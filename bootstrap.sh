#!/bin/bash
# 把一台新的 Mac 装成 ~/jc-mac-config 里描述的样子。中途失败可以直接重跑。
set -euo pipefail

REPO_URL="${MAC_CONFIG_REPO:-https://github.com/joshuasevenc617/jc-mac-config}"
DIR="$HOME/jc-mac-config"
MARKER="$HOME/.local/state/jc-mac-config/bootstrap-started"
NIX=/nix/var/nix/profiles/default/bin/nix
BREW=/opt/homebrew/bin/brew

say() { printf '\n==> %s\n' "$*"; }
die() { printf '\n错误：%s\n' "$*" >&2; exit 1; }

[ "$(uname -s)" = Darwin ] || die "只能在 macOS 上运行"
[ "$(uname -m)" = arm64 ] || die "只支持 Apple 芯片的 Mac"
[ "$(id -u)" -ne 0 ] || die "请用普通用户运行，不要加 sudo"

# 这份配置会卸载清单以外的 Homebrew 软件，所以不在已经用了一段时间的电脑上直接运行
if [ ! -e "$MARKER" ] && [ "${ALLOW_EXISTING:-}" != 1 ]; then
  if [ -e /run/current-system ]; then
    die "这台电脑已经装过 nix-darwin。确定要换成这份配置，请加上 ALLOW_EXISTING=1 再运行"
  fi
  if [ -x "$BREW" ] && [ -n "$("$BREW" list 2>/dev/null)" ]; then
    die "这台电脑已经有 Homebrew 软件，不在清单里的会被卸载。确定要继续，请加上 ALLOW_EXISTING=1 再运行"
  fi
fi
mkdir -p "$(dirname "$MARKER")"
touch "$MARKER"

say "需要管理员密码"
sudo -v
while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &
keepalive=$!
trap 'kill "$keepalive" 2>/dev/null || true' EXIT

if [ ! -x "$BREW" ]; then
  say "安装 Homebrew（会一并安装 Apple 命令行工具）"
  installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
  NONINTERACTIVE=1 /bin/bash -c "$installer"
fi

if [ ! -d "$DIR/.git" ]; then
  say "下载配置"
  git clone "$REPO_URL" "$DIR"
fi

if [ ! -x "$NIX" ]; then
  say "安装 Nix"
  installer=$(curl -fsSL https://channels.nixos.org/nix-latest/nix-installer)
  sh -c "$installer" nix-installer install --enable-flakes --no-confirm
fi

# nix-darwin 要自己管理这些文件，先把安装程序留下的版本改名保留
if [ ! -e /run/current-system ]; then
  for f in /etc/nix/nix.conf /etc/bashrc /etc/zshrc /etc/zshenv /etc/zprofile; do
    if [ -f "$f" ] && [ ! -L "$f" ]; then
      sudo mv "$f" "$f.before-nix-darwin"
    fi
  done
fi

say "应用配置（第一次要下载不少东西）"
sudo -H "$NIX" --extra-experimental-features "nix-command flakes" \
  run "$DIR#darwin-rebuild" -- switch --impure --flake "$DIR#mac"

identity="$HOME/.config/git/identity"
if [ ! -e "$identity" ] && [ -r /dev/tty ]; then
  say "Git 提交时用的姓名和邮箱（只存在本机）"
  read -r -p "姓名：" name </dev/tty
  read -r -p "邮箱：" email </dev/tty
  mkdir -p "$(dirname "$identity")"
  git config --file "$identity" user.name "$name"
  git config --file "$identity" user.email "$email"
fi

cat <<'EOF'

装好了。接下来手动登录：
  1. 1Password
  2. Chrome（扩展会自动同步）和 Firefox
  3. Tailscale、Word（登录一次，Office 都能用）
  4. 各打开一次 Rectangle、Thaw 和 Amphetamine，按提示授权
     没有 Amphetamine 的话，先登录 App Store，再运行 mac switch
  5. 打开 Ghostty，运行 gh auth login，再运行 claude

以后改配置用 mac 命令，直接输入 mac 可以看到用法。
EOF
