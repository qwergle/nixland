# CachyOS kernels and driver, and mesa without panfrost.
{ flake-inputs, ... }:

{
  nixpkgs.overlays =
    let
      dropPanfrost = mesa:
        (mesa.override {
          galliumDrivers = builtins.filter (d: d != "panfrost") mesa.galliumDrivers;
          vulkanDrivers = builtins.filter (d: d != "panfrost") mesa.vulkanDrivers;
        }).overrideAttrs (old: {
          mesonFlags = builtins.map (
            flag:
              if flag == "-Dpanfrost-virtio=true" then
                "-Dpanfrost-virtio=false"
              else if flag == "-Dtools=asahi,panfrost" then
                "-Dtools=asahi"
              else
                flag
          ) old.mesonFlags;
          postInstall = builtins.replaceStrings [
            "moveToOutput bin/panfrost_compile $cross_tools\n"
            "moveToOutput bin/panfrost_texfeatures $cross_tools\n"
            "moveToOutput bin/panfrostdump $cross_tools\n"
          ] [ "" "" "" ] old.postInstall;
        });
    in [
      flake-inputs.cachyos.overlays.pinned
      (final: prev: {
        mesa = dropPanfrost prev.mesa;

        pkgsi686Linux = prev.pkgsi686Linux.extend (final32: prev32: {
          mesa = dropPanfrost prev32.mesa;
        });
      })
    ];
}
