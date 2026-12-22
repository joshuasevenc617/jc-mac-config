# macOS settings. Trailing comments give the macOS default.
{
  lib,
  pkgs,
  username,
  ...
}:
let
  maxResolution = pkgs.runCommandCC "max-resolution" { } ''
    mkdir -p $out/bin
    $CC -Wall -o $out/bin/max-resolution ${./scripts/max-resolution.c} -framework CoreGraphics -framework CoreFoundation
  '';
in
{
  system.defaults = {
    dock = {
      autohide = true; # false
      tilesize = 50; # 48
      magnification = true; # false
      largesize = 128;
      orientation = "bottom";
      show-recents = false; # true
      # Apps pinned to the Dock, in order; Finder and Trash are always shown
      persistent-apps = [ "/System/Applications/Apps.app" ];
      persistent-others = [
        {
          folder = {
            path = "/Users/${username}/Downloads";
            arrangement = "date-added";
            displayas = "stack";
            showas = "grid";
          };
        }
      ];
      wvous-br-corner = 5; # bottom right corner: start screen saver
    };

    finder = {
      FXPreferredViewStyle = "clmv"; # column view; default is icon view
      NewWindowTarget = "Desktop"; # "Recents"
      ShowPathbar = true; # false
      ShowHardDrivesOnDesktop = false;
      ShowExternalHardDrivesOnDesktop = true;
      ShowRemovableMediaOnDesktop = true;
    };

    NSGlobalDomain = {
      AppleInterfaceStyleSwitchesAutomatically = true; # light and dark by time of day; default is light
      AppleICUForce24HourTime = true;
      KeyRepeat = 2; # 6, lower is faster
      InitialKeyRepeat = 15; # 25
      NSAutomaticPeriodSubstitutionEnabled = false; # true, double space types a full stop
    };

    trackpad = {
      Clicking = true; # false, tap to click
      TrackpadThreeFingerDrag = true; # false
      # Three fingers drag windows, so switching spaces and Mission Control use four
      TrackpadThreeFingerHorizSwipeGesture = 0;
      TrackpadThreeFingerVertSwipeGesture = 0;
      TrackpadFourFingerHorizSwipeGesture = 2;
      TrackpadFourFingerVertSwipeGesture = 2;
    };

    menuExtraClock = {
      Show24Hour = true;
      ShowSeconds = true; # false
      ShowDayOfWeek = true;
      ShowDate = 0; # show the date when there is room
    };
    controlcenter.BatteryShowPercentage = true; # false

    WindowManager = {
      GloballyEnabled = false; # Stage Manager
      EnableTilingByEdgeDrag = false; # true, Rectangle handles this
      EnableTiledWindowMargins = false; # true, gaps between tiled windows
      StandardHideWidgets = true; # false, no widgets on the desktop
      StageManagerHideWidgets = true; # false
    };

    hitoolbox.AppleFnUsageType = "Change Input Source"; # the globe key switches input source, after a restart

    CustomUserPreferences."com.apple.TextInputMenu".visible = true; # show the current input source in the menu bar

    # Input sources: U.S. and Simplified Pinyin
    # (the other two are the system emoji panel and press-and-hold accents)
    CustomUserPreferences."com.apple.HIToolbox".AppleEnabledInputSources = [
      {
        InputSourceKind = "Keyboard Layout";
        "KeyboardLayout ID" = 0;
        "KeyboardLayout Name" = "U.S.";
      }
      {
        InputSourceKind = "Keyboard Input Method";
        "Bundle ID" = "com.apple.inputmethod.SCIM";
      }
      {
        InputSourceKind = "Input Mode";
        "Bundle ID" = "com.apple.inputmethod.SCIM";
        "Input Mode" = "com.apple.inputmethod.SCIM.ITABC";
      }
      {
        InputSourceKind = "Non Keyboard Input Method";
        "Bundle ID" = "com.apple.CharacterPaletteIM";
      }
      {
        InputSourceKind = "Non Keyboard Input Method";
        "Bundle ID" = "com.apple.PressAndHold";
      }
    ];
  };

  networking.applicationFirewall.enable = true; # false

  # Turn off three system shortcuts: 61 next input source, 65 Finder search, 164 dictation.
  # Written one by one so other shortcuts are left alone.
  system.activationScripts.postActivation.text = ''
    echo >&2 "keyboard shortcuts..."
    for id in 61 65 164; do
      launchctl asuser "$(id -u -- ${username})" sudo --user=${username} -- \
        defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$id" '<dict><key>enabled</key><false/></dict>'
    done
    launchctl asuser "$(id -u -- ${username})" sudo --user=${username} -- \
      /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u || true

    # macOS starts it again, and the menu bar then shows the input source
    killall -qu ${username} TextInputMenuAgent || true

    # The built-in display only; external displays keep their own setting
    echo >&2 "display resolution..."
    launchctl asuser "$(id -u -- ${username})" sudo --user=${username} -- ${lib.getExe' maxResolution "max-resolution"} \
      || echo >&2 "Could not change the display resolution"
  '';
}
