-- ============================================================================
--  Reviewing changes in the editor itself: the changed files in quickfix and
--  the current file before / after.  The full-screen review is in lua/float.lua.
-- ============================================================================

local M = {}

local function git(root, args)
  local cmd = vim.list_extend({ 'git', '-c', 'core.quotePath=false' }, args)
  local out = vim.system(cmd, { cwd = root, text = true }):wait()
  return out.code == 0 and out.stdout or ''
end

-- path → { line = first changed line, added = n, removed = n }
local function diff_stats(root)
  local stats, file = {}, nil
  local diff = git(root, { 'diff', 'HEAD', '-U0', '--no-color', '--no-ext-diff', '--src-prefix=a/', '--dst-prefix=b/' })
  for line in vim.gsplit(diff, '\n', { plain = true }) do
    local start = line:match('^@@ %-%S+ %+(%d+)')
    if vim.startswith(line, 'diff --git ') then
      file = nil                               -- until its +++ line: --- and +++ are not changes
    elseif not file and vim.startswith(line, '+++ b/') then
      file = { line = nil, added = 0, removed = 0 }
      stats[(line:sub(7):gsub('\t$', ''))] = file
    elseif file and start then
      file.line = file.line or math.max(tonumber(start), 1)
    elseif file and vim.startswith(line, '+') then
      file.added = file.added + 1
    elseif file and vim.startswith(line, '-') then
      file.removed = file.removed + 1
    end
  end
  return stats
end

-- Changed files in quickfix, new ones included: one entry per file, on its
-- first change against HEAD.
function M.open()
  local root = vim.fs.root(0, '.git') or vim.fs.root(vim.fn.getcwd(), '.git')
  if not root then return vim.notify('Not in a git repository') end

  local stats, items = diff_stats(root), {}
  local entries = vim.split(git(root, { 'status', '--porcelain=v1', '-z', '-uall' }), '\0', { plain = true })
  local i = 1
  while entries[i] and entries[i] ~= '' do
    local status, path = entries[i]:sub(1, 2), entries[i]:sub(4)
    if status:find('[RC]') then i = i + 1 end  -- followed by the old path
    local deleted, stat = status:find('D') ~= nil, stats[path]
    items[#items + 1] = {
      filename = vim.fs.joinpath(root, path),
      lnum     = stat and stat.line or 1,
      text     = status == '??' and 'new' or deleted and 'deleted'
          or vim.trim(status) .. (stat and (' +%d -%d'):format(stat.added, stat.removed) or ''),
      valid    = deleted and 0 or 1,           -- ]q skips it: there is nothing to open
    }
    i = i + 1
  end
  if #items == 0 then return vim.notify('No changes') end
  vim.fn.setqflist({}, ' ', { title = 'Changed files', items = items })
  vim.cmd('botright copen')
end

local function close_diff()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.wo[win].diff and vim.startswith(vim.api.nvim_buf_get_name(buf), 'gitsigns://') then
      pcall(vim.cmd.bdelete, buf)              -- closes its window too
    end
  end
  vim.cmd('diffoff!')
end

-- Toggles the old version of the current file next to it. It also closes when
-- its window goes to another file, so ]q leaves no old version behind.
function M.diff(base)
  if vim.wo.diff then return close_diff() end
  local buf = vim.api.nvim_get_current_buf()
  require('gitsigns').diffthis(base, nil, function()
    vim.api.nvim_create_autocmd('BufWinLeave', {
      group    = vim.api.nvim_create_augroup('user-diff-file', { clear = true }),
      buffer   = buf,
      once     = true,
      callback = function() vim.schedule(close_diff) end,
    })
  end)
end

return M
