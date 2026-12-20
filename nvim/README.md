# Neovim config

Personal Neovim config in Lua, for Neovim 0.12+ (built on 0.13). Plugins are
managed by the built-in `vim.pack`; no plugin manager is installed.

## Layout

```
init.lua                 loads the modules below, in order
nvim-pack-lock.json      plugin lockfile (vim.pack), commit it with plugin changes
stylua.toml              2-space indent
after/lsp/<name>.lua     per-server LSP settings, merged by Neovim on top of nvim-lspconfig
lua/
  options/init.lua       editor options (leader keys are set here, before plugins load)
  plugins/init.lua       requires every plugin file below, in order
  plugins/*.lua          one file per area; each calls vim.pack.add, then setup
  keymaps/init.lua       general keymaps (no plugin needed)
  autocmds/init.lua      yank highlight, cursorline, autosave, autoload, start screen (q, nvim <dir>)
  commands/init.lua      user commands (:ToggleFormatter)
  utils/root.lua         project root detection (LSP root, then markers, then cwd)
  utils/lualine.lua      lualine components (root dir, pretty path, recording)
  utils/icons.lua        shared icons mini.icons does not cover (diagnostics)
  utils/lazygit.lua      lazygit opener and its `e` (edit) command
  utils/codeblock.lua    copy the selection as a markdown code block (<leader>cc)
  utils/oil_details.lua  oil permissions, size and date as right-aligned virtual text
```

## Plugins

| File | Plugins | What for |
|---|---|---|
| `ui.lua` | tokyonight (moon), mini.icons, snacks, nui, noice, incline | Colors, icons (mocks nvim-web-devicons), notifier, indent guides, statuscolumn, word highlights, smooth scroll, floating cmdline, filename tags |
| `copier.lua` | haphamdev/copier.nvim | Own plugin: copy/paste with the system clipboard |
| `lualine.lua` | lualine | Statusline (global) |
| `picker.lua` | (snacks) | Picker keymaps |
| `oil.lua` | oil.nvim | File explorer as a buffer |
| `treesitter.lua` | nvim-treesitter (main branch) | 39 parsers, highlighting, indent, folds |
| `highlights.lua` | todo-comments, nvim-highlight-colors | TODO highlights, color previews |
| `completion.lua` | blink.cmp (^1) | Completion, signature help |
| `pairs.lua` | mini.pairs | Auto pairs in insert and command mode |
| `lsp.lua` | mason, mason-tool-installer, nvim-lspconfig | Servers, diagnostics look, LSP keymaps |
| `format.lua` | conform.nvim | Format on save |
| `git.lua` | gitsigns, mini.diff (craftzdog fork, `feat/grouping`), codediff, gitlinker | Git signs, blame, staging; `git diff`-style overlay; side-by-side diffs and history; GitHub links; lazygit (Snacks) |
| `ai.lua` | claudecode.nvim | Claude Code connected to Neovim (context, diffs) |
| `flash.lua` | flash.nvim | Jump with labels, Treesitter selection |
| `whichkey.lua` | which-key | Key hints popup |

Plugin maintenance:

- Update: `:lua vim.pack.update()` (review, then `:write` to apply), then commit `nvim-pack-lock.json`.
- Remove: delete the `vim.pack.add` entry, then `:lua vim.pack.del({ "name" })`.
- New plugins install on the next start.

## Options worth knowing

- Leader is `<Space>`, localleader is `,`.
- Mouse off; clipboard is **not** shared with the system (`clipboard=""`); use copier.nvim keys.
- 2-space indent, `iskeyword` includes `-`.
- No swapfile, persistent undo in `stdpath("cache")/undodir`.
- `cmdheight=0`, global statusline, rounded borders.
- Folds come from Treesitter, all open by default (`foldlevel=99`).
- `timeoutlen=500`, `updatetime=300`.
- `confirm`: quitting with unsaved changes asks Yes / No / Cancel (instead of E37/E162).
- No `~` past the end of a buffer (`fillchars` `eob: `).

## Behavior

- **Autosave**: modified files are saved (and formatted) 2 s after the last
  normal-mode change or after leaving insert mode, and right away on buffer
  switch or focus loss. Only normal file buffers; oil buffers are never
  autosaved (a write would apply file operations). The delay is
  `autosave_delay_ms` in `autocmds/init.lua`.
- **Autoload**: files changed outside Neovim reload on focus, buffer enter,
  idle, and terminal leave, with a notification.
- **Format on save**: conform, 1000 ms timeout, LSP fallback.
  `:ToggleFormatter` turns it off/on for the current buffer.
