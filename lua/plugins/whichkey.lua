-- ============================================================================
--  Leader tree.  Top-level keys first, then one block per group.
--  <leader>m is markdown-only: after/ftplugin/markdown.lua.
-- ============================================================================

local wk = require("which-key")
local fzf = require("fzf-lua")
local gs = require("gitsigns")
local float = require("float")
local tabline = require("tabline")

wk.setup({
  preset = "modern",
  delay = 0,
  sort = { "alphanum" },
})

-- ─── helpers ────────────────────────────────────────────────────────────────
local trash = vim.fn.stdpath("data") .. "/mini.files/trash"
local before_trash

-- Reopens the last visited directory with its cursor and expanded folders;
-- cwd on the first call, when get_latest_path() is nil.
local function explorer()
  local mf = require("mini.files")
  local path = mf.get_latest_path()
  mf.open(path == trash and before_trash or path)
end

-- <leader>e still returns to the directory visited before the trash.
local function explorer_trash()
  if vim.fn.isdirectory(trash) == 0 then
    return vim.notify("Trash is empty")
  end
  local mf = require("mini.files")
  local path = mf.get_latest_path()
  if path ~= trash then
    before_trash = path or vim.fn.getcwd()
  end
  mf.open(trash, false)
end

local function explorer_reveal()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" or vim.fn.filereadable(path) == 0 then
    path = vim.fn.getcwd()
  end
  require("mini.files").open(path)
end

local function new_file()
  vim.ui.input({ prompt = "New file: " }, function(name)
    if name and name ~= "" then
      vim.cmd("edit " .. vim.fn.fnameescape(name))
      vim.cmd("write")
    end
  end)
end

-- Unsaved changes go to the new file.
local function rename_file()
  local buf, old = vim.api.nvim_get_current_buf(), vim.api.nvim_buf_get_name(0)
  vim.ui.input({ prompt = "Rename / move to: ", default = old, completion = "file" }, function(new)
    if not new or new == "" then
      return
    end
    new = vim.fn.fnamemodify(new, ":p")
    if new == old then
      return
    end
    vim.fn.mkdir(vim.fs.dirname(new), "p")
    vim.cmd("saveas " .. vim.fn.fnameescape(new))
    -- Still the old name: overwriting an existing file was declined.
    if vim.api.nvim_buf_get_name(buf) == old then
      return
    end
    vim.fn.delete(old)
    vim.cmd("silent! bdelete! " .. vim.fn.fnameescape(old))
  end)
end

local function delete_file()
  local path = vim.api.nvim_buf_get_name(0)
  if vim.fn.confirm("Delete " .. path .. "?", "&Yes\n&No", 2) == 1 then
    vim.fn.delete(path)
    vim.cmd("bdelete!")
  end
end

local function copy_relative_path()
  local path = vim.fn.expand("%:.")
  vim.fn.setreg("+", path)
  vim.notify("Copied " .. path)
end

local function toggle_autoformat()
  vim.g.disable_autoformat = not vim.g.disable_autoformat
  vim.notify("Autoformat " .. (vim.g.disable_autoformat and "OFF" or "ON"))
end

local function toggle_diagnostics()
  if vim.fn.getqflist({ winid = 0 }).winid ~= 0 then
    vim.cmd.cclose()
  else
    vim.diagnostic.setqflist({ title = "Diagnostics" })
  end
end

local function toggle_inline_diagnostics()
  local on = not vim.diagnostic.config().virtual_text
  vim.diagnostic.config({ virtual_text = on })
  vim.notify("Inline diagnostics " .. (on and "ON" or "OFF"))
end

local function code_action(kind, apply)
  return function()
    vim.lsp.buf.code_action({ context = { only = { kind } }, apply = apply })
  end
end

local function visual_range()
  return { vim.fn.line("v"), vim.fn.line(".") }
end

