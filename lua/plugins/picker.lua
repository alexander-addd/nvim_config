-- ============================================================================
--  Picker — fzf-lua
-- ============================================================================

local fzf = require('fzf-lua')

local has_fd = vim.fn.executable('fd') == 1

-- ─── Peek: move the cursor into the preview and back ────────────────────────
-- The preview is a scratch copy of the file, so keys mapped on its buffer never
-- leak into the real one.
local function focus_preview()
  local win = require('fzf-lua.win').__SELF()
  if not win or not win:validate_preview() then return end
  win:focus_preview()

  local function map(lhs, rhs, desc)
    vim.keymap.set('n', lhs, rhs, { buf = 0, nowait = true, desc = desc })
  end

  -- Every window key returns to the list: the global ones would move to a
  -- window under the picker and leave it hanging.
  for _, lhs in ipairs({ '<C-h>', '<C-j>', '<C-k>', '<C-l>' }) do
    map(lhs, function()
      vim.api.nvim_set_current_win(win.fzf_winid)
      vim.cmd.startinsert()
    end, 'Back to the list')
  end

  map('q', function() win:close() end, 'Close the picker')

  map('<CR>', function()
    local entry = win._previewer and win._previewer.loaded_entry
    if not entry then return end
    local buf = entry.bufnr
    if not (buf and vim.api.nvim_buf_is_valid(buf)) then
      if not entry.path then return end
      buf = vim.fn.bufadd(vim.fn.fnamemodify(entry.path, ':p'))
    end
    local pos, target = vim.api.nvim_win_get_cursor(0), win.src_winid
    win:close()
    vim.api.nvim_set_current_win(target)
    vim.cmd("normal! m'")                      -- <C-o> comes back here
    vim.bo[buf].buflisted = true
    vim.api.nvim_win_set_buf(target, buf)
    pcall(vim.api.nvim_win_set_cursor, target, pos)
    vim.cmd('normal! zz')
  end, 'Open the file at the cursor')
end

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

  oldfiles = { include_current_session = true },   -- also files closed a moment ago

  git = {
    commits = {
      actions = {
        -- the default is `git checkout` of the commit
        ['enter'] = function(selected)
          if selected[1] then require('float').review(selected[1]:match('%x+')) end
        end,
      },
    },
  },

  winopts = {
    height    = 0.85,
    width     = 0.85,
    preview   = { layout = 'flex', flip_columns = 130 },
    on_create = function(ev)
      vim.keymap.set('t', '<C-l>', focus_preview, { buf = ev.bufnr, nowait = true, desc = 'Focus the preview' })
    end,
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
