# bell's VR setup: HP Reverb G2 (wired) -> Monado -> WayVR.
#
# Nothing starts by itself. Plug the headset in first (DisplayPort, USB 3 and
# its power adapter), then:
#   systemctl --user start wayvr
#   systemctl --user stop wayvr monado
# Logs: journalctl --user -b -u monado -u wayvr
#
# A black "Monado" window on the desktop means it did not get the headset's
# display and fell back to a window.
{ pkgs, ... }:
{
  services.monado = {
    enable = true;
    defaultRuntime = true; # register as default openxr runtime
  };

  systemd.user.services.monado = {
    # Hand tracking needs model files that are not packaged; Monado can fail
    # to start without them.
    environment.WMR_HANDTRACKING = "0";
    # It can hang on exit; don't wait the default 90 seconds.
    serviceConfig.TimeoutStopSec = 5;
  };

  systemd.user.services.wayvr = {
    description = "WayVR desktop overlay for OpenXR/OpenVR";
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    # No wantedBy and no Restart: WayVR wakes Monado through its socket, so
    # either one would bring the window back without a headset.
    serviceConfig.ExecStart = "${pkgs.wayvr}/bin/wayvr --replace";
  };
}
