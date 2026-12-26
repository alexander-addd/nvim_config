-- ============================================================================
--  Non-leader keymaps.  The <leader> tree is in lua/plugins/whichkey.lua.
-- ============================================================================

local map = vim.keymap.set

-- ─── Buffer navigation  (<S-h> / <S-l>) ─────────────────────────────────────
map('n', '<S-h>', '<cmd>bprevious<cr>', { desc = 'Previous buffer' })
map('n', '<S-l>', '<cmd>bnext<cr>',     { desc = 'Next buffer' })

-- ─── Clear search highlight + multicursors  (<Esc><Esc>) ────────────────────
-- Multicursor is built in: Q toggles a cursor, <C-LeftMouse> adds one, zq* puts
-- one on every match of the word, gQ restores the last set. The default "clear"
-- key is <C-l>, which moves between windows here.
map('n', '<Esc><Esc>', function()
  vim.cmd.nohlsearch()
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace('nvim.multicursor'), 0, -1)
end, { desc = 'Clear search highlight and multicursors' })

-- ─── Parent directory  ( - ) — built-in directory browser ───────────────────
map('n', '-', '<Plug>(nvim-dir-up)', { desc = 'Open parent directory' })

-- ─── Jump history  (Cmd+[ / Cmd+]) ──────────────────────────────────────────
map('n', '<D-[>', '<C-o>', { desc = 'Go back' })
map('n', '<D-]>', '<C-i>', { desc = 'Go forward' })

-- ─── Move lines  ( [e / ]e ) — normal + visual ──────────────────────────────
map('n', '[e', '<cmd>m .-2<cr>==', { desc = 'Move line up' })
map('n', ']e', '<cmd>m .+1<cr>==', { desc = 'Move line down' })
map('x', '[e', ":m '<-2<cr>gv=gv", { desc = 'Move selection up' })
map('x', ']e', ":m '>+1<cr>gv=gv", { desc = 'Move selection down' })

-- ─── Comment + open line  ( gco / gcO ) — built-in `gcc` toggles current ────
map('n', 'gco', 'o<Esc>gccA', { remap = true, desc = 'Comment new line below' })
map('n', 'gcO', 'O<Esc>gccA', { remap = true, desc = 'Comment new line above' })

-- ─── Center cursor after big jumps  (`zz` after the key) ────────────────────
for _, key in ipairs({ '<C-d>', '<C-u>', 'n', 'N', '{', '}' }) do
  map('n', key, key .. 'zz', { desc = 'Centered jump' })
end

-- ─── Line nav  gh = ^ / gl = $ ──────────────────────────────────────────────
map({ 'n', 'x', 'o' }, 'gh', '_', { desc = 'Start of line (non-blank)' })
map({ 'n', 'x', 'o' }, 'gl', '$', { desc = 'End of line' })

-- ─── System-clipboard helpers ───────────────────────────────────────────────
map('n', 'Y',     '"*yiw', { desc = 'Yank word under cursor → system clipboard' })
map('x', '<C-y>', '"*y',   { desc = 'Yank selection → system clipboard' })

-- ─── Visual-mode QoL ────────────────────────────────────────────────────────
map('x', '<', '<gv',  { desc = 'Outdent and reselect' })
map('x', '>', '>gv',  { desc = 'Indent and reselect' })
map('x', 'p', 'P',    { desc = 'Paste without clobbering register' })

-- ─── Window navigation  (Ctrl + hjkl) ──────────────────────────────────────
-- Moves to the next nvim window. At the edge, moves to the next tmux pane, or
-- to the next Rex pane outside tmux.
local function navigate(key, direction)
  return function()
    local win = vim.api.nvim_get_current_win()
    vim.cmd.wincmd(key)
    if vim.api.nvim_get_current_win() ~= win then return end
    if vim.env.TMUX then
      -- -L / -D / -U / -R
      pcall(vim.system, { 'tmux', 'select-pane', '-t', vim.env.TMUX_PANE, '-' .. direction:sub(1, 1) })
    elseif vim.env.REX_BLOCK then
      pcall(vim.system, { 'rex', 'focus', direction:lower() })
    end
  end
end

map('n', '<C-h>', navigate('h', 'Left'),  { desc = 'Window left'  })
map('n', '<C-j>', navigate('j', 'Down'),  { desc = 'Window down'  })
map('n', '<C-k>', navigate('k', 'Up'),    { desc = 'Window up'    })
map('n', '<C-l>', navigate('l', 'Right'), { desc = 'Window right' })

-- ─── Terminal escape ────────────────────────────────────────────────────────
map('t', '<Esc><Esc>', [[<C-\><C-n>]], { desc = 'Exit terminal mode' })

-- ─── Floating programs: lazygit, yazi, git review ───────────────────────────
map('n', [[<C-\>]], function() require('float').toggle() end, { desc = 'Hide / show the floating program' })

-- ─── Toggle Zen / centred buffer (also <leader>z) ─────────────────────────
-- Routed through lua/zen.lua so the width auto-scales to terminal columns
-- (handy when moving the terminal between monitors).
map('n', '<C-z>', function() require('zen').toggle() end, { desc = 'Toggle Zen mode (smart width)' })
