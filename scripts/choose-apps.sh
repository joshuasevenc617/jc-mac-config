#!/bin/bash
# Menu of the optional apps. The answer is kept on this Mac only, in the file that apps.nix reads.
# Must work with the bash 3.2 that comes with macOS, before anything else is installed.
set -euo pipefail

list="$(cd "$(dirname "$0")/.." && pwd)/optional-apps.txt"
choices="$HOME/.config/jc-mac-config/apps"

ids=() names=() ticks=()
while IFS='|' read -r id tick name _; do
  id="${id// /}" tick="${tick// /}"
  case "$id" in '' | '#'*) continue ;; esac
  # An earlier answer on this Mac wins over the default
  if [ -f "$choices" ]; then
    saved=$(sed -n "s/^$id=//p" "$choices")
    tick="${saved:-$tick}"
  fi
  name="${name#"${name%%[! ]*}"}"
  ids+=("$id") names+=("${name%"${name##*[! ]}"}") ticks+=("$tick")
done <"$list"
count=${#ids[@]}

save() {
  mkdir -p "$(dirname "$choices")"
  for ((i = 0; i < count; i++)); do echo "${ids[i]}=${ticks[i]}"; done >"$choices.new"
  mv "$choices.new" "$choices"
}

# Nobody to ask, so keep the defaults
if ! { true </dev/tty; } 2>/dev/null; then
  save
  exit
fi

draw() {
  local i mark
  for ((i = 0; i < count; i++)); do
    mark=' '
    [ "${ticks[i]}" = yes ] && mark=x
    if [ "$i" = "$at" ]; then
      printf '\033[K\033[7m [%s] %s \033[0m\n' "$mark" "${names[i]}"
    else
      printf '\033[K [%s] %s\n' "$mark" "${names[i]}"
    fi
  done
}

at=0
{
  printf '\nWhich apps should this Mac have?\n'
  printf 'Up/Down: move   Space: tick or untick   Enter: continue   Ctrl-C: cancel\n\n'
  printf '\033[?25l'
  trap 'printf "\033[?25h"' EXIT
  trap 'exit 130' INT TERM
  draw
  while true; do
    IFS= read -rsn1 key
    # Arrow keys send three characters
    if [ "$key" = $'\033' ]; then
      IFS= read -rsn2 -t 1 key || key=
    fi
    case "$key" in
      '[A' | OA | k) at=$(((at + count - 1) % count)) ;;
      '[B' | OB | j) at=$(((at + 1) % count)) ;;
      ' ') if [ "${ticks[at]}" = yes ]; then ticks[at]=no; else ticks[at]=yes; fi ;;
      '') break ;;
    esac
    printf '\033[%dA' "$count"
    draw
  done
} </dev/tty >/dev/tty
save
