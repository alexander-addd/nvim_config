-- ============================================================================
--  Git — gitsigns (hunks, blame).  Lazygit lives in lua/float.lua.
-- ============================================================================

require('gitsigns').setup({
  signs              = {
    add          = { text = '▎' },
    change       = { text = '▎' },
    delete       = { text = '▁' },               -- below this line
    topdelete    = { text = '▔' },               -- above the first line
    changedelete = { text = '▎' },
    untracked    = { text = '▎' },
  },
  signcolumn         = true,
  current_line_blame = false,                    -- toggled via <leader>gb

  on_attach = function(buf)
    local gs = require('gitsigns')

    local function m(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buf = buf, desc = desc })
    end

    -- [c / ]c  →  prev / next hunk
    m('n', ']c', function()
      if vim.wo.diff then
        vim.cmd.normal({ ']c', bang = true }); return
      end
      gs.nav_hunk('next')
    end, 'Next git change')

    m('n', '[c', function()
      if vim.wo.diff then
        vim.cmd.normal({ '[c', bang = true }); return
      end
      gs.nav_hunk('prev')
    end, 'Prev git change')

    -- [C / ]C — first / last hunk; during a multicursor session, the built-in
    -- jump to the previous / next cursor
    local cursors = vim.api.nvim_create_namespace('nvim.multicursor')
    local function hunk_or_cursor(lhs, target)
      return function()
        if #vim.api.nvim_buf_get_extmarks(buf, cursors, 0, -1, { limit = 1 }) > 0 then
          vim.cmd.normal({ vim.v.count1 .. lhs, bang = true })
        else
          gs.nav_hunk(target)
        end
      end
    end
    m('n', ']C', hunk_or_cursor(']C', 'last'),  'Last git change / next cursor')
    m('n', '[C', hunk_or_cursor('[C', 'first'), 'First git change / previous cursor')

    -- ih text-object for hunks (e.g. `vih`, `dih`)
    m({ 'o', 'x' }, 'ih', ':<C-U>Gitsigns select_hunk<cr>', 'Inner hunk')
  end,
})
