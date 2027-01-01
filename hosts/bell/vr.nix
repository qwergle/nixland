# the vr setup on this thing
{ pkgs, flake-inputs, ... }:
{
  services.monado = {
    enable = true;
    defaultRuntime = true; # register as default openxr runtime
  };

  systemd.user.services.wayvr = {
    description = "WayVR desktop overlay for OpenXR/OpenVR";
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.wayvr}/bin/wayvr --replace";
      Restart = "on-failure";
    };
  };
}
