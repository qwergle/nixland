# bell: a ThinkCentre used as a terminal. The same system as athena, minus the
# NVIDIA, gaming, VR and local-model parts.
{
  imports = [
    ./hardware-configuration.nix
    ./keyd.nix
    ./vr.nix
  ];

  # Compressed swap in RAM; no swap partition needed.
  zramSwap.enable = true;

  services.openssh.settings.PermitRootLogin = "no";

  # The release bell was first installed with. Don't change it on upgrades.
  system.stateVersion = "27.05";
}
