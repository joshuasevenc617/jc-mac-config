# 图形 App（通过 Homebrew 安装）和 Firefox 扩展
{
  lib,
  pkgs,
  username,
  ...
}:
let
  # Office 不带自己的更新程序，所以由 `mac switch` 和 `mac update` 负责更新
  office = name: {
    inherit name;
    greedy = true;
  };
  firefoxExtension = id: {
    installation_mode = "normal_installed"; # 自动安装，可以在 Firefox 里停用
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${id}/latest.xpi";
  };
in
{
  homebrew = {
    enable = true;
    enableZshIntegration = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      # 从清单里删掉的软件会被卸载；不在清单里的 Homebrew 软件也会
      cleanup = "uninstall";
    };
    casks = [
      "google-chrome"
      "firefox"
      "1password"
      "ghostty"
      "tailscale-app"
      "claude-code"
      "rectangle" # 分屏
      "thaw" # 折叠菜单栏图标，需要 macOS 27
      (office "microsoft-word")
      (office "microsoft-excel")
      (office "microsoft-powerpoint")
      (office "microsoft-outlook")
    ];
  };

  # Amphetamine 只在 App Store 上架。没登录 App Store 时只提醒，不让整个安装失败
  system.activationScripts.postActivation.text = lib.mkAfter ''
    if [ ! -d /Applications/Amphetamine.app ]; then
      echo >&2 "Amphetamine..."
      launchctl asuser "$(id -u -- ${username})" sudo --user=${username} -- ${lib.getExe pkgs.mas} get 937984704 \
        || echo >&2 "没装上 Amphetamine：请先登录 App Store，再运行 mac switch"
    fi
  '';

  system.defaults.CustomUserPreferences."com.knollsoft.Rectangle" = {
    launchOnLogin = true;
    alternateDefaultShortcuts = true; # Rectangle 推荐的那套快捷键（Ctrl+Option+方向键等）
  };

  # Chrome 的扩展登录账号后自动同步，这里只管 Firefox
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
