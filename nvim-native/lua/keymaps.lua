-- The keys of AstroNvim. Press <Space> and wait to see them all
local function map(mode, lhs, rhs, desc, opts)
  vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", { desc = desc, silent = true }, opts or {}))
end
local tabs = require "statusline"
local splits = require "smart-splits"
local pick = Snacks.picker
local tree = require "tree"

-- Basics
map("i", "jk", "<Esc>", "Leave insert mode")
map("i", "jj", "<Esc>", "Leave insert mode")
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", "Down", { expr = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", "Up", { expr = true })
map("n", "<Esc>", "<Cmd>nohlsearch<CR><Esc>", "Clear search highlight")
map("n", "<Leader>w", "<Cmd>w<CR>", "Save")
map({ "n", "x" }, "<C-S>", "<Cmd>silent! update! | redraw<CR>", "Save")
map("n", "<Leader>q", "<Cmd>confirm q<CR>", "Quit Window")
map("n", "<Leader>Q", "<Cmd>confirm qall<CR>", "Quit Neovim")
map("n", "<C-Q>", "<Cmd>q!<CR>", "Force quit")
map("n", "<Leader>n", "<Cmd>enew<CR>", "New File")
map("n", "<Leader>R", function() Snacks.rename.rename_file() end, "Rename file")
map("n", "<Leader>h", function() Snacks.dashboard() end, "Home Screen")
map("n", "<Leader>/", "gcc", "Toggle comment", { remap = true })
map("x", "<Leader>/", "gc", "Toggle comment", { remap = true })
map("x", "<Tab>", ">gv", "Indent")
map("x", "<S-Tab>", "<gv", "Unindent")

-- Files (tabs at the top). Do not map <C-I>: terminals may send the same code for it and Tab
map("n", "<Tab>", function() tabs.go(vim.v.count1) end, "Next file")
map("n", "<S-Tab>", function() tabs.go(-vim.v.count1) end, "Previous file")
map("n", "]b", function() tabs.go(vim.v.count1) end, "Next file")
map("n", "[b", function() tabs.go(-vim.v.count1) end, "Previous file")
map("n", "<Leader>c", function() Snacks.bufdelete() end, "Close file")
map("n", "<Leader>C", function() Snacks.bufdelete { force = true } end, "Force close file")
map("n", "<Leader>bc", function() Snacks.bufdelete.other() end, "Close all other files")
map("n", "<Leader>bC", function() Snacks.bufdelete.all() end, "Close all files")
map("n", "<Leader>bb", function() pick.buffers() end, "Pick a file")

-- Windows
map("n", "|", "<Cmd>vsplit<CR>", "Vertical Split")
map("n", "\\", "<Cmd>split<CR>", "Horizontal Split")
for lhs, dir in pairs { h = "left", j = "down", k = "up", l = "right" } do
  map({ "n", "t" }, "<C-" .. lhs .. ">", function() splits["move_cursor_" .. dir]() end, "Go " .. dir)
end
for lhs, dir in pairs { Left = "left", Down = "down", Up = "up", Right = "right" } do
  map("n", "<C-" .. lhs .. ">", function() splits["resize_" .. dir]() end, "Resize " .. dir)
end

-- File tree
map("n", "<Leader>e", tree.toggle, "Toggle Explorer")
map("n", "<Leader>o", tree.focus, "Toggle Explorer Focus")

