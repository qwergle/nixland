# bell: a ThinkCentre used as a terminal. Same user and sway desktop as athena,
# without the NVIDIA, gaming, VR and local-model parts.
{ pkgs, ... }:

{
  imports = [ ./keyd.nix ];

  networking.hostName = "bell";
  networking.networkmanager.enable = true;

  boot.loader = {
    systemd-boot.enable = true;
    systemd-boot.configurationLimit = 5;
    systemd-boot.editor = false;
    efi.canTouchEfiVariables = true;
    timeout = 3;
  };

  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  nix = {
    settings.experimental-features = [ "nix-command" "flakes" ];
    settings.auto-optimise-store = true;
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };
  nixpkgs.config.allowUnfree = true;

  users.defaultUserShell = pkgs.zsh;
  users.users.charlotte = {
    isNormalUser = true;
    extraGroups = [ "wheel" "video" "networkmanager" ];
  };

  # Compressed swap in RAM; no swap partition needed.
  zramSwap.enable = true;

  # Integrated graphics, whichever vendor.
  hardware.graphics.enable = true;
  hardware.enableRedistributableFirmware = true;
  hardware.bluetooth.enable = true;

  programs = {
    sway.enable = true;
    zsh.enable = true;
    dconf.enable = true;
  };

  security.rtkit.enable = true;
  services = {
    displayManager.regreet.enable = true;
    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };
    openssh.enable = true;
    openssh.settings.PermitRootLogin = "no";
    fstrim.enable = true;
    fwupd.enable = true;
  };

  fonts.packages = with pkgs; [
    hack-font
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  environment.systemPackages = with pkgs; [
    firefox
    foot
    git
    home-manager
    pavucontrol
    tmux
    vim
  ];

  system.stateVersion = "27.05";
}