wk.add({
  -- ── Top level ─────────────────────────────────────────────────────────
  { "<leader>|",       "<cmd>vsplit<cr>",              desc = "Vertical split" },
  { "<leader>-",       "<cmd>split<cr>",               desc = "Horizontal split" },
  { "<leader><space>", fzf.buffers,                    desc = "Buffers" },
  { "<leader>p",       fzf.files,                      desc = "Find files" },
  { "<leader>P",       fzf.commands,                   desc = "Commands" },
  { "<leader>/",       fzf.lgrep_curbuf,               desc = "Find in current buffer" },
  { "<leader>s",       fzf.lsp_document_symbols,       desc = "Symbols in file" },
  { "<leader>S",       fzf.lsp_live_workspace_symbols, desc = "Symbols in project" },
  { "<leader>e",       explorer,                       desc = "Explorer (last directory)" },
  { "<leader>r",       explorer_reveal,                desc = "Explorer (current file)" },
  { "<leader>E",       float.yazi,                     desc = "Yazi (last directory)" },
  {
    "<leader>R",
    function()
      float.yazi(vim.api.nvim_buf_get_name(0))
    end,
    desc = "Yazi (current file)",
  },
  { "<leader>z",  require("zen").toggle, desc = "Zen mode" },

  -- ── f  Find ───────────────────────────────────────────────────────────
  { "<leader>f",  group = "Find" },
  { "<leader>ff", fzf.live_grep,         desc = "Find in files (text -- *.ts filters by glob)" },
  {
    "<leader>fk",
    function()
      fzf.live_grep({ resume = true })
    end,
    desc = "Resume last search",
  },
  {
    "<leader>ff",
    function()
      local utils = require("fzf-lua.utils")
      fzf.live_grep({ search = utils.rg_escape(utils.get_visual_selection()), no_esc = true })
    end,
    mode = "x",
    desc = "Find the selection in files",
  },
  { "<leader>fr", fzf.oldfiles,       desc = "Recent files" },
  { "<leader>fq", fzf.quickfix_stack, desc = "Quickfix lists" },
  { "<leader>fh", fzf.helptags,       desc = "Help" },
  { "<leader>fo", fzf.builtin,        desc = "All pickers" },

  -- ── b  Buffers ────────────────────────────────────────────────────────
  { "<leader>b",  group = "Buffers" },
  { "<leader>bk", "<cmd>bdelete<cr>", desc = "Close buffer" },
  {
    "<leader>bo",
    function()
      tabline.close("others")
    end,
    desc = "Close others",
  },
  {
    "<leader>br",
    function()
      tabline.close("right")
    end,
    desc = "Close to the right",
  },
  {
    "<leader>bl",
    function()
      tabline.close("left")
    end,
    desc = "Close to the left",
  },
  { "<leader>bp", tabline.toggle_pin,           desc = "Pin / unpin" },

  -- ── F  File ───────────────────────────────────────────────────────────
  { "<leader>F",  group = "File" },
  { "<leader>Fn", new_file,                     desc = "New file" },
  { "<leader>Fr", rename_file,                  desc = "Rename / move file" },
  { "<leader>Fd", delete_file,                  desc = "Delete file" },
  { "<leader>Fc", copy_relative_path,           desc = "Copy relative path" },
  { "<leader>Ft", explorer_trash,               desc = "Trash (files deleted in the explorer)" },

  -- ── j  Terminal ───────────────────────────────────────────────────────
  { "<leader>j",  group = "Terminal" },
  { "<leader>jj", float.terminal,               desc = "Floating terminal" },
  { "<leader>jl", float.list,                   desc = "Running floats" },

  -- ── g  Git ────────────────────────────────────────────────────────────
  { "<leader>g",  group = "Git" },
  { "<leader>gg", float.lazygit,                desc = "Lazygit" },
  { "<leader>gb", gs.toggle_current_line_blame, desc = "Toggle line blame" },
  {
    "<leader>gB",
    function()
      gs.blame_line({ full = true })
    end,
    desc = "Blame popup",
  },
  { "<leader>ga", gs.blame,         desc = "Blame file (annotate)" },
  {
    "<leader>gr",
    function()
      float.review()
    end,
    desc = "Review changes (before / after)",
  },
  {
    "<leader>gq",
    function()
      require("changes").open()
    end,
    desc = "Changed files in quickfix",
  },
  {
    "<leader>gQ",
    function()
      gs.setqflist("all")
    end,
    desc = "Every hunk in quickfix",
  },
  { "<leader>gc", fzf.git_commits,  desc = "Commits (Enter: before / after)" },
  { "<leader>gh", fzf.git_bcommits, desc = "File history" },
  {
    "<leader>gC",
    function()
      require("changes").diff()
    end,
    desc = "Diff file (toggle)",
  },
  {
    "<leader>gP",
    function()
      require("changes").diff("~")
    end,
    desc = "Diff file with previous commit",
  },
  { "<leader>gp", gs.preview_hunk,       desc = "Preview hunk" },
  { "<leader>gs", gs.stage_hunk,         desc = "Stage / unstage hunk" },
  { "<leader>gS", gs.stage_buffer,       desc = "Stage file" },
  { "<leader>gU", gs.reset_buffer_index, desc = "Unstage file" },
  { "<leader>gd", gs.reset_hunk,         desc = "Discard hunk" },
  { "<leader>gD", gs.reset_buffer,       desc = "Discard all changes in file" },
  {
    "<leader>gs",
    function()
      gs.stage_hunk(visual_range())
    end,
    mode = "x",
    desc = "Stage selected lines",
  },
  {
    "<leader>gd",
    function()
      gs.reset_hunk(visual_range())
    end,
    mode = "x",
    desc = "Discard selected lines",
  },

  -- ── c  Code ───────────────────────────────────────────────────────────
  { "<leader>c",  group = "Code" },
  { "<leader>ca", vim.lsp.buf.code_action,                     desc = "Code action" },
  { "<leader>cA", code_action("source"),                       desc = "Source action" },
  { "<leader>co", code_action("source.organizeImports", true), desc = "Organize imports" },
  { "<leader>cr", vim.lsp.buf.rename,                          desc = "Rename symbol" },
  {
    "<leader>cf",
    function()
      require("conform").format({ lsp_format = "fallback" })
    end,
    desc = "Format file",
  },
  { "<leader>cF", toggle_autoformat,         desc = "Toggle format on save" },

  -- ── x  Errors ─────────────────────────────────────────────────────────
  { "<leader>x",  group = "Errors" },
  { "<leader>xj", toggle_diagnostics,        desc = "Toggle error list" },
  { "<leader>xl", toggle_inline_diagnostics, desc = "Toggle inline errors" },

  -- ── w  Window ─────────────────────────────────────────────────────────
  { "<leader>w",  group = "Window" },
  { "<leader>ww", "<cmd>set wrap!<cr>",      desc = "Toggle word wrap" },
  { "<leader>wm", "<cmd>only<cr>",           desc = "Close other windows" },
  { "<leader>w=", "<C-w>=",                  desc = "Even window sizes" },
})
