-- ============================================================================
--  Terminal programs in a floating window: lazygit, yazi and git difftool.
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

-- Running programs, the last shown one at the end: { key, buf, win }
local floats = {}

local function is_visible(float) return float.win and vim.api.nvim_win_is_valid(float.win) end

local function show(float)
  for i, other in ipairs(floats) do
    if other == float then table.remove(floats, i) break end
  end
  table.insert(floats, float)
  float.win = vim.api.nvim_open_win(float.buf, true, layout())
  -- The program draws the whole window: scroll margins would shift its screen.
  vim.wo[float.win][0].scrolloff     = 0
  vim.wo[float.win][0].sidescrolloff = 0
  vim.fn.winrestview({ leftcol = 0 })
end

-- <C-\>: hides the float while its program keeps running, or shows the last one.
function M.toggle()
  local float = floats[#floats]
  if not float then return vim.notify('Nothing is running in a float') end
  if is_visible(float) then
    vim.api.nvim_win_close(float.win, true)
    vim.cmd.checktime()                          -- the program may have changed files
  else
    show(float)
    vim.cmd.startinsert()
  end
end

-- Runs `cmd` in a float, closes it when the program exits, then calls on_exit.
-- The same command that is still running, but hidden, is shown again instead.
function M.open(cmd, opts, on_exit)
  local key = table.concat(cmd, ' ') .. (opts and opts.cwd or '')
  for _, float in ipairs(floats) do
    if float.key == key and not is_visible(float) then
      show(float)
      return vim.cmd.startinsert()
    end
  end

  local buf   = vim.api.nvim_create_buf(false, true)
  local float = { key = key, buf = buf }
  vim.bo[buf].bufhidden = 'hide'
  show(float)

  -- The program needs <Esc> itself, so skip the global <Esc><Esc> mapping.
  vim.keymap.set('t', '<Esc>', '<Esc>', { buf = buf, nowait = true })
  vim.keymap.set('t', '<C-\\>', M.toggle, { buf = buf, nowait = true, desc = 'Hide the float' })
  local resize = vim.api.nvim_create_autocmd('VimResized', {
    callback = function()
      if is_visible(float) then vim.api.nvim_win_set_config(float.win, layout()) end
    end,
  })

  vim.fn.jobstart(cmd, vim.tbl_extend('force', opts or {}, {
    term    = true,
    on_exit = function()
      vim.api.nvim_del_autocmd(resize)
      for i, other in ipairs(floats) do
        if other == float then table.remove(floats, i) break end
      end
      if is_visible(float) then vim.api.nvim_win_close(float.win, true) end
      if vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_buf_delete(buf, { force = true }) end
      vim.cmd.checktime()
      if on_exit then on_exit() end
    end,
  }))
end

function M.lazygit()
  M.open({ 'lazygit' }, { cwd = vim.fs.root(0, '.git') or vim.fn.getcwd() })
end

-- Before / after of every changed file: `git difftool -d`, which runs the
-- built-in nvim.difftool (difftool.nvim.cmd in the global git config).
-- No arguments: uncommitted changes. rev: that commit against its parent.
function M.review(rev)
  local cwd   = vim.fs.root(0, '.git') or vim.fn.getcwd()
  local range = {}
  if rev then
    local parent = vim.system({ 'git', 'rev-parse', '--verify', '-q', rev .. '^' }, { cwd = cwd }):wait()
    -- the first commit has no parent: compare it with the empty tree
    range = { parent.code == 0 and rev .. '^' or '4b825dc642cb6eb9a060e54bf8d69288fbee4904', rev }
  end
  local diff = vim.system(vim.list_extend({ 'git', 'diff', '--quiet' }, range), { cwd = cwd }):wait()
  if diff.code == 0 then return vim.notify('No changes in tracked files') end
  if diff.code ~= 1 then return vim.notify(diff.stderr, vim.log.levels.ERROR) end
  M.open(vim.list_extend({ 'git', 'difftool', '-d' }, range), { cwd = cwd })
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
