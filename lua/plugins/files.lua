-- ============================================================================
--  Files — mini.files.  Yazi lives in lua/float.lua; opening
--  a directory (`nvim .`, `-`) uses the built-in read-only browser (:h dir).
-- ============================================================================

require('mini.files').setup({
  mappings = {
    -- Vim movement: h = parent dir, l = enter dir / open file
    -- (j/k for cursor movement are vim defaults — nothing to set)
    close       = 'q',
    go_in       = 'l',
    go_in_plus  = 'L',                          -- open and close the explorer
    go_out      = 'h',
    go_out_plus = 'H',                          -- go to parent AND collapse children
    mark_goto   = "'",
    mark_set    = 'm',
    reset       = '<BS>',
    reveal_cwd  = '@',
    show_help   = 'g?',
    synchronize = '=',
    trim_left   = '<',
    trim_right  = '>',
  },
  options = {
    use_as_default_explorer = false,
    permanent_delete        = false,           -- to ~/.local/share/nvim/mini.files/trash
  },
  windows = { preview = true, width_focus = 30, width_preview = 50 },
})

-- ─── Buffer-local aliases that survive `mappings` overrides ────────────────
-- <CR> is a common reach for "open"; keep it working alongside `l`.
vim.api.nvim_create_autocmd('User', {
  pattern  = 'MiniFilesBufferCreate',
  callback = function(args)
    local buf = args.data.buf_id
    vim.keymap.set('n', '<CR>', function() require('mini.files').go_in() end,
      { buf = buf, desc = 'mini.files: open' })
    -- :w applies the changes, same as =
    vim.bo[buf].buftype = 'acwrite'
    vim.api.nvim_create_autocmd('BufWriteCmd', {
      buffer   = buf,
      callback = function() require('mini.files').synchronize() end,
    })
  end,
})
-- Listing a directory is not an edit: without this :qa would ask to save it.
vim.api.nvim_create_autocmd('User', {
  pattern  = 'MiniFilesBufferUpdate',
  callback = function(args) vim.bo[args.data.buf_id].modified = false end,
})
