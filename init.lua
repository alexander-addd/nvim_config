-- ============================================================================
--  Neovim configuration
--
--  Layout:
--    init.lua            you are here
--    lua/options.lua     vim.opt
--    lua/keymaps.lua     non-leader keymaps (Ctrl+hjkl, [d/]d, gh/gl, Y, …)
--    lua/autocmds.lua    highlight-on-yank, format-on-save, last-cursor, …
--    lua/session.lua     open buffers come back in the same directory
--    lua/plugins/        one file per topic, all installed via vim.pack
-- ============================================================================

vim.g.mapleader      = ' '
vim.g.maplocalleader = ' '

require('options')
require('keymaps')
require('autocmds')
require('session')
require('plugins')
