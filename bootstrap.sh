#!/bin/bash
# Sets up a new Mac as described in ~/repos/jc-mac-config. Safe to run again if it fails part way.
set -euo pipefail

REPO_URL="${MAC_CONFIG_REPO:-https://github.com/joshuasevenc617/jc-mac-config}"
DIR="$HOME/repos/jc-mac-config"
CHOICES="$HOME/.config/jc-mac-config/apps"
MARKER="$HOME/.local/state/jc-mac-config/bootstrap-started"
NIX=/nix/var/nix/profiles/default/bin/nix
BREW=/opt/homebrew/bin/brew

say() { printf '\n==> %s\n' "$*"; }
die() { printf '\nError: %s\n' "$*" >&2; exit 1; }

[ "$(uname -s)" = Darwin ] || die "This only runs on macOS"
[ "$(uname -m)" = arm64 ] || die "This needs a Mac with Apple silicon"
[ "$(id -u)" -ne 0 ] || die "Run this as a normal user, without sudo"

# The config uninstalls Homebrew software that is not on its list, so stop on a Mac that is already in use
if [ ! -e "$MARKER" ] && [ "${ALLOW_EXISTING:-}" != 1 ]; then
  if [ -e /run/current-system ]; then
    die "This Mac already has nix-darwin. To replace its config with this one, run again with ALLOW_EXISTING=1"
  fi
  if [ -x "$BREW" ] && [ -n "$("$BREW" list 2>/dev/null)" ]; then
    die "This Mac already has Homebrew software, and anything not listed here would be uninstalled. To go ahead, run again with ALLOW_EXISTING=1"
  fi
fi
# Ask before anything is installed. Git may not be here yet, so the menu comes from a plain download
if [ -e "$CHOICES" ]; then
  say "Using the apps chosen earlier on this Mac (to change them later: mac apps)"
elif [ -d "$DIR/.git" ]; then
  /bin/bash "$DIR/scripts/choose-apps.sh"
else
  menu=$(mktemp -d)
  curl -fsSL "$REPO_URL/archive/HEAD.tar.gz" | tar -xz -C "$menu" --strip-components 1
  /bin/bash "$menu/scripts/choose-apps.sh"
  rm -rf "$menu"
fi

mkdir -p "$(dirname "$MARKER")"
touch "$MARKER"

say "Your Mac password is needed"
sudo -v
while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &
keepalive=$!
trap 'kill "$keepalive" 2>/dev/null || true' EXIT

if [ ! -x "$BREW" ]; then
  say "Installing Homebrew and Apple's command line tools"
  installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
  NONINTERACTIVE=1 /bin/bash -c "$installer"
fi

if [ ! -d "$DIR/.git" ]; then
  say "Downloading the config"
  git clone "$REPO_URL" "$DIR"
fi

if [ ! -x "$NIX" ]; then
  say "Installing Nix"
  installer=$(curl -fsSL https://channels.nixos.org/nix-latest/nix-installer)
  sh -c "$installer" nix-installer install --enable-flakes --no-confirm
fi

# nix-darwin manages these files itself, so rename the versions already there
if [ ! -e /run/current-system ]; then
  for f in /etc/nix/nix.conf /etc/bashrc /etc/zshrc /etc/zshenv /etc/zprofile; do
    if [ -f "$f" ] && [ ! -L "$f" ]; then
      sudo mv "$f" "$f.before-nix-darwin"
    fi
  done
fi

say "Applying the config (the first time downloads a lot)"
sudo -H "$NIX" --extra-experimental-features "nix-command flakes" \
  run "$DIR#darwin-rebuild" -- switch --impure --flake "$DIR#mac"

identity="$HOME/.config/git/identity"
if [ ! -e "$identity" ] && { true </dev/tty; } 2>/dev/null; then
  say "Name and email for Git commits (kept on this Mac only)"
  read -r -p "Name: " name </dev/tty
  read -r -p "Email: " email </dev/tty
  mkdir -p "$(dirname "$identity")"
  git config --file "$identity" user.name "$name"
  git config --file "$identity" user.email "$email"
fi

has() { grep -qx "$1=yes" "$CHOICES"; }

echo
echo "Done. What is left to do by hand:"
step() { echo "  - $*"; }
if has 1password; then step "Sign in to 1Password"; fi
if has chrome; then step "Sign in to Chrome (extensions sync by themselves)"; fi
if has firefox; then step "Sign in to Firefox"; fi
if has tailscale; then step "Sign in to Tailscale"; fi
if has office; then step "Sign in to Word (one sign-in covers all of Office)"; fi
# Apps that cannot be installed by a script: open their download pages
while IFS='|' read -r id _ _ page app; do
  id="${id// /}" page="${page// /}" app="${app# }"
  if [ -n "$app" ] && has "$id" && [ ! -d "/Applications/$app.app" ]; then
    step "Get $app from the page that just opened: $page"
    open "${page/#https:\/\/apps.apple.com/macappstore://apps.apple.com}" || true
  fi
done < <(grep -v '^#' "$DIR/optional-apps.txt")
if has rectangle; then step "Open Rectangle once and allow what it asks for"; fi
if has thaw; then step "Open Thaw once and allow what it asks for"; fi
step "Open Ghostty, run: gh auth login, then: claude"
step "Restart the Mac: the fn key switches input source only after that"
echo
echo "Use the mac command to manage this config later. Run it alone to see how."
