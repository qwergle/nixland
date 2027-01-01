# Athena installer ISO — a custom NixOS installer for this exact machine. ⚓
#
# Builds a bootable ISO that carries install.sh (a guided auto-installer).
# Written 2026-11-01 (keel), alongside the nixos flake.
#
# Build:   nix build .#nixosConfigurations.athena-iso.config.system.build.isoImage
# Flash:   sudo dd if=result/iso/*.iso of=/dev/sdX bs=4M status=progress oflag=sync
# Then boot it, log in as nixos / nixos, and run:  sudo /etc/install.sh

{ config, pkgs, lib, flake-inputs, ... }:

{
  imports = [
    "${flake-inputs.nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
  ];

  # ── the image itself ──────────────────────────────────────────────────────
  isoImage = {
    isoName = lib.mkForce "athena-installer-${config.system.nixos.release}.iso";
    volumeID = "ATHENA_INSTALL";
    makeEfiBootable = true;   # systemd-boot on the installed system
    makeUsbBootable = true;
  };

  # ── tools the installer script + a human need ─────────────────────────────
  environment.systemPackages = with pkgs; [
    git       # nixos-install --flake copies the flake via git
    curl
    vim
  ];

  # ── login on the live image (changing this would be pointless security) ───
  users.users.root.initialPassword = "nixos";
  users.users.nixos = {
    isNormalUser = true;
    initialPassword = "nixos";
    extraGroups = [ "wheel" ];
  };

  # ── carry the guided installer ────────────────────────────────────────────
  environment.etc."install.sh".source = ./install.sh;

  # handy boot banner
  services.getty.greetingLine = ''\l — athena installer · log in as nixos / nixos · run: sudo /etc/install.sh'';
}
