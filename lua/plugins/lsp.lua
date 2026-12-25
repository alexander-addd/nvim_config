-- ============================================================================
--  LSP — native vim.lsp.config / vim.lsp.enable; Mason installs the binaries,
--  nvim-lspconfig supplies the per-server defaults (cmd, filetypes, root).
-- ============================================================================

require('mason').setup({})

-- ─── LSP servers ────────────────────────────────────────────────────────────
-- To add one: server name (:h lspconfig-all) = Mason package (:Mason), or false
-- when the binary comes from elsewhere. Then :restart.
local servers = {
  tsc      = 'tsc',                            -- TypeScript 7 (native); prefers the project's own when it is 7+
  eslint   = 'eslint-lsp',
  gopls    = 'gopls',
  clangd   = 'clangd',
  rust_analyzer = 'rust-analyzer',
  roslyn_ls     = 'roslyn-language-server',    -- C#; needs the .NET SDK
  lua_ls   = 'lua-language-server',
  jsonls   = 'json-lsp',
  yamlls   = 'yaml-language-server',
  html     = 'html-lsp',
  cssls    = 'css-lsp',
  bashls   = 'bash-language-server',
  marksman = 'marksman',
}

-- ─── Mason: the servers above plus formatters and tools ─────────────────────
local mason_packages = {
  'tree-sitter-cli',                           -- nvim-treesitter compiles parsers with it
  'prettier', 'stylua', 'goimports',
}
for _, package in pairs(servers) do
  if package then table.insert(mason_packages, package) end
end

vim.defer_fn(function()
  local ok, registry = pcall(require, 'mason-registry')
  if not ok then return end
  registry.refresh(function()
    for _, name in ipairs(mason_packages) do
      if registry.has_package(name) then
        local pkg = registry.get_package(name)
        if not pkg:is_installed() and not pkg:is_installing() then pkg:install() end
      end
    end
  end)
end, 2000)

-- ─── Per-server tweaks ──────────────────────────────────────────────────────
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime     = { version = 'LuaJIT' },
      workspace   = { checkThirdParty = false, library = vim.api.nvim_get_runtime_file('', true) },
      diagnostics = { globals = { 'vim', 'MiniIcons' } },
      telemetry   = { enable = false },
      -- hint disabled — inlay hints are turned off in LspAttach below
    },
  },
})

vim.lsp.config('tsc', {
  settings = { ['js/ts'] = { preferences = { importModuleSpecifier = 'relative' } } },
})

vim.lsp.config('gopls', {
  settings = {
    gopls = {
      analyses    = { unusedparams = true },
      staticcheck = true,
      hints       = {
        assignVariableTypes  = true,
        parameterNames       = true,
        rangeVariableTypes   = true,
        compositeLiteralTypes= true,
      },
    },
  },
})

vim.lsp.config('clangd', {
  cmd = { 'clangd', '--background-index', '--clang-tidy', '--header-insertion=iwyu' },
})

vim.lsp.config('rust_analyzer', {
  settings = {
    ['rust-analyzer'] = {
      check = { command = 'clippy' },          -- lints on save, not only compiler errors
      cargo = { targetDir = true },            -- own build directory, so `cargo build` never waits for it
    },
  },
})

vim.lsp.enable(vim.tbl_keys(servers))

-- ─── Diagnostic display ─────────────────────────────────────────────────────
vim.diagnostic.config({
  virtual_text     = false,                    -- toggled by <leader>xl
  underline        = true,
  update_in_insert = false,
  severity_sort    = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = ' ',
      [vim.diagnostic.severity.WARN]  = ' ',
      [vim.diagnostic.severity.INFO]  = ' ',
      [vim.diagnostic.severity.HINT]  = ' ',
    },
  },
  float = { source = true },
  -- [d / ]d are built in; this makes them open the message too
  jump = {
    on_jump = function(_, buf) vim.diagnostic.open_float({ bufnr = buf, scope = 'cursor', focus = false }) end,
  },
})

-- The built-in grr / grn / gra / gri / grt / grx would make `gr` wait for
-- 'timeoutlen'. Rename and code actions are on <leader>cr and <leader>ca.
for _, lhs in ipairs({ 'grr', 'grn', 'gra', 'gri', 'grt', 'grx' }) do
  pcall(vim.keymap.del, 'n', lhs)
end

-- ─── Per-buffer LSP keymaps ─────────────────────────────────────────────────
vim.api.nvim_create_autocmd('LspAttach', {
  group    = vim.api.nvim_create_augroup('user-lsp-attach', { clear = true }),
  callback = function(ev)
    local buf = ev.buf
    local fzf = require('fzf-lua')
    require('completion').attach(assert(vim.lsp.get_client_by_id(ev.data.client_id)), buf)

    local function m(lhs, rhs, desc)
      vim.keymap.set('n', lhs, rhs, { buf = buf, desc = desc })
    end

    -- The picker's window would close an open peek, so inside one the same key
    -- shows the result there.
    local function peek_or(method, picker)
      return function()
        local glance = require('glance')
        if glance.is_open() then glance.open(method) else picker() end
      end
    end

    -- K (hover) is a built-in default. One result: jump. Several: pick from a list.
    m('gd', peek_or('definitions', fzf.lsp_definitions),     'Go to definition')
    m('gD', function() fzf.lsp_definitions({ jump1_action = fzf.actions.file_vsplit }) end, 'Open definition aside')
    m('gr', peek_or('references', fzf.lsp_references),       'References')
    m('gR', function() vim.lsp.buf.references() end,         'References → quickfix (]q / [q)')
    m('gI', peek_or('implementations', fzf.lsp_implementations), 'Implementation')
    m('gt', peek_or('type_definitions', fzf.lsp_typedefs),   'Type definition')
    m('gH', fzf.lsp_incoming_calls,                          'Incoming call hierarchy')
    m('gs', function()
      vim.cmd.startinsert()
      vim.schedule(vim.lsp.completion.get)
    end, 'Trigger suggestions')

    -- Peek: inside the current window, even for a single result (lua/plugins/peek.lua)
    m('gpd', '<cmd>Glance definitions<cr>',                  'Peek definition')
    m('gpr', '<cmd>Glance references<cr>',                   'Peek references')
    m('gpt', '<cmd>Glance type_definitions<cr>',             'Peek type definition')
    m('gpi', '<cmd>Glance implementations<cr>',              'Peek implementation')
    m('gph', fzf.lsp_incoming_calls,                         'Peek call hierarchy')

    -- Inlay hints intentionally NOT enabled — they clutter `require(name: ...)`
    -- calls and array literals (`[01]`, `[02]`, …) in Lua. Re-enable with
    -- `:lua vim.lsp.inlay_hint.enable(true)` per buffer if you want them.
  end,
})
