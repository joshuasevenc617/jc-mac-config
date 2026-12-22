{ pkgs, ... }:
let
  sessionizer = pkgs.writeShellApplication {
    name = "tmux-sessionizer";
    runtimeInputs = [
      pkgs.fzf
      pkgs.tmux
    ];
    text = builtins.readFile ./scripts/tmux-sessionizer.sh;
  };

  # Status bar: this fork looks different from the catppuccin plugin in nixpkgs
  catppuccin = pkgs.tmuxPlugins.mkTmuxPlugin {
    pluginName = "catppuccin";
    version = "2023-04-17";
    src = pkgs.fetchFromGitHub {
      owner = "dreamsofcode-io";
      repo = "catppuccin-tmux";
      rev = "b4e0715356f820fc72ea8e8baf34f0f60e891718";
      hash = "sha256-FJHM6LJkiAwxaLd5pnAoF3a7AE1ZqHWoCpUJE0ncCA8=";
    };
  };
in
{
  home.packages = [ sessionizer ];

  programs.tmux = {
    enable = true;
    prefix = "C-a";
    terminal = "tmux-256color";
    baseIndex = 1;
    keyMode = "vi";
    mouse = true;
    escapeTime = 0;
    focusEvents = true;
    historyLimit = 50000;

    plugins = [
      {
        plugin = catppuccin;
        extraConfig = "set -g @catppuccin_flavour mocha"; # or frappe, macchiato, latte
      }
      # Save by hand: prefix + Ctrl-S; restore: prefix + Ctrl-R
      pkgs.tmuxPlugins.resurrect
    ];

    extraConfig = ''
      set -ag terminal-features ",xterm-ghostty:RGB"
      set -g renumber-windows on
      set -g set-clipboard on
      set -g window-status-current-style default # tmux underlines the current window otherwise

      # Splits keep the current directory
      unbind '"'
      unbind %
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"

      # prefix + hjkl resizes, m zooms the current pane
      bind -r h resize-pane -L 5
      bind -r j resize-pane -D 5
      bind -r k resize-pane -U 5
      bind -r l resize-pane -R 5
      bind -r m resize-pane -Z

      # vi copy mode
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi y send -X copy-pipe-and-cancel
      unbind -T copy-mode-vi MouseDragEnd1Pane # keep the selection after releasing the mouse

      # Ctrl-hjkl moves between tmux panes and neovim windows
      # @pane-is-vim is set by smart-splits in neovim
      bind -n C-h if -F '#{@pane-is-vim}' { send-keys C-h } { select-pane -L }
      bind -n C-j if -F '#{@pane-is-vim}' { send-keys C-j } { select-pane -D }
      bind -n C-k if -F '#{@pane-is-vim}' { send-keys C-k } { select-pane -U }
      bind -n C-l if -F '#{@pane-is-vim}' { send-keys C-l } { select-pane -R }
      bind -T copy-mode-vi C-h select-pane -L
      bind -T copy-mode-vi C-j select-pane -D
      bind -T copy-mode-vi C-k select-pane -U
      bind -T copy-mode-vi C-l select-pane -R

      # prefix + f picks a project, one session per project
      bind f display-popup -E tmux-sessionizer
      bind r source-file ~/.config/tmux/tmux.conf \; display "tmux config reloaded"
    '';
  };
}
