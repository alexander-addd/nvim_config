# Neovim config

A small Neovim configuration that prefers built-in features over plugins.

## First launch

Requires Neovim 0.13+. `vim.pack` clones every plugin and Mason queues every LSP and
formatter. Expect 1–3 minutes the first time. Useful checks while you
wait:

- `:Mason` — see install progress
- `:checkhealth vim.pack` — confirm plugin install
- `:checkhealth vim.lsp` — confirm LSPs are coming up

Once Mason finishes, open a `.ts` / `.go` / `.lua` file and `:checkhealth
vim.lsp` should show the matching server attached.

## What's where

| Path                                | What lives there                                                |
| ----------------------------------- | --------------------------------------------------------------- |
| `init.lua`                          | Tiny bootstrap — loads everything below                         |
| `lua/options.lua`                   | `vim.opt`                                                       |
| `lua/keymaps.lua`                   | Non-leader keymaps (Ctrl+hjkl, `[d`/`]d`, `gh`/`gl`, `Y`, …)    |
| `lua/autocmds.lua`                  | Highlight-on-yank, format-on-save, indent guides, `:` suggestions |
| `lua/completion.lua`                | Native `'autocomplete'` + LSP completion + signature help       |
| `lua/statusline.lua`                | Native `'statusline'`                                           |
| `lua/tabline.lua`                   | Buffer tabs on the native `'tabline'` (pin, close others/left/right) |
| `lua/changes.lua`                   | Changed files in quickfix, before / after of the current file   |
| `lua/session.lua`                   | Open buffers come back on the next `nvim` in the same directory |
| `lua/float.lua`                     | Shell, lazygit, Yazi and git difftool in a floating `:terminal` |
| `lua/markdown.lua`                  | Markdown browser preview (pandoc) and raw/rendered toggle       |
| `lua/zen.lua`                       | Zen width that follows the terminal size                        |
| `lua/plugins/init.lua`              | Single `vim.pack.add({…})` for every plugin                     |
| `lua/plugins/ui.lua`                | Theme, icons, Zen mode                                          |
| `lua/plugins/picker.lua`            | `fzf-lua` defaults                                              |
| `lua/plugins/lsp.lua`               | Mason + `vim.lsp.config` + LspAttach keymaps + diagnostic style |
| `lua/plugins/peek.lua`              | `glance.nvim`: peek window for LSP locations                    |
| `lua/plugins/treesitter.lua`        | `nvim-treesitter` (main) + per-buffer enable                    |
| `lua/plugins/editing.lua`           | `mini.surround` / `mini.pairs` / `conform.nvim`                 |
| `lua/plugins/git.lua`               | `gitsigns.nvim`                                                 |
| `lua/plugins/files.lua`             | `mini.files`                                                    |
| `lua/plugins/whichkey.lua`          | The whole `<leader>` tree                                       |
| `colors/dark-modern-v2-soft.lua`    | Theme; `:Inspect` names the group under the cursor              |
| `after/ftplugin/markdown.lua`       | Rendered view and keys of markdown buffers                      |
| `assets/markdown.css`               | Style of the browser preview                                    |

## Leader menu (Space)

| Key              | Action                                                             |
| ---------------- | ------------------------------------------------------------------ |
| `<Space>`        | Buffers                                                            |
| `\|` / `-`       | Vertical / horizontal split                                        |
| `p` / `P`        | Find files / commands                                              |
| `/`              | Find in current buffer                                             |
| `s` / `S`        | Symbols in file / in project                                       |
| `e` / `r`        | Explorer (mini.files): last directory / current file               |
| `E` / `R`        | Yazi: last directory / current file                                |
| `z`              | Zen mode                                                           |
| `f …`            | Find: `f` in files (`text -- *.ts` filters by glob), `k` resume, `r` recent files, `q` quickfix lists, `h` help, `o` all pickers. In visual mode `f` searches the selection |
| `b …`            | Buffers: `k` close, `o` `r` `l` close others / right / left, `p` pin |
| `F …`            | File: `n` new, `r` rename or move, `d` move to the macOS Trash (the explorer does the same), `c` copy path, `t` open it |
| `j …`            | Terminal: `j` floating terminal (`<C-\>` hides and shows it), `l` list of running floats |
| `g …`            | Git: `g` lazygit, `r` review changes, `q` changed files in quickfix (`Q` every hunk), `C` diff file, `c` commits, `h` file history, `a` blame file, `s` stage / unstage hunk, `d` discard, `p` preview |
| `c …`            | Code: `a` action, `r` rename, `o` organize imports, `f` format     |
| `x …`            | Errors: `j` list, `l` inline (`]d` / `[d` jump between them)       |
| `m …`            | Markdown buffers only: `p` browser preview (Cmd+E), `r` raw markup |
| `w …`            | Window: `w` wrap, `m` close others, `=` even sizes                 |

