-- ============================================================================
--  Treesitter — nvim-treesitter (main branch).
--
--  Main branch is a thin installer; highlighting/indent/folds come from
--  Neovim's built-in vim.treesitter.* APIs. We install a baseline set of
--  parsers on first run and enable them per buffer via FileType autocmd.
-- ============================================================================

local nts = require('nvim-treesitter')

local parsers = {
  'bash', 'c', 'c_sharp', 'comment', 'cpp', 'css', 'diff', 'dockerfile', 'gitcommit', 'gitignore',
  'go', 'gomod', 'gosum', 'html', 'javascript', 'jsdoc', 'json',
  'lua', 'luadoc', 'luap', 'markdown', 'markdown_inline', 'python',
  'regex', 'rust', 'sql', 'toml', 'tsx', 'typescript', 'vim', 'vimdoc', 'yaml',
}

-- ─── Install parsers (needs the `tree-sitter` CLI; Mason installs it) ──────
-- Add Mason's bin dir to PATH so vim.fn.executable finds the freshly installed
-- tree-sitter CLI without restart.
local mason_bin = vim.fn.stdpath('data') .. '/mason/bin'
if not vim.env.PATH:find(mason_bin, 1, true) then
  vim.env.PATH = mason_bin .. ':' .. vim.env.PATH
end

local function install_parsers() pcall(function() nts.install(parsers) end) end

if vim.fn.executable('tree-sitter') == 1 then
  install_parsers()
else
  -- Wait for Mason's deferred install (see lua/plugins/lsp.lua) to finish,
  -- then compile parsers. Listening to the registry event is exact; a 30s
  -- fallback timer covers the case where Mason itself fails.
  local ok, registry = pcall(require, 'mason-registry')
  if ok then
    registry:on('package:install:success', function(pkg)
      if pkg.name == 'tree-sitter-cli' then vim.schedule(install_parsers) end
    end)
  end
  vim.defer_fn(function()
    if vim.fn.executable('tree-sitter') == 1 then install_parsers() end
  end, 30000)
end

-- Map common filetypes → tree-sitter language names where they differ.
local ft_to_lang = {
  ['javascriptreact'] = 'javascript',
  ['typescriptreact'] = 'tsx',
}

vim.api.nvim_create_autocmd('FileType', {
  group    = vim.api.nvim_create_augroup('user-treesitter', { clear = true }),
  callback = function(ev)
    local ft   = vim.bo[ev.buf].filetype
    local lang = ft_to_lang[ft] or vim.treesitter.language.get_lang(ft) or ft
    if not lang or lang == '' then return end
    if not pcall(vim.treesitter.start, ev.buf, lang) then return end

    -- Indent via TS (when available)
    if pcall(require, 'nvim-treesitter') and nts.indentexpr then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
    -- Folds via TS — kept off by default (foldenable = false), but ready
    vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    vim.wo.foldmethod = 'expr'
  end,
})
