# GUI apps (installed with Homebrew) and Firefox extensions
{
  config,
  lib,
  pkgs,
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
  # Which default column applies, see optional-apps.txt
  defaultColumn =
    if lib.elem "purpose=personal" choices then
      1
    else if lib.elem "purpose=work" choices then
      2
    else
      3;
  parse =
    line:
    let
      fields = map lib.trim (lib.splitString "|" line);
      id = lib.elemAt fields 0;
    in
    {
      inherit id;
      casks =
        lib.optionals (lib.length fields == 7) # scripts/get-apps.sh handles the others
          (lib.splitString " " (lib.elemAt fields 6));
      wanted =
        if lib.elem "${id}=yes" choices then
          true
        else if lib.elem "${id}=no" choices then
          false
        else
          lib.elemAt fields defaultColumn == "yes";
    };
  isApp = line: line != "" && !lib.hasPrefix "#" line && !lib.hasPrefix "[" line; # [Group] lines are for the menu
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

  # The Python side of the quant option: its packages are in quant/pyproject.toml
  home-manager.users.${username}.home.packages = lib.optional (has "quant") (
    pkgs.writeShellApplication {
      name = "quant";
      runtimeInputs = [ pkgs.uv ];
      text = builtins.readFile ./scripts/quant.sh;
    }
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
