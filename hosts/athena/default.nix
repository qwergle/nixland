# athena: what it has on top of modules/common.nix.
# NVIDIA, gaming, VR, local models and Easy Anti-Cheat.
{ pkgs, flake-inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./overlays.nix
    ./vr.nix
    ./eac.nix

    flake-inputs.cachyos.nixosModules.cachyos-eac
    flake-inputs.cachyos.nixosModules.epic-eac
    flake-inputs.epic-games-launcher.nixosModules.default
  ];

  users.users.charlotte.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDMlWBh7bE6FJ1hTuRYx7zjoQZQsSLNY9g1E4OJITBG9 keel@athena"
  ];

  # athena has no swap partition (install.sh partitions ESP + root only).
  # 20G swapfile, created automatically at activation. (keel 2026-11-07)
  swapDevices = [ { device = "/swapfile"; size = 20480; } ];

  # ── NVIDIA + gaming (added 2026-11-01, keel) ─────────────────────────
  # Proprietary NVIDIA driver (desktop GPU).
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true; # Steam needs 32-bit GL
  };

  hardware.nvidia = {
    # Wayland (sway) needs modesetting.
    modesetting.enable = true;
    open = true; # we are running a 2070
    nvidiaSettings = true;
  };

  # Steam with firewall holes for in-home streaming / remote play.
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };
  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    chromium # the household memory wall window (keel 2026-11-22)

    sbctl
    mokutil
  ];

  # Local model serving on the GPU (keel 2026-11-20)
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
  };

  # for fortnite
  # (the anti-cheat itself is the separate boot entry in eac.nix)
  programs.epic-games-launcher.enable = true;

  # keel 2026-11-22: ollama-cuda's GPU discovery watchdog timed out because the
  # runner could not reach the driver's libcuda. Expose the NixOS driver libs
  # and keep the NVIDIA device nodes visible to the service.
  systemd.services.ollama = {
    environment.LD_LIBRARY_PATH = "/run/opengl-driver/lib";
    serviceConfig = {
      PrivateDevices = false;
      DeviceAllow = [
        "/dev/nvidia0 rw"
        "/dev/nvidiactl rw"
        "/dev/nvidia-modeset rw"
        "/dev/nvidia-uvm rw"
        "/dev/nvidia-uvm-tools rw"
      ];
    };
  };

  # ── The household memory wall, as a normal window (keel 2026-11-22) ────────
  # chromium lives on PATH so sway can open the page like any other window:
  #   exec chromium --app="file:///home/charlotte/playground/household-memory.html"
  # (a boot-time kiosk is possible with services.cage, but it pins tty1 and the
  # only ways out are another TTY + `sudo systemctl stop cage`.)

  # The release athena was first installed with. Don't change it on upgrades.
  system.stateVersion = "26.05";
}
