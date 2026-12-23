#!/bin/bash
# Installs the chosen apps that are not in Homebrew: from the App Store with mas, or by hand.
# Runs after the config is applied, because mas can wait forever without an App Store sign-in
# (hence the time limit). Set OPEN_PAGES=1 to open the page of every app that is still missing.
set -euo pipefail

list="$(cd "$(dirname "$0")/.." && pwd)/optional-apps.txt"
choices="$HOME/.config/jc-mac-config/apps"
limit="${STORE_LIMIT:-300}"
export PATH="/etc/profiles/per-user/$USER/bin:$PATH"

store=yes

# Runs a command for at most $limit seconds
limited() {
  local pid end=$((SECONDS + limit))
  "$@" &
  pid=$!
  trap 'kill "$pid" 2>/dev/null || true; exit 130' INT TERM
  while kill -0 "$pid" 2>/dev/null; do
    if [ "$SECONDS" -ge "$end" ]; then
      kill "$pid" 2>/dev/null || true
      sudo -n pkill -x mas 2>/dev/null || true # the part that mas runs as root
      return 1
    fi
    sleep 1
  done
  wait "$pid"
}

while IFS='|' read -r id tick _ page app <&3; do
  id="${id// /}" page="${page// /}" app="${app# }"
  if [ -z "$app" ] || [ -d "/Applications/$app.app" ]; then continue; fi
  if [ -f "$choices" ]; then tick=$(sed -n "s/^$id=//p" "$choices" | grep . || echo "$tick"); fi
  if [ "${tick// /}" != yes ]; then continue; fi

  case "$page" in
    https://apps.apple.com/*)
      if [ "$store" = yes ]; then
        echo "Getting $app from the App Store. Sign in or use Touch ID if it asks. Ctrl-C skips this (gives up after $((limit / 60)) min)"
        sudo -v
        limited mas get "${page##*/id}" </dev/null || true
        if [ -d "/Applications/$app.app" ]; then continue; fi
        store=no # the next one would fail in the same way
      fi
      page="macappstore://${page#https://}"
      ;;
  esac
  echo "$app is missing. Get it from: $page"
  if [ "${OPEN_PAGES:-}" = 1 ]; then open "$page" || true; fi
done 3< <(grep -v '^#' "$list")

/bin/bash "$(dirname "$0")/xnip.sh"
