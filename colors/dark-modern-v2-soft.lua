-- ============================================================================
--  Dark Modern v2 Soft
--
--  To find the group behind a piece of text, put the cursor on it and run :Inspect.
-- ============================================================================

vim.cmd.highlight('clear')
vim.o.background  = 'dark'
vim.g.colors_name = 'dark-modern-v2-soft'

-- ─── Palette ────────────────────────────────────────────────────────────────
local c = {
  -- interface
  bg     = '#1E1F20',  -- editor background
  panel  = '#191A1B',  -- statusline, inactive tabs
  widget = '#141516',  -- floats, peek, completion menu
  line   = '#242526',  -- cursor line
  border = '#2A2B2C',
  fg     = '#CCCCCC',  -- text
  ui     = '#BFBFBF',  -- interface text
  muted  = '#8C8C8C',  -- secondary text
  accent = '#3994BC',
  link   = '#48A0C7',
  teal   = '#013232',  -- selected list item
  tab    = '#025656',  -- active tab
  cursor = '#52AD70',  -- cursor
  purple = '#9B02BE',  -- yanked text, current match

  -- syntax
  keyword  = '#569CD6',
  control  = '#C586C0',
  func     = '#DCDCAA',
  type     = '#4EC9B0',
  variable = '#9CDCFE',
  constant = '#4FC1FF',
  string   = '#CE9178',
  number   = '#B5CEA8',
  comment  = '#6A9955',
  escape   = '#D7BA7D',
  regexp   = '#D16969',
  plain    = '#D4D4D4',
  tagpunct = '#808080',

  -- state
  error   = '#F14C4C',
  warn    = '#CCA700',
  info    = '#3794FF',
  hint    = '#8C8C8C',
  added   = '#72C892',
  changed = '#0078D4',
  deleted = '#F28772',
}

-- Highlights have no alpha, so blend translucent colours over a background.
local function blend(color, alpha, under)
  local function rgb(hex) return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16) end
  local r1, g1, b1 = rgb(color)
  local r2, g2, b2 = rgb(under or c.bg)
  local function mix(a, b) return math.floor(a * alpha + b * (1 - alpha) + 0.5) end
  return ('#%02X%02X%02X'):format(mix(r1, r2), mix(g1, g2), mix(b1, b2))
end

