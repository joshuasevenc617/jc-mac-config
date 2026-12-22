# GUI apps (installed with Homebrew) and Firefox extensions
{
  lib,
  pkgs,
  username,
  ...
}:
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
      "claude-code"
      "rectangle" # window snapping
      "thaw" # folds menu bar icons, needs macOS 27
      (office "microsoft-word")
      (office "microsoft-excel")
      (office "microsoft-powerpoint")
      (office "microsoft-outlook")
    ];
  };

  # Amphetamine is only on the App Store. Without an App Store sign-in, warn instead of failing the whole install
  system.activationScripts.postActivation.text = lib.mkAfter ''
    if [ ! -d /Applications/Amphetamine.app ]; then
      echo >&2 "Amphetamine..."
      launchctl asuser "$(id -u -- ${username})" sudo --user=${username} -- ${lib.getExe pkgs.mas} get 937984704 \
        || echo >&2 "Amphetamine was not installed: sign in to the App Store, then run mac switch"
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
