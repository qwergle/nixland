{ config, pkgs, flake-inputs, ... }@allargs:

let
  ff-addons = flake-inputs.firefox-addons.legacyPackages.${pkgs.system}.firefox-addons;

  # Tampermonkey is license-marked unfree in rycee's set (EULA), which makes the
  # whole addon flake refuse to evaluate under follows=. Build it locally from
  # the same AMO file instead — same bytes, no unfree metadata in our flake.
  tampermonkey = pkgs.stdenvNoCC.mkDerivation {
    name = "tampermonkey-5.5.0";
    src = pkgs.fetchurl {
      url = "https://addons.mozilla.org/firefox/downloads/file/4797143/tampermonkey-5.5.0.xpi";
      sha256 = "190031c78dbc5696114835601f2c8e6b855ad1e134df5df278f8fc158c065908";
    };
    preferLocalBuild = true;
    passthru.addonId = "firefox@tampermonkey.net";
    buildCommand = ''
      dst="$out/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}"
      mkdir -p "$dst"
      install -m644 "$src" "$dst/firefox@tampermonkey.net.xpi"
    '';
  };
in
{
  programs.firefox = {
    enable = true;

    languagePacks = [ "en-US" "de" "es-ES" ];

    policies = {
      hardwareAcceleration = false;
    };

    profiles.default = {
      # Extensions ported from the laptop (2026-11-01, keel).
      # home-manager ≥ this pin: extensions is a submodule → .packages
      extensions.packages = with ff-addons; [
        ublock-origin
        vimium
        auth-helper             # Authenticator (addonId authenticator@mymindstorm)
        copy-selected-tabs-to-clipboard
        dont-track-me-google1  # Don't track me Google
        tampermonkey  # locally-built (unfree in rycee's set)
        # NOT in rycee's set — install by hand from addons.mozilla.org:
        #   Zotero Connector      https://addons.mozilla.org/en-US/firefox/addon/zotero-connector/
        #   Hide Discord Sidebar  https://addons.mozilla.org/en-US/firefox/addon/hide-discord-sidebar/
        #   IdentFavIcon Quantum  https://addons.mozilla.org/en-US/firefox/addon/identfavicon/
      ];

      settings = {
        # prefs formerly at the removed programs.firefox.preferences option
        "browser.startup.homepage"     = "https://windows93.net";
        "privacy.resistFingerprinting" = true;
        # the laptop look: native vertical tabs, sidebar always visible
        "extensions.autoDisableScopes" = 0;  # auto-enable installed addons
        "sidebar.revamp" = true;
        "sidebar.verticalTabs" = true;
        "sidebar.visibility" = "always";
        "sidebar.position_start" = true;
      };
    };
  };
}
