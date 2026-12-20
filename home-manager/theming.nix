{ config, pkgs, flake-inputs, ... }@allargs:
let scheme = (builtins.fromTOML (builtins.readFile "${flake-inputs.iterm2-color-schemes}/otty/Miami Heat.ottytheme")).terminal;
    color = index: builtins.elemAt scheme.palette (index - 1);
  in
{
  wayland.windowManager.sway.config.colors = {
    focused = {
      background  = color 1;
      border      = scheme.cursor;
      childBorder = color 9;
      indicator   = scheme.cursor;
      text        = scheme.cursor;
    };
    unfocused = {
      background  = color 1;
      border      = color 9;
      childBorder = color 9;
      indicator   = scheme.cursor;
      text        = color 9;
    };
    focusedInactive = {
      background  = color 9;
      border      = scheme.cursor;
      childBorder = color 9;
      indicator   = scheme.cursor;
      text        = color 1;
    };
  };

  programs.waybar.settings.mainBar."clock".tooltip-format = "<span color='${color 8}'><tt><small>{calendar}</small></tt></span>";
  programs.waybar.settings.mainBar."clock".calendar = {
    mode-mon-col = 4;
    weeks-pos = "left";
    on-scroll = 1;
    on-click-right = "mode";
    format = {
      months = "<span color='${scheme.cursor}'><b>{}</b></span>";
      weeks = "<span color='${color 1}'><b>{}</b></span>";
      weekdays = "<span color='${color 5}'><b>{}</b></span>";
      today = "<span color='${scheme.cursor}'><b><u>{}</u></b></span>";
    };
  };
  # TODO: mark previously focused workspace somehow
  programs.waybar.style = ''
    * {
      border: none;
      border-radius: 0;
      font-family: "Atkinson Hyperlegible Mono", "Source Sans Pro", "FontAwesome 6 Free";
      font-size: 13px;
      box-shadow: none;
      text-shadow: none;
      transition-duration: 0s;
    }

    window#waybar {
      color: ${scheme.cursor};
      background-color: alpha(${color 1}, 0.6);
      border-bottom: 2px solid alpha(${scheme.cursor}, 0.4);
      margin-bottom: 0;
    }

    window#waybar.solo {
      color: ${scheme.cursor};
    }

    #workspaces {
      margin-right: 5px;
    }

    #custom-scratchpad {
      margin-right: 5px;
      padding: 0px 5px;
    }

    #workspaces button {
      padding: 0 5px;
      color: ${color 9};
    }

    #workspaces button.focused {
      color: ${scheme.cursor};
    }

    #workspaces button.visible {
      color: ${scheme.cursor};
    }

    #workspaces button.urgent {
      color: ${color 3};
    }

    #mode,
    #battery,
    #cpu,
    #memory,
    #network,
    #bluetooth,
    #pulseaudio,
    #idle_inhibitor,
    #temperature,
    #custom-layout,
    #backlight {
      margin: 0px 6px 0px 10px;
      /* min-width: 30px; */
    }

    #clock {
      margin: 0px 6px 0px 10px;
    }

    #battery.warning {
      color: ${color 4};
    }

    #battery.critical {
      color: ${color 12};
    }

    #battery.charging {
      color: ${scheme.foreground};
    }

    #bluetooth.disabled {
      color: ${color 9};
    }

    #bluetooth.off {
      color: ${color 9};
    }

    #bluetooth.connected {
      color: ${color 3};
    }

    /* ── netmath marathon bar (pace-aware) ─────────────────────────────── */
    #custom-netmath {
      min-width: 64px;
      border-radius: 3px;
      padding: 0 6px;
    }
    #custom-netmath.good { background-color: ${color 3}; color: ${scheme.background}; }
    #custom-netmath.warn { background-color: ${color 4}; color: ${scheme.background}; }
    #custom-netmath.bad  { background-color: ${color 2}; color: ${scheme.foreground}; }

    /* ── pomodoro bar ──────────────────────────────────────────────────── */
    #custom-pomodoro {
      min-width: 56px;
      border-radius: 3px;
      padding: 0 6px;
      background-color: ${color 6};
      color: ${scheme.foreground};
    }
  '';

  # synced with ~/.config/swaync/style.css
  services.swaync.style = ''
    @define-color cc-bg alpha(${color 1}, 0.4);

    @define-color noti-text-color ${scheme.cursor};
    @define-color noti-border-color alpha(${scheme.cursor}, 0.4);
    @define-color noti-bg alpha(${color 1}, 0.4);
    @define-color noti-bg-hover ${color 1};
    @define-color noti-bg-focus alpha(${color 1}, 0.6);
    @define-color noti-close-bg alpha(${scheme.foreground}, 0.1);
    @define-color noti-close-bg-hover alpha(${scheme.foreground}, 0.15);

    @define-color bg-selected #21a4df;

    * {
      font-family: "Atkinson Hyperlegible Mono";
      font-size: 10px;
    }

    .notification-row {
      outline: none;
    }

    .notification-row:focus,
    .notification-row:hover {
      background: @noti-bg-focus;
    }

    .notification {
      border-radius: 3px;
      margin: 3px 3px;
      box-shadow: 0 0 0 1px rgba(0, 0, 0, 0.3), 0 1px 3px 1px rgba(0, 0, 0, 0.7),
        0 2px 6px 2px rgba(0, 0, 0, 0.3);
      padding: 0;
    }

    .critical {
      background: @bg-selected;
      padding: 0px;
      border-radius: 2px;
    }

    .notification-content {
      background: transparent;
      padding: 2px;
      border-radius: 2px;
    }

    .close-button {
      background: @noti-close-bg;
      color: @noti-text-color;
      text-shadow: none;
      padding: 0;
      border-radius: 100%;
      margin-top: 10px;
      margin-right: 16px;
      box-shadow: none;
      border: none;
      min-width: 5px;
      min-height: 5px;
    }

    .close-button:hover {
      box-shadow: none;
      background: @noti-close-bg-hover;
      transition: all 0.15s ease-in-out;
      border: none;
    }

    .notification-default-action,
    .notification-action {
      padding: 4px;
      margin: 0;
      box-shadow: none;
      background: @noti-bg;
      border: 1px solid @noti-border-color;
      color: white;
    }

    .notification-default-action:hover,
    .notification-action:hover {
      -gtk-icon-effect: none;
      background: @noti-bg-hover;
    }

    .notification-default-action {
      border-radius: 2px;
    }

    /* When alternative actions are visible */
    .notification-default-action:not(:only-child) {
      border-bottom-left-radius: 0px;
      border-bottom-right-radius: 0px;
    }

    .notification-action {
      border-radius: 0px;
      border-top: none;
      border-right: none;
    }

    /* add bottom border radius to eliminate clipping */
    .notification-action:first-child {
      border-bottom-left-radius: 10px;
    }

    .notification-action:last-child {
      border-bottom-right-radius: 10px;
      border-right: 1px solid @noti-border-color;
    }

    .image {
    }

    .body-image {
      margin-top: 6px;
      background-color: white;
      border-radius: 12px;
    }

    .summary {
      color: @noti-text-color;
      text-shadow: none;
    }

    .time {
      color: @noti-text-color;
      text-shadow: none;
      margin-right: 18px;
    }

    .body {
      background: transparent;
      color: @noti-text-color;
      text-shadow: none;
    }

    /* The "Notifications" and "Do Not Disturb" text widget */
    .top-action-title {
      color: @noti-text-color;
      text-shadow: none;
    }

    .control-center-clear-all {
      color: @noti-text-color;
      text-shadow: none;
      background: @cc-bg;
      border: 1px solid @noti-border-color;
      box-shadow: none;
      border-radius: 12px;
    }

    .control-center-clear-all:hover {
      background: @noti-bg-hover;
    }

    .control-center-dnd {
      border-radius: 12px;
      background: @noti-bg;
      border: 1px solid @noti-border-color;
      box-shadow: none;
    }

    .control-center-dnd:checked {
      background: @bg-selected;
    }

    .control-center-dnd slider:hover {
      background: @noti-close-bg-hover;
    }

    .control-center-dnd slider {
      background: @noti-bg-hover;
      border-radius: 12px;
    }

    /* The .control-center Window.
     * Can't apply padding and margin so may be easier to use "> box" instead
     */
    .control-center {
      background: @cc-bg;
    }

    /* The first control-center child. May be easier to style this than .control-center */
    .control-center > box {
    }

    .control-center-list {
      background: transparent;
    }

    .floating-notifications {
      background: transparent;
    }

    /* Window behind control center and on all other monitors */
    .blank-window {
      background: alpha(black, 0.25);
    }
  '';

  # synced with ~/.config/fish/conf.d/theme-ansi.fish
  xdg.configFile."fish/conf.d/theme-ansi.fish".text = ''
    # ANSI-only fish theme: every color is a terminal palette *name*, so fish
    # follows whatever light/dark scheme the terminal is using instead of forcing
    # hard-coded hex values (the old fish_frozen_theme.fish did the latter).
    #
    # Uses the *normal* (non-bright) ANSI colors for foreground accents: on light
    # schemes the bright variants are pale and wash out, while normal blue/green/
    # cyan/red stay readable. De-emphasized text uses brblack, which is dark in
    # light schemes and muted in dark schemes.
    #
    # Tweak freely; names are: black red green yellow blue magenta cyan white
    # and their bright variants brblack brred brgreen bryellow brblue brmagenta
    # brcyan brwhite, plus "normal".

    set -g fish_color_normal normal
    set -g fish_color_command blue
    set -g fish_color_quote yellow
    set -g fish_color_redirection cyan
    set -g fish_color_end green
    set -g fish_color_error red
    set -g fish_color_param cyan
    set -g fish_color_comment brblack
    set -g fish_color_selection white --bold --background=brblack
    set -g fish_color_search_match bryellow --background=brblack
    set -g fish_color_history_current --bold
    set -g fish_color_operator cyan
    set -g fish_color_escape cyan
    set -g fish_color_cwd green
    set -g fish_color_cwd_root red
    set -g fish_color_valid_path --underline
    set -g fish_color_autosuggestion brblack --dim
    set -g fish_color_user green
    set -g fish_color_host normal
    set -g fish_color_host_remote yellow
    set -g fish_color_cancel -r
    set -g fish_color_status red
    set -g fish_pager_color_completion normal
    set -g fish_pager_color_description brblack --dim
    set -g fish_pager_color_prefix blue --bold --underline
    set -g fish_pager_color_progress brwhite --background=cyan
  '';

  programs.wofi.style = ''
    window {
      background-color: alpha(${color 1}, 0.8);
    }
    #outer-box {
      margin: 10px;
    }

    #input {
      color: ${scheme.cursor};
      background-color: ${scheme.selection-background};
      font-family: monospace;
      font-size: 16px;
      border: none;
      border-radius: 0;
    }

    #input:focus {
      border: 2px solid ${scheme.cursor};
      outline: none;
    }

    #scroll {
      color: ${color 8};
      font-family: monospace;
      font-size: 14px;
      margin: 5px 0px;
    }
    #entry:selected {
      color: ${scheme.cursor};
      background-color: ${scheme.selection-background};
    }
  '';
}
