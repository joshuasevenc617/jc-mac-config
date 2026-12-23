#!/bin/bash
# Asks what this Mac is for, which optional apps it should have and which browser is the default.
# The answers are kept on this Mac only, in the file that apps.nix reads.
# Must work with the bash 3.2 that comes with macOS, before anything else is installed.
set -euo pipefail
# shellcheck source=scripts/app-list.sh
. "$(dirname "$0")/app-list.sh"

per_line=4 # apps on one line, so that the menu fits in the 80 by 24 window Terminal opens

purpose=$(saved purpose)
browser=$(saved browser)

save() {
  local i
  mkdir -p "$(dirname "$choices")"
  {
    if [ -n "$purpose" ]; then echo "purpose=$purpose"; fi
    if [ -n "$browser" ]; then echo "browser=$browser"; fi
    for ((i = 0; i < ${#ids[@]}; i++)); do echo "${ids[i]}=${ticks[i]}"; done
  } >"$choices.new"
  mv "$choices.new" "$choices"
}

# Nobody to ask, so keep the defaults
if ! { true </dev/tty; } 2>/dev/null; then
  read_apps "$purpose"
  save
  exit
fi

# Sets key to up, down, left, right, space, enter or nothing
read_key() {
  local k
  IFS= read -rsn1 k
  # Arrow keys send three characters
  if [ "$k" = $'\033' ]; then
    IFS= read -rsn2 -t 1 k || k=other
  fi
  case "$k" in
    '[A' | OA | k) key=up ;;
    '[B' | OB | j) key=down ;;
    '[D' | OD | h) key=left ;;
    '[C' | OC | l) key=right ;;
    ' ') key=space ;;
    '') key=enter ;;
    *) key= ;;
  esac
}

# choose_one QUESTION START LINE... sets picked to the number of the chosen line, from 0
choose_one() {
  local i count
  printf '\n%s\n\033[2mUp/Down: move   Enter: choose   Ctrl-C: cancel\033[0m\n\n' "$1"
  picked=$2
  shift 2
  count=$#
  while true; do
    for ((i = 0; i < count; i++)); do
      if [ "$i" = "$picked" ]; then
        printf '\033[K\033[7m > %s \033[0m\n' "$1"
      else
        printf '\033[K   %s\n' "$1"
      fi
      set -- "${@:2}" "$1" # after a full round the lines are back in order
    done
    read_key
    case "$key" in
      up) picked=$(((picked + count - 1) % count)) ;;
      down) picked=$(((picked + 1) % count)) ;;
      enter) break ;;
    esac
    printf '\033[%dA' "$count"
  done
}

# Puts every app in a line and a column: a new line for each group, and after per_line apps
lay_out() {
  local i line=-1 column=0
  lines=() columns=()
  for ((i = 0; i < ${#ids[@]}; i++)); do
    if [ "$i" = 0 ] || [ "${groups[i]}" != "${groups[i - 1]}" ] || [ "$column" = "$per_line" ]; then
      line=$((line + 1)) column=0
    fi
    lines+=("$line") columns+=("$column")
    column=$((column + 1))
  done
  height=$((line + 1))
}

# Moves to the line $1 lines further, as close to the same column as it gets
move_line() {
  local i line=$(((lines[at] + $1 + height) % height)) column=${columns[at]}
  for ((i = 0; i < ${#ids[@]}; i++)); do
    if [ "${lines[i]}" = "$line" ] && [ "${columns[i]}" -le "$column" ]; then at=$i; fi
  done
}

draw_apps() {
  local i mark label
  for ((i = 0; i < ${#ids[@]}; i++)); do
    if [ "${columns[i]}" = 0 ]; then
      label=
      if [ "$i" = 0 ] || [ "${groups[i]}" != "${groups[i - 1]}" ]; then label="${groups[i]}"; fi
      if [ "$i" != 0 ]; then printf '\n'; fi
      printf '\033[K \033[1m%-10s\033[0m ' "$label"
    fi
    mark=' '
    if [ "${ticks[i]}" = yes ]; then mark=x; fi
    if [ "$i" = "$at" ]; then
      printf '\033[7m[%s] %s\033[0m%*s' "$mark" "${names[i]}" $((12 - ${#names[i]})) ''
    else
      printf '[%s] %-12s' "$mark" "${names[i]}"
    fi
  done
  printf '\n\n\033[K %s\n' "${names[at]}: ${abouts[at]}"
}

choose_apps() {
  printf '\nWhat should this Mac have?\n'
  printf '\033[2mArrows: move   Space: tick or untick   Enter: continue   Ctrl-C: cancel\033[0m\n\n'
  at=0
  lay_out
  while true; do
    draw_apps
    read_key
    case "$key" in
      up) move_line -1 ;;
      down) move_line 1 ;;
      left) at=$(((at + ${#ids[@]} - 1) % ${#ids[@]})) ;;
      right) at=$(((at + 1) % ${#ids[@]})) ;;
      space) if [ "${ticks[at]}" = yes ]; then ticks[at]=no; else ticks[at]=yes; fi ;;
      enter) break ;;
    esac
    printf '\033[%dA' $((height + 2))
  done
}

ticked() {
  local i
  for ((i = 0; i < ${#ids[@]}; i++)); do
    if [ "${ids[i]}" = "$1" ]; then [ "${ticks[i]}" = yes ] && return; fi
  done
  return 1
}

{
  printf '\033[?25l'
  trap 'printf "\033[?25h" >/dev/tty' EXIT
  trap 'exit 130' INT TERM

  # Only on a new Mac: elsewhere the ticks already are what this Mac has
  if [ ! -e "$choices" ]; then
    choose_one 'What is this Mac for? You can adjust the apps in the next step.' 0 \
      'Personal   everything except the modules' \
      'Work       without the chat apps and the Claude desktop app' \
      'Custom     start from a basic set'
    case "$picked" in
      0) purpose=personal ;;
      1) purpose=work ;;
      2) purpose=custom ;;
    esac
  fi

  read_apps "$purpose"
  choose_apps

  if ticked chrome && ticked firefox; then
    start=0
    if [ "$browser" = firefox ]; then start=1; fi
    choose_one 'Which one should be the default browser? macOS asks you to confirm it later.' "$start" Chrome Firefox
    if [ "$picked" = 0 ]; then browser=chrome; else browser=firefox; fi
  else
    browser=
  fi
} </dev/tty >/dev/tty
save
