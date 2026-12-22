# 管理这台 Mac 的配置
repo="$HOME/jc-mac-config"

apply() {
  sudo -H darwin-rebuild switch --impure --flake "$repo#mac"
}

case "${1:-}" in
  switch) apply ;;
  update)
    nix flake update --flake "$repo"
    apply
    ;;
  check) nix build --impure --no-link "$repo#darwinConfigurations.mac.system" ;;
  undo) sudo darwin-rebuild switch --rollback ;;
  *)
    cat <<'EOF'
mac switch   应用配置，并更新 App
mac update   同时更新命令行工具，再应用配置
mac check    只检查能不能构建，不做任何改动
mac undo     退回上一个版本（不含 Homebrew 安装的 App）
EOF
    ;;
esac
