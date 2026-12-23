-- Plugins, installed by Neovim itself. Versions are pinned in nvim-pack-lock.json
local function gh(repo) return "https://github.com/" .. repo end

vim.pack.add({
  gh "Mofiqul/dracula.nvim",
  gh "nvim-mini/mini.icons",
  gh "folke/snacks.nvim", -- file tree, search, start screen, terminal, notifications
  gh "folke/which-key.nvim", -- shows the keys after <Space>
  gh "lewis6991/gitsigns.nvim",
  gh "windwp/nvim-autopairs",
  gh "NMAC427/guess-indent.nvim", -- follow the indentation already in the file
  gh "neovim/nvim-lspconfig", -- only settings for the built-in LSP client
  gh "smart-splits-nvim/smart-splits.nvim", -- Ctrl-hjkl across Neovim and tmux
  gh "smart-splits-nvim/backend-tmux",
}, { confirm = false })

require("dracula").setup {}
vim.cmd.colorscheme "dracula"

require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

local function key(icon, k, desc, action) return { icon = icon, key = k, desc = desc, action = action } end
require("snacks").setup {
  bigfile = {},
  dashboard = {
    preset = {
      header = table.concat({
        "███    ██ ██    ██ ██ ███    ███",
        "████   ██ ██    ██ ██ ████  ████",
        "██ ██  ██ ██    ██ ██ ██ ████ ██",
        "██  ██ ██  ██  ██  ██ ██  ██  ██",
        "██   ████   ████   ██ ██      ██",
      }, "\n"),
      keys = {
        key("\u{f15b}", "n", "New File", "<Leader>n"),
        key("\u{f002}", "f", "Find File", "<Leader>ff"),
        key("\u{f0219}", "o", "Recents", "<Leader>fo"),
        key("\u{f022d}", "w", "Find Word", "<Leader>fw"),
        key("\u{f01e}", "s", "Last Session", "<Leader>Sl"),
      },
    },
    sections = { { section = "header", padding = 2 }, { section = "keys", gap = 1 } },
  },
  explorer = {},
  image = { enabled = false },
  indent = { animate = { enabled = false } },
  input = {},
  notifier = {},
  picker = {
    ui_select = true,
    sources = {
      explorer = { layout = { layout = { width = 30 }, hidden = { "input" }, auto_hide = { "input" } } }, -- press / to search
    },
  },
  terminal = { win = { wo = { winbar = "" } } },
  words = {},
}

local icons = {
  { "<Leader>b", group = "Buffers", icon = "\u{f04e9}" },
  { "<Leader>f", group = "Find", icon = "\u{f002}" },
  { "<Leader>g", group = "Git", icon = "\u{f02a2}" },
  { "<Leader>l", group = "Language Tools", icon = "\u{f085}" },
  { "<Leader>p", group = "Packages", icon = "\u{f03d6}" },
  { "<Leader>S", group = "Session", icon = "\u{f10ac}" },
  { "<Leader>t", group = "Terminal", icon = "\u{f489}" },
  { "<Leader>u", group = "UI/UX", icon = "\u{f2d0}" },
  { "<Leader>x", group = "Quickfix/Lists", icon = "\u{f03a}" },
}
require("which-key").setup { icons = { mappings = false }, spec = icons }

require("gitsigns").setup {
  signs = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "▎" },
    topdelete = { text = "▎" },
    changedelete = { text = "▎" },
  },
}
require("nvim-autopairs").setup { map_cr = false } -- Enter is set in keymaps.lua
require("guess-indent").setup {}
require("smart-splits").setup { mux = { backend = "smart-splits-backend-tmux" } }
