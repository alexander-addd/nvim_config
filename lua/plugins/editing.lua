-- ============================================================================
--  Editing — surround, pairs, formatter
-- ============================================================================

-- ─── mini.surround  (with the classic vim-surround keys) ───────────────────
require('mini.surround').setup({
  mappings = {
    add            = 'ys',
    delete         = 'ds',
    replace        = 'cs',
    find           = '',
    find_left      = '',
    highlight      = '',
    update_n_lines = '',
  },
  search_method = 'cover_or_next',
})

-- ─── mini.pairs  (auto-close brackets / quotes) ────────────────────────────
require('mini.pairs').setup({})

-- ─── conform.nvim  (formatter — Prettier, stylua, goimports, LSP fallback) ─
require('conform').setup({
  formatters_by_ft = {
    javascript      = { 'prettier' },
    javascriptreact = { 'prettier' },
    typescript      = { 'prettier' },
    typescriptreact = { 'prettier' },
    html            = { 'prettier' },
    css             = { 'prettier' },
    json            = { 'prettier' },
    jsonc           = { 'prettier' },
    yaml            = { 'prettier' },
    markdown        = { 'prettier' },
    lua             = { 'stylua' },
    go              = { 'goimports', 'gofmt' },
    -- C has no formatter here, so clangd formats it
  },
  -- Without a stylua.toml in the project, lua-language-server formats Lua: it
  -- keeps the columns aligned. Its rules for this config are in .editorconfig.
  formatters       = { stylua = { require_cwd = true } },
  notify_on_error  = false,
  format_on_save   = nil,    -- handled by the autocmd in lua/autocmds.lua
})

-- TODO / FIXME / HACK … are highlighted by the `comment` treesitter parser.
-- <leader>xj lists diagnostics in the native quickfix window.
