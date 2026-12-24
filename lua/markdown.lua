-- ============================================================================
--  Markdown reading.  The buffer renders itself (after/ftplugin/markdown.lua);
--  <leader>mp / Cmd+E opens a browser preview built by pandoc.
-- ============================================================================

local M = {}

function M.toggle_raw()
  vim.wo.conceallevel = vim.wo.conceallevel == 0 and 2 or 0
end

-- Renders the buffer as it is now, saved or not. Run it again to refresh.
function M.preview()
  if vim.fn.executable('pandoc') == 0 then return vim.notify('pandoc is missing: brew install pandoc', vim.log.levels.ERROR) end

  local name = vim.api.nvim_buf_get_name(0)
  local out  = ('%s/preview-%s.html'):format(vim.fn.stdpath('cache'), vim.fn.sha256(name):sub(1, 12))
  vim.system({
    'pandoc', '--from=gfm', '--to=html5', '--standalone', '--embed-resources',
    '--syntax-highlighting=breezedark',
    '--metadata=pagetitle:' .. vim.fs.basename(name),
    '--css=' .. vim.fn.stdpath('config') .. '/assets/markdown.css',
    '--resource-path=' .. vim.fs.dirname(name),        -- relative images
    '--output=' .. out,
  }, { stdin = vim.api.nvim_buf_get_lines(0, 0, -1, false) }, vim.schedule_wrap(function(result)
    if result.code ~= 0 then return vim.notify('pandoc: ' .. result.stderr, vim.log.levels.ERROR) end
    vim.ui.open(out)
  end))
end

return M
