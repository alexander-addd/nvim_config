-- ============================================================================
--  Completion — native 'autocomplete' fed by LSP, or by buffer words without LSP.
--
--  C-n / C-p navigate, C-y or Enter accepts, C-e cancels, C-Space (re)opens.
--  File paths: <C-x><C-f>.
-- ============================================================================

vim.o.autocomplete = true
vim.o.complete     = '.^5,w^5,b^5'               -- LSP buffers switch to 'o', see attach()
vim.o.completeopt  = 'menu,menuone,noselect,fuzzy,popup'
vim.o.pumborder    = 'rounded'

local function selected()
  return vim.fn.pumvisible() == 1 and vim.fn.complete_info({ 'selected' }).selected >= 0
end

local function map(lhs, rhs, desc, opts)
  vim.keymap.set('i', lhs, rhs, vim.tbl_extend('force', { desc = desc }, opts or {}))
end

-- <Down>/<Up> move the selection without inserting its text.
map('<C-n>', function() return vim.fn.pumvisible() == 1 and '<Down>' or '<C-n>' end, 'Next suggestion',     { expr = true })
map('<C-p>', function() return vim.fn.pumvisible() == 1 and '<Up>' or '<C-p>' end,   'Previous suggestion', { expr = true })

-- mini.pairs owns <CR> otherwise (it splits `{|}` over three lines).
map('<CR>', function()
  if selected() then return (vim.keycode('<C-y>')) end
  return require('mini.pairs').cr()
end, 'Accept suggestion / newline', { expr = true, replace_keycodes = false })

map('<C-Space>', function() vim.lsp.completion.get() end, 'Trigger suggest')
map('<D-i>',     function() vim.lsp.completion.get() end, 'Trigger suggest')

-- Prompts, REPLs and pickers have their own completion.
vim.api.nvim_create_autocmd({ 'FileType', 'BufWinEnter' }, {
  group    = vim.api.nvim_create_augroup('user-completion', { clear = true }),
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= '' then vim.bo[ev.buf].autocomplete = false end
  end,
})

local M = {}

-- Called from LspAttach.
function M.attach(client, buf)
  if client:supports_method('textDocument/completion') then
    vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
    -- 'omnifunc' only: a buffer word outranks the identical LSP item, and
    -- accepting it skips the auto-import.
    vim.bo[buf].complete = 'o^50'
  end

  -- Signature help opens after `(` or `,` and closes after `)` or on leaving insert.
  if client:supports_method('textDocument/signatureHelp') and not vim.b[buf].signature_attached then
    vim.b[buf].signature_attached = true
    local triggers = client.server_capabilities.signatureHelpProvider.triggerCharacters or {}
    vim.api.nvim_create_autocmd('InsertCharPre', {
      buf      = buf,
      callback = function()
        if not vim.list_contains(triggers, vim.v.char) then return end
        vim.schedule(function()
          vim.lsp.buf.signature_help({ silent = true, focusable = false, close_events = { 'InsertLeave', 'BufLeave' } })
        end)
      end,
    })
    -- Not InsertCharPre: mini.pairs steps over an existing `)` without inserting it.
    vim.api.nvim_create_autocmd('CursorMovedI', {
      buf      = buf,
      callback = function()
        local win = vim.b[buf].lsp_floating_preview
        if not win or not vim.api.nvim_win_is_valid(win) then return end
        local col = vim.api.nvim_win_get_cursor(0)[2]
        if vim.api.nvim_get_current_line():sub(col, col) == ')' then vim.api.nvim_win_close(win, true) end
      end,
    })
  end
end

return M
