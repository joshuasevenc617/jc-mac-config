# 维护说明（给 Claude）

- 用户不写 Nix，由你来改。用中文回复，说明改了什么、怎么用。
- 保持最小：只加用户点名要的软件，不顺手加别的。
- 图形 App 放 `apps.nix`（Homebrew cask）；命令行工具放 `home.nix`（nixpkgs）；macOS 系统设置放 `macos.nix`；字体、sudo、Nix 放 `system.nix`。
- 这份配置要能用在任何一台 Apple 芯片的 Mac 上：不写死用户名、主机名和本机路径，个人软件先问过再加。
- 仓库里不能出现密钥、token、邮箱或登录状态。
- 新建的文件要先 `git add`，否则 flake 看不到。
- 改完先运行 `mac check`。通过后请用户自己运行 `mac switch`，它需要管理员密码。
- 从 `apps.nix` 删掉的 App 会在下次 `mac switch` 时被卸载，删之前告诉用户。
- `nvim/` 直接链接到 `~/.config/nvim`，改完重开 neovim 就生效；`nvim/lazy-lock.json` 要一起提交。
- neovim 里不要单独映射 `<C-I>`，在 tmux 里会让 `Tab` 失效。
- 用户在系统设置里手动改的值，会在下次 `mac switch` 时被 `macos.nix` 覆盖；要长期保留就写进来。
- 不要改两个 `stateVersion`。
- Amphetamine 从 App Store 安装，写在 `apps.nix` 末尾的脚本里；没登录 App Store 时会跳过。
