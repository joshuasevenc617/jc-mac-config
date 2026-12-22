# GUI apps (installed with Homebrew) and Firefox extensions
{ lib, ... }:
let
  # These Office packages skip Microsoft's own updater, so `mac switch` and `mac update` keep them current
  office = name: {
    inherit name;
    greedy = true;
  };
  firefoxExtension = id: {
    installation_mode = "normal_installed"; # installed automatically, can be disabled in Firefox
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${id}/latest.xpi";
  };
in
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      # Anything removed from this list is uninstalled, and so is any other Homebrew software not on it
      cleanup = "uninstall";
    };
    casks = [
      "google-chrome"
      "firefox"
      "1password"
      "ghostty"
      "tailscale-app"
      "claude"
      "claude-code"
      "rectangle" # window snapping
      "thaw" # folds menu bar icons, needs macOS 27
      (office "microsoft-word")
      (office "microsoft-excel")
      (office "microsoft-powerpoint")
      (office "microsoft-outlook")
    ];
  };

  # Amphetamine is only on the App Store, and installing from there by script hangs
  # without a sign-in, so this only gives a reminder
  system.activationScripts.postActivation.text = lib.mkAfter ''
    if [ ! -d /Applications/Amphetamine.app ]; then
      echo >&2 "Amphetamine is missing. Get it from the App Store: https://apps.apple.com/app/id937984704"
    fi
  '';

  system.defaults.CustomUserPreferences."com.knollsoft.Rectangle" = {
    launchOnLogin = true;
    alternateDefaultShortcuts = true; # Rectangle's recommended shortcuts (Ctrl+Option+arrows and so on)
  };

  # Chrome extensions sync once you sign in, so only Firefox is handled here
  system.defaults.CustomSystemPreferences."/Library/Preferences/org.mozilla.firefox" = {
    EnterprisePoliciesEnabled = true;
    ExtensionSettings = {
      # 1Password
      "{d634138d-c276-4fc8-924b-40a0ea21d284}" = firefoxExtension "1password-x-password-manager";
      # Multi-Account Containers
      "@testpilot-containers" = firefoxExtension "multi-account-containers";
    };
  };
}
