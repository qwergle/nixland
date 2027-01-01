# vr.nix — athena's Quest-wireless VR stack ⚓🥽 (keel, 2026-11-08)
#
# Stack: sway (unchanged) → WayVR (window mirroring into OpenXR)
#        → WiVRn (Monado-based streaming) → NVENC/h265 → Quest.
# Per the LVRA wiki + NixOS wiki: WiVRn for wireless standalone headsets,
# WayVR for "desktop windows as VR panels" (it is the successor of
# wlx-overlay-s — same project, new name).
{
  config,
  pkgs,
  lib,
  ...
}:

{
  # ── the runtime + wireless stream ─────────────────────────────────────────
  services.wivrn = {
    enable = true;
    openFirewall = true;
    # (WiVRn ≥ 0.23 manages the active OpenXR runtime itself — the old
    # defaultRuntime option was removed from nixpkgs.)
    autoStart = true;        # systemd service at boot
    config = {
      enable = true;
      json = {
        # 1.0x foveation — the single biggest encoder-side efficiency lever
        scale = 1.0;
        # 100 Mb/s h265 on NVENC: athena's GPU has dedicated silicon for this
        bitrate = 100000000;
        encoders = [
          {
            encoder = "nvenc";
            codec = "h265";
            width = 1.0;
            height = 1.0;
            offset_x = 0.0;
            offset_y = 0.0;
          }
        ];
      };
    };
  };

  # ── the VR window manager (mirror sway windows into the headset) ──────────
  environment.systemPackages = [ pkgs.wayvr ];

  # Run it from a sway terminal AFTER the headset connects via WiVRn:
  #   wayvr
  # Immersive recipe:
  #   * sway: `fullscreen global` on the window (mod+f) → full-FOV panel
  #   * WayVR: huge curved panel, black void background, chroma-key keyboard cutout
  #   * Quest: disable guardian + passthrough for "inescapable" mode

  # Optional: bigger UI for legibility on fresnel lenses. Uncomment if small
  # text is fuzzy — terminals/editors at 1.25–1.5× read better than 2× res.
  # environment.variables = {
  #   GDK_SCALE = "1.5";
  #   QT_SCALE_FACTOR = "1.5";
  # };
}
