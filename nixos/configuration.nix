# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, flake-inputs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      flake-inputs.epic-games-launcher.nixosModules.default
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "athena"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/New_York";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."charlotte" = {
    isNormalUser = true;
    description = "charlotte";
    extraGroups = [ "networkmanager" "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDMlWBh7bE6FJ1hTuRYx7zjoQZQsSLNY9g1E4OJITBG9 keel@athena"
    ];
    packages = with pkgs; [];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # athena has no swap partition (install.sh partitions ESP + root only).
  # 8G swapfile, created automatically at activation. (keel 2026-11-07)
  swapDevices = [ { device = "/swapfile"; size = 20480; } ];


  # ── NVIDIA + gaming (added 2026-11-01, keel) ─────────────────────────
  # Proprietary NVIDIA driver (desktop GPU).
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true; # Steam needs 32-bit GL
  };

  hardware.nvidia = {
    # Wayland (sway) needs modesetting.
    modesetting.enable = true;
    open = true; # we are running a 2070
    nvidiaSettings = true;
  };

  # Steam with firewall holes for in-home streaming / remote play.
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };
  programs.gamemode.enable = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    git # for flakes
    vim # editor
    wget
    chromium # the household memory wall window (keel 2026-11-22)

    sbctl
    mokutil
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Local model serving on the GPU (keel 2026-11-20)
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
  };

  # for fortnite
  cachyos-eac.enable = true;
  services.epic-eac.enable = true;
  programs.epic-games-launcher.enable = true;

  # keel 2026-11-22: ollama-cuda's GPU discovery watchdog timed out because the
  # runner could not reach the driver's libcuda. Expose the NixOS driver libs
  # and keep the NVIDIA device nodes visible to the service.
  systemd.services.ollama = {
    environment.LD_LIBRARY_PATH = "/run/opengl-driver/lib";
    serviceConfig = {
      PrivateDevices = false;
      DeviceAllow = [
        "/dev/nvidia0 rw"
        "/dev/nvidiactl rw"
        "/dev/nvidia-modeset rw"
        "/dev/nvidia-uvm rw"
        "/dev/nvidia-uvm-tools rw"
      ];
    };
  };

  # ── The household memory wall, as a normal window (keel 2026-11-22) ────────
  # chromium lives on PATH so sway can open the page like any other window:
  #   exec chromium --app="file:///home/charlotte/playground/household-memory.html"
  # (a boot-time kiosk is possible with services.cage, but it pins tty1 and the
  # only ways out are another TTY + `sudo systemctl stop cage`.)

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?

}
