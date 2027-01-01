# multi-user flake setup, shared by every machine (see hosts/ for the rest)
# shamelessly copied (with major changes) from github:TLATER/dotfiles/nixos-config/default.nix
{
  config,
  pkgs,
  flake-inputs,
  ...
}: {
  imports = [
    flake-inputs.home-manager.nixosModules.home-manager
    flake-inputs.peerix.nixosModules.peerix
    flake-inputs.sops-nix.nixosModules.sops

    # i just use the protonvpn flatpak LMAO
  ];

  nix = {
    # package = pkgs.nixFlakes;

    settings = {
      auto-optimise-store = true;
      experimental-features = ["nix-command" "flakes"];
      # sway is awesome and hyprland is for losers
      # TODO: **DELETE ABOVE COMMENT IF I EVER START USING HYPRLAND**
    };

    gc = {
      automatic = true;
      dates = "Thu"; # change maybe?
    };

    # make the nixpkgs flake input be used for various nix commands
    nixPath = ["nixpkgs=${flake-inputs.nixpkgs}"];
    registry.nixpkgs = {
      from = {
        id = "nixpkgs";
        type = "indirect";
      };
      flake = flake-inputs.nixpkgs;
    };
  };

  sops = {
    gnupg = {
      home = "/var/lib/sops";
      sshKeyPaths = [];
    };

    defaultSopsFile = /etc/sops/secrets.yaml;
    validateSopsFiles = false;
  };

  services.peerix = {
    enable = true;
    openFirewall = true;
    user = "peerix";
    group = "peerix";

# peerix passes --listen, which nix-serve-ng calls --socket.
package = flake-inputs.peerix.packages.${pkgs.stdenv.hostPlatform.system}.peerix-unwrapped.overridePythonAttrs (_: {
  propagatedBuildInputs = [
    pkgs.nix
    (pkgs.writeShellScriptBin "nix-serve" ''
      if [ "$1" = --listen ]; then shift; set -- --socket "$@"; fi
      exec ${pkgs.nix-serve-ng}/bin/nix-serve "$@"
    '')
  ];
});
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs.flake-inputs = flake-inputs; # pass it down
  };

  boot = {
    tmp.cleanOnBoot = true;
    plymouth.enable = true;
    # kernelPackages = pkgs.linuxPackages_latest;

    loader = {
      timeout = 5; # 0 would hide the menu, and athena's eac entry with it
      efi.canTouchEfiVariables = true;

      systemd-boot = {
        enable = true;
        configurationLimit = 5;
        editor = false;
      };
    };
  };

  # fileSystems."/nix".options = ["defaults" "noatime"];

  networking = {
    wireless = {
      enable = true;

      allowAuxiliaryImperativeNetworks = true;
      userControlled = true;
    };
    networkmanager.enable = true;
  };
  systemd.network.wait-online.anyInterface = true;

  time.timeZone = "America/New_York";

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

  nixpkgs.config.allowUnfree = true;

  users = {
    defaultUserShell = pkgs.fish;

    groups = {
      peerix = {};
      network = {};
    };

    users = {
      charlotte = {
        isNormalUser = true;
        description = "charlotte";
        extraGroups = ["wheel" "video" "networkmanager" "seat"];
      };

      peerix = {
        group = "peerix";
        isSystemUser = true;
      };
    };
  };

  # make sure man -k works
  documentation.man.cache.enable = true;

  environment.systemPackages = with pkgs; [
    git # for managing nixos config, flakes, sync, etc -- why would you not need git??
    home-manager # per-user config
    pavucontrol # in case the user doesn't have audio (this can't be in the user config)
    wpa_supplicant_gui # for managing wireless networks

    firefox
    vim
    tmux
    wget

    usbutils # lsusb
  ];

  programs = {
    dconf.enable = true;
    fish.enable = true;
  };

  services.displayManager.regreet.enable = true;

  fonts = {
    enableDefaultPackages = true;

    packages = with pkgs; [
      hack-font
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
    ];

    fontconfig = {
      defaultFonts = {
        serif = ["NotoSerif"];
        sansSerif = ["NotoSans"];
        monospace = ["Hack"];
      };
    };
  };

  # configure xdg desktop portal
  # TODO: ADD CONFIG FOR MORE WMs AND DEs
  xdg = {
    portal = {
      enable = true;

      config = {
        # configure sway
        sway = {
          default = [ "gtk" ];
          "org.freedesktop.impl.Screenshot" = [ "wlr" ];
          "org.freedesktop.impl.ScreenCast" = [ "wlr" ];
        };
      };

      extraPortals = with pkgs; [
        xdg-desktop-portal-wlr
        xdg-desktop-portal-gtk
      ];
    };
  };
  programs.sway.enable = true;

  services = {
    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };

    nscd.enableNsncd = true;
    blueman.enable = true;
    chrony.enable = true;
    pcscd.enable = true; # i dont use yubikey or whatever yet but it couldn't hurt to add support for later
    flatpak.enable = true;
    fstrim.enable = true;
    fwupd.enable = true;
    gvfs.enable = true; # needed for some gnome stuff (links)
    openssh.enable = true;
    seatd.enable = true; # needed for wlroots
  };

  hardware = {
    bluetooth.enable = true;
    enableRedistributableFirmware = true;
  };

  security = {
    rtkit.enable = true; # for real-time audio i think?
    polkit.enable = true; # for sway/wayland
  };

}
