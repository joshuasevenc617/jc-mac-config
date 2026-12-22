# 选一个项目，进入它的 tmux 会话；没有就新建。
# 用法：tmux-sessionizer [目录]，不带参数时从 ~/repos 里选。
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
