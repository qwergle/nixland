# synced with ~/.config/sway/config + ~/.config/sway/config.d/*
{ pkgs, lib, ... }: rec {
  enable = true;
  wrapperFeatures.gtk = true; # fixes common issues with gtk 3 apps
  config = rec {
    modifier = "Mod4";
    bars = [];
    terminal = "wezterm";
    defaultWorkspace = "1";
    startup = [
      { command = "firefox"; }
    ];
    menu = "wofi"; # style is set in ./theming.nix

    fonts = {
      names = [ "Atkinson Hyperlegible Mono" ];
      size = 10.0;
    };

    gaps = {
      inner = 0;
      outer = 0;
    };

    input = {
      "type:touchpad" = {
        tap = "enabled";
        natural_scroll = "enabled";
        middle_emulation = "enabled";
        dwt = "disabled";
      };
    };

    output = {
      "*" = {
        bg = "/usr/share/wallpapers/openSUSEdefault/contents/images/default-dark.png fill";
      };
    };

    keybindings = lib.mkOptionDefault {
      "${modifier}+d" = "exec ${menu}";
      "${modifier}+z" = "focus child";
      "${modifier}+Tab" = "workspace next_on_output";
      "${modifier}+Shift+Tab" = "workspace prev_on_output";
      "${modifier}+Shift+c" = "exec brightnessctl -q set $(( $(brightnessctl max) / 2 )) && swaymsg reload";
    };
  };

    # ── media keys, lock/idle, screenshots, floating rules (from config.d) ──
    extraConfig = ''
      # Keycode-based splits (config.d/50-openSUSE.conf)
      unbindsym ${config.modifier}+b
      unbindsym ${config.modifier}+v
      bindsym --to-code ${config.modifier}+b splith
      bindsym --to-code ${config.modifier}+v splitv

      # Media keys
      bindsym XF86AudioMicMute exec pactl set-source-mute @DEFAULT_SOURCE@ toggle
      bindsym XF86MonBrightnessDown exec elvish -c "use math; brightnessctl -q set (math:ceil (/ (brightnessctl g) (math:pow 2 0.5)))"
      bindsym XF86MonBrightnessUp exec elvish -c "use math; brightnessctl -q set (math:min (/ (brightnessctl m) 2) (math:ceil (/ (brightnessctl g) (math:pow 2 -0.5))))"

      bindsym XF86AudioRaiseVolume exec pamixer --allow-boost -ui 2 && dc -e "[`pamixer --get-volume`]sM 100d `pamixer --get-volume`<Mp" > $SWAYSOCK.wob
      bindsym XF86AudioLowerVolume exec pamixer --allow-boost -ud 2 && dc -e "[`pamixer --get-volume`]sM 100d `pamixer --get-volume`<Mp" > $SWAYSOCK.wob
      bindsym XF86AudioMute exec pamixer --toggle-mute && ( pamixer --get-mute && echo 0 > $SWAYSOCK.wob )

      # Media player controls
      bindsym --no-warn XF86AudioPlay exec playerctl play-pause
      bindsym --no-warn XF86AudioNext exec playerctl next
      bindsym --no-warn XF86AudioPrev exec playerctl previous

      # Lock screen
      set $screenlock 'swaylock --config /etc/swaylock/openSUSEway.conf'
      bindsym ${config.modifier}+l exec $screenlock

      # Idle: screen off after 16 min, lock before sleep
      exec swayidle -w \
           timeout 960 'swaymsg "output * power off"' \
                resume 'swaymsg "output * power on"' \
           before-sleep $screenlock

      # Screenshot mode menu — Mod+Print
      set $selected_window swaymsg -t get_tree | jq -r '.. | select(.pid? and .visible?) | .rect | "\(.x),\(.y) \(.width)x\(.height)"' | slurp
      set $focused_window swaymsg -t get_tree | jq -j '.. | select(.type?) | select(.focused).rect | "\(.x),\(.y) \(.width)x\(.height)"'
      set $focused_output swaymsg -t get_outputs | jq -r '.[] | select(.focused) | .name'
      set $screenshot_full grim
      set $screenshot_full_clipboard grim - | wl-copy
      set $screenshot_selected_window $selected_window | grim -g-
      set $screenshot_selected_window_clipboard $selected_window | grim -g- - | wl-copy
      set $screenshot_selected_area slurp | grim -g-
      set $screenshot_selected_area_clipboard slurp | grim -g- - | wl-copy
      set $screenshot_focused_window $focused_window | grim -g-
      set $screenshot_focused_window_clipboard $focused_window | grim -g- - | wl-copy
      set $screenshot_focused_output grim -o $($focused_output)
      set $screenshot_focused_output_clipboard grim -o $($focused_output) - | wl-copy
      set $screenshot "Screenshot: (f) full, (s) select window, (a) select area, (w) focused window, (o) focused output [Ctrl+ saves to clipboard]"
      mode $screenshot {
          # Full
          bindsym f exec $screenshot_full; mode "default"
          bindsym Ctrl+f exec $screenshot_full_clipboard; mode "default"
          # Selected window
          bindsym s exec $screenshot_selected_window; mode "default"
          bindsym Ctrl+s exec $screenshot_selected_window_clipboard; mode "default"
          # Selected area
          bindsym a exec $screenshot_selected_area; mode "default"
          bindsym Ctrl+a exec $screenshot_selected_area_clipboard; mode "default"
          # Focused window
          bindsym w exec $screenshot_focused_window; mode "default"
          bindsym Ctrl+w exec $screenshot_focused_window_clipboard; mode "default"
          # Focused output
          bindsym o exec $screenshot_focused_output; mode "default"
          bindsym Ctrl+o exec $screenshot_focused_output_clipboard; mode "default"

          # Exit screenshot mode menu
          bindsym Return mode "default"
          bindsym Escape mode "default"
          bindsym ${config.modifier}+Print mode "default"
      }
      bindsym ${config.modifier}+Print mode $screenshot

      # capture all screens to clipboard
      bindsym Print exec grim - | wl-copy
      # capture the specified screen area to clipboard
      bindsym Shift+Print exec grim -g "$(slurp)" - | wl-copy
      # capture the focused monitor to clipboard
      bindsym Alt+Print exec grim -o $(swaymsg -t get_outputs | jq -r '.[] | select(.focused) | .name') - | wl-copy

      # System mode menu — Mod+Shift+e
      set $mode_system "What to do? (l) lock, (e) logout, (r) reboot, (s) suspend, (Shift+s) shutdown"
      mode $mode_system {
          bindsym l exec $screenlock; mode "default"
          bindsym e exec swaymsg exit; mode "default"
          bindsym r exec systemctl reboot; mode "default"
          bindsym s exec systemctl suspend; mode "default"
          bindsym Shift+s exec systemctl poweroff; mode "default"

          bindsym Return mode "default"
          bindsym Escape mode "default"
      }
      unbindsym ${config.modifier}+Shift+e
      bindsym ${config.modifier}+Shift+e mode $mode_system

      # Toggle notification bar
      set $toggle_notification "swaync-client -t -sw"
      bindsym ${config.modifier}+Shift+n exec $toggle_notification

      # wayscriber shortcut
      bindsym ${config.modifier}+Grave exec wayscriber --daemon-toggle

      # Wayland default floats (config.d/55-openSUSE-windows.conf)
      for_window [app_id="(Calendar|Calculator|Power-statistics|Control-center)"] floating enable
      for_window [app_id="org.gnome.(Nautilus|Weather)"] floating enable
      for_window [app_id="nm-connection-editor"] floating enable
      for_window [app_id="(pavucontrol|psensor)"] floating enable
      for_window [app_id="evolution-alarm-notify"] floating enable
      for_window [app_id="nemo"] floating enable
      for_window [app_id="evolution" title="Compose Message"] floating enable
      for_window [app_id="evolution" title="Re(.*)"] floating enable
      for_window [app_id="evolution" title="Fwd(.*)"] floating enable
      for_window [app_id="mpv"] floating enable
      for_window [app_id="mpv"] resize set 960 540
      for_window [app_id="mpv"] border pixel 0
      for_window [app_id="firefox" title="Pushbullet"] floating enable
      for_window [app_id="firefox" title="Firefox — Sharing Indicator"] floating enable
      for_window [app_id="firefox" title="Picture-in-Picture"] floating enable
      for_window [app_id="firefox" title="Pushbullet – Mozilla Firefox"] floating enable
      for_window [app_id="firefox" title="About Mozilla Firefox"] floating enable
      # Brave, chrome, chromium
      for_window [title="Picture-in-picture"] floating enable

      # Volume/brightness overlay + gsettings (swaync runs as a HM systemd service)
      set $wob wob --config /etc/sway/wob/wob.ini
      exec_always {
          systemctl --user import-environment
          gsettings set org.gnome.desktop.interface gtk-theme 'HighContrast'
          gsettings set org.gnome.desktop.interface icon-theme 'Adwaita'
          gsettings set org.gnome.desktop.interface cursor-theme 'Adwaita'
          gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
          test -e $SWAYSOCK.wob || mkfifo $SWAYSOCK.wob
          tail -f $SWAYSOCK.wob | $wob
      }

      # Polkit authentication agent
      exec /usr/libexec/polkit-gnome-authentication-agent-1
    '';
}
