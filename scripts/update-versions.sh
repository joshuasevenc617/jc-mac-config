#!/bin/bash
# Moves the pinned versions (command line tools, both Neovim configs, quant Python packages) to the newest ones.
# Part of the monthly update, which is tested before it reaches main; it changes only lock files.
# Runs on macOS and Linux with Nix, in a throwaway home folder.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
export NIX_CONFIG="experimental-features = nix-command flakes"

nix flake update --flake "$repo"

# Use the Neovim and uv that the updated config installs
shell=$(nix build --no-link --print-out-paths --inputs-from "$repo" nixpkgs#neovim nixpkgs#tree-sitter nixpkgs#uv)
while read -r path; do PATH="$path/bin:$PATH"; done <<<"$shell"
export PATH

HOME=$(mktemp -d)
export HOME
unset XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_CACHE_HOME
trap 'rm -rf "$HOME"' EXIT
mkdir "$HOME/.config"

uv lock --upgrade --project "$repo/quant"

ln -s "$repo/nvim" "$repo/nvim-native" "$HOME/.config/"

nvim --headless "+Lazy! update" +qa
NVIM_APPNAME=nvim-native nvim --headless "+lua vim.pack.update(nil, { force = true })" +qa
echo
git -C "$repo" --no-pager diff --stat
