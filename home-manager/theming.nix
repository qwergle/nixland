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
      font-family: monospace;
      font-size: 13px;
      box-shadow: none;
      text-shadow: none;
      transition-duration: 0s;
    }
    window#waybar {
      color: ${scheme.cursor};
      background-color: ${color 1};
      border-bottom: 2px solid ${scheme.cursor};
      margin-bottom: 0;
    }
    window#waybar.solo {
      color: ${scheme.cursor};
    }
    #workspaces {
      margin-right: 5px;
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
      color: ${color 7};
    }
    #cpu,
    #memory,
    #network,
    #bluetooth,
    #temperature {
      margin: 0px 5px 0px 5px;
    }
    #clock {
      margin: 0px 6px 0px 10px;
    }

    #bluetooth.disabled {
      color: #ff0033; /* coolsauce awesome custom color */
    }
    #bluetooth.off {
      color: ${color 9};
    }
    #bluetooth.connected {
      color: ${color 3};
    }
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
