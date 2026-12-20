{ config, pkgs, flake-inputs, ... }@allargs:

{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "charlotte";
  home.homeDirectory = "/home/charlotte";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.05"; # Please read the comment before changing.
  nixpkgs.config = { allowBroken = true; allowUnfree = true; };

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = [
    pkgs.kdePackages.dolphin
    pkgs.corefonts
    pkgs.nerd-fonts.symbols-only
    pkgs.hack-font
    pkgs.noto-fonts
    pkgs.noto-fonts-cjk-sans
    pkgs.noto-fonts-cjk-serif
    pkgs.noto-fonts-color-emoji
    pkgs.atkinson-hyperlegible-next
    pkgs.atkinson-hyperlegible-mono
    pkgs.grim
    pkgs.slurp
    pkgs.jq
    pkgs.wl-clipboard
    pkgs.swaylock
    pkgs.swayidle
    pkgs.gh
  ];

  fonts.fontconfig.enable = true;
  fonts.fontconfig.defaultFonts = {
    sansSerif = ["Atkinson Hyperlegible Next" "Noto Sans" "Symbols Nerd Font"];
    monospace = ["Atkinson Hyperlegible Mono" "Hack" "Noto Sans Mono" "Symbols Nerd Font"];
    serif = ["Times New Roman" "Noto Serif" "Symbols Nerd Font"];
  };

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';

    # ".config/wezterm/wezterm.lua" = ...
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/charlotte/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    # EDITOR = "emacs";
  };

  services = {
    kanshi = {
      enable = true;
      systemdTarget = "sway-session.target";

      settings = [
        {
	  profile = {
	    name = "fallback";
	    outputs = [
	      { criteria = "*"; status = "enable"; }
	    ];
          };
        }
      ];
    };
  };

  wayland.windowManager.sway = import ./sway_config.nix allargs;
  programs.waybar = import ./waybar.nix allargs;

  stylix.base16Scheme = "${pkgs.fetchurl {
    url = "raw.githubusercontent.com/vic/base16-rebecca/refs/heads/master/rebecca.yaml";
    hash = "sha256-xjyi5cQayW6rbnjxW9KD+w7MMNP810eUYlSpiNnNyZw=";
  }}";

  programs.nixvim = {
    enable = true;
    imports = [ ./nixvim.nix ];

    # import Miami Heat
#   extraConfigVim = "source ${flake-inputs.iterm2-color-schemes}/vim/Miami-Heat.vim";
    extraPlugins = [
      (pkgs.vimUtils.buildVimPlugin {
        name = "Miami-Heat";
        src = pkgs.runCommand "Miami-Heat-src" { } ''
          mkdir -p $out/colors
          cp ${flake-inputs.iterm2-color-schemes}/vim/Miami-Heat.vim $out/colors/Miami-Heat.vim
        '';
      })
    ];
    colorscheme = "Miami-Heat";
  };
  programs.wofi = {
    enable = true;
    settings = {
      width = 800;
      height = 400;
      insensitive = true;
      mode = "drun,run";
    };
  };
  programs.wezterm = {
    enable = true;
    colorSchemes = {
      "Miami Heat" = (builtins.fromTOML (builtins.readFile "${flake-inputs.iterm2-color-schemes}/wezterm/Miami Heat.toml")).colors;
    };
    settings = {
      color_scheme = "Miami Heat";
      hide_tab_bar_if_only_one_tab = true;
      use_fancy_tab_bar = false;
      font_size = 8;
    };
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
