#!/bin/bash
# Brings the installed Neovim plugins to the versions in the lock files. Neovim does not do this by
# itself after a git pull. Skipped when the lock files have not changed since the last time.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
done_file="$HOME/.local/state/jc-mac-config/nvim-plugins"
export PATH="/etc/profiles/per-user/$USER/bin:$PATH"

versions=$(cat "$repo/nvim/lazy-lock.json" "$repo/nvim-native/nvim-pack-lock.json" | shasum -a 256)
if [ "$versions" = "$(cat "$done_file" 2>/dev/null)" ]; then exit 0; fi

echo "Updating the Neovim plugins"
mkdir -p "$(dirname "$done_file")"
log="$done_file.log" # thousands of lines, so show only the end, and only if it fails
if ! {
  nvim --headless "+Lazy! restore" +qa &&
    NVIM_APPNAME=nvim-native nvim --headless \
      "+lua vim.pack.update(nil, { target = 'lockfile', force = true })" +qa
} >"$log" 2>&1; then
  tail -n 20 "$log"
  exit 1
fi
echo "$versions" > "$done_file"
