-- ============================================================================
--  Autocommands — small behaviours that don't fit cleanly in options or maps.
-- ============================================================================

local function group(name)
  return vim.api.nvim_create_augroup('user-' .. name, { clear = true })
end

-- ─── Highlight yanked text ──────────────────────────────────────────────────
vim.api.nvim_create_autocmd('TextYankPost', {
  group    = group('highlight-yank'),
  callback = function()
    vim.hl.hl_op({ higroup = 'IncSearch', timeout = 100 })
  end,
})

-- ─── Format on save ─────────────────────────────────────────────────────────
-- Delegates to conform.nvim, which falls back to LSP formatting.
-- Toggled by <leader>cF which flips vim.g.disable_autoformat.
vim.api.nvim_create_autocmd('BufWritePre', {
  group    = group('format-on-save'),
  callback = function(ev)
    if vim.g.disable_autoformat or vim.b[ev.buf].disable_autoformat then return end
    require('conform').format({ bufnr = ev.buf, timeout_ms = 1500, lsp_format = 'fallback' })
  end,
})

-- ─── Re-equalize splits on host-window resize ───────────────────────────────
vim.api.nvim_create_autocmd('VimResized', {
  group    = group('resize-splits'),
  callback = function()
    local tab = vim.api.nvim_get_current_tabpage()
    vim.cmd('tabdo wincmd =')
    vim.api.nvim_set_current_tabpage(tab)
  end,
})

-- ─── Restore last cursor position when reopening a file ─────────────────────
vim.api.nvim_create_autocmd('BufReadPost', {
  group    = group('last-cursor'),
  callback = function(ev)
    if vim.bo[ev.buf].filetype == 'gitcommit' then return end
    local mark   = vim.api.nvim_buf_get_mark(ev.buf, '"')
    local lcount = vim.api.nvim_buf_line_count(ev.buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- ─── `q` closes utility buffers (help, qf, man, …) ──────────────────────────
vim.api.nvim_create_autocmd('FileType', {
  group   = group('q-to-close'),
  pattern = { 'help', 'qf', 'man', 'checkhealth' },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set('n', 'q', '<cmd>close<cr>', { buf = ev.buf, silent = true })
  end,
})

-- ─── Strip trailing whitespace on save for code files ───────────────────────
vim.api.nvim_create_autocmd('BufWritePre', {
  group   = group('strip-trailing'),
  pattern = { '*.lua', '*.go', '*.ts', '*.tsx', '*.js', '*.jsx',
              '*.py', '*.c', '*.cpp', '*.h', '*.json', '*.jsonc',
              '*.yml', '*.yaml', '*.md' },
  callback = function()
    if vim.g.disable_autoformat then return end
    local view = vim.fn.winsaveview()
    vim.cmd([[silent! keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

-- ─── Command-line suggestions while typing (:h cmdline-autocompletion) ──────
-- Nothing is selected until <Tab>, so <CR> runs exactly what was typed.
vim.opt.wildmode = { 'noselect:lastused', 'full' }
vim.api.nvim_create_autocmd('CmdlineChanged', {
  group    = group('cmdline-suggestions'),
  pattern  = ':',
  callback = function()
    -- `:!` would search the whole $PATH on every key; <Tab> still works there
    if not vim.fn.getcmdline():find('^%s*!') then vim.fn.wildtrigger() end
  end,
})
-- <Up> / <Down> stay on the command history while the menu is open
for _, key in ipairs({ '<Up>', '<Down>' }) do
  vim.keymap.set('c', key, function()
    return vim.fn.wildmenumode() == 1 and '<C-e>' .. key or key
  end, { expr = true, desc = 'Command history' })
end

-- ─── Directory listings stay out of the buffer tabs ─────────────────────────
vim.api.nvim_create_autocmd('User', {
  group    = group('unlist-directories'),
  pattern  = 'DirReadPost',
  callback = function(ev) vim.bo[ev.buf].buflisted = false end,
})

-- ─── Indent guides — native 'listchars' ─────────────────────────────────────
-- 'leadmultispace' repeats every indent level, so it follows 'shiftwidth'.
local function indent_guides()
  vim.opt_local.listchars:append({
    leadmultispace = '│' .. (' '):rep(math.max(vim.fn.shiftwidth(), 1) - 1),
    leadtab        = '│ ',
  })
end
vim.api.nvim_create_autocmd({ 'BufWinEnter', 'FileType' }, { group = group('indent-guides'), callback = indent_guides })
vim.api.nvim_create_autocmd('OptionSet', {
  group    = group('indent-guides-option'),
  pattern  = { 'shiftwidth', 'tabstop' },
  callback = indent_guides,
})

-- ─── Make terminal buffers feel right ───────────────────────────────────────
vim.api.nvim_create_autocmd('TermOpen', {
  group    = group('term-open'),
  callback = function()
    vim.opt_local.number         = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn     = 'no'
    vim.cmd('startinsert')
  end,
})
