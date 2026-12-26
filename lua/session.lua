-- ============================================================================
--  One session per directory: plain `nvim` brings back the buffers, windows and
--  tabs that were open there.  Built on :mksession.
--
--  `nvim <file>`, `git commit`, git difftool and the like neither load nor save it.
-- ============================================================================

local dir  = vim.fn.stdpath('state') .. '/sessions'
local path = dir .. '/' .. vim.fn.getcwd():gsub('[/\\:]', '%%') .. '.vim'

-- :restart drops the file arguments, so whether to save survives it in the
-- session itself: 'globals' keeps g: variables that start with a capital.
vim.opt.sessionoptions = { 'buffers', 'curdir', 'tabpages', 'winsize', 'globals' }

local group = vim.api.nvim_create_augroup('user-session', { clear = true })

vim.api.nvim_create_autocmd('VimEnter', {
  group    = group,
  nested   = true,                             -- the restored files need their FileType, LSP, …
  callback = function()
    if vim.v.startreason == 'restart' then return end
    local args = vim.tbl_filter(function(arg) return arg ~= '--embed' end, vim.list_slice(vim.v.argv, 2))
    vim.g.SessionSave = #args == 0 and #vim.api.nvim_list_uis() > 0 and 1 or 0
    if vim.g.SessionSave == 1 and vim.uv.fs_stat(path) then
      vim.cmd('silent! source ' .. vim.fn.fnameescape(path))
      -- files that are gone since then, e.g. after switching the branch
      for _, buf in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
        if buf.name ~= '' and not vim.uv.fs_stat(buf.name) then vim.cmd.bdelete(buf.bufnr) end
      end
    end
  end,
})

vim.api.nvim_create_autocmd('VimLeavePre', {
  group    = group,
  callback = function()
    if vim.g.SessionSave ~= 1 then return end
    local files = 0
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      local name = vim.api.nvim_buf_get_name(buf)
      if vim.bo[buf].buflisted and (vim.bo[buf].buftype ~= '' or name:find('^%a+://')) then
        vim.bo[buf].buflisted = false          -- old versions from a diff, terminals
      elseif vim.bo[buf].buflisted and name ~= '' then
        files = files + 1
      end
    end
    if files == 0 then return vim.fn.delete(path) end
    vim.fn.mkdir(dir, 'p')
    vim.cmd('mksession! ' .. vim.fn.fnameescape(path))
  end,
})
