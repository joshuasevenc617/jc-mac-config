# 系统层：Nix、字体、sudo
{ pkgs, username, ... }:
{
  nixpkgs.hostPlatform = "aarch64-darwin";

  system.primaryUser = username;
  users.users.${username}.home = "/Users/${username}";

  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    # 每周清理一次旧版本
    gc = {
      automatic = true;
      options = "--delete-older-than 30d";
    };
    optimise.automatic = true;
  };

  fonts.packages = [
    pkgs.maple-mono.NF-CN
    pkgs.nerd-fonts.jetbrains-mono
  ];

  # sudo 用指纹确认，在 tmux 里也有效
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  # zsh 的补全和提示符由 home.nix 负责
  programs.zsh = {
    enable = true;
    enableCompletion = false;
    promptInit = "";
  };

  # 首次安装时的版本号，之后不要改
  system.stateVersion = 6;
}
