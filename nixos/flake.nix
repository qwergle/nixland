# the flake that configures the configurations
# also stolen from TLATER, with some minor adjustments
{
  description = "root configuration of The System";

  inputs = {
    # nixos related inputs
    # nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-unfree = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nixpkgs-stable.follows = "nixpkgs";
    };
    peerix = {
      url = "github:sophronesis/peerix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cachyos.url = "github:xddxdd/nix-cachyos-kernel";
    epic-games-launcher.url = "github:Hy4ri/epic-games-launcher-flake";

    # home-manager related inputs
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nurpkgs.url = "github:nix-community/NUR";
    nixpkgs.follows = "cachyos/nixpkgs";
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    sops-nix,
    cachyos,
    epic-games-launcher,
    ...
  } @ inputs: {
    nixosConfigurations = {
      athena-iso = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [ ./installer.nix ];
        specialArgs.flake-inputs = inputs;
      };

      athena = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./root-config.nix
          ./configuration.nix # TODO: ABSORB INTO ROOT-CONFIG
          ./hardware-configuration.nix
          ./vr.nix
          ./eac.nix

          cachyos.nixosModules.cachyos-eac
          cachyos.nixosModules.epic-eac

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
                cachyos.overlays.pinned
                (final: prev: {
                  mesa = dropPanfrost prev.mesa;

                  pkgsi686Linux = prev.pkgsi686Linux.extend (final32: prev32: {
                    mesa = dropPanfrost prev32.mesa;
                  });
                })
              ];
          }
        ];
        specialArgs.flake-inputs = inputs;
      };
    };
  };
}
