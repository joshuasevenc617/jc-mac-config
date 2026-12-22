# Pick a project and enter its tmux session, creating it if needed.
# Usage: tmux-sessionizer [directory]. Without an argument, pick from ~/repos.
if [ $# -eq 1 ]; then
  dir=$1
else
  mkdir -p "$HOME/repos"
  dir=$({ find "$HOME/repos" -mindepth 1 -maxdepth 1 -type d; echo "$HOME/jc-mac-config"; } | sort | fzf) || exit 0
fi

name=$(basename "$dir" | tr '.: ' '___')
tmux has-session -t "=$name" 2>/dev/null || tmux new-session -d -s "$name" -c "$dir"

if [ -n "${TMUX:-}" ]; then
  tmux switch-client -t "=$name"
else
  tmux attach-session -t "=$name"
fi