local dim    = blend('#838485', 0.30)            -- indent guides
local frame  = blend(c.cursor, 0.50, c.widget)   -- dark green border of the floats
local groups = {
  -- ─── Editor ───────────────────────────────────────────────────────────────
  Normal       = { fg = c.fg, bg = c.bg },
  Cursor       = { fg = '#000000', bg = c.cursor },
  CursorLine   = { bg = c.line },
  CursorColumn = { bg = c.line },
  ColorColumn  = { bg = c.line },
  LineNr       = { fg = '#858889' },
  CursorLineNr = { fg = '#BBBEBF' },
  SignColumn   = { bg = c.bg },
  Folded       = { fg = c.muted, bg = blend('#276782', 0.30) },
  FoldColumn   = { fg = c.muted },
  NonText      = { fg = dim },
  Whitespace   = { fg = dim },
  SpecialKey   = { fg = dim },
  Conceal      = { fg = c.muted },
  Dimmed       = { fg = c.muted },
  Directory    = { fg = c.link },
  Title        = { fg = c.keyword, bold = true },
  MatchParen   = { bg = blend(c.accent, 0.33) },
  Visual       = { bg = blend('#276782', 0.87) },
  Search       = { fg = '#FF80AB', bg = blend('#96FFFF', 0.30) },   -- vim.searchHighlight*
  IncSearch    = { fg = '#FFFFFF', bg = c.purple },                  -- also the yank flash
  CurSearch    = { link = 'IncSearch' },
  WinSeparator = { fg = blend('#FFFFFF', 0.09) },
  QuickFixLine = { bg = c.teal },

  -- ─── Floats, menus, bars ──────────────────────────────────────────────────
  NormalFloat   = { fg = c.ui, bg = c.widget },
  FloatBorder   = { fg = frame, bg = c.widget },
  FloatTitle    = { fg = c.ui, bg = c.widget, bold = true },
  FloatFooter   = { fg = c.muted, bg = c.widget },
  Pmenu         = { fg = c.ui, bg = c.widget },
  PmenuSel      = { bg = blend('#FFFFFF', 0.15, c.widget) },
  PmenuMatch    = { fg = c.link, bold = true },
  PmenuMatchSel = { fg = c.link, bold = true },
  PmenuKind     = { fg = c.muted, bg = c.widget },
  PmenuExtra    = { fg = c.muted, bg = c.widget },
  PmenuBorder   = { link = 'FloatBorder' },
  PmenuSbar     = { bg = c.widget },
  PmenuThumb    = { bg = blend('#A8A9AA', 0.52) },
  WildMenu      = { link = 'PmenuSel' },
  StatusLine    = { fg = c.muted, bg = c.panel },
  StatusLineNC  = { fg = c.muted, bg = c.panel },
  WinBar        = { fg = c.muted, bg = c.bg },
  WinBarNC      = { fg = c.muted, bg = c.bg },
  TabLineFill   = { fg = c.muted, bg = c.panel },
  TabLine       = { fg = c.muted, bg = c.panel },
  TabLineSel    = { fg = '#EDEDED', bg = c.tab },

  -- mode blocks of lua/statusline.lua
  StatusModeNormal  = { fg = '#FFFFFF', bg = '#297AA0', bold = true },
  StatusModeInsert  = { fg = c.panel, bg = c.type, bold = true },
  StatusModeVisual  = { fg = c.panel, bg = c.escape, bold = true },
  StatusModeReplace = { fg = c.panel, bg = c.deleted, bold = true },
  StatusModeCommand = { fg = c.panel, bg = c.control, bold = true },

  -- ─── Messages, diagnostics, spelling ──────────────────────────────────────
  ErrorMsg   = { fg = c.error },
  WarningMsg = { fg = c.warn },
  ModeMsg    = { fg = c.ui },
  MoreMsg    = { fg = c.link },
  Question   = { fg = c.link },
  OkMsg      = { fg = c.added },

  DiagnosticError          = { fg = c.error },
  DiagnosticWarn           = { fg = c.warn },
  DiagnosticInfo           = { fg = c.info },
  DiagnosticHint           = { fg = c.hint },
  DiagnosticOk             = { fg = c.added },
  DiagnosticUnderlineError = { undercurl = true, sp = c.error },
  DiagnosticUnderlineWarn  = { undercurl = true, sp = c.warn },
  DiagnosticUnderlineInfo  = { undercurl = true, sp = c.info },
  DiagnosticUnderlineHint  = { undercurl = true, sp = c.hint },
  DiagnosticUnnecessary    = { fg = blend(c.fg, 0.60) },
  DiagnosticDeprecated     = { strikethrough = true },
  SpellBad                 = { undercurl = true, sp = c.info },
  SpellCap                 = { undercurl = true, sp = c.info },
  SpellLocal               = { undercurl = true, sp = c.info },
  SpellRare                = { undercurl = true, sp = c.info },

  -- ─── Diff and git ─────────────────────────────────────────────────────────
  DiffAdd     = { bg = blend('#347D39', 0.15) },
  DiffChange  = { bg = blend('#347D39', 0.15) },
  DiffText    = { bg = blend('#57AB5A', 0.30) },
  DiffTextAdd = { link = 'DiffText' },
  DiffDelete  = { fg = dim, bg = blend('#C93C37', 0.15) },
  Added       = { fg = c.added },
  Changed     = { fg = c.changed },
  Removed     = { fg = c.deleted },

  -- ─── Syntax: classic groups (treesitter captures link to them) ─────────────
  Comment      = { fg = c.comment },
  Constant     = { fg = c.constant },
  String       = { fg = c.string },
  Character    = { fg = c.string },
  Number       = { fg = c.number },
  Float        = { fg = c.number },
  Boolean      = { fg = c.keyword },
  Identifier   = { fg = c.variable },
  Function     = { fg = c.func },
  Statement    = { fg = c.keyword },
  Keyword      = { fg = c.keyword },
  Conditional  = { fg = c.control },
  Repeat       = { fg = c.control },
  Exception    = { fg = c.control },
  Label        = { fg = '#C8C8C8' },
  Operator     = { fg = c.plain },
  PreProc      = { fg = c.control },
  Type         = { fg = c.type },
  StorageClass = { fg = c.keyword },
  Structure    = { fg = c.keyword },
  Special      = { fg = c.escape },
  Delimiter    = { fg = c.plain },
  Underlined   = { fg = c.link, underline = true },
  Error        = { fg = '#F44747' },
  Todo         = { fg = c.info, bold = true },

  -- ─── Syntax: treesitter ───────────────────────────────────────────────────
  ['@variable']                    = { fg = c.variable },
  ['@variable.builtin']            = { fg = c.keyword },               -- this, self
  ['@property']                    = { fg = c.variable },
  ['@constant.builtin']            = { fg = c.keyword },               -- null, undefined, nil
  ['@module']                      = { fg = c.type },
  ['@module.builtin']              = { fg = c.type },
  ['@constructor']                 = { fg = c.type },
  ['@constructor.lua']             = { fg = c.plain },                 -- table braces
  ['@function.builtin']            = { fg = c.func },
  ['@attribute']                   = { fg = c.func },
  ['@attribute.builtin']           = { fg = c.func },
  ['@string.regexp']               = { fg = c.regexp },
  ['@string.escape']               = { fg = c.escape },
  ['@string.special.url']          = { underline = true },
  ['@type.builtin']                = { fg = c.type },
  ['@type.builtin.c']              = { fg = c.keyword },
  ['@type.builtin.cpp']            = { fg = c.keyword },
  ['@type.builtin.c_sharp']        = { fg = c.keyword },
  ['@keyword.conditional']         = { fg = c.control },
  ['@keyword.conditional.ternary'] = { fg = c.plain },
  ['@keyword.repeat']              = { fg = c.control },
  ['@keyword.return']              = { fg = c.control },
  ['@keyword.exception']           = { fg = c.control },
  ['@keyword.import']              = { fg = c.control },
  ['@keyword.coroutine']           = { fg = c.control },
  ['@keyword.directive']           = { fg = c.control },
  ['@keyword.operator']            = { fg = c.keyword },
  ['@punctuation.special']         = { fg = c.keyword },               -- ${ }
  ['@tag']                         = { fg = c.keyword },
  ['@tag.builtin']                 = { fg = c.keyword },
  ['@tag.tsx']                     = { fg = c.type },                  -- JSX components
  ['@tag.javascript']              = { fg = c.type },
  ['@tag.attribute']               = { fg = c.variable },
  ['@tag.delimiter']               = { fg = c.tagpunct },
  ['@tag.css']                     = { fg = c.escape },
  ['@type.css']                    = { fg = c.escape },
  ['@constant.css']                = { fg = c.escape },
  ['@property.yaml']               = { fg = c.keyword },
  ['@diff.plus']                   = { fg = c.number },
  ['@diff.minus']                  = { fg = c.string },
  ['@diff.delta']                  = { fg = c.keyword },

  ['@comment.todo']    = { fg = c.info, bold = true },
  ['@comment.note']    = { fg = c.info, bold = true },
  ['@comment.warning'] = { fg = c.warn, bold = true },
  ['@comment.error']   = { fg = c.error, bold = true },

  ['@markup.heading']        = { fg = c.keyword, bold = true },
  ['@markup.strong']         = { fg = c.keyword, bold = true },
  ['@markup.italic']         = { fg = c.control, italic = true },
  ['@markup.strikethrough']  = { strikethrough = true },
  ['@markup.raw']            = { fg = c.string },
  ['@markup.raw.block']      = { fg = c.fg },
  ['@markup.link']           = { fg = c.link },
  ['@markup.link.label']     = { fg = c.link },
  ['@markup.link.url']       = { fg = c.link, underline = true },
  ['@markup.list']           = { fg = '#6796E6' },
  ['@markup.list.checked']   = { fg = c.added },
  ['@markup.list.unchecked'] = { fg = c.muted },
  ['@markup.quote']          = { fg = c.comment },

  -- ─── Syntax: LSP semantic tokens ──────────────────────────────────────────
  ['@lsp.type.variable']             = { fg = c.variable },
  ['@lsp.type.parameter']            = { fg = c.variable },
  ['@lsp.type.property']             = { fg = c.variable },
  ['@lsp.type.enumMember']           = { fg = c.constant },
  ['@lsp.type.namespace']            = { fg = c.type },
  ['@lsp.type.comment']              = {},                               -- keep TODO colours
  ['@lsp.typemod.variable.readonly'] = { fg = c.constant },
  ['@lsp.typemod.property.readonly'] = { fg = c.constant },

  -- ─── LSP and plugins ──────────────────────────────────────────────────────
  LspReferenceText            = { bg = blend('#276782', 0.31) },
  LspReferenceRead            = { bg = blend('#276782', 0.31) },
  LspReferenceWrite           = { bg = blend('#276782', 0.50) },
  LspSignatureActiveParameter = { fg = c.link, bold = true },
  LspInlayHint                = { fg = c.muted },
  LspCodeLens                 = { fg = c.muted },
  GitSignsCurrentLineBlame    = { fg = c.muted },
  MiniFilesCursorLine         = { bg = c.teal },
  MiniFilesTitleFocused       = { fg = '#EDEDED', bg = c.widget, bold = true },

  FzfLuaNormal = { link = 'NormalFloat' },
  FzfLuaBorder = { link = 'FloatBorder' },

  GlancePreviewNormal       = { bg = c.widget },
  GlancePreviewSignColumn   = { bg = c.widget },
  GlancePreviewFoldColumn   = { bg = c.widget },
  GlancePreviewEndOfBuffer  = { fg = c.widget, bg = c.widget },
  GlancePreviewCursorLine   = { bg = c.line },
  GlancePreviewBorderBottom = { link = 'FloatBorder' },
  GlanceListNormal          = { fg = c.fg, bg = c.widget },
  GlanceListEndOfBuffer     = { fg = c.widget, bg = c.widget },
  GlanceListCursorLine      = { bg = c.line },
  GlanceListBorderBottom    = { link = 'FloatBorder' },
  GlanceWinBarFilename      = { fg = c.fg, bg = c.border },
  GlanceWinBarFilepath      = { fg = c.muted, bg = c.border },
  GlanceWinBarTitle         = { fg = c.fg, bg = c.border },
  GlanceBorderTop           = { link = 'FloatBorder' },
}

for name, hl in pairs(groups) do
  vim.api.nvim_set_hl(0, name, hl)
end

-- No vim.g.terminal_color_*: programs in :terminal get the host terminal's palette.