-- Find
map("n", "<Leader>ff", function() pick.files() end, "Find files")
map("n", "<Leader>fF", function() pick.files { hidden = true, ignored = true } end, "Find all files")
map("n", "<Leader>fw", function() pick.grep() end, "Find words")
map("n", "<Leader>fW", function() pick.grep { hidden = true, ignored = true } end, "Find words in all files")
map({ "n", "x" }, "<Leader>fc", function() pick.grep_word() end, "Find word under cursor")
map("n", "<Leader>fb", function() pick.buffers() end, "Find buffers")
map("n", "<Leader>fo", function() pick.recent() end, "Find old files")
map("n", "<Leader>fO", function() pick.recent { filter = { cwd = true } } end, "Find old files (cwd)")
map("n", "<Leader>fs", function() pick.smart() end, "Find buffers/recent/files")
map("n", "<Leader>fg", function() pick.git_files() end, "Find git files")
map("n", "<Leader>fl", function() pick.lines() end, "Find lines")
map("n", "<Leader>fh", function() pick.help() end, "Find help")
map("n", "<Leader>fk", function() pick.keymaps() end, "Find keymaps")
map("n", "<Leader>fC", function() pick.commands() end, "Find commands")
map("n", "<Leader>fm", function() pick.man() end, "Find man")
map("n", "<Leader>fn", function() pick.notifications() end, "Find notifications")
map("n", "<Leader>fp", function() pick.projects { dev = { "~/repos" } } end, "Find projects")
map("n", "<Leader>fr", function() pick.registers() end, "Find registers")
map("n", "<Leader>ft", function() pick.colorschemes() end, "Find themes")
map("n", "<Leader>fu", function() pick.undo() end, "Find undo history")
map("n", "<Leader>f'", function() pick.marks() end, "Find marks")
map("n", "<Leader>fa", function() pick.files { cwd = vim.fn.stdpath "config" } end, "Find config files")
map("n", "<Leader>f<CR>", function() pick.resume() end, "Resume previous search")

-- Git
local git = require "gitsigns"
map("n", "<Leader>gg", function() Snacks.lazygit() end, "Lazygit")
map("n", "<Leader>gb", function() pick.git_branches() end, "Git branches")
map("n", "<Leader>gc", function() pick.git_log() end, "Git commits (repository)")
map("n", "<Leader>gC", function() pick.git_log_file() end, "Git commits (current file)")
map("n", "<Leader>gt", function() pick.git_status() end, "Git status")
map("n", "<Leader>gT", function() pick.git_stash() end, "Git stash")
map({ "n", "x" }, "<Leader>go", function() Snacks.gitbrowse() end, "Git browse (open)")
map("n", "<Leader>gl", function() git.blame_line() end, "View Git blame")
map("n", "<Leader>gL", function() git.blame_line { full = true } end, "View full Git blame")
map("n", "<Leader>gp", function() git.preview_hunk_inline() end, "Preview Git hunk")
map("n", "<Leader>gd", function() git.diffthis() end, "View Git diff")
map("n", "<Leader>gs", function() git.stage_hunk() end, "Stage/Unstage Git hunk")
map("x", "<Leader>gs", function() git.stage_hunk { vim.fn.line ".", vim.fn.line "v" } end, "Stage Git hunk")
map("n", "<Leader>gS", function() git.stage_buffer() end, "Stage Git buffer")
map("n", "<Leader>gr", function() git.reset_hunk() end, "Reset Git hunk")
map("x", "<Leader>gr", function() git.reset_hunk { vim.fn.line ".", vim.fn.line "v" } end, "Reset Git hunk")
map("n", "<Leader>gR", function() git.reset_buffer() end, "Reset Git buffer")
map("n", "]g", function() git.nav_hunk "next" end, "Next Git hunk")
map("n", "[g", function() git.nav_hunk "prev" end, "Previous Git hunk")

-- Code. K, gra, grn, grr and gO are built in
map("n", "gd", function() pick.lsp_definitions() end, "Go to definition")
map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
map("n", "gI", function() pick.lsp_implementations() end, "Go to implementation")
map("n", "gy", function() pick.lsp_type_definitions() end, "Go to type")
map("n", "gK", vim.lsp.buf.signature_help, "Signature help") -- in insert mode: Ctrl-S
map("n", "gl", vim.diagnostic.open_float, "Show the problem on this line")
map("n", "<Leader>ld", vim.diagnostic.open_float, "Show the problem on this line")
map("n", "<Leader>lD", function() pick.diagnostics() end, "Search diagnostics")
map({ "n", "x" }, "<Leader>la", vim.lsp.buf.code_action, "Code action")
map({ "n", "x" }, "<Leader>lf", function() vim.lsp.buf.format() end, "Format")
map("n", "<Leader>lh", vim.lsp.buf.signature_help, "Signature help")
map("n", "<Leader>li", "<Cmd>checkhealth vim.lsp<CR>", "LSP information")
map("n", "<Leader>lr", vim.lsp.buf.rename, "Rename symbol")
map("n", "<Leader>lR", function() pick.lsp_references() end, "Search references")
map("n", "<Leader>ls", function() pick.lsp_symbols() end, "Search symbols")
map("n", "<Leader>lS", function() pick.lsp_symbols { layout = { preset = "right" }, focus = "list", auto_close = false } end, "Symbols outline")
map("n", "<Leader>lG", function() pick.lsp_workspace_symbols() end, "Search workspace symbols")
local severity = vim.diagnostic.severity
for key, level in pairs { e = severity.ERROR, w = severity.WARN } do
  map("n", "]" .. key, function() vim.diagnostic.jump { count = 1, severity = level } end, "Next " .. severity[level]:lower())
  map("n", "[" .. key, function() vim.diagnostic.jump { count = -1, severity = level } end, "Previous " .. severity[level]:lower())
