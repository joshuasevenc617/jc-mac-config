-- Plugins, installed by Neovim itself. Versions are pinned in nvim-pack-lock.json
local function gh(repo) return "https://github.com/" .. repo end

vim.pack.add({
  gh "Mofiqul/dracula.nvim",
  gh "nvim-mini/mini.icons",
  gh "folke/snacks.nvim", -- search, start screen, terminal, notifications
  gh "folke/which-key.nvim", -- shows the keys after <Space>
  gh "lewis6991/gitsigns.nvim",
  gh "windwp/nvim-autopairs",
  gh "NMAC427/guess-indent.nvim", -- follow the indentation already in the file
  gh "neovim/nvim-lspconfig", -- only settings for the built-in LSP client
  gh "smart-splits-nvim/smart-splits.nvim", -- Ctrl-hjkl across Neovim and tmux
  gh "smart-splits-nvim/backend-tmux",
  gh "MeanderingProgrammer/render-markdown.nvim", -- formatted Markdown right in the file
}, { confirm = false })

-- The file tree, installed here and loaded in tree.lua
vim.pack.add({
  { src = gh "nvim-neo-tree/neo-tree.nvim", version = "v3.x" },
  gh "nvim-lua/plenary.nvim",
  gh "MunifTanjim/nui.nvim",
}, { confirm = false, load = function() end })

-- Italics as in the Dracula specification and its official VS Code theme
require("dracula").setup {
  italic_comment = true,
  overrides = function(colors)
    local self = { fg = colors.purple, italic = true }
    local parameter = { fg = colors.orange, italic = true }
    return {
      ["@variable.builtin"] = self, -- self, this, super
      ["@lsp.type.selfParameter"] = self,
      ["@lsp.type.clsParameter"] = self,
      ["@variable.parameter"] = parameter,
      ["@lsp.type.parameter"] = parameter,
      ["@lsp.type.typeParameter"] = parameter,
      ["@tag.attribute"] = { fg = colors.green, italic = true },
    }
  end,
}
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
  image = { enabled = false },
  indent = { animate = { enabled = false } },
  input = {},
  notifier = {},
  picker = {
    ui_select = true,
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

-- Markdown: the line with the cursor shows the plain text
local headings = {
  { "#bd93f9", "#3e3a53" },
  { "#ff79c6", "#48364c" },
  { "#8be9fd", "#374754" },
  { "#50fa7b", "#2e4940" },
  { "#ffb86c", "#483f3e" },
  { "#f1fa8c", "#464943" },
}
for level, colour in ipairs(headings) do
  vim.api.nvim_set_hl(0, "RenderMarkdownH" .. level, { fg = colour[1], bold = true })
  vim.api.nvim_set_hl(0, "RenderMarkdownH" .. level .. "Bg", { fg = colour[1], bg = colour[2], bold = true })
end
-- The sign column is for Git and problems
require("render-markdown").setup { heading = { sign = false }, code = { sign = false } }
