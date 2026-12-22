-- Personal settings on top of the official AstroNvim template.
---@type LazySpec
return {
  { "Mofiqul/dracula.nvim", lazy = true },
  { "AstroNvim/astroui", opts = { colorscheme = "dracula" } },
  {
    "AstroNvim/astrocore",
    opts = {
      options = { opt = { wrap = true } },
      mappings = {
        n = {
          ["<Tab>"] = { function() require("astrocore.buffer").nav(vim.v.count1) end, desc = "Next buffer" },
          ["<S-Tab>"] = { function() require("astrocore.buffer").nav(-vim.v.count1) end, desc = "Previous buffer" },
        },
      },
    },
  },
  -- No automatic signature popup. On demand: Ctrl-S (insert), gK or <Leader>lh (normal).
  { "AstroNvim/astrolsp", opts = { features = { signature_help = false } } },
  { "saghen/blink.cmp", opts = { signature = { enabled = false } } },
  -- Ctrl-hjkl crosses from Neovim windows into tmux panes; the tmux half is in tmux.nix.
  {
    "smart-splits-nvim/smart-splits.nvim",
    lazy = false, -- tmux must know the pane is Neovim as soon as it starts
    dependencies = { { "smart-splits-nvim/backend-tmux", main = "smart-splits-backend-tmux" } },
    opts = { mux = { backend = "smart-splits-backend-tmux" } },
  },
  -- jk leaves insert mode through better-escape.nvim, which AstroNvim ships with.
}
