# GUI apps (installed with Homebrew) and Firefox extensions
{
  config,
  lib,
  username,
  ...
}:
let
  # The apps in optional-apps.txt that this Mac should have. The menu (scripts/choose-apps.sh)
  # saves the choice on each Mac, outside this repo; until then the defaults in the list apply.
  choicesFile = "${config.users.users.${username}.home}/.config/jc-mac-config/apps";
  choices = lib.optionals (builtins.pathExists choicesFile) (
    lib.splitString "\n" (builtins.readFile choicesFile)
  );
  parse =
    line:
    let
      fields = map lib.trim (lib.splitString "|" line);
      id = lib.elemAt fields 0;
      byHand = lib.length fields > 4;
    in
    {
      inherit id;
      casks = lib.optionals (!byHand) (lib.splitString " " (lib.elemAt fields 3));
      page = lib.elemAt fields 3;
      app = if byHand then lib.elemAt fields 4 else null;
      wanted =
        if lib.elem "${id}=yes" choices then
          true
        else if lib.elem "${id}=no" choices then
          false
        else
          lib.elemAt fields 1 == "yes";
    };
  isApp = line: line != "" && !lib.hasPrefix "#" line;
  chosen = lib.filter (app: app.wanted) (
    map parse (lib.filter isApp (lib.splitString "\n" (builtins.readFile ./optional-apps.txt)))
  );
  has = id: lib.any (app: app.id == id) chosen;

  # The Office packages skip Microsoft's own updater, so `mac switch` and `mac update` keep them current
  cask = name: {
    inherit name;
    greedy = lib.hasPrefix "microsoft-" name;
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
      "ghostty"
      "claude-code"
    ]
    ++ map cask (lib.concatMap (app: app.casks) chosen);
  };

  # Amphetamine and Xnip are only on the App Store, where installing by script hangs without a sign-in,
  # and QQ no longer allows scripted downloads, so there is only a reminder for these
  system.activationScripts.postActivation.text = lib.mkAfter (
    lib.concatMapStrings (app: ''
      if [ ! -d "/Applications/${app.app}.app" ]; then
        echo >&2 "${app.app} is missing. Get it from ${app.page}"
      fi
    '') (lib.filter (app: app.app != null) chosen)
  );

  system.defaults.CustomUserPreferences."com.knollsoft.Rectangle" = {
    launchOnLogin = true;
    alternateDefaultShortcuts = true; # Rectangle's recommended shortcuts (Ctrl+Option+arrows and so on)
  };

  # Chrome extensions sync once you sign in, so only Firefox is handled here
  system.defaults.CustomSystemPreferences."/Library/Preferences/org.mozilla.firefox" = {
    EnterprisePoliciesEnabled = true;
    ExtensionSettings = {
      # Multi-Account Containers
      "@testpilot-containers" = firefoxExtension "multi-account-containers";
    }
    // lib.optionalAttrs (has "1password") {
      "{d634138d-c276-4fc8-924b-40a0ea21d284}" = firefoxExtension "1password-x-password-manager";
    };
  };
}
