# macOS 系统设置。行尾注释是 macOS 的默认值。
{ username, ... }:
{
  system.defaults = {
    dock = {
      autohide = true; # false
      tilesize = 50; # 48
      magnification = true; # false
      largesize = 128;
      orientation = "bottom";
      show-recents = false; # true
      # Dock 上固定的 App，按顺序排列；访达和废纸篓总会显示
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
      wvous-br-corner = 5; # 右下角触发角：启动屏幕保护
    };

    finder = {
      FXPreferredViewStyle = "clmv"; # 分栏视图；默认图标视图
      NewWindowTarget = "Desktop"; # "Recents"
      ShowPathbar = true; # false
      ShowHardDrivesOnDesktop = false;
      ShowExternalHardDrivesOnDesktop = true;
      ShowRemovableMediaOnDesktop = true;
    };

    NSGlobalDomain = {
      AppleInterfaceStyleSwitchesAutomatically = true; # 深浅色随时间切换；默认浅色
      AppleICUForce24HourTime = true;
      KeyRepeat = 2; # 6，越小越快
      InitialKeyRepeat = 15; # 25
      NSAutomaticPeriodSubstitutionEnabled = false; # true，连按两次空格变句号
    };

    trackpad = {
      Clicking = true; # false，轻点即点按
      TrackpadThreeFingerDrag = true; # false
      # 三指用来拖移，所以切换桌面和调度中心改用四指
      TrackpadThreeFingerHorizSwipeGesture = 0;
      TrackpadThreeFingerVertSwipeGesture = 0;
      TrackpadFourFingerHorizSwipeGesture = 2;
      TrackpadFourFingerVertSwipeGesture = 2;
    };

    menuExtraClock = {
      Show24Hour = true;
      ShowSeconds = true; # false
      ShowDayOfWeek = true;
      ShowDate = 0; # 空间够时显示日期
    };
    controlcenter.BatteryShowPercentage = true; # false

    WindowManager = {
      GloballyEnabled = false; # 台前调度
      EnableTilingByEdgeDrag = false; # true，分屏交给 Rectangle
      EnableTiledWindowMargins = false; # true，分屏窗口之间的空隙
    };

    hitoolbox.AppleFnUsageType = "Change Input Source"; # 地球键切换输入法

    # 输入法：美式英文和简体拼音
    # （另外两项是系统自带的表情面板和长按选字）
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

  # 关掉三个系统快捷键：61 下一个输入法，65 访达搜索，164 听写。
  # 逐个写入，不影响其他快捷键。
  system.activationScripts.postActivation.text = ''
    echo >&2 "keyboard shortcuts..."
    for id in 61 65 164; do
      launchctl asuser "$(id -u -- ${username})" sudo --user=${username} -- \
        defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$id" '<dict><key>enabled</key><false/></dict>'
    done
    launchctl asuser "$(id -u -- ${username})" sudo --user=${username} -- \
      /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u || true
  '';
}
