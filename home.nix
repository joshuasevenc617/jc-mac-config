# User level: command line tools, zsh, Ghostty, neovim
{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Change only this line to switch fonts: "maple" or "jetbrains"
  font = "maple";

  fonts = {
    maple = [ "Maple Mono NF CN" ];
    # JetBrains Mono has no Chinese glyphs, so Maple covers those
    jetbrains = [
      "JetBrainsMono Nerd Font"
      "Maple Mono NF CN"
    ];
  };

  repo = "${config.home.homeDirectory}/repos/jc-mac-config";

  mac = pkgs.writeShellApplication {
    name = "mac";
    text = builtins.readFile ./scripts/mac.sh;
  };

  zoxideInit = pkgs.runCommand "zoxide-init.zsh" { } "${lib.getExe pkgs.zoxide} init zsh > $out";
in
{
  imports = [ ./tmux.nix ];

  home.packages = [
    mac
    pkgs.neovim
    pkgs.tree-sitter # AstroNvim compiles syntax parsers with it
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
    # Name and email stay on this machine, not in the repo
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
    # Building the completion index is the slowest step. Rebuild it once per applied config, otherwise read the cache
    completionInit = ''
      autoload -Uz compinit
      () {
        local dump="''${XDG_CACHE_HOME:-$HOME/.cache}/zsh/compdump"
        local system="''${''${:-/run/current-system}:A:t}"
        if [[ -s $dump && -r $dump.system && "$(<$dump.system)" == $system ]]; then
          compinit -C -d $dump
        else
          mkdir -p ''${dump:h}
          : > $dump
          compinit -i -d $dump
          zcompile $dump
          print -r -- $system > $dump.system
        fi
      }
    '';
    initContent = lib.mkMerge [
      # p10k instant prompt, must come first
      (lib.mkBefore ''
        if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
          source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
        fi
      '')
      # Homebrew paths are hard-coded to avoid running brew on every start; they come last so Nix versions win
      (lib.mkOrder 550 ''
        path+=(/opt/homebrew/bin /opt/homebrew/sbin)
        fpath+=(/opt/homebrew/share/zsh/site-functions)
      '')
      # fzf-tab must load after completion is set up and before autosuggestions
      (lib.mkOrder 600 "source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh")
      ''
        source ${pkgs.zsh-powerlevel10k}/share/zsh/themes/powerlevel10k/powerlevel10k.zsh-theme
        source ${./p10k.zsh}
        source ${zoxideInit}
      ''
    ];
  };
  programs.fzf.enable = true;
  # The init script is generated at build time, so zoxide does not run on every start
  programs.zoxide = {
    enable = true;
    enableZshIntegration = false;
  };
  programs.eza = {
    enable = true;
    icons = "auto";
  };

  # Homebrew installs the app itself; this only writes its config
  programs.ghostty = {
    enable = true;
    package = null;
    settings = {
      font-family = fonts.${font};
      font-size = 14;
      theme = "Dracula";
      macos-option-as-alt = true;
      # Keeps things readable on servers that lack Ghostty's terminfo
      shell-integration-features = "ssh-env,ssh-terminfo";
    };
  };

  # Links straight to the repo, so edits apply at once and the plugin lock file stays in the repo
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "${repo}/nvim";

  # Version at first install, do not change
  home.stateVersion = "26.11";
}
