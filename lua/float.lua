-- ============================================================================
--  Programs in a floating terminal: a shell, lazygit, yazi and git difftool.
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

-- Running programs, the last shown one at the end: { name, cwd, buf, win }
local floats = {}

-- The palette already comes from the host terminal (the colorscheme sets no
-- terminal_color_*), but its default text and background have to be asked for.
local colors, border = {}, nil
vim.api.nvim_create_autocmd('TermResponse', {
  group    = vim.api.nvim_create_augroup('user-float-colors', { clear = true }),
  callback = function(ev)
    local code, r, g, b = ev.data.sequence:match('^\27%](1[01]);rgba?:(%x%x)%x*/(%x%x)%x*/(%x%x)')
    if not code then return end
    colors[code == '10' and 'fg' or 'bg'] = '#' .. r .. g .. b
    vim.api.nvim_set_hl(0, 'TerminalFloat',       colors)
    vim.api.nvim_set_hl(0, 'TerminalFloatBorder', { fg = border, bg = colors.bg })
  end,
})

local function is_visible(float) return float.win and vim.api.nvim_win_is_valid(float.win) end

local function show(float)
  for i, other in ipairs(floats) do
    if other == float then
      table.remove(floats, i)
      break
    end
  end
  table.insert(floats, float)
  -- read before opening: inside the float 'winhighlight' replaces this group
  border                             = vim.api.nvim_get_hl(0, { name = 'FloatBorder', link = false }).fg
  float.win                          = vim.api.nvim_open_win(float.buf, true, layout())
  -- The program draws the whole window: scroll margins would shift its screen.
  vim.wo[float.win][0].scrolloff     = 0
  vim.wo[float.win][0].sidescrolloff = 0
  vim.wo[float.win][0].winhighlight  = 'NormalFloat:TerminalFloat,FloatBorder:TerminalFloatBorder'
  vim.api.nvim_ui_send('\27]10;?\27\\\27]11;?\27\\')      -- every time: the theme may have changed
  vim.fn.winrestview({ leftcol = 0 })
end

-- Shows a hidden program again; returns nil when it is not running.
local function show_running(name, cwd)
  for _, float in ipairs(floats) do
    if float.name == name and float.cwd == cwd and not is_visible(float) then
      show(float)
      vim.cmd.startinsert()
      return float
    end
  end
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

-- Picker of the running programs, the last shown one first.
function M.list()
  if #floats == 0 then return vim.notify('Nothing is running in a float') end
  local labels, by_label = {}, {}
  for i = #floats, 1, -1 do
    local float = floats[i]
    local label = float.name .. (float.cwd and '  ' .. vim.fn.fnamemodify(float.cwd, ':~') or '')
    labels[#labels + 1], by_label[label] = label, float
  end
  require('fzf-lua').fzf_exec(labels, {
    winopts = { title = ' Running ', height = 0.3, width = 0.5 },
    actions = {
      ['enter'] = function(selected)
        local float = by_label[selected[1]]
        if float then show_running(float.name, float.cwd) end
      end,
    },
  })
end

-- Runs `cmd` in a float, closes it when the program exits, then calls on_exit.
-- A hidden program with the same name and cwd is shown again instead.
function M.open(name, cmd, opts, on_exit)
  local cwd = opts and opts.cwd
  if show_running(name, cwd) then return end

  local buf             = vim.api.nvim_create_buf(false, true)
  local float           = { name = name, cwd = cwd, buf = buf }
  vim.bo[buf].bufhidden = 'hide'
  show(float)

  -- The program needs <Esc> itself, so skip the global <Esc><Esc> mapping. The
  -- shell keeps it: normal mode is the way to scroll and copy its output.
  if name ~= 'terminal' then vim.keymap.set('t', '<Esc>', '<Esc>', { buf = buf, nowait = true }) end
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
        if other == float then
          table.remove(floats, i)
          break
        end
      end
      if is_visible(float) then vim.api.nvim_win_close(float.win, true) end
      if vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_buf_delete(buf, { force = true }) end
      vim.cmd.checktime()
      if on_exit then on_exit() end
    end,
  }))
end

-- One shell per global working directory, whatever :lcd or :bcd the buffer has.
function M.terminal()
  M.open('terminal', { vim.o.shell }, { cwd = vim.fn.getcwd(-1, -1) })
end

function M.lazygit()
  M.open('lazygit', { 'lazygit' }, { cwd = vim.fs.root(0, '.git') or vim.fn.getcwd() })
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
  local name = rev and 'review of ' .. rev or 'review of uncommitted changes'
  M.open(name, vim.list_extend({ 'git', 'difftool', '-d' }, range), { cwd = cwd })
end

local last_dir
local yazi_id = tostring(vim.uv.os_getpid())     -- lets `ya` talk to our yazi

-- path: file to hover or directory to open; defaults to the last visited one.
-- A hidden yazi comes back as it was, or moves to `path`.
function M.yazi(path)
  if show_running('yazi') then
    if path and path ~= '' then vim.system({ 'ya', 'emit-to', yazi_id, 'reveal', path }) end
    return
  end
  local chosen, cwd = vim.fn.tempname(), vim.fn.tempname()
  if not path or path == '' then path = last_dir or vim.fn.getcwd() end
  M.open('yazi', { 'yazi', path, '--client-id=' .. yazi_id, '--chooser-file=' .. chosen, '--cwd-file=' .. cwd }, {}, function()
    if vim.fn.filereadable(cwd) == 1 then last_dir = vim.fn.readfile(cwd)[1] end
    if vim.fn.filereadable(chosen) == 0 then return end
    for _, file in ipairs(vim.fn.readfile(chosen)) do
      last_dir = vim.fs.dirname(file)
      vim.cmd.edit(vim.fn.fnameescape(file))
    end
  end)
end

return M
