#!/bin/bash
# Sets up a new Mac as described in ~/repos/jc-mac-config. Safe to run again if it fails part way.
set -euo pipefail

REPO_URL="${MAC_CONFIG_REPO:-https://github.com/joshuasevenc617/jc-mac-config}"
DIR="$HOME/repos/jc-mac-config"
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

if [ ! -d /Applications/Amphetamine.app ]; then
  open "macappstore://apps.apple.com/app/id937984704" || true
fi

cat <<'EOF'

Done. What is left to do by hand:
  1. Sign in to 1Password
  2. Sign in to Chrome (extensions sync by themselves) and Firefox
  3. Sign in to Tailscale and Word (one sign-in covers all of Office)
  4. Get Amphetamine from the App Store page that just opened
     (https://apps.apple.com/app/id937984704)
  5. Open Rectangle, Thaw and Amphetamine once each and allow what they ask for
  6. Open Ghostty, run: gh auth login, then: claude
  7. Restart the Mac: the fn key switches input source only after that

Use the mac command to manage this config later. Run it alone to see how.
EOF
