-- ============================================================================
--  Zen / NoNeckPain helpers
--
--  Encapsulates the no-neck-pain default-width heuristic + live width
--  adjustments so ui.lua / whichkey.lua / keymaps.lua all share one source
--  of truth.
--
--  The default width is recomputed every time you toggle Zen on, using the
--  current `vim.o.columns` — this is how moving the terminal between
--  monitors automatically picks the right centered width without a config
--  change. Manual +/- adjustments stick until you call `reset()` (or
--  restart nvim).
-- ============================================================================

local M = {}

-- ─── Default width tiers, keyed by current terminal width ──────────────────
-- Tweak the thresholds / widths to taste — these are the values I'd start
-- with for the typical "Dark Modern + 120 colorcolumn + JetBrains Mono"
-- setup. Anything below ~140 cols just centers as much as it can without
-- starving the main buffer.
function M.default_width()
  local cols = vim.o.columns
  if cols >= 240 then return 200 end                 -- 6K / ultrawide
  if cols >= 200 then return 170 end                 -- big external monitor
  if cols >= 160 then return 140 end                 -- 16" laptop, full width
  if cols >= 130 then return 120 end                 -- 14" laptop
  return math.max(80, cols - 20)                     -- small / split panes
end

-- ─── Per-session width state ───────────────────────────────────────────────
-- `nil` means "haven't decided yet — use the default on next toggle".
-- Manual adjustments populate it; `reset()` clears back to the default.
local current = nil
local STEP = 10                                       -- columns per +/- press
local MIN_WIDTH = 40

local function apply()
  pcall(vim.cmd, 'NoNeckPainResize ' .. tostring(current))
end

-- ─── Public API ────────────────────────────────────────────────────────────

-- Toggle Zen on/off. When turning on, picks a width matching the current
-- terminal size (overriding any stale value from a previous monitor).
function M.toggle()
  current = M.default_width()                         -- always fresh on toggle
  vim.cmd('NoNeckPain')
  vim.schedule(apply)                                 -- resize after the toggle settles
end

function M.widen()
  current = (current or M.default_width()) + STEP
  apply()
end

function M.narrow()
  current = math.max(MIN_WIDTH, (current or M.default_width()) - STEP)
  apply()
end

function M.reset()
  current = M.default_width()
  apply()
  vim.notify('Zen width reset to ' .. tostring(current) .. ' cols')
end

-- Set an explicit width. Used by ui.lua at setup time and available for
-- the user from the cmdline: `:lua require('zen').set(160)`
function M.set(width)
  current = math.max(MIN_WIDTH, width)
  apply()
end

return M