## Code navigation

| Key                   | Action                                                         |
| --------------------- | -------------------------------------------------------------- |
| `gd` / `gD`           | Definition / in a split                                        |
| `gr` / `gR`           | References: picker / quickfix (`]q` `[q` to walk)              |
| `gI` / `gH`           | Implementation / incoming calls                                |
| `gpd` `gpr` `gpt` `gpi` | Peek inside the window, grouped by file (glance.nvim). List: `J` / `K` next / previous file, `<Tab>` / `<S-Tab>` next / previous result, `l` / `h` unfold / fold. `<C-l>` list ↔ code, `<CR>` open, `q` close. `gd` `gr` `gI` in the code show their result in the same peek |
| `gph`                 | Peek incoming calls (picker)                                   |
| `<C-l>` in any picker | Move into the preview: `<C-l>` back to the list, `<CR>` open the file at the cursor, `q` close |
| `K`                   | Hover                                                          |
| `<C-o>` / `<C-i>`     | Back / forward (also Cmd+[ / Cmd+])                            |

## Reviewing changes

**In the editor.** `<leader>gq` lists the changed files in quickfix, new ones included.
`]q` / `[q` go through the files, `]c` / `[c` through the changes, `<leader>gp` shows the old
lines, `<leader>gC` toggles the old version of the whole file next to it.

**In a separate window.** `<leader>gr` shows every changed file before / after; `<CR>` on a commit in `<leader>gc`
shows that commit the same way. `]q` / `[q` switch files, `]c` / `[c` changes, `:qa` closes.
`<C-\>` hides the window and shows it again; it works for lazygit and yazi too.
`<leader>jl` lists the hidden ones.
Save edits before hiding a review: quitting Neovim also ends hidden programs, without asking.
Untracked files are not included; lazygit (`<leader>gg`) lists them.

It is `git difftool -d` with the built-in `nvim.difftool`, so it also works from a terminal
(`git difftool -d main`). It needs this once per machine:

```sh
git config --global diff.tool nvim
git config --global difftool.nvim.cmd 'nvim -c "packadd nvim.difftool" -c "DiffTool $LOCAL $REMOTE"'
```

## Sessions

Plain `nvim` reopens the buffers, splits and tabs that were open in that directory.
`nvim <file>` starts clean and leaves the saved session alone. `nvim +enew` starts clean
without a file. Sessions are in `~/.local/state/nvim/sessions`.

## Adding a language

1. **Server** — add a line to `servers` in `lua/plugins/lsp.lua`: lspconfig name = Mason
   package. Names: `:h lspconfig-all` and `:Mason`. Use `false` when the binary is not from Mason.
2. **Settings** (optional) — `vim.lsp.config('<server>', { settings = { … } })` in the same file.
3. **Highlighting** — add the parser to `parsers` in `lua/plugins/treesitter.lua`.
4. **Formatter** (optional) — `formatters_by_ft` in `lua/plugins/editing.lua`; without one, the
   server formats. Add its Mason package to `mason_packages`.
5. `:restart`, then `:checkhealth vim.lsp`.

## Built-in features worth knowing

- **Multicursor** — `Q` toggles a cursor, `<C-LeftMouse>` adds one, `zq*` puts one on
  every match of the word, visual `Q` one per line, `gQ` restores the last set.
  `<Esc><Esc>` clears them (the default `<C-l>` moves between windows here).
- **Directory browser** — `-` opens the parent directory (read-only).
- **`:` suggestions** — the menu opens while typing: `<Tab>` / `<S-Tab>` pick, `<C-e>` closes it,
  `<Up>` / `<Down>` stay on the history. After `:!` only `<Tab>` opens it.
- **`:restart`** (`ZR`) — restarts Neovim and restores the session.
- **`:packupdate`** / **`:packdel`** — update and remove plugins.
- **`:Mason`**, then `U` — update language servers and formatters; they do not update themselves.
- **`an` / `in`** in visual mode — grow / shrink the selection by syntax node.
- **`:packadd nvim.undotree`**, then `:Undotree` — undo history.

## Toggling format-on-save

`<leader>cF` flips `vim.g.disable_autoformat`. Per-buffer: `:lua vim.b.disable_autoformat = true`.

## Disabled by design

- **AI plugin** — run Claude / Codex from the floating terminal (`<leader>jj`).
- **Tests and debugging** — done outside Neovim.
- **Snippet collections** — completion offers LSP items, or buffer words without an LSP. File paths: `<C-x><C-f>`.
