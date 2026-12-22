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
        plugin = pkgs.tmuxPlugins.dracula;
        extraConfig = ''
          set -g @dracula-plugins "git"
          set -g @dracula-show-powerline true
          set -g @dracula-show-left-icon session
        '';
      }
      # 手动保存：前缀 + Ctrl-S；手动恢复：前缀 + Ctrl-R
      pkgs.tmuxPlugins.resurrect
    ];

    extraConfig = ''
      set -ag terminal-features ",xterm-ghostty:RGB"
      set -g renumber-windows on
      set -g set-clipboard on

      # 分屏，沿用当前目录
      unbind '"'
      unbind %
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"

      # 前缀 + hjkl 调整大小，m 放大当前窗格
      bind -r h resize-pane -L 5
      bind -r j resize-pane -D 5
      bind -r k resize-pane -U 5
      bind -r l resize-pane -R 5
      bind -r m resize-pane -Z

      # vi 复制模式
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi y send -X copy-pipe-and-cancel
      unbind -T copy-mode-vi MouseDragEnd1Pane # 松开鼠标后保留选区

      # Ctrl-hjkl 在 tmux 窗格和 neovim 窗口之间移动
      # @pane-is-vim 由 neovim 的 smart-splits 设置
      bind -n C-h if -F '#{@pane-is-vim}' { send-keys C-h } { select-pane -L }
      bind -n C-j if -F '#{@pane-is-vim}' { send-keys C-j } { select-pane -D }
      bind -n C-k if -F '#{@pane-is-vim}' { send-keys C-k } { select-pane -U }
      bind -n C-l if -F '#{@pane-is-vim}' { send-keys C-l } { select-pane -R }
      bind -T copy-mode-vi C-h select-pane -L
      bind -T copy-mode-vi C-j select-pane -D
      bind -T copy-mode-vi C-k select-pane -U
      bind -T copy-mode-vi C-l select-pane -R

      # 前缀 + f 选项目，每个项目一个会话
      bind f display-popup -E tmux-sessionizer
      bind r source-file ~/.config/tmux/tmux.conf \; display "tmux 配置已重新加载"
    '';
  };
}
