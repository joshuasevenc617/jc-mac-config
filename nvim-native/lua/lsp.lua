-- Language servers. The programs come from Nix (home.nix); clangd comes with Apple's command line tools
local servers = {
  basedpyright = "basedpyright-langserver", -- Python
  ruff = "ruff", -- Python formatting and lint
  vtsls = "vtsls", -- TypeScript and JavaScript
  html = "vscode-html-language-server",
  cssls = "vscode-css-language-server",
  jsonls = "vscode-json-language-server",
  clangd = "clangd", -- C and C++
  rust_analyzer = "rust-analyzer", -- starts working once Rust is installed
  lua_ls = "lua-language-server",
  nil_ls = "nil", -- Nix
}

vim.lsp.config("basedpyright", { settings = { basedpyright = { analysis = { typeCheckingMode = "standard" } } } })
vim.lsp.config("nil_ls", { settings = { ["nil"] = { formatting = { command = { "nixfmt" } } } } })
-- Knows the Neovim API, for editing this config
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
      format = { enable = false }, -- keeps the layout of files that have no formatter settings
    },
  },
})

for name, program in pairs(servers) do
  if vim.fn.executable(program) == 1 then vim.lsp.enable(name) end
end

-- Completion order: names that start with what was typed come first, then the order the server suggests
local function rank(item)
  local typed = vim.api.nvim_get_current_line():sub(1, vim.api.nvim_win_get_cursor(0)[2]):match "[%w_]*$"
  local name = item.filterText or item.label
  local place = vim.startswith(name, typed) and 1 or vim.startswith(name:lower(), typed:lower()) and 2 or 3
  return { _order = place .. (item.sortText or item.label) }
end

local function by_rank(a, b) return (a._order or "4") < (b._order or "4") end

vim.g.autoformat = true
local group = vim.api.nvim_create_augroup("lsp", {})

vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    if client.name == "ruff" then client.server_capabilities.hoverProvider = false end -- basedpyright shows better help
    if client:supports_method "textDocument/completion" then
      vim.lsp.completion.enable(true, client.id, ev.buf, { convert = rank, cmp = by_rank })
      vim.bo[ev.buf].complete = "o"
    end
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  callback = function(ev)
    local on = vim.b[ev.buf].autoformat
    if on == nil then on = vim.g.autoformat end
    if on and #vim.lsp.get_clients { bufnr = ev.buf, method = "textDocument/formatting" } > 0 then
      vim.lsp.buf.format { bufnr = ev.buf, timeout_ms = 1000 }
    end
  end,
})
