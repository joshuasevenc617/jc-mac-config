# User level: command line tools, zsh, Ghostty, neovim
{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Change only this line to switch fonts: "maple" or "jetbrains"
  font = "jetbrains";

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

  # Syntax parsers for nvim-native, built here so that Neovim does not have to compile them
  treesitter =
    let
      plugin = pkgs.vimPlugins.nvim-treesitter.withPlugins (p: [
        p.bash
        p.c
        p.cmake
        p.cpp
        p.css
        p.diff
        p.gitcommit
        p.html
        p.javascript
        p.json
        p.lua
        p.make
        p.markdown
        p.markdown_inline
        p.nix
        p.python
        p.query
        p.regex
        p.rust
        p.sql
        p.toml
        p.tsx
        p.typescript
        p.vim
        p.vimdoc
        p.yaml
      ]);
      # Rules that JavaScript, TypeScript and HTML inherit; they have no parser, so they are not included by themselves
      shared = pkgs.linkFarm "nvim-treesitter-shared" (
        map
          (name: {
            name = "queries/${name}";
            path = "${pkgs.vimPlugins.nvim-treesitter}/runtime/queries/${name}";
          })
          [
            "ecma"
            "html_tags"
            "jsx"
          ]
      );
    in
    pkgs.symlinkJoin {
      name = "nvim-treesitter";
      paths = [
        plugin
        shared
      ]
      ++ plugin.dependencies;
    };

  # The oh-my-zsh git aliases. The plugin runs git on every start to read its version, so fill that in at build time
  gitAliases = pkgs.runCommand "git-aliases.zsh" { } ''
    substitute ${pkgs.oh-my-zsh}/share/oh-my-zsh/plugins/git/git.plugin.zsh $out \
      --replace-fail '"''${''${(As: :)$(git version 2>/dev/null)}[3]}"' '${lib.getVersion config.programs.git.package}'
  '';
in
{
  imports = [ ./tmux.nix ];

  home.packages = [
    mac
    pkgs.gh # not programs.gh: it makes config.yml read-only, and gh auth login then fails
    pkgs.mas # App Store, used by scripts/get-apps.sh
    pkgs.neovim
    pkgs.tree-sitter # AstroNvim compiles syntax parsers with it
    pkgs.ripgrep
    pkgs.fd
    pkgs.lazygit
    pkgs.uv
    pkgs.nodejs_24

    # Language servers and formatters for nvim-native (C++ uses Apple's clangd)
    pkgs.basedpyright
    pkgs.lua-language-server
    pkgs.nil
    pkgs.nixfmt
    pkgs.ruff
    pkgs.vscode-langservers-extracted
    pkgs.vtsls
  ];

  home.sessionVariables.EDITOR = "nvim";
  home.sessionPath = [ "$HOME/.local/bin" ];

  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      # Git signs in to GitHub through gh. The leading ! is how gh recognizes its own helper
      credential = lib.genAttrs [ "https://github.com" "https://gist.github.com" ] (_: {
        helper = [
          ""
          "!${lib.getExe pkgs.gh} auth git-credential"
        ];
      });
    };
    # Name and email stay on this machine, not in the repo
    includes = [ { path = "~/.config/git/identity"; } ];
    ignores = [ ".DS_Store" ];
  };

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    defaultKeymap = "emacs"; # EDITOR=nvim would otherwise switch zsh to vi keys
    history = {
      size = 50000;
      save = 50000;
      ignoreAllDups = true;
      saveNoDups = true;
      findNoDups = true;
      ignoreSpace = true;
      share = true;
    };
    shellAliases = {
      ls = "ls --color";
      l = "eza -l --icons --git";
      la = "eza -l --icons --git -a";
      lt = "eza --tree --level=2 --long --icons --git";
      lta = "eza --tree --level=2 --long --icons --git -a";
      c = "clear";
      tm = "tmux";
      ".." = "cd ..";
      "..." = "cd ../..";
      "...." = "cd ../../..";
      nv = "nvim";
      nn = "NVIM_APPNAME=nvim-native nvim"; # the new config, on trial next to AstroNvim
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

        # Aliases and Esc Esc for sudo from oh-my-zsh; shellAliases above win over these
        git_current_branch() { command git branch --show-current }
        source ${gitAliases}
        source ${pkgs.oh-my-zsh}/share/oh-my-zsh/plugins/common-aliases/common-aliases.plugin.zsh
        source ${pkgs.oh-my-zsh}/share/oh-my-zsh/plugins/sudo/sudo.plugin.zsh

        # Ctrl-P and Ctrl-N search history for what is already typed; Home and End
        bindkey '^p' history-search-backward
        bindkey '^n' history-search-forward
        bindkey '^[[H' beginning-of-line
        bindkey '^[[1~' beginning-of-line
        bindkey '^[[F' end-of-line
        bindkey '^[[4~' end-of-line

        # Completion ignores case; fzf-tab shows the menu and previews folders
        zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
        zstyle ':completion:*' menu no
        zstyle ':fzf-tab:complete:(cd|__zoxide_z):*' fzf-preview 'ls --color $realpath'

        # Private environment variables stay on this machine, not in the repo
        [[ -r ~/.zshrc_private ]] && source ~/.zshrc_private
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
    enableZshIntegration = false; # the aliases are set above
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
  xdg.configFile."nvim-native".source = config.lib.file.mkOutOfStoreSymlink "${repo}/nvim-native";
  xdg.dataFile."nvim-native/site/pack/nix/start/nvim-treesitter".source = treesitter;

  # Version at first install, do not change
  home.stateVersion = "26.11";
}
