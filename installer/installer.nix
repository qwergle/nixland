# Minimal NixOS live image carrying the guided athena installer.
# Build: nix build ./installer      Flash: sudo ./installer/flash.sh /dev/sdX
{ lib, modulesPath, pkgs, ... }:

{
  imports = [ (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix") ];

  isoImage.volumeID = lib.mkForce "ATHENA_INSTALL";
  isoImage.squashfsCompression = "zstd -Xcompression-level 6";

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "install-athena";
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
      exec install-athena "$@"
    '';
  };

  services.getty.helpLine = lib.mkForce ''

    athena installer. Get online first (nmtui), then run:  sudo install-athena
    Rehearse without changing anything:                    sudo install-athena --dry-run
  '';
}
