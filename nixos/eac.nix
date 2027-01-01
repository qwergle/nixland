# eac.nix: Epic Easy Anti-Cheat as its own boot entry.
#
# The default entry runs an ordinary kernel. The "eac" entry runs the
# CachyOS-signed EAC kernel, its matching NVIDIA driver and the Epic service.
#
# Needs, in the flake that imports it (athena already uses all three):
#   cachyos.nixosModules.cachyos-eac
#   cachyos.nixosModules.epic-eac
#   nixpkgs.overlays = [ cachyos.overlays.pinned ]
#
# See ../README.md for setup and the Secure Boot trade-off.
{ lib, pkgs, ... }:

{
  # ── default entry ─────────────────────────────────────────────────────────
  # mkForce so this wins over an older `cachyos-eac.enable = true` elsewhere.
  cachyos-eac.enable = lib.mkForce false;
  services.epic-eac.enable = lib.mkForce false;

  # The bootloader is installed by the default system, never by a
  # specialisation, so the signed systemd-boot has to be enabled out here.
  cachyos-eac.enableBootloader = lib.mkForce true;

  # root-config.nix sets timeout = 0, which hides the menu (and this entry).
  boot.loader.timeout = lib.mkForce 5;

  # ── "eac" entry ───────────────────────────────────────────────────────────
  # A specialisation inherits everything above, so it needs a stronger
  # priority than mkForce (50) to flip those options back.
  specialisation.eac.configuration = {
    system.nixos.tags = [ "eac" ];

    cachyos-eac.enable = lib.mkOverride 40 true;
    services.epic-eac.enable = lib.mkOverride 40 true;

    boot.kernelPackages = lib.mkForce pkgs.cachyosKernels.linuxPackages-cachyos-eac;

    # Only the signed open module is accepted (RTX 2070 = Turing, supported).
    hardware.nvidia = {
      open = lib.mkForce true;
      package = lib.mkForce pkgs.cachyosKernels.linuxPackages-cachyos-eac.nvidiaPackages.stable;
    };
  };
}
