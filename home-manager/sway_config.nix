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
    menu = "wofi"; # todo: add style

    keybindings = lib.mkOptionDefault {
      "${modifier}+d" = "exec ${menu}";
    };
  };

    # ── power menu, lock, screenshots (ported from openSUSEway, 2026-11-01 keel) ──
    extraConfig = ''
      # Lock screen
      set $screenlock 'swaylock -f -c 000000'
      bindsym ${config.modifier}+l exec $screenlock

      # Idle: lock after 5 min, screen off after 10
      exec swayidle -w \
           timeout 300 '$screenlock' \
           timeout 600 'swaymsg "output * power off"' \
                resume 'swaymsg "output * power on"' \
           before-sleep '$screenlock'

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
      bindsym ${config.modifier}+Shift+e mode $mode_system

      # Screenshots (windows-style, saved to ~/Pictures/screenshots + clipboard)
      #   Print       → full screen
      #   Shift+Print → select area on the frozen frame (no cursor in capture)
      #   Alt+Print   → focused window
      set $focused_window swaymsg -t get_tree | jq -j '.. | select(.type?) | select(.focused).rect | "\(.x),\(.y) \(.width)x\(.height)"'

      set $shot_full sh -c "f=\"$HOME/Pictures/screenshots/shot-$(date +%Y%m%d-%H%M%S).png\"; mkdir -p \"$(dirname \"$f\")\"; grim \"$f\"; wl-copy < \"$f\""
      set $shot_area sh -c "f=\"$HOME/Pictures/screenshots/shot-$(date +%Y%m%d-%H%M%S).png\"; mkdir -p \"$(dirname \"$f\")\"; slurp | grim -g- \"$f\"; wl-copy < \"$f\""
      set $shot_win sh -c "f=\"$HOME/Pictures/screenshots/shot-$(date +%Y%m%d-%H%M%S).png\"; mkdir -p \"$(dirname \"$f\")\"; $focused_window | grim -g- \"$f\"; wl-copy < \"$f\""
      bindsym Print exec $shot_full
      bindsym Shift+Print exec $shot_area
      bindsym Alt+Print exec $shot_win
    '';
}
