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
    pkgs.ripgrep
    pkgs.opencode
  ];

  fonts.fontconfig.enable = true;
  fonts.fontconfig.defaultFonts = {
    sansSerif = ["Atkinson Hyperlegible Next" "Noto Sans" "Symbols Nerd Font"];
    monospace = ["Atkinson Hyperlegible Mono" "Hack" "Noto Sans Mono" "Symbols Nerd Font"];
    serif = ["Times New Roman" "Noto Serif" "Symbols Nerd Font"];
  };
  gtk = {
    enable = true;
    colorScheme = "dark";

    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    iconTheme = {
        name = "Adwaita";
        package = pkgs.adwaita-icon-theme;
    };
    cursorTheme = {
        name = "Adwaita";
        package = pkgs.adwaita-icon-theme;
        size = 24;
    };
    font = {
        name = "Noto Sans";
        size = 10;
        package = pkgs.noto-fonts;
    };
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

    swaync = {
      enable = true;
      settings = {
        "$schema" = "/etc/xdg/swaync/configSchema.json";
        positionX = "right";
        positionY = "top";
        control-center-margin-top = 0;
        control-center-margin-bottom = 0;
        control-center-margin-right = 0;
        control-center-margin-left = 0;
        notification-icon-size = 16;
        notification-body-image-height = 25;
        notification-body-image-width = 50;
        timeout = 10;
        timeout-low = 5;
        timeout-critical = 0;
        fit-to-screen = true;
        control-center-width = 400;
        control-center-height = 600;
        notification-window-width = 400;
        keyboard-shortcuts = true;
        image-visibility = "when-available";
        transition-time = 200;
        hide-on-clear = false;
        hide-on-action = true;
        script-fail-notify = true;
      };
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
      "Noctis Lilac" = (builtins.fromTOML (builtins.readFile "${flake-inputs.iterm2-color-schemes}/wezterm/Noctis Lilac.toml")).colors;
    };
    settings = {
      # synced with ~/.wezterm.lua
      default_prog = [ "${pkgs.fish}/bin/fish" ];
      hide_tab_bar_if_only_one_tab = true;
      use_fancy_tab_bar = false;
      font_size = 8;
    };
    extraConfig = ''
      local act = wezterm.action

      -- wezterm.gui is not available to the mux server, so take care to
      -- do something reasonable when this config is evaluated by the mux
      local function get_appearance()
        if wezterm.gui then
          return wezterm.gui.get_appearance()
        end
        return 'Dark'
      end

      local function scheme_for_appearance(appearance)
        if appearance:find 'Light' then
          return 'Noctis Lilac'
        else
          return 'Miami Heat'
        end
      end

      return {
        color_scheme = scheme_for_appearance(get_appearance()),
        font = wezterm.font_with_fallback { 'Atkinson Hyperlegible Mono', 'Noto Color Emoji', 'Noto Sans Mono CJK JP', 'Noto Sans Mono CJK SC', 'Noto Sans Mono CJK KR' },
        keys = {
          {
            key = 'c',
            mods = 'CTRL',
            action = wezterm.action_callback(function(window, pane)
              selection_text = window:get_selection_text_for_pane(pane)
              is_selection_active = string.len(selection_text) ~= 0
              if is_selection_active then
                window:perform_action(wezterm.action.CopyTo('ClipboardAndPrimarySelection'), pane)
              else
                window:perform_action(wezterm.action.SendKey{ key='c', mods='CTRL' }, pane)
              end
            end),
          },
          { key = 'v', mods = 'CTRL', action = act.PasteFrom 'Clipboard' },
          { key = 'v', mods = 'CTRL', action = act.PasteFrom 'PrimarySelection' },
          { key = 'UpArrow', mods = 'CTRL', action = act.ScrollToPrompt(-1) },
          { key = 'DownArrow', mods = 'CTRL', action = act.ScrollToPrompt(1) },
        },
        hyperlink_rules = wezterm.default_hyperlink_rules(),
      }
    '';
  };

  programs.tmux = {
    enable = true;
    # synced with ~/nixvim/tmux/tmux.conf
    extraConfig = ''
      # tmux.conf — keel ⚓ 2026-12-03
      # Prefix is C-a (screen/dotfiles convention); C-b still works as a second prefix.
      # Everything is commented so you can learn by editing.

      # --- terminal / rendering -------------------------------------------------
      set -g default-terminal "tmux-256color"
      set -ag terminal-overrides ",*:RGB"        # truecolor for nvim
      set -sg escape-time 10                     # snappy ESC (nvim insert mode)
      set -g focus-events on                     # nvim FocusGained/autocmds
      set -g history-limit 10000                 # deep scrollback

      # --- quality of life ------------------------------------------------------
      set -g mouse on                            # click panes, scroll, resize
      set -g base-index 1                        # windows start at 1
      setw -g pane-base-index 1                  # panes too
      set -g renumber-windows on                 # no gaps when closing windows
      setw -g mode-keys vi                       # vi keys in copy mode
      set -g set-clipboard on                    # OSC52 to system clipboard

      # --- prefix -----------------------------------------------------------------
      unbind C-b
      set -g prefix C-a
      bind C-a send-prefix                       # C-a C-a sends a literal C-a
      bind C-b send-prefix                       # keep C-b as an alternative

      # --- reload -----------------------------------------------------------------
      bind r source-file ~/.config/tmux/tmux.conf \; display "~/.config/tmux/tmux.conf reloaded"

      # --- panes: split with | and - ---------------------------------------------
      unbind '"'
      unbind %
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"   # new window in same dir
      bind x kill-pane
      bind X kill-pane -a                        # kill all other panes

      # --- pane navigation: vim keys, no prefix for Alt-arrows --------------------
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R
      bind -n M-h select-pane -L
      bind -n M-j select-pane -D
      bind -n M-k select-pane -U
      bind -n M-l select-pane -R

      # --- window navigation ------------------------------------------------------
      bind Tab last-window                       # C-a Tab = previous window
      bind -n M-1 select-window -t 1
      bind -n M-2 select-window -t 2
      bind -n M-3 select-window -t 3
      bind -n M-4 select-window -t 4
      bind -n M-5 select-window -t 5

      # --- pane resizing (repeatable) --------------------------------------------
      bind -r H resize-pane -L 5
      bind -r J resize-pane -D 5
      bind -r K resize-pane -U 5
      bind -r L resize-pane -R 5

      # --- copy mode --------------------------------------------------------------
      bind Enter copy-mode                       # C-a Enter enters copy mode
      # v to select, y to yank (tmux 3.x uses vi keys already)

      # --- status bar -------------------------------------------------------------
      set -g status-interval 5
      set -g status-position bottom
      set -g status-left "[#S] "
      set -g status-right "%H:%M  #H"
      setw -g window-status-current-format "#[bold] #I:#W "
      setw -g window-status-format " #I:#W "
      setw -g window-status-current-style "fg=#1e1e2e,bg=#89b4fa"
      setw -g window-status-style "fg=#a6adc8"
      set -g status-style "fg=#cdd6f4,bg=#1e1e2e"
      set -g message-style "fg=#1e1e2e,bg=#f9e2af"

      # --- tidiness ---------------------------------------------------------------
      setw -g automatic-rename on
      setw -g allow-rename off
      set -g detach-on-destroy off               # closing a session doesn't kill the client
    '';
  };

  programs.fish = {
    enable = true;
    shellAliases = {
      dotfiles = "/usr/bin/git --git-dir=$HOME/Dotfiles --work-tree=$HOME";
    };
    shellInit = ''
      set -q GHCUP_INSTALL_BASE_PREFIX[1]; or set GHCUP_INSTALL_BASE_PREFIX $HOME ; set -gx PATH $HOME/.cabal/bin $HOME/.ghcup/bin $PATH # ghcup-env

      # Added by Antigravity CLI installer
      set -gx PATH "$HOME/.local/bin" $PATH
    '';
  };

  xdg.configFile."fish/conf.d/artcraft.fish".text = ''
    # ArtCraft apps installed via `nix profile install` live in ~/.nix-profile/bin.
    # They still need the SYSTEM graphics drivers (host Mesa/Vulkan) — the nix
    # RPATH hides them, so LD_LIBRARY_PATH=/usr/lib64 at RUN time only.
    function craft
        if test (count $argv) -lt 1
            echo "usage: craft <app> [args...]   (vectorcraft, photocraft, filmcraft, ...)"
            return 1
        end
        set -l app $argv[1]
        env LD_LIBRARY_PATH=/usr/lib64 ~/.nix-profile/bin/$app $argv[2..-1]
    end
    # direct commands too, for muscle memory:
    function vectorcraft; craft vectorcraft $argv; end
    function photocraft; craft photocraft $argv; end
    function filmcraft; craft filmcraft $argv; end
    function solidcraft; ~/.local/bin/solidcraft $argv; end
    function effectcraft; craft effectcraft $argv; end
    function designcraft; craft designcraft $argv; end
  '';

  # synced with ~/.config/waybar/focus_represent.fish
  xdg.configFile."waybar/focus_represent.fish".text = ''
    set old_hash ""
    set max_length $argv[1]

    while true
        set tree (swaymsg -t get_tree)
        set hash (echo $tree | md5sum)
        if test $hash != $old_hash
            set old_hash $hash
        #        set tiny (echo $tree | jq -r 'def represent(first_layer): if .layout == "none" then (if first_layer then .name else .app_id[:1] end) else {"splitv": "V[", "splith": "H[", "tabbed": "T[", "stacked": "S["}[.layout] + (reduce .nodes[] as $i (""; . + ($i | represent(false)) + " "))[:-1] + "]" end;
        # .. | select(.focused? == true) | represent(true)')
        #        set short (echo $tree | jq -r 'def represent(first_layer): if .layout == "none" then (if first_layer then .name else .app_id end) else {"splitv": "V[", "splith": "H[", "tabbed": "T[", "stacked": "S["}[.layout] + (reduce .nodes[] as $i (""; . + ($i | represent(false)) + " "))[:-1] + "]" end;
        # .. | select(.focused? == true) | represent(true)')
        # if test (echo $short | wc -c) -gt $max_length
        #            echo $tiny
        # else
            set title (echo $tree | jq -r 'def represent: if .layout == "none" then .name else {"splitv": "V[", "splith": "H[", "tabbed": "T[", "stacked": "S["}[.layout] + (reduce .nodes[] as $i (""; . + ($i | represent) + ", "))[:-2] + "]" end;
        .. | select(.focused? == true) | represent')
            set title (string replace -a \n ' ' -- $title)
        if test (string length -- "$title") -gt $max_length
                set title (echo $title | sed 's/\(.*\)/\1 /')
        end
        #         if test (echo $long | wc -c) -gt $max_length
        #             echo $short
        #         else
        #             echo $long
        #         end
        #     end
        end
        echo (string sub --e $max_length -- $title)
        if test (string length -- "$title") -gt $max_length
            set title (echo $title | sed 's/\(.\)\(.*\)/\2\1/')
        end
        sleep 0.02
    end
  '';

  programs.alacritty = {
    enable = true;
    settings = {
      general.import = [ "~/.config/alacritty/tempus-themes/tempus_totus.toml" ];
      font = {
        size = 9.0;
        normal = {
          family = "Atkinson Hyperlegible Mono";
          style = "Regular";
        };
      };
      terminal.shell = {
        program = "/usr/local/bin/elvish";
        args = [ ];
      };
    };
  };

  # synced with ~/.config/alacritty/tempus-themes/tempus_totus.toml
  xdg.configFile."alacritty/tempus-themes/tempus_totus.toml".text = ''
    # vi:ft=toml
    # name = 'Tempus Totus'
    # author = 'Protesilaos Stavrou (https://protesilaos.com)'
    # description = 'Light theme for prose or for coding in an open space (WCAG AAA compliant)'

    [colors.bright]
    black = "#5e4b4f"
    blue = "#2d45b0"
    cyan = "#005289"
    green = "#4a5500"
    magenta = "#700dc9"
    red = "#992030"
    white = "#ffffff"
    yellow = "#8a3600"

    [colors.cursor]
    cursor = "#4a484d"
    text = "#ffffff"

    [colors.normal]
    black = "#4a484d"
    blue = "#1d3ccf"
    cyan = "#185570"
    green = "#005d26"
    magenta = "#88267a"
    red = "#a50000"
    white = "#efefef"
    yellow = "#714700"

    [colors.primary]
    background = "#ffffff"
    foreground = "#4a484d"

    [colors.selection]
    background = "#4a484d"
    text = "#ffffff"
  '';

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
