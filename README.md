# jc-mac-config

Sets up any new Mac the same way with one command, using nix-darwin. Apple silicon only.

## Install

Open the built-in Terminal and run:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/joshuasevenc617/jc-mac-config/main/bootstrap.sh)"
```

Before anything is installed, a menu asks what this Mac is for (personal, work or custom), which apps and modules it should have, and which browser is the default. macOS asks you to confirm the browser at the end. The answer stays on that Mac, so running it again does not ask twice.

If it fails part way, run it again. On a Mac that already has Homebrew software or nix-darwin, the script stops first, because Homebrew software that is not listed here gets uninstalled.

## Daily use

| Command | What it does |
| --- | --- |
| `mac switch` | Apply the config and update apps |
| `mac update` | Download the latest tested config and versions, then apply |
| `mac apps` | Choose again which optional apps this Mac has, then apply |
| `mac check` | Only check that it builds, change nothing |
| `mac undo` | Go back to the previous version (not Homebrew apps) |
| `quant lab` | Open JupyterLab in the current folder (needs the quant option) |
| `quant python FILE.py` | Run a script in the quant Python environment |

To add or remove software, open Claude Code in `~/repos/jc-mac-config` and say what you want.

## Monthly update

Command line tools and Neovim plugins stay at the versions in the lock files. Once a month Claude moves them forward with `scripts/update-versions.sh`, sets up a hosted Mac with the result (`.github/workflows/test.yml`), and merges it only if that passes. `mac update` then brings it to each Mac.

## Files

| File | Contents |
| --- | --- |
| `apps.nix` | GUI apps, Claude Code and Firefox extensions |
| `optional-apps.txt` | The apps and modules offered in the menu, one per line, and what is ticked at first |
| `home.nix` | Command line tools, zsh and Ghostty (fonts are switched here) |
| `tmux.nix` | tmux |
| `macos.nix` | Dock, Finder, trackpad, keyboard, display resolution and other macOS settings |
| `quant/` | Python packages for the quant option and their pinned versions |
| `p10k.zsh` | Prompt style |
| `system.nix` | Fonts, Touch ID for sudo, Nix itself |
| `nvim/` | The official AstroNvim template; own settings are in `lua/plugins/joshua.lua` |
| `nvim-native/` | Trial: Neovim on its built-in features, with the look and keys of AstroNvim. `nn` opens it, `nv` opens AstroNvim |

## Not in this repo

Sign-ins, keys, names and email addresses stay out. Git's name and email live in `~/.config/git/identity` on each machine, and private environment variables can go in `~/.zshrc_private`, which zsh loads if it exists.
