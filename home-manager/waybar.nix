# synced with ~/.config/waybar/config.jsonc (openSUSEway)
{ pkgs, lib, ... }: {
  enable = true;
  systemd.enable = true;
  settings.mainBar = {
    layer = "top";
    height = 30;

    modules-left = [ "sway/workspaces" "custom/scratchpad" "sway/mode" "tray" ];
    modules-center = [ "custom/netmath" "custom/pomodoro" ];
    modules-right = [
      "custom/zypper"
      "network"
      "bluetooth"
      "cpu"
      "memory"
      "temperature"
      "backlight"
      "battery"
      "battery#bat2"
      "pulseaudio"
      "custom/layout"
      "clock"
      "custom/notification"
    ];

    "sway/mode" = {
      format = " {}";
    };
    "sway/workspaces" = {
      all-outputs = false;
      disable-scroll = true;
      format = "{index} {icon}";
      format-icons = {
        urgent = "";
        focused = "";
        default = "";
      };
    };

    "custom/pomodoro" = {
      exec = "~/.local/bin/pomodoro status-json";
      return-type = "json";
      interval = 1;
      format = "{}";
    };
    "custom/netmath" = {
      exec = "~/.local/bin/progress chem bar";
      return-type = "json";
      interval = 15;
      format = "{}";
      tooltip = true;
    };
    "custom/focus" = {
      tooltip = false;
      exec = "fish ~/.config/waybar/focus_represent.fish 120";
    };
    "custom/layout" = {
      tooltip = false;
      exec = "swaymsg -mrt subscribe '[\"input\"]' | jq -r --unbuffered \"select(.change == \\\"xkb_layout\\\") | .input | select(.type == \\\"keyboard\\\") | .xkb_active_layout_name | .[0:2]\"";
    };
    "custom/zypper" = {
      format = "{} ";
      interval = 3600;
      exec = "zypper lu | grep 'v \\+|' | wc -l; echo 'packages to update'";
      exec-if = "exit 0";
      on-click = "exec alacritty -e sudo sh -c 'zypper ref; zypper dup; pkill -SIGRTMIN+8 waybar'";
      signal = 8;
    };
    "custom/scratchpad" = {
      format-text = "{}";
      return-type = "json";
      interval = 3;
      exec = "/usr/share/openSUSEway/helpers/scratchpad-indicator.sh 2> /dev/null";
      exec-if = "exit 0";
      on-click = "swaymsg 'scratchpad show'";
      on-click-right = "swaymsg 'move scratchpad'";
    };
    "custom/notification" = {
      tooltip = true;
      format = "{icon}";
      format-icons = {
        notification = "<span foreground='red'><small><sup>⬤</sup></small></span>";
        none = " ";
        dnd-notification = "<span foreground='red'><small><sup>⬤</sup></small></span>";
        dnd-none = " ";
      };
      return-type = "json";
      exec-if = "which swaync-client";
      exec = "swaync-client -swb";
      on-click = "swaync-client -t -sw";
      on-click-right = "swaync-client -d -sw";
      escape = true;
    };

    idle_inhibitor = {
      format = "{icon}";
      format-icons = {
        activated = "";
        deactivated = "";
      };
    };
    tray = {
      spacing = 10;
    };

    clock = {
      format = " {:%b %d %Y %R}";
      format-alt = "{:%a %d %b w:%V %H:%M}";
      # tooltip-format and calendar are set in ./theming.nix
      actions = {
        on-click-right = "mode";
        on-scroll-up = "shift_up";
        on-scroll-down = "shift_down";
      };
      interval = 10;
    };
    cpu = {
      format = "{usage}% ";
      tooltip = false;
    };
    memory = {
      format = "{}% ";
    };
    temperature = {
      critical-threshold = 80;
      format = "{temperatureC}°C {icon}";
      format-icons = [ "" "" "" ];
    };
    backlight = {
      format = "{percent}% {icon}";
      format-icons = [ "" "" ];
    };
    battery = {
      states = {
        warning = 30;
        critical = 15;
      };
      format = "{icon}";
      format-charging = "";
      format-plugged = "";
      format-alt = "{capacity}% {time}";
      format-icons = [ "" "" "" "" "" ];
    };
    "battery#bat2" = {
      bat = "BAT2";
    };
    network = {
      format-wifi = "";
      format-ethernet = "";
      format-linked = "";
      format-disconnected = "⚠";
      format-alt = "{ifname} {essid} ({signalStrength}%)";
    };
    bluetooth = {
      format = "";
      format-disabled = "";
      format-off = "";
      format-connected = " {num_connections}";
      tooltip-format = "{controller_address} {status}\n\n{num_connections} connected";
      tooltip-format-disabled = "{status}";
      tooltip-format-connected = "{controller_address}\n\n{num_connections} connected\n\n{device_enumerate}";
      tooltip-format-enumerate-connected = "{device_alias}\t{device_address}";
      format-connected-battery = " {device_alias} {device_battery_percentage}%";
      tooltip-format-enumerate-connected-battery = "{device_alias}\t{device_address}\t{device_battery_percentage}%";
      on-click = "bluetooth toggle; pkill -SIGRTMIN+8 waybar";
      on-click-right = "exec alacritty -e sh -c 'bluetoothctl'";
    };
    pulseaudio = {
      format = "{icon}";
      format-alt = "{volume} {icon}";
      format-alt-click = "click-middle";
      format-muted = "";
      format-icons = {
        headphones = "";
        handsfree = "";
        headset = "";
        phone = "";
        portable = "";
        car = "";
        default = [ "" "" "" ];
      };
      scroll-step = 10;
      on-click = "pactl set-sink-mute @DEFAULT_SINK@ toggle";
      on-click-right = "pavucontrol";
      tooltip = true;
    };
  };
}
