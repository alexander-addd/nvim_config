-- ============================================================================
--  Plugin manager — Neovim's built-in vim.pack.
--
--  Every plugin is listed once below; per-topic configuration lives in the
--  sibling files (ui.lua, lsp.lua, …) and is loaded after vim.pack.add
--  has put them on the runtimepath.
--
--  Update: :packupdate (then :w to confirm).  Remove: delete the line here,
--  :restart, then :packdel <name>.
-- ============================================================================

-- ─── Build hooks — must exist before vim.pack.add, which fires PackChanged ──
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("user-pack-hooks", { clear = true }),
  callback = function(ev)
    -- Parsers have to match the plugin's revision.
    if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      require("nvim-treesitter").update()
    end
  end,
})

vim.pack.add({
  -- ── Icons ───────────────────────────────────────────────────────────────
  { src = "https://github.com/nvim-mini/mini.icons" },

  -- ── Picker & menus ──────────────────────────────────────────────────────
  { src = "https://github.com/ibhagwan/fzf-lua" },
  { src = "https://github.com/folke/which-key.nvim" },

  -- ── LSP / Mason ─────────────────────────────────────────────────────────
  { src = "https://github.com/mason-org/mason.nvim" },
  -- nvim-lspconfig is shipped *only* for its per-server defaults
  -- (filetypes / cmd / root_dir) in lsp/*.lua that vim.lsp.enable consumes.
  { src = "https://github.com/neovim/nvim-lspconfig" },
  { src = "https://github.com/DNLHC/glance.nvim" },

  -- ── Treesitter (parsers + queries; the engine is built in) ───────────────
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },

  -- ── Editing ─────────────────────────────────────────────────────────────
  { src = "https://github.com/nvim-mini/mini.surround" },
  { src = "https://github.com/nvim-mini/mini.pairs" },
  { src = "https://github.com/nvim-mini/mini.files" },
  { src = "https://github.com/stevearc/conform.nvim" },

  -- ── Git ─────────────────────────────────────────────────────────────────
  { src = "https://github.com/lewis6991/gitsigns.nvim" },

  -- ── Zen ─────────────────────────────────────────────────────────────────
  { src = "https://github.com/shortcuts/no-neck-pain.nvim" },
})

-- ─── Load topic modules in a dependency-aware order ─────────────────────────
-- ui:        theme first so colours apply asap
-- picker:    before lsp/whichkey, they reference fzf-lua
-- lsp:       sets up mason; treesitter then hooks into the same registry
-- peek:      the gp* keys in lsp open it
-- completion: after editing, its <CR> mapping wraps the one from mini.pairs
-- whichkey:  last; references everything above
require("plugins.ui")
require("plugins.picker")
require("plugins.lsp")
require("plugins.peek")
require("plugins.treesitter")
require("plugins.editing")
require("completion")
require("plugins.git")
require("plugins.files")
require("plugins.whichkey")
