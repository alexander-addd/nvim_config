-- ============================================================================
--  Peek — glance.nvim: LSP locations inside the current window, grouped by file.
--  The preview is the real buffer, so it can be edited and has LSP.
-- ============================================================================

local glance  = require('glance')
local actions = glance.actions

local icons = { fold_closed = '▸', fold_open = '▾' }

-- With a single file the list has no file headers, so there is nowhere to go.
local function has_files()
  local first = vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] or ''
  return vim.startswith(first, ' ' .. icons.fold_closed) or vim.startswith(first, ' ' .. icons.fold_open)
end

-- Folds the current file, unfolds the neighbour and selects its first location.
local function go_to_file(step)
  return function()
    if not has_files() then return end
    actions.close_fold()                       -- leaves the cursor on the file header
    step()
    actions.open_fold()
    actions.next()
  end
end

-- Opens the previewed file at the preview cursor; the built-in jump goes to the
-- location selected in the list.
local function open_here()
  local buf, pos = vim.api.nvim_get_current_buf(), vim.api.nvim_win_get_cursor(0)
  vim.bo[buf].buflisted = true                 -- closing deletes unlisted buffers
  actions.close()                              -- back in the parent window
  vim.cmd("normal! m'")                        -- <C-o> comes back here
  vim.api.nvim_win_set_buf(0, buf)
  vim.api.nvim_win_set_cursor(0, pos)
  vim.cmd('normal! zz')
end

local list    = {
  ['J']         = go_to_file(actions.next),
  ['K']         = go_to_file(actions.previous),
  ['<leader>l'] = false,
}
local preview = {
  ['q']         = actions.close,
  ['<CR>']      = open_here,
  ['<leader>l'] = false,
}
-- Same as in the picker: the window keys switch between the list and the code.
for _, lhs in ipairs({ '<C-h>', '<C-j>', '<C-k>', '<C-l>' }) do
  list[lhs]    = actions.enter_win('preview')
  preview[lhs] = actions.enter_win('list')
end

glance.setup({
  height           = 20,
  border           = { enable = true, top_char = '─', bottom_char = '─' },   -- glance has no side borders
  preview_win_opts = { cursorline = true, number = true, relativenumber = true, wrap = false },
  folds            = { fold_closed = icons.fold_closed, fold_open = icons.fold_open, folded = true },
  mappings         = { list = list, preview = preview },
})
