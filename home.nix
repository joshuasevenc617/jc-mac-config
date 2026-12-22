# 用户层：命令行工具、zsh、Ghostty、neovim
{
  config,
  lib,
  pkgs,
  ...
}:
let
  # 换字体只改这一行："maple" 或 "jetbrains"
  font = "maple";

  fonts = {
    maple = [ "Maple Mono NF CN" ];
    # JetBrains Mono 不含中文，中文由 Maple 显示
    jetbrains = [
      "JetBrainsMono Nerd Font"
      "Maple Mono NF CN"
    ];
  };

  repo = "${config.home.homeDirectory}/jc-mac-config";

  mac = pkgs.writeShellApplication {
    name = "mac";
    text = builtins.readFile ./scripts/mac.sh;
  };
in
{
  imports = [ ./tmux.nix ];

  home.packages = [
    mac
    pkgs.neovim
    pkgs.tree-sitter # AstroNvim 用来编译语法高亮
    pkgs.ripgrep
    pkgs.fd
    pkgs.lazygit
    pkgs.uv
    pkgs.nodejs_24
  ];

  home.sessionVariables.EDITOR = "nvim";

  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
    };
    # 姓名和邮箱只留在本机，不进仓库
    includes = [ { path = "~/.config/git/identity"; } ];
    ignores = [ ".DS_Store" ];
  };
  programs.gh.enable = true;

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history = {
      size = 50000;
      save = 50000;
      ignoreDups = true;
      share = true;
    };
    shellAliases = {
      vi = "nvim";
      vim = "nvim";
      lg = "lazygit";
      sn = "tmux-sessionizer";
    };
    initContent = lib.mkMerge [
      # p10k 的即时提示符，要放在最前面
      (lib.mkBefore ''
        if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
          source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
        fi
      '')
      # fzf-tab 要在补全初始化之后、自动建议之前加载
      (lib.mkOrder 600 "source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh")
      ''
        source ${pkgs.zsh-powerlevel10k}/share/zsh/themes/powerlevel10k/powerlevel10k.zsh-theme
        source ${./p10k.zsh}
      ''
    ];
  };
  programs.fzf.enable = true;
  programs.zoxide.enable = true;
  programs.eza = {
    enable = true;
    icons = "auto";
  };

  # App 本身由 Homebrew 安装，这里只写配置
  programs.ghostty = {
    enable = true;
    package = null;
    settings = {
      font-family = fonts.${font};
      font-size = 14;
      theme = "Dracula";
      macos-option-as-alt = true;
      # 连到没有 Ghostty 终端信息的服务器时也能正常显示
      shell-integration-features = "ssh-env,ssh-terminfo";
    };
  };

  # 直接指向仓库，改完马上生效，插件版本锁也会留在仓库里
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "${repo}/nvim";

  # 首次安装时的版本号，之后不要改
  home.stateVersion = "26.11";
}
