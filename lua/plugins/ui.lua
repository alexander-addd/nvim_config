-- ============================================================================
--  UI — theme, icons, statusline, buffer tabs, Zen mode
-- ============================================================================

-- ─── Theme — colors/dark-modern-v2-soft.lua ─────────────────────────────────
vim.cmd.colorscheme('dark-modern-v2-soft')

-- ─── Icons  (mini.icons registers itself as the devicons provider) ─────────
require('mini.icons').setup({ style = 'glyph' })
MiniIcons.mock_nvim_web_devicons()

-- ─── Statusline + buffer tabs (native; after the theme so colours apply) ───
require('statusline')
require('tabline')

-- ─── Zen / centred buffer  (<leader>z / <C-z>) ─────────────────────────────
-- Default width is computed from the current terminal width so moving the
-- terminal between monitors auto-picks a sensible value. See lua/zen.lua
-- for the tiers.
require('no-neck-pain').setup({
  width = require('zen').default_width(),
  autocmds = {
    enableOnVimEnter             = false,
    skipEnteringNoNeckPainBuffer = true,
  },
  buffers = {
    setNames = true,
    colors   = { blend = -0.1 },
  },
})
