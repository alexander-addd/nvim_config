-- ============================================================================
--  Options
-- ============================================================================

local opt = vim.opt

-- ─── Display / lines ────────────────────────────────────────────────────────
opt.number         = true
opt.relativenumber = true
opt.cursorline     = true
opt.scrolloff      = 8
opt.sidescrolloff  = 8
opt.signcolumn     = 'yes'
opt.colorcolumn    = '120'
opt.wrap           = false
opt.linebreak      = true
opt.list           = true
opt.listchars      = { trail = '·', tab = '  ', nbsp = '␣' }
opt.fillchars:append({ eob = ' ' })

-- ─── Indentation ────────────────────────────────────────────────────────────
opt.tabstop     = 2
opt.shiftwidth  = 2
opt.softtabstop = 2
opt.expandtab   = true
opt.smartindent = true
opt.autoindent  = true

-- ─── Search ─────────────────────────────────────────────────────────────────
opt.hlsearch   = true
opt.incsearch  = true
opt.ignorecase = true
opt.smartcase  = true

-- ─── Clipboard ──────────────────────────────────────────────────────────────
-- Yanks stay inside Neovim; "* and "+ reach the system clipboard.
opt.clipboard = ''

-- ─── Splits ─────────────────────────────────────────────────────────────────
opt.splitbelow = true
opt.splitright = true

-- ─── UI feel ────────────────────────────────────────────────────────────────
opt.termguicolors = true
opt.mouse         = 'a'
opt.showmode      = false                    -- the statusline renders the mode
opt.updatetime    = 200                      -- gitsigns + CursorHold
opt.timeoutlen    = 300                      -- which-key trigger window
opt.cmdheight     = 1
opt.pumheight     = 12
opt.laststatus    = 3                        -- single global statusline
opt.winminwidth   = 5
opt.winborder     = 'rounded'                -- default border of every float
opt.confirm       = true                     -- ask before discarding changes

opt.guicursor = {
  'n-v-c-sm:block-Cursor',
  'i-ci-ve:ver25-Cursor',
  'r-cr-o:hor20-Cursor',
}

opt.foldenable     = false
opt.foldlevel      = 99
opt.foldlevelstart = 99

-- ─── Files ──────────────────────────────────────────────────────────────────
opt.swapfile = false
opt.backup   = false
opt.undofile = true
opt.undodir  = vim.fn.stdpath('state') .. '/undo'

opt.wildignore:append({
  '*/node_modules/*', '*/dist/*', '*/.git/*', '*/.vscode/*',
})

-- ─── Window title ───────────────────────────────────────────────────────────
opt.title = true

opt.shortmess:append('c')                    -- no completion messages

-- ─── Performance ────────────────────────────────────────────────────────────
opt.synmaxcol = 300

-- ─── netrw — superseded by the built-in directory browser (:h dir) ──────────
vim.g.loaded_netrw       = 1
vim.g.loaded_netrwPlugin = 1
