# Minimal NixOS live image carrying the guided installer and the
# config for both machines.
# Build: nix build ./installer      Flash: sudo ./installer/flash.sh /dev/sdX
{ lib, modulesPath, pkgs, ... }:

{
  imports = [ (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix") ];

  isoImage.volumeID = lib.mkForce "NIXLAND_INSTALL";
  isoImage.squashfsCompression = "zstd -Xcompression-level 6";

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "install-nixland";
      runtimeInputs = with pkgs; [
        coreutils curl dosfstools e2fsprogs exfatprogs findutils gawk gnugrep
        gptfdisk parted rsync util-linux
      ];
      text = builtins.readFile ./install.sh;
    })
    pkgs.git
    pkgs.gh
    pkgs.vim
  ];

  # The old path keeps working: sudo /etc/install.sh
  environment.etc."install.sh" = {
    mode = "0755";
    text = ''
      #!/bin/sh
      exec install-nixland "$@"
    '';
  };

  environment.etc."nixland".source = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [ ../flake.nix ../flake.lock ../modules ../hosts ];
  };

  services.getty.helpLine = lib.mkForce ''

    nixland installer. Get online first (nmtui), then run:  sudo install-nixland
    Rehearse without changing anything:                     sudo install-nixland --dry-run
  '';
}
