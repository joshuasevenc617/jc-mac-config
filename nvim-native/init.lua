-- Neovim on its built-in features, with the look and keys of AstroNvim
vim.loader.enable()
vim.g.mapleader = " "
vim.g.maplocalleader = ","

require "options"
require "plugins"
require "statusline"
require "lsp"
require "keymaps"
