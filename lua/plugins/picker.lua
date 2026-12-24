-- ============================================================================
--  Picker — fzf-lua
-- ============================================================================

local fzf = require('fzf-lua')

local has_fd = vim.fn.executable('fd') == 1

fzf.setup({
  defaults = { formatter = 'path.filename_first' },

  files = {
    cmd = has_fd
      and 'fd --type f --hidden --follow --exclude .git --exclude node_modules --exclude dist'
       or 'rg --files --hidden --follow --glob "!.git" --glob "!node_modules" --glob "!dist"',
  },

  grep = {
    rg_opts = table.concat({
      '--column', '--line-number', '--no-heading', '--color=always',
      '--smart-case', '--hidden',
      '-g "!.git"', '-g "!node_modules"', '-g "!dist"',
    }, ' '),
  },

  winopts = {
    height  = 0.85,
    width   = 0.85,
    preview = { layout = 'flex', flip_columns = 130 },
  },

  fzf_colors = true,

  keymap = {
    builtin = {
      ['<C-d>'] = 'preview-page-down',
      ['<C-u>'] = 'preview-page-up',
      ['?']     = 'toggle-help',
    },
    fzf = {
      ['ctrl-q'] = 'select-all+accept',  -- send everything to quickfix
    },
  },
})
