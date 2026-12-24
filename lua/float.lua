-- ============================================================================
--  Terminal programs in a floating window: lazygit and yazi.
-- ============================================================================

local M = {}

local function layout()
  local width  = math.floor(vim.o.columns * 0.95)
  local height = math.floor(vim.o.lines * 0.9)
  return {
    relative = 'editor',
    style    = 'minimal',
    width    = width,
    height   = height,
    col      = math.floor((vim.o.columns - width) / 2),
    row      = math.floor((vim.o.lines - height) / 2) - 1,
  }
end

-- Runs `cmd` in a float, closes it when the program exits, then calls on_exit.
function M.open(cmd, opts, on_exit)
  local buf = vim.api.nvim_create_buf(false, true)
  local win = vim.api.nvim_open_win(buf, true, layout())
  vim.bo[buf].bufhidden = 'wipe'

  -- The program needs <Esc> itself, so skip the global <Esc><Esc> mapping.
  vim.keymap.set('t', '<Esc>', '<Esc>', { buf = buf, nowait = true })
  local resize = vim.api.nvim_create_autocmd('VimResized', {
    callback = function()
      if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_set_config(win, layout()) end
    end,
  })

  vim.fn.jobstart(cmd, vim.tbl_extend('force', opts or {}, {
    term    = true,
    on_exit = function()
      vim.api.nvim_del_autocmd(resize)
      if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
      vim.cmd.checktime()
      if on_exit then on_exit() end
    end,
  }))
end

function M.lazygit()
  M.open({ 'lazygit' }, { cwd = vim.fs.root(0, '.git') or vim.fn.getcwd() })
end

local last_dir

-- path: file to hover or directory to open; defaults to the last visited one
function M.yazi(path)
  local chosen, cwd = vim.fn.tempname(), vim.fn.tempname()
  if not path or path == '' then path = last_dir or vim.fn.getcwd() end
  M.open({ 'yazi', path, '--chooser-file=' .. chosen, '--cwd-file=' .. cwd }, {}, function()
    if vim.fn.filereadable(cwd) == 1 then last_dir = vim.fn.readfile(cwd)[1] end
    if vim.fn.filereadable(chosen) == 0 then return end
    for _, file in ipairs(vim.fn.readfile(chosen)) do
      last_dir = vim.fs.dirname(file)
      vim.cmd.edit(vim.fn.fnameescape(file))
    end
  end)
end

return M
