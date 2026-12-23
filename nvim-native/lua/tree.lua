-- File tree with the settings of AstroNvim. Press ? in the tree to see its keys
local M = {}
local loaded = false

local function open_with_system(state) vim.ui.open(state.tree:get_node():get_id()) end

local function parent_or_close(state)
  local node = state.tree:get_node()
  if node:has_children() and node:is_expanded() then
    state.commands.toggle_node(state)
  else
    require("neo-tree.ui.renderer").focus_node(state, node:get_parent_id())
  end
end

local function child_or_open(state)
  local node = state.tree:get_node()
  if not node:has_children() then
    state.commands[node.type == "directory" and "toggle_node" or "open"](state)
  elseif not node:is_expanded() then
    state.commands.toggle_node(state)
  else
    require("neo-tree.ui.renderer").focus_node(state, node:get_child_ids()[1])
  end
end

local function copy_name(state)
  local path = state.tree:get_node():get_id()
  local choices = { vim.fs.basename(path), vim.fn.fnamemodify(path, ":."), path }
  vim.ui.select(choices, { prompt = "Copy to clipboard" }, function(choice)
    if choice then vim.fn.setreg("+", choice) end
  end)
end

-- Loaded the first time it is needed, which keeps the start fast
function M.load()
  if loaded then return end
  loaded = true
  for _, name in ipairs { "plenary.nvim", "nui.nvim", "neo-tree.nvim" } do
    vim.cmd.packadd(name)
  end
  -- Tell the language server about new names, so that imports follow
  local function renamed(args) Snacks.rename.on_rename_file(args.source, args.destination) end
  local tabs = {
    { source = "filesystem", display_name = "\u{e5ff} File" },
    { source = "buffers", display_name = "\u{f0219} Bufs" },
    { source = "git_status", display_name = "\u{f02a2} Git" },
  }
  require("neo-tree").setup {
    close_if_last_window = true,
    popup_border_style = "",
    sources = { "filesystem", "buffers", "git_status" },
    source_selector = { winbar = true, content_layout = "center", sources = tabs },
    default_component_configs = {
      indent = { padding = 0, expander_collapsed = "\u{f460}", expander_expanded = "\u{f47c}" },
      icon = { folder_closed = "\u{e5ff}", folder_open = "\u{e5fe}", folder_empty = "\u{f414}", folder_empty_open = "\u{f414}" },
      modified = { symbol = "\u{f444}" },
      -- Extra columns when the tree is this wide (Ctrl-Right)
      last_modified = { required_width = 50 },
      file_size = { required_width = 64 },
      git_status = {
        symbols = {
          added = "\u{f0fe}",
          deleted = "\u{f146}",
          modified = "\u{f14b}",
          renamed = "➜",
          untracked = "★",
          ignored = "◌",
          unstaged = "✗",
          staged = "✓",
          conflict = "\u{e727}",
        },
      },
    },
    window = {
      width = 30,
      mappings = {
        ["<space>"] = false, -- keep the <Space> menu
        ["<tab>"] = false,
        ["[b"] = "prev_source",
        ["]b"] = "next_source",
        O = open_with_system,
        Y = copy_name,
        h = parent_or_close,
        l = child_or_open,
      },
      fuzzy_finder_mappings = { ["<C-J>"] = "move_cursor_down", ["<C-K>"] = "move_cursor_up" },
    },
    filesystem = {
      follow_current_file = { enabled = true },
      hijack_netrw_behavior = "open_current",
      use_libuv_file_watcher = true,
    },
    event_handlers = {
      { event = "file_renamed", handler = renamed },
      { event = "file_moved", handler = renamed },
      { event = "neo_tree_buffer_enter", handler = function() vim.opt_local.signcolumn = "auto" end },
    },
  }
end

function M.toggle()
  M.load()
  vim.cmd "Neotree toggle"
end

function M.focus()
  if vim.bo.filetype == "neo-tree" then
    vim.cmd.wincmd "p"
  else
    M.load()
    vim.cmd "Neotree focus"
  end
end

-- Opening a folder shows it in the tree
local group = vim.api.nvim_create_augroup("tree", {})
vim.api.nvim_create_autocmd("BufEnter", {
  group = group,
  callback = function(ev)
    if loaded then return true end
    if vim.fn.isdirectory(vim.api.nvim_buf_get_name(ev.buf)) == 1 then
      M.load()
      require("neo-tree.setup.netrw").hijack()
      return true
    end
  end,
})
-- Show the new Git state after lazygit
vim.api.nvim_create_autocmd("TermClose", {
  group = group,
  callback = function()
    if loaded then require("neo-tree.events").fire_event "git_event" end
  end,
})

return M
