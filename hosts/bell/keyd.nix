# Caps Lock on every keyboard: tap = Esc, hold = Super.
# With Shift: tap = Caps Lock, hold = Shift+Super.
# To use it on athena too, move this file's import to modules/common.nix.
{
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings = {
        # Held longer than this (ms), the tap action no longer fires.
        global.overload_tap_timeout = 250;
        main.capslock = "overload(meta, esc)";
        shift.capslock = "overload(meta, capslock)";
      };
    };
  };
}