- Only the active window shows the cursorline; yanks flash.
- **Start screen**: started with no file or folder, `q` quits. The key goes away
  once that empty buffer is typed in or left, so `q` records macros again.
- **Started with a folder** (`nvim .`, `nvim some/dir`): the folder becomes the
  working directory and an empty buffer shows instead of oil; `<leader>e` opens
  oil there. Only at startup: `:e some/dir` still opens oil.
- **Oil float**: 60% of the screen wide, opens with the preview on (lower half,
  follows the cursor; `<C-p>` toggles it). Only the icon sits before the name;
  permissions (`r` yellow, `w` red, `x` green), size and date are drawn on the
  right as virtual text, so they cannot be edited (no chmod by editing). They
  are read only for lines on screen, hidden when the window is under 60 columns
  or a name would reach them, and missing on new lines until `:w`. From an oil
  buffer, `<leader>e` opens the same folder (oil's default is its parent).
  Closing the float also closes its preview.

## Git

| Tool | Role |
|---|---|
| gitsigns | Signs in the status column (staged hunks look different), blame, staging, statusline `+~-` counts |
| mini.diff (craftzdog fork) | Diff overlay only, grouped like `git diff` (`view.overlay_style = "hunk"`); its signs stay hidden behind gitsigns' |
| codediff | Side-by-side diff of all changes in a new tab: tree explorer (50 cols) that opens files as the cursor moves, `+/-` line stats, compact mode (changes plus 8 context lines, folds synced across panes) |
| gitlinker | GitHub links (`:GitLink` copies, `:GitLink!` opens), for a line or a range |
| lazygit (Snacks) | Float with the colorscheme synced and the active border in `WarningMsg` color |

- **Lazygit `e`** quits lazygit, focuses the window it was opened from (via
  `$NVIM` and `nvim --server --remote-send`), then opens the file there with
  `--remote`: no new tab, no nested Neovim. Outside Neovim it runs `nvim <file>`.
- **codediff** downloads its native diff library from GitHub on first use
  (`:CodeDiff install!` reinstalls it).

## AI

claudecode.nvim runs Claude Code beside Neovim and connects the two (run `/ide`
in Claude to check). Claude sees the current file and selection, can open files,
and proposes edits as a diff in Neovim: `:w` accepts, `:q` rejects.

- **Rex pane**: inside Rex, the default provider (`auto`) opens Claude in a Rex
  pane to the right of Neovim, not in a Neovim terminal buffer. Move between them
  with Rex's pane keys. Hiding Claude keeps it running off screen. Outside Rex it
  falls back to a Snacks terminal split.
- **Autosave never accepts a diff**: the proposal buffer is `acwrite`, and
  autosave only writes normal file buffers.

## Languages

### Servers (installed by Mason on start, never auto-updated)

| Server | Notes |
|---|---|
| lua_ls | Knows the Neovim runtime (`after/lsp/lua_ls.lua`), param-type hints |
| vtsls | Workspace TypeScript, import updates on file move, Vue plugin (`after/lsp/vtsls.lua`) |
| vue_ls | Vue templates/styles; TypeScript in `.vue` goes through vtsls |
| eslint, oxlint | Linting (oxlint uses the project's `node_modules/.bin/oxlint` if present) |
| tailwindcss, cssls | cssls ignores empty rules (`after/lsp/cssls.lua`) |
| rust_analyzer | |
| intelephense | PHP / Laravel |
| fish_lsp | fish shell |
| copilot-language-server | Installed only, not enabled yet |

Update Mason tools by hand: `:MasonToolsUpdate` (or `:Mason`).

### Formatters (conform)

| Filetypes | Formatter |
|---|---|
| js, ts, jsx, tsx, json, css, scss, less, html, markdown, mdx, yaml | oxfmt, else prettierd, else prettier |
| lua | stylua |
| sh | shfmt |
| fish | fish_indent |
| php | pint (`vendor/bin/pint`, else global) |

oxfmt only runs when the project has an oxfmt config (`.oxfmtrc.json(c)`,
`oxfmt.config.ts/mts`) or a `vite.config.ts/js` importing `vite-plus`.
`.mdx` files get the `mdx` filetype from `format.lua`.

## Keymaps

Press a prefix and wait for which-key; `<leader>?` shows buffer-local keys.

### General

| Keys | Action |
|---|---|
| `jj` (insert) | Escape |
| `H` / `L` | Start / end of line |
| `x` | Delete character without yanking |
| `<C-u>` (insert) | Toggle case of current word |
| `<Esc>` | Clear search highlight |
| `n` / `N` | Next / previous match, centered |
| `<` / `>` (visual) | Indent and keep selection |
| `<leader>v` / `<leader>h` | Split below / right |
| `<leader>q` | Quit window (blocked if unsaved) |
| `<leader>fp` | Copy file path (relative) to clipboard |
| `<leader>fl` | Copy `path:line`; in visual mode `path:start-end` |
| `<leader>rl` | Reload config |
| Arrow keys | Disabled |

### Motion (flash.nvim)

| Keys | Mode | Action |
|---|---|---|
| `s` | n, x, o | Jump: type characters, then the label (replaces Vim's `s`; use `cl`) |
| `S` | n, x, o | Pick a Treesitter node around the cursor (replaces `S`; use `cc`) |
| `r` | o | Remote: e.g. `yr` + jump + `iw`, cursor stays put |
| `R` | o, x | Treesitter search |
| `<C-space>` | n, x, o | Incremental selection: `<C-space>` grows, `<BS>` shrinks |
| `<C-s>` | `/` search | Toggle flash labels |
| `f` `t` `F` `T` | | Show labels, work across lines; repeat `f` for the next match |

### Clipboard (copier.nvim)

| Keys | Action |
|---|---|
| `cp{motion}` / `cp` (visual) | Copy to clipboard |
| `cpp` | Copy line to clipboard |
| `cv{motion}` | Replace with clipboard |
| `cvv` | Paste from clipboard |
| `<leader>cc` (visual) | Copy the lines as a markdown code block, shared indentation removed |
| `<leader>cC` (visual) | Same, indentation kept as in the file |

The code block starts with the path (relative to the project root, or `~/…`
outside a project) and the line range, e.g. `` `lua/plugins/git.lua:12-18` ``,
then a fence tagged with the filetype. Whole lines are copied, even from `v`
mode. Indentation is removed only when every non-blank line starts with the
same characters (tabs and spaces mixed across lines block it).

### Files, search, buffers

| Keys | Action |
|---|---|
| `<leader><space>` | Find files (project root); in picker `Alt-h` hidden, `Alt-i` ignored |
| `<leader>,` | Open buffers, most recent first; the previous one is on top, so `<CR>` flips back (`<C-x>` / `dd` deletes) |
| `<leader>fr` / `<leader>fR` | Recent files (root / cwd) |
| `<leader>sg` / `<leader>sG` | Grep (root / cwd) |
| `<leader>sw` / `<leader>sW` | Grep word or selection (root / cwd) |
| `<leader>sR` | Resume last picker |
| `<leader>sd` / `<leader>sD` | Diagnostics (all / buffer) |
| `<leader>n` | Notification history |
| `<leader>snh` | Noice message history |
| `<leader>un` | Dismiss notifications |
| `<leader>e` | Oil (float, preview on); inside: `h` parent, `l` open, `<C-p>` preview, `q` close, `:w` applies changes |
| `<leader>bd` / `<leader>bD` | Delete buffer / all saved buffers |

### LSP (set when a server attaches)

| Keys | Action |
|---|---|
| `gd` | Definition (picker) |
| `gD` | TS: source definition (skips `.d.ts`); others: declaration |
| `grr` / `gri` / `grt` | References / implementations / type definitions (picker) |
| `grn` / `<leader>cr` | Rename |
| `gra` / `<leader>ca` | Code action |
| `K` | Hover |
| `<C-s>` (insert) | Signature help (it also pops up by itself after `(` and `,`) |
| `<leader>ss` / `<leader>sS` | Document / workspace symbols |
| `<leader>uh` | Toggle inlay hints |
| `<leader>cf` | Format now (also visual range) |
| `]]` / `[[` | Next / previous reference of the word under cursor |

### Diagnostics

| Keys | Action |
|---|---|
| `]d` / `[d` | Next / previous diagnostic, opens a float |
| `]e` / `[e` | Next / previous error only |
| `<leader>cd` | Line diagnostics float |

### Git

All under `<leader>g` (which-key group "git"), plus hunk jumps.

| Keys | Action | Tool |
|---|---|---|
| `]h` / `[h` | Next / previous hunk (`]H` / `[H` last / first) | mini.diff |
| `<leader>gh` | Stage the hunk, or unstage it if it is already staged | gitsigns |
| `<leader>gs` | Stage the buffer, or unstage it if nothing is left to stage | gitsigns |
| `<leader>gb` / `<leader>gB` | Blame the line (popup) / the buffer (panel) | gitsigns |
| `<leader>go` | Open the file as of the commit that last touched the line, in a new tab | gitsigns |
| `<leader>gd` | Toggle the diff overlay | mini.diff |
| `<leader>gD` | Hunks in the picker (`<Tab>` stages) | Snacks |
| `<leader>gv` | Diff view of all changes; again, or `q`, closes it | codediff |
| `<leader>gf` / `<leader>gl` | History of the current file / the repo | codediff |
| `<leader>gy` / `<leader>gY` | Copy / open the GitHub link (line, or selection in visual mode) | gitlinker |
| `<leader>gg` | Lazygit; `e` on a file opens it in the window lazygit came from | lazygit |

Inside the codediff view, keys are set to match the ones above where they overlap:

| Keys | Action |
|---|---|
| `]h` / `[h` | Next / previous hunk (codediff default `]c` / `[c`) |
| `]f` / `[f` | Next / previous file |
| `<leader>gh` / `<leader>gu` | Stage / unstage the hunk (default `<leader>hs` / `<leader>hu`) |
| `<leader>gx` | Toggle the explorer (default `<leader>b`, which would shadow `<leader>bd`) |
| `-` | Stage / unstage the file |
| `gc` | Toggle compact mode (shadows the comment operator, only in the view) |
| `g?` | Show all keys of the view |

### AI (claudecode.nvim)

All under `<leader>a` (which-key group "ai").

| Keys | Action |
|---|---|
| `<leader>ac` | Show / hide Claude |
| `<leader>af` | Focus Claude |
| `<leader>ar` / `<leader>aC` | Pick a session to resume / continue the last one |
| `<leader>am` | Select the model, then open Claude |
| `<leader>ab` | Add the current file to Claude's context |
| `<leader>as` | Send the selection (visual); in oil, add the file under the cursor |
| `<leader>aa` / `<leader>ad` | Accept / reject the diff |

### Completion (blink.cmp, default preset)

`<C-n>`/`<C-p>` select, `<C-y>` accept, `<C-e>` close, `<C-space>` open /
toggle docs, `<C-b>`/`<C-f>` scroll docs, `<Tab>`/`<S-Tab>` snippet fields.
`<CR>` always inserts a newline. `<C-k>` is **not** mapped.

## Notes for later

- **`<C-h/j/k/l>` belong to the terminal** (moving between Rex panes). Do not map
  them in Neovim. Window navigation that works with Rex needs a plugin later.
- **Tabline (spec 2.3) is postponed.** When added: an oil tab shows its
  directory (`~/foo`) with no icon; paths over 20 characters are cut from the
  left to `…` plus the last 17.
- **Lazygit's own config** is `~/.config/lazygit/config.yml`, outside this repo
  (delta diffs, mouse off, auto-fetch off). Snacks loads it with the synced theme.
  The `e` command is fish syntax and lazygit runs it with `$SHELL`, so `$SHELL`
  must be fish when Neovim starts (`:echo $SHELL`).
- **Git signs come from gitsigns only.** Snacks' statuscolumn shows one git sign
  per line, the highest priority, so gitsigns runs with `sign_priority = 200`
  (mini.diff uses 199). mini.diff's `gh`/`gH` staging maps are off: staging
  goes through gitsigns. mini.diff is pinned to a fork branch, so it gets no
  upstream fixes unless the fork is rebased.
- **`<leader>gv` closing the view** calls `require("codediff.ui.lifecycle").close()`,
  codediff's internal function behind `q` (not public API). If a codediff
  update breaks it, use `q` and fix the toggle in `plugins/git.lua`.
- **Lazygit's `C` (commitizen)** from the spec is skipped for now.
- **Copilot**: the server is installed but not enabled. blink's ghost text is off
  so Copilot's inline suggestions won't clash.
- **Blade** has no good server or Treesitter parser here; tailwindcss covers class names.
- **lua_ls** does not know plugin globals (`Snacks`, `MiniIcons`), so it may warn
  about them. Fix with lazydev or extra `workspace.library` entries if it gets noisy.
- **Treesitter** parsers need the `tree-sitter` CLI to build (currently from
  LazyVim's Mason bin on PATH; `brew install tree-sitter-cli` to be independent).
  Parsers update with the plugin via `:TSUpdate` on `PackChanged`.
- **pint** has no global install; PHP outside Laravel projects falls back to
  intelephense formatting.
- **Autosave + format**: `u` may look like it does nothing when the undo only
  removed formatting; `:ToggleFormatter` to step through history.
- **Named colors** (`red`, `blue`) are not painted by nvim-highlight-colors (off on purpose).
- Info commands: `:LspInfo`, `:ConformInfo`, `:Mason`, `:BlinkCmp status`,
  `:checkhealth which-key`, `:checkhealth snacks` (lazygit), `:Gitsigns debug_messages`,
  `:checkhealth claudecode`, `:ClaudeCodeStatus`.
