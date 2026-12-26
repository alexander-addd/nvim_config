-- Reading view: markup is hidden except on the cursor line, long lines wrap.
-- <leader>mr shows the raw text, <leader>mp opens the browser preview.
local o        = vim.opt_local
o.conceallevel = 2
o.wrap         = true
o.linebreak    = true
o.breakindent  = true
o.list         = false
o.colorcolumn  = ''

-- Move by screen line, unless a count asks for real lines (5j).
for _, key in ipairs({ 'j', 'k' }) do
  vim.keymap.set({ 'n', 'x' }, key, function() return vim.v.count == 0 and 'g' .. key or key end,
    { buf = 0, expr = true, desc = 'Move by screen line' })
end

local function preview() require('markdown').preview() end
vim.keymap.set('n', '<D-e>', preview, { buf = 0, desc = 'Markdown preview' })
require('which-key').add({
  buffer = vim.api.nvim_get_current_buf(),
  { '<leader>m',  group = 'Markdown' },
  { '<leader>mp', preview,                                         desc = 'Preview in browser' },
  { '<leader>mr', function() require('markdown').toggle_raw() end, desc = 'Toggle raw markup' },
})
