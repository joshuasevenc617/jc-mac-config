-- Status line at the bottom and file tabs at the top
local M = {}
local api = vim.api

local modes = {
  n = { "NORMAL", "purple" },
  i = { "INSERT", "green" },
  v = { "VISUAL", "yellow" },
  V = { "V-LINE", "yellow" },
  ["\22"] = { "V-BLOCK", "yellow" },
  s = { "SELECT", "yellow" },
  S = { "S-LINE", "yellow" },
  R = { "REPLACE", "red" },
  c = { "COMMAND", "orange" },
  t = { "TERMINAL", "cyan" },
}

local function set_colours()
  local ok, dracula = pcall(require, "dracula")
  local c = ok and dracula.colors() or {}
  local bar, dark = c.menu or "#21222C", c.bg or "#282A36"
  local function hl(name, val) api.nvim_set_hl(0, name, val) end
  hl("StatusLine", { fg = c.fg, bg = bar })
  hl("StDim", { fg = c.comment, bg = bar })
  for _, name in ipairs { "purple", "green", "yellow", "red", "orange", "cyan" } do
    hl("StMode_" .. name, { fg = dark, bg = c[name], bold = true })
    hl("StEdge_" .. name, { fg = c[name], bg = bar })
    hl("St_" .. name, { fg = c[name], bg = bar })
  end
  hl("TabLineFill", { bg = bar })
  hl("TabLine", { fg = c.comment, bg = bar })
  hl("TabLineSel", { fg = c.fg, bg = dark, bold = true })
  hl("TabMark", { fg = c.purple, bg = dark })
  hl("TabEdit", { fg = c.green, bg = bar })
  hl("TabEditSel", { fg = c.green, bg = dark })
end
set_colours()

local function esc(s) return (s:gsub("%%", "%%%%")) end

local function count(icon, n, hl) return (n or 0) > 0 and ("%%#St_%s#%s%d "):format(hl, icon, n) or "" end