end
map("n", "]r", function() Snacks.words.jump(vim.v.count1) end, "Next reference")
map("n", "[r", function() Snacks.words.jump(-vim.v.count1) end, "Previous reference")

-- Completion menu: Tab and Shift-Tab choose, Enter accepts, Ctrl-Space opens it
local pum = function() return vim.fn.pumvisible() == 1 end
map({ "i", "s" }, "<Tab>", function()
  if pum() then return "<C-N>" end
  if vim.snippet.active { direction = 1 } then return "<Cmd>lua vim.snippet.jump(1)<CR>" end
  return "<Tab>"
end, "Next choice", { expr = true })
map({ "i", "s" }, "<S-Tab>", function()
  if pum() then return "<C-P>" end
  if vim.snippet.active { direction = -1 } then return "<Cmd>lua vim.snippet.jump(-1)<CR>" end
  return "<S-Tab>"
end, "Previous choice", { expr = true })
map("i", "<CR>", function()
  if pum() and vim.fn.complete_info({ "selected" }).selected ~= -1 then return vim.keycode "<C-Y>" end
  return (pum() and vim.keycode "<C-E>" or "") .. require("nvim-autopairs").autopairs_cr()
end, "Accept", { expr = true, replace_keycodes = false })
map("i", "<C-Space>", function() vim.lsp.completion.get() end, "Open completion")

-- Terminal
map({ "n", "t" }, "<F7>", function() Snacks.terminal.toggle() end, "Toggle terminal")
map({ "n", "t" }, "<C-'>", function() Snacks.terminal.toggle() end, "Toggle terminal")
map("n", "<Leader>tf", function() Snacks.terminal.toggle(nil, { win = { position = "float" } }) end, "Floating terminal")
map("n", "<Leader>th", function() Snacks.terminal.toggle(nil, { win = { position = "bottom", height = 12 } }) end, "Terminal below")
map("n", "<Leader>tv", function() Snacks.terminal.toggle(nil, { win = { position = "right", width = 80 } }) end, "Terminal on the right")
map("n", "<Leader>tl", function() Snacks.lazygit() end, "Lazygit")

-- Packages, sessions, lists
map("n", "<Leader>pu", function() vim.pack.update() end, "Update plugins (:w accepts, :q cancels)")
map("n", "<Leader>ps", function() vim.pack.update(nil, { offline = true }) end, "Plugins Status")
map("n", "<Leader>Sl", "<Cmd>LastSession<CR>", "Load last session")
map("n", "<Leader>xq", "<Cmd>copen<CR>", "Quickfix List")
map("n", "<Leader>xl", "<Cmd>lopen<CR>", "Location List")

-- Toggles
local toggle = Snacks.toggle
toggle.option("wrap", { name = "wrap" }):map "<Leader>uw"
toggle.option("spell", { name = "spellcheck" }):map "<Leader>us"
toggle({ name = "Markdown formatting", get = function() return require("render-markdown").get() end, set = function(on) require("render-markdown").set(on) end }):map "<Leader>um"
toggle.option("relativenumber", { name = "relative numbers" }):map "<Leader>un"
toggle.option("background", { off = "light", on = "dark", name = "dark background" }):map "<Leader>ub"
toggle.diagnostics():map "<Leader>ud"
toggle.inlay_hints():map "<Leader>uh"
toggle.treesitter():map "<Leader>uy"
toggle.indent():map "<Leader>u|"
toggle.zen():map "<Leader>uZ"
toggle({ name = "completion", get = function() return vim.g.autocomplete end, set = function(on) vim.g.autocomplete = on end }):map "<Leader>uc"
toggle({ name = "format on save", get = function() return vim.g.autoformat end, set = function(on) vim.g.autoformat = on end }):map "<Leader>uf"
map("n", "<Leader>uD", function() Snacks.notifier.hide() end, "Dismiss notifications")
