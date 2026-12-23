# Manage the configuration of this Mac
repo="$HOME/repos/jc-mac-config"

apply() {
  sudo -H darwin-rebuild switch --impure --flake "$repo#mac"
  /bin/bash "$repo/scripts/get-apps.sh" || true
}

case "${1:-}" in
  switch) apply ;;
  update)
    nix flake update --flake "$repo"
    apply
    ;;
  check) nix build --impure --no-link "$repo#darwinConfigurations.mac.system" ;;
  apps)
    /bin/bash "$repo/scripts/choose-apps.sh"
    apply
    /bin/bash "$repo/scripts/default-browser.sh" || true
    ;;
  undo) sudo darwin-rebuild switch --rollback ;;
  *)
    cat <<'EOF'
mac switch   apply the config and update apps
mac update   also update command line tools, then apply
mac apps     choose which optional apps this Mac has, then apply
mac check    only check that it builds, change nothing
mac undo     go back to the previous version (not Homebrew apps)
EOF
    ;;
esac
