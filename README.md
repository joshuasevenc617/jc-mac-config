# jc-mac-config

一条命令把新 Mac 装成同一个样子，基于 nix-darwin。只支持 Apple 芯片。

## 安装

打开系统自带的“终端”，运行：

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/joshuasevenc617/jc-mac-config/main/bootstrap.sh)"
```

中途失败可以直接重跑。已经装过 Homebrew 软件或 nix-darwin 的电脑，脚本会先停下来，因为清单以外的 Homebrew 软件会被卸载。

## 日常使用

| 命令 | 作用 |
| --- | --- |
| `mac switch` | 应用配置，并更新 App |
| `mac update` | 同时更新命令行工具，再应用配置 |
| `mac check` | 只检查能不能构建，不做改动 |
| `mac undo` | 退回上一个版本（不含 Homebrew 安装的 App） |

增删软件时，在 `~/jc-mac-config` 里打开 Claude Code，直接说要加什么、删什么。

## 文件

| 文件 | 内容 |
| --- | --- |
| `apps.nix` | 图形 App、Claude Code 和 Firefox 扩展 |
| `home.nix` | 命令行工具、zsh、Ghostty（换字体也在这里） |
| `tmux.nix` | tmux |
| `macos.nix` | Dock、访达、触控板、键盘等系统设置 |
| `p10k.zsh` | 命令行提示符样式 |
| `system.nix` | 字体、指纹 sudo、Nix 自身 |
| `nvim/` | AstroNvim 官方模板，自己的设置在 `lua/plugins/joshua.lua` |

## 不在这里的东西

登录状态、密钥、姓名和邮箱都不进仓库。Git 的姓名和邮箱存在本机的 `~/.config/git/identity`。
