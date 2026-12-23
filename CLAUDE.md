# Maintenance notes for Claude

- The user does not write Nix; you make the changes. Talk to the user in Chinese, and say what changed and how to use it.
- Everything in this repo is in English: code, comments, script output, docs and commit messages.
- Keep it minimal: add only software the user asks for by name.
- GUI apps go in `apps.nix` (Homebrew casks), command line tools in `home.nix` (nixpkgs), macOS settings in `macos.nix`, and fonts, sudo and Nix in `system.nix`.
- The config must work on any Apple silicon Mac: no hard-coded usernames, host names or local paths. Ask before adding personal apps.
- This repo is public. Never commit keys, tokens, email addresses or sign-in state.
- `git add` new files first, otherwise the flake cannot see them.
- Run `mac check` after a change. Once it passes, ask the user to run `mac switch`, which needs their password.
- An app removed from `apps.nix` is uninstalled at the next `mac switch`. Tell the user before removing one.
- `nvim/` is linked straight to `~/.config/nvim`, so changes apply when neovim restarts. Commit `nvim/lazy-lock.json` with them.
- `nvim-native/` is linked straight to `~/.config/nvim-native` in the same way. Commit `nvim-native/nvim-pack-lock.json` with it. Its language servers and syntax parsers come from `home.nix`, not from a plugin; clangd comes from Apple's command line tools. Prefer a built-in Neovim feature over a new plugin.
- Do not map `<C-I>` separately in neovim: it breaks `Tab` inside tmux.
- Do not add `eval "$(tool init zsh)"` lines, which slow down every shell start. Generate the script at build time, as `home.nix` does for zoxide.
- Values changed by hand in System Settings are overwritten by `macos.nix` at the next `mac switch`. Add them there to keep them.
- Do not change either `stateVersion`.
- Amphetamine is installed by hand from the App Store; `apps.nix` only reminds. Do not automate it with `mas`: it hangs forever without an App Store sign-in.
