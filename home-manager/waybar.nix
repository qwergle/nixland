# nearly unchanged clone of OpenSUSEway's default config
{ pkgs, lib, ... }: {
  enable = true; 
  systemd.enable = true;
  settings = rec {
    mainBar = {
      layer = "top";
      height = 30;

      modules-left = ["sway/workspaces" "sway/mode" "tray"]; # TODO: add scratchpad indicator
      modules-center = ["sway/window"];
      modules-right = ["network" "bluetooth" "cpu" "memory" "temperature" "clock"];

      "sway/workspaces" = {
        disable-scroll = true;
        all-outputs = true;

        format = "{index} {icon}";
        format-icons = {
          urgent = "󱈸";
          focused = "";
          default = "";
        };
      };
      "sway/mode" = {
        format = "󰄾 {}";
      };
      "tray" = {
        spacing = 10;
      };

      "sway/window" = {
        max-length = 80;
        tooltip = false;
      };

      "network" = {
        format-wifi = "󰖩 {ifname} {essid} ({signalStrength}%)";
        format-ethernet = "󰈀 {ifname} {essid} ({signalStrength}%)";
        format-linked = "󰲽 {ifname} {essid} (connected)";
        format-disconnected = "󰀦";
      };
      "bluetooth" = {
        format = "󰂯";
        format-disabled = "󰂯";
        format-off = "󰂲";
        format-connected = "󰂯 {num_connections}";
        format-connected-battery = "󰂯 {device_alias} {device_battery_percentage}";

        tooltip-format = "{controller_address} {status}\n\n{num_connections} connected";
        tooltip-format-connected = "{controller_address} {status}\n\n{num_connections} connected\n\n{device_enumerate}";
        tooltip-format-disabled = "{status}";
        tooltip-format-enumerate-connected = "{device_alias}\t{device_address}";
        tooltip-format-enumerate-connected-battery = "{device_alias}\t{device_address}\t{device_battery_percentage}%";
        # TODO: add click actions
      };
      "cpu" = {
        format = "{usage}% ";
      };
      "memory" = {
        format = "{}% ";
      };
      "temperature" = {
        critical-threshold = 80;
        format = "{temperature}°C {icon}";
        format-icons = ["" "" "" "" ""];
      };
      "clock" = {
        format = " {:%b %d %Y %R}";
        format-alt = " {:%a %d %b %w:%V %H:%M}";
        # tooltip style is specified in ./theming.nix
        # calendar style is specified in ./theming.nix
        actions = {
          on-click-right = "mode";
          on-scroll-up = "shift_up";
          on-scroll-down = "shift_down";
        };
        interval = 10;
      };
    };
  };
}

