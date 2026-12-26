-- ============================================================================
--  Statusline on the native 'statusline':
--  mode │ branch +added ~changed -removed │ path      diagnostics  filetype  % │ line:col
-- ============================================================================

local M = {}

-- mode → { label, suffix of the StatusMode* highlight in the colorscheme }
local modes = {
  n = { 'NORMAL', 'Normal' },
  i = { 'INSERT', 'Insert' },
  c = { 'COMMAND', 'Command' },
  v = { 'VISUAL', 'Visual' },
  V = { 'V-LINE', 'Visual' },
  ['\22'] = { 'V-BLOCK', 'Visual' },
  s = { 'SELECT', 'Visual' },
  S = { 'S-LINE', 'Visual' },
  ['\19'] = { 'S-BLOCK', 'Visual' },
  R = { 'REPLACE', 'Replace' },
  t = { 'TERMINAL', 'Insert' },
}

local function git()
  local status = vim.b.gitsigns_status_dict           -- set by gitsigns.nvim
  if not status or not status.head then return '' end
  local out = { status.head }
  for _, item in ipairs({ { 'added', '+' }, { 'changed', '~' }, { 'removed', '-' } }) do
    local n = status[item[1]]
    if n and n > 0 then out[#out + 1] = item[2] .. n end
  end
  return ' ' .. table.concat(out, ' '):gsub('%%', '%%%%') .. ' │'
end

function M.render()
  local mode = vim.api.nvim_get_mode().mode
  local name, hl = unpack(modes[mode:sub(1, 1)] or modes.n)
  return table.concat({
    '%#StatusMode' .. hl .. '# ' .. name .. ' %*',
    git(),
    ' %<%f %m%r',
    '%=',
    vim.ui.progress_status(), ' ',
    vim.diagnostic.status(), ' ',
    '%{&filetype}  %p%% ',
    '%#StatusMode' .. hl .. '# %l:%c %*',
  })
end

vim.o.statusline = "%!v:lua.require'statusline'.render()"
vim.api.nvim_create_autocmd('DiagnosticChanged', {
  group   = vim.api.nvim_create_augroup('user-statusline', { clear = true }),
  command = 'redrawstatus',
})

return M
