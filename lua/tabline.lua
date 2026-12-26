-- ============================================================================
--  Buffer tabs on the native 'tabline'.
--
--  Buffers appear in :bnext order. Pinned buffers survive the close_* helpers.
-- ============================================================================

local M = {}

local function listed()
  return vim.tbl_filter(function(buf) return vim.bo[buf].buflisted end, vim.api.nvim_list_bufs())
end

-- Two open files with the same name get their parent directory as a prefix.
local function labels(bufs)
  local count = {}
  for _, buf in ipairs(bufs) do
    local tail = vim.fs.basename(vim.api.nvim_buf_get_name(buf))
    count[tail] = (count[tail] or 0) + 1
  end
  return vim.tbl_map(function(buf)
    local name = vim.api.nvim_buf_get_name(buf)
    local tail = vim.fs.basename(name)
    if tail == '' then
      tail = '[No Name]'
    elseif count[tail] > 1 then
      tail = vim.fs.basename(vim.fs.dirname(name)) .. '/' .. tail
    end
    return (vim.b[buf].pinned and ' ▪ ' or ' ') .. tail .. (vim.bo[buf].modified and ' ● ' or ' ')
  end, bufs)
end

local last_current = 1

function M.render()
  local bufs = listed()
  if #bufs == 0 then return '' end
  local text = labels(bufs)

  -- Floats and terminals are not listed: keep the previous tab highlighted.
  local current = vim.fn.index(bufs, vim.api.nvim_get_current_buf()) + 1
  if current == 0 then current = math.min(last_current, #bufs) end
  last_current = current

  local tabpages = #vim.api.nvim_list_tabpages()
  local right = tabpages > 1 and (' tab %d/%d '):format(vim.fn.tabpagenr(), tabpages) or ''

  -- Grow outwards from the current buffer until the line is full.
  local room = vim.o.columns - #right - 4
  local first, last, width = current, current, vim.fn.strdisplaywidth(text[current])
  local grew = true
  while grew do
    grew = false
    for _, i in ipairs({ last + 1, first - 1 }) do
      local w = text[i] and vim.fn.strdisplaywidth(text[i])
      if w and width + w <= room then
        width, grew = width + w, true
        first, last = math.min(first, i), math.max(last, i)
      end
    end
  end

  local out = { first > 1 and '%#TabLine#‹ ' or '' }
  for i = first, last do
    out[#out + 1] = ('%%#%s#%%%d@v:lua.TablineClick@%s%%X'):format(
      i == current and 'TabLineSel' or 'TabLine', bufs[i], (text[i]:gsub('%%', '%%%%')))
  end
  out[#out + 1] = (last < #bufs and '%#TabLine# ›' or '') .. '%#TabLineFill#%=' .. right
  return table.concat(out)
end

function _G.TablineClick(buf) vim.api.nvim_set_current_buf(buf) end

function M.toggle_pin()
  vim.b.pinned = not vim.b.pinned
  vim.cmd.redrawtabline()
end

-- which: 'others' | 'left' | 'right'
function M.close(which)
  local current = vim.api.nvim_get_current_buf()
  for _, buf in ipairs(listed()) do
    local hit = which == 'others' and buf ~= current
        or which == 'left' and buf < current
        or which == 'right' and buf > current
    -- :bdelete asks about unsaved changes because of 'confirm'
    if hit and not vim.b[buf].pinned then pcall(vim.cmd.bdelete, buf) end
  end
end

vim.o.showtabline = 2
vim.o.tabline = "%!v:lua.require'tabline'.render()"

return M
