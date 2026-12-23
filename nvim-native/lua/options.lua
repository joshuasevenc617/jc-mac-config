local opt = vim.opt

vim.g.markdown_recommended_style = 0
vim.g.loaded_netrwPlugin = 1 -- snacks opens folders instead

opt.breakindent = true
opt.clipboard = "unnamedplus" -- share the system clipboard
opt.cmdheight = 0 -- hide the command line until needed
opt.confirm = true -- ask about unsaved changes instead of failing
opt.cursorline = true
opt.expandtab = true
opt.fillchars = { eob = " ", foldopen = "\u{f078}", foldclose = "\u{f054}", foldsep = " ", foldinner = " " }
opt.foldlevelstart = 99 -- start with everything unfolded
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldtext = ""
opt.ignorecase = true
opt.smartcase = true
opt.laststatus = 3 -- one status line for all windows
opt.linebreak = true -- wrap between words
opt.number = true
opt.relativenumber = true
opt.scrolloff = 4
opt.shiftround = true
opt.shiftwidth = 0 -- follow tabstop
opt.shortmess:append "sIcC"
opt.showmode = false
opt.showtabline = 2
opt.signcolumn = "yes"
opt.splitbelow = true
opt.splitright = true
opt.tabstop = 2
opt.timeoutlen = 500
opt.title = true
opt.undofile = true
opt.updatetime = 300
opt.virtualedit = "block"
opt.winborder = "rounded"
opt.wrap = true
opt.writebackup = false

-- Completion as you type: words from open files, or the language server where there is one (lsp.lua)
vim.g.autocomplete = true
opt.complete = { ".", "w", "b" }
opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }
opt.pumheight = 10
opt.pumborder = "rounded"

vim.diagnostic.config {
  severity_sort = true,
  virtual_text = true,
  jump = { on_jump = function(_, bufnr) vim.diagnostic.open_float { bufnr = bufnr, scope = "cursor", focus = false } end },
  signs = { text = { "\u{f057}", "\u{f071}", "\u{f05a}", "\u{f0335}" } },
}

local group = vim.api.nvim_create_augroup("options", {})
local function on(event, opts)
  opts.group = group
  vim.api.nvim_create_autocmd(event, opts)
end

on("TextYankPost", { callback = function() vim.hl.on_yank() end })

-- No completion menu in search boxes and other prompts
on("InsertEnter", { callback = function(ev) vim.bo[ev.buf].autocomplete = vim.g.autocomplete and vim.bo[ev.buf].buftype == "" end })

-- Syntax colours; the parsers come from Nix (home.nix)
on("FileType", {
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
  end,
})

-- Reopen files at the last position
on("BufReadPost", {
  callback = function(ev)
    local line = vim.api.nvim_buf_get_mark(ev.buf, '"')[1]
    if line > 1 and line <= vim.api.nvim_buf_line_count(ev.buf) and vim.bo[ev.buf].filetype ~= "gitcommit" then
      vim.cmd 'normal! g`"'
    end
  end,
})

-- Close helper windows with q
on("FileType", {
  pattern = { "help", "qf", "checkhealth", "man" },
  callback = function(ev) vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = ev.buf, desc = "Close window" }) end,
})

-- Remember the last session, for <Leader>Sl
opt.sessionoptions = { "buffers", "curdir", "folds", "tabpages", "winsize" }
local session = vim.fn.stdpath "state" .. "/last-session.vim"
on("VimLeavePre", {
  callback = function()
    local files = vim.tbl_filter(
      function(b) return vim.bo[b].buflisted and vim.bo[b].buftype == "" and vim.api.nvim_buf_get_name(b) ~= "" end,
      vim.api.nvim_list_bufs()
    )
    if #files > 0 then vim.cmd("mksession! " .. vim.fn.fnameescape(session)) end
  end,
})
vim.api.nvim_create_user_command("LastSession", function()
  if vim.uv.fs_stat(session) then vim.cmd("source " .. vim.fn.fnameescape(session)) end
end, { desc = "Load last session" })