function M.statusline()
  local buf = api.nvim_get_current_buf()
  local mode = modes[api.nvim_get_mode().mode:sub(1, 1)] or modes.n
  local out = { ("%%#StMode_%s# %s %%#StEdge_%s#\u{e0b0} "):format(mode[2], mode[1], mode[2]) }

  local git = vim.b[buf].gitsigns_status_dict
  if git then
    if git.head and git.head ~= "" then out[#out + 1] = "%#St_purple#\u{e725} " .. esc(git.head) .. "  " end
    out[#out + 1] = count("\u{f457} ", git.added, "green")
    out[#out + 1] = count("\u{f459} ", git.changed, "orange")
    out[#out + 1] = count("\u{f458} ", git.removed, "red")
  end

  local d = vim.diagnostic.count(buf)
  out[#out + 1] = count("\u{f057} ", d[1], "red")
  out[#out + 1] = count("\u{f071} ", d[2], "yellow")
  out[#out + 1] = count("\u{f05a} ", d[3], "cyan")
  out[#out + 1] = count("\u{f0335} ", d[4], "green")

  out[#out + 1] = "%#StatusLine#%="
  local rec = vim.fn.reg_recording()
  if rec ~= "" then out[#out + 1] = "%#St_red#recording @" .. rec .. "  " end

  local names = vim.tbl_map(function(client) return client.name end, vim.lsp.get_clients { bufnr = buf })
  if #names > 0 then out[#out + 1] = "%#St_cyan#\u{f085} " .. esc(table.concat(names, ", ")) .. "  " end
  local ft = vim.bo[buf].filetype
  if ft ~= "" and vim.bo[buf].buftype == "" then
    out[#out + 1] = "%#StatusLine#" .. MiniIcons.get("filetype", ft) .. " " .. ft .. "  "
  end
  out[#out + 1] = ("%%#StDim#%%l:%%c  %%P %%#StEdge_%s#\u{e0b2}%%#StMode_%s# \u{f017} %s "):format(mode[2], mode[2], os.date "%H:%M")
  return table.concat(out)
end

-- Files shown as tabs, in the order they were opened
function M.buffers()
  return vim.tbl_filter(function(b) return vim.bo[b].buflisted end, api.nvim_list_bufs())
end

function M.click(buf, _, button)
  if button == "m" then
    Snacks.bufdelete(buf)
  else
    vim.cmd.buffer(buf)
  end
end

function M.tabline()
  local bufs, current = M.buffers(), api.nvim_get_current_buf()
  local tails = {}
  for _, b in ipairs(bufs) do
    local tail = vim.fs.basename(api.nvim_buf_get_name(b))
    tails[tail] = (tails[tail] or 0) + 1
  end

  local cells, widths, at = {}, {}, 1
  for i, b in ipairs(bufs) do
    local path = api.nvim_buf_get_name(b)
    local name = vim.fs.basename(path)
    if name == "" then
      name = "Untitled"
    elseif tails[name] > 1 then
      name = vim.fs.basename(vim.fs.dirname(path)) .. "/" .. name -- same name twice: add the folder
    end
    local sel = b == current
    if sel then at = i end
    local base, icon = sel and "%#TabLineSel#" or "%#TabLine#", MiniIcons.get("file", path)
    local dot = vim.bo[b].modified and (sel and "%#TabEditSel#" or "%#TabEdit#") .. "\u{f111} " or "  "
    cells[i] = ("%%%d@v:lua.require'statusline'.click@%s%s %s %s %s%%X"):format(
      b, sel and "%#TabMark#▎" or "%#TabLine# ", base .. icon, base .. esc(name), "", dot)
    widths[i] = vim.fn.strdisplaywidth(name) + 7
  end

  -- Leave the space above the file tree empty
  local left = 0
  local corner = vim.fn.win_getid(1)
  if vim.bo[api.nvim_win_get_buf(corner)].filetype:find "^snacks_" then left = api.nvim_win_get_width(corner) + 1 end
  local room = vim.o.columns - left - 4

  -- With too many files to fit, keep the current one in view
  local first, last, used = at, math.min(at, #cells), widths[at] or 0 -- no files on the start screen
  while true do
    local grew = false
    if last < #cells and used + widths[last + 1] < room then
      last, used, grew = last + 1, used + widths[last + 1], true
    end
    if first > 1 and used + widths[first - 1] < room then
      first, used, grew = first - 1, used + widths[first - 1], true
    end
    if not grew then break end
  end
  local tabs = vim.fn.tabpagenr "$" > 1 and ("%%=%%#TabLine# %d/%d "):format(vim.fn.tabpagenr(), vim.fn.tabpagenr "$") or ""
  return "%#TabLineFill#" .. (" "):rep(left) .. (first > 1 and "%#TabLine#‹ " or "") .. table.concat(cells, "", first, last) .. (last < #cells and "%#TabLine# ›" or "") .. "%#TabLineFill#" .. tabs
end

-- Go to the next or previous file tab
function M.go(step)
  local bufs = M.buffers()
  local at = vim.fn.index(bufs, api.nvim_get_current_buf())
  if #bufs > 0 and vim.bo.buftype == "" then vim.cmd.buffer(bufs[(at + step) % #bufs + 1]) end
end

vim.o.statusline = "%!v:lua.require'statusline'.statusline()"
vim.o.tabline = "%!v:lua.require'statusline'.tabline()"

local group = api.nvim_create_augroup("statusline", {})
api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_colours })
api.nvim_create_autocmd({ "DiagnosticChanged", "LspAttach", "LspDetach", "RecordingEnter" }, {
  group = group,
  callback = vim.schedule_wrap(function() vim.cmd.redrawstatus() end),
})
api.nvim_create_autocmd("User", { group = group, pattern = "GitSignsUpdate", callback = vim.schedule_wrap(function() vim.cmd.redrawstatus() end) })

return M
