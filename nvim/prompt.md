# Neovim Setup

This is the prompt for claude code to set up my Neovim config

Goal: set up my neovim with my own configs, using Lua.

- Read the spec and implement only the step I name. Add nothing beyond it.
- Check your work lightly:
  - Neovim starts without errors: nvim --headless +qa
  - New keymaps exist: :verbose map <key>
- Don't build test projects or drive the UI. I check the behavior myself after the restart.

## 1 Foundation

### 1.1 Layout

- Root dir is in the current working directory `~/.config/nvim`
  - `init.lua`: enable `vim.loader` for faster startup, then require these files directly, in order:
    - options/init.lua: this is where the vim options go
    - plugins/init.lua: this is where the plugins go, there might be one plugin setup per lua file later. For now, just keep the init.lua file. If it is not needed at the end of the day, we can remove it later.
    - keymaps/init.lua: this is where the global keymaps go. I think plugin-specific keymap should sit beside the plugin setup.
    - <other folders/files later if anything does not fit in the above mentioned files/folders. Explicitly tell me in this case.
- Lua files are indented using 2 spaces, formatted by stylua with its defaults.

### 1.2 Leader and basics

- Leader is Space, local leader is comma
- Mouse is off. Keyboard-only.
- Clipboard: I dont want the yanked text to be added to clipboard. Later I will tell you to have specific plugin and keymaps to copy stuff to clipboard explicitly
- Indent is 2 spaces:
- tabstop, shiftwidth, and softtabstop are all 2
- expandtab and smartindent are on
- hyphen counts as part of a word, so foo-bar is one word.
  Fits CSS classes and kebab-case name

### 1.3 Look and buffer

- Hybrid line number: number + relativenumber on
- cursorline on. nowrap. scrolloff is 10. sidescrolloff is 8
- signcolumn is always on so that text does not jump when git or diagnostic marks appear.
- cmdheight 0 and one global statusline (laststatus 3)
  - maximizes vertical space
- rounded borders on every float (winborder)
- popup menu: at most 10 rows, slightly see-through (pumheight 10, pumblend 10)
- matching brackets flash briefly (showmatch on, matchtime 2)
- title on, so the terminal tab shows the file name
- Diagonal `/` fill in empty diff area

### 1.4 Search, files, undo

- `ignorecase` + `smartcase` on
- `path` adds `**` soo :find searches subfolders
- `:` completions
  - `wildmode` is `longest:full,full`
  - `wildignore` skips `*/node_modules/*`, `*.o`, `*.obj`, *.pyc, *.class, *.jar, and any other files like that when I work with go, php, and javascript
- `swapfile` and `writebackup` off
- Persistent undo (undofile on) lives in `~/.cache/nvim/undodir`
  - undo survives closing the file.
- snappier timing: `updatetime` 300, timeoutlen 500, ttimeoutlen 0
  - faster CursorHold events, and key sequences resolve without lag

### 1.5 Splits and folds

- New splits open below and to the right
- Folds come from Treesitter, with `foldlevel` 99
  - Everything starts unfolded, and folds can still be closed by syntax

### 1.6 Messages

Neovim ui 2 handles messsages. It's turned on at the end of options/init.lua

- short message: corner popup up to 30% of the screen tall, gone after 5s
- Long output (errors, :ls, :verbose, shell commands, progress): a scrollable pager up to half the screen
- Search count, search pattern, completion, : completion list, and confirm prompts stay in the command line
- Output of a command fi type goes to the command line too, whatever its kind.
  - It expands over the bottom of the screen until the next key
  - `Enter` moves it into the pager

`tiny-cmdline.nvim` shows the : command as a floating box, centered left to right, 20% from the top. It's set up in `plugins/ui.lua` (all ui-related plugins with not long setup go here)

- With cmdheight 0, the command line needs somewhere to appear, and near the top is where the eyes already are

### 1.7 Autocmds

- Yanked text flashes briefly
- Only the active window shows the cursorline

### 1.8 Global keymaps

- x delete the character without copying
- `jj` is escape from insert mode (silent)
- H and L to move to beginning and end of line in v n o (slient)
- leader+v: and leader+h for split and vsplit
- Ctrl+u in insert mode switch text case for the current word
- <leader>fp to copy the filepath of the current file from cwd
- <leader>rl to reload the config
- disable arrow keys in n and i

Read ~/.config/lazyvim/lua/config/keymaps.lua for references.

### 1.9 Other keymaps:

- leader+bd: delete the current buffer
- leader+bD: delete all buffers except unsaved ones
- Any keymaps that you think helpful and can be set up now?
- After the setup, come back and propose some useful keymaps to me. We need to postpone it because we will install the fzf picker later.

## 2. Look and feel

### 2.1 Colorscheme

- I like tokyonight-moon

### 2.2 Icons

- mini.icons, also mocking nvim-web-devicons.
  - One icon source for every plugin.

### 2.3 Tabline

I dont use tabpage much in neovim. I wonder if I should postpone this tabline setup.

### 2.4 Lualine for statusline

lualine, one global bar, theme auto.

Section and Content
a Mode
b Git branch
c Project root name (only when it differs from cwd), filetype icon, pretty path
x Macro recording register, diagnostics, git diff counts
y Progress
z line:column

- The project root is found by searching upward for .git, lua, package.json, Makefile, Cargo.toml, go.mod, or pyproject.toml.
- Refreshes on cursor move and macro start/stop.
  - The recording indicator replaces the hidden command line.

### 2.5 Window labels

- incline.nvim shows a filename tag with an icon in the top-right corner of each window, plus [+] when unsaved.
  - With a single global statusline, each split still needs to say which file it holds.
  - The tag hides when the cursor reaches its line.

### 2.6 Snacks

- snacks.nvim provides the notifier, indent guides, statuscolumn, and word highlighting.
  Later steps turn on more of it, like the picker and the lazygit integration.

- Words: the word under the cursor is highlighted everywhere. ]] / [[ jump between occurrences.
  - It needs a language server, so it works after step 5.1.
- Smooth scroll is on.
  - Scrolling should feel smooth.

## 3. Navigating

### 3.1

The snacks.nvim picker

```
Keys | Action | Notes
;f | Finds files, including hidden ones | Dotfiles like .github/ and .env.example are part of real projects.
;r | Live-greps, including hidden files
;; | Reopens the last picker
\\ | Lists open buffers | Jumps to a window that already shows the buffer.
;e | Lists diagnostics
;n | Shows notification history
;h | Lists git hunks
```

This is the keymaps from someone else. I'm not sure that it works for me because I'm more familiar with lazyvim keymap

- Find files: I usually use leader+ff, but leader+space is also good for me. I should I try it. I dont know if snacks.nvim picker offers a way to toggle hidden files and git ignored files.
- Live-gresp: leader+sg (search in root dir of lsp), leader+sG (search in cwd)
- Reopens last picker: I'm not sure what it does, could you help me understand it and its use cases.
- Diagnostics: leader+cd like lazyvim
- Notification history: leader+n
- List git hunks: postpone, we will deal with git later

Work with me interactively each item here, finish one before moving to the next. I will ask clarifying questions along the way.

### 3.2 File explorer

oil.nvim replaces netrw and shows hidden files.

The directory is a buffer, so renaming, moving, and deleting files is plain text editing followed by :w.
Columns: icon, permissions, size, modified time.
Renaming a file asks the LSP to update imports and saves those edits automatically.
In the tabline (2.3), an oil tab shows its directory (~/foo) with no icon.
Paths longer than 20 characters are cut from the left to … plus the last 17.

leader+e for opening oil, at most 200 columns wide, with rounded borders
h: back to parent folder
l: open folder or open file
q: close oil

# 4. Syntax

## 4.1 Treesitter

nvim-treesitter, main branch.

- Ensures 38 parsers:
  astro, bash, c, cmake, cpp, css, diff, fish, gitignore, go, graphql, html, http, java, javascript, jsdoc, json, lua, luadoc, luap, markdown, markdown_inline, php, printf, python, query, regex, rust, scss, sql, svelte, toml, tsx, typescript, vim, vimdoc, xml, yaml
- A FileType autocmd starts highlighting and Treesitter indent whenever a parser exists.
- :TSUpdate runs on the PackChanged event.
  - Parsers stay in sync with the plugin version.

Check if any dependency tools are needed.

## 4.2 Small highlights

- todo-comments.nvim highlights TODO, FIXME, and the like, with defaults.
- nvim-highlight-colors paints hex, rgb, hsl, ANSI, and CSS variable colors as backgrounds. Tailwind is off.
  - Neovim's LSP document colors are turned off, so colors aren't painted twice.

# 5. Code smarts

## 5.1 Language servers

- Mason + mason-tool-installer install on start, and never auto-update:
  - Servers: lua-language-server, vtsls, eslint-lsp, oxlint, tailwindcss-language-server, css-lsp, rust-analyzer, copilot-language-server
  - Formatters: prettier, prettierd, oxfmt, stylua, shfmt

- nvim-lspconfig supplies defaults.
  - Servers are turned on with vim.lsp.enable: eslint, oxlint, lua_ls, cssls, vtsls, tailwindcss, rust_analyzer.
  - Every server gets file-rename support (didRename / willRename).
  - I also work with Vue and Laravel, propose good LS for them

## 5.2 Diagnostics look

- Underlined, not updated while typing, sorted by severity.
- Inline text: ● message, with the source only when there are several.
- Gutter icons come from the shared icon set.

For example, typing const x: number = 'a' in a TSX file:

- The error is underlined, with ● Type 'string' is not assignable… inline and an icon in the gutter.
- The line also has a "never read" hint, but the gutter shows the error icon, since they are sorted by severity.
- oxlint flags the unused x too, so each message shows its source (ts, oxc).

## 5.3 Per-server settings

Per-server settings live in after/lsp/<name>.lua.
Neovim 0.12 merges these automatically, so there's no setup boilerplate.

- vtsls:
  - Uses the workspace TypeScript and updates imports on file move.
  - Server-side fuzzy matching and function-call completion.
- lua_ls: knows the Neovim runtime, shows param-type hints, silences a few noisy checks.
- cssls: ignores empty rules.
- oxlint: starts with oxlint --lsp.

You can look athttps://github.com/craftzdog/dotfiles/tree/master/dot_config/nvim/after for references

## 5.4 Completion

blink.cmp, version ^1, enter preset: Enter accepts.

Every language server from 5.1 also gets blink.cmp's completion capabilities.
Auto-brackets after functions. Docs pop up after 200 ms.
Menu items are colorized by Treesitter, with kind icons from the shared icon set.
Copilot already shows inline suggestions, and two ghost texts would clash.
In the command line, the menu opens by itself for : commands only, with nothing preselected.

## 5.5 Pairs

mini.pairs with defaults, in insert and command mode.

## 5.6 Formatting

conform.nvim formats on save with a 1000 ms timeout, falling back to the LSP.

Filetypes|Formatter
js, ts, jsx, tsx, json, css, scss, less, html, markdown, mdx, yaml | oxfmt, then prettierd, then prettier (first available)
lua| stylua
sh |shfmt
fish |fish_indent

- oxfmt runs only when the project has an oxfmt config, like .oxfmtrc.json or a Vite+ vite.config.ts.
  - Projects using prettier keep their own formatter.
- :ToggleFormatter turns format-on-save off or back on for the current buffer, with a notification.
  - The command lives in a separate lua file

I also want pint for php

Now I wonder if there is a good language server for fish shell. Could you also check it?

## 5.7 LSP keymaps

Now give me a list of keymaps related to LSP.
The below table is the list I copied from craftzdog:
Keys Action Notes
gd Goes to the definition Through the picker, like gD, gy, and gr.
gD Goes to the declaration
gy Goes to the type definition
gr Lists references
gI Goes to the source definition in TypeScript, the implementation in other languages Skips the .d.ts to reach the real code.
;c Lists incoming calls
K Shows hover docs
gK / <C-k> (insert) Show signature help
<C-j> Jumps to the next diagnostic with a float
<leader>ca Shows code actions
<leader>cr Renames the symbol
<leader>cR Renames the file with import updates
<leader>f Formats now
<leader>cl Shows LSP info

I dont want to copy everything from him, just add it here for your references and we can consider if we need that action, and a good keymap for it.
I dont make change, just give me what you think.

# 6. Git

Since I mostly review code written by my agent now, this is the part of the setup I use the most.

## 6.1 Signs and blame

gitsigns.nvim with defaults.

Keys | Action | Notes
<leader>gb Blames the line
<leader>gB Blames the buffer
<leader>go Opens the file as of the commit that last touched the line, in a new tab | Shows the context of an old change without leaving the editor.
<leader>gs Stages the buffer, or unstages it if nothing is left to stage
<leader>gh Stages or unstages the hunk

## 6.2 Diff overlay

mini.diff from craftzdog fork (craftzdog/mini.diff, branch feat/grouping).

The fork groups changes into whole hunks, the way git diff shows them.
Keys Action
<leader>gd Toggles the overlay
]h / [h Jump between hunks

Check if my keymaps make sense, show me what you think first.

## 6.3 Diff view

codediff.nvim for side-by-side diffs and history.
I use it when my agent makes a lot of changes in the codebase.

- Explorer: tree view, 50 columns wide, opens files as the cursor moves, shows +/- line stats.
- Compact mode: only changes plus 8 context lines, with folds synced across panes.
  Keys Action
  <leader>dv Toggles the diff view
  <leader>dh Shows the current file's history
  <leader>dH Shows the repo history

  Those keymaps are from craftzdog, I am thinking of changing them to the g group, not sure if we can find good keymaps for them in that group. Tell me what you think first.

## 6.4 Lazygit

;g opens lazygit in a float through snacks.nvim, with the theme synced and the active border in the WarningMsg color.

Pressing e on a file closes lazygit and opens the file in the window it was launched from, through $NVIM and nvim --server --remote.

;g remembers the current window.
e quits lazygit, focuses that window with --remote-send, then opens the file, so the cursor ends up in the file.
Not a new tab and not a nested Neovim. Outside Neovim, it just runs nvim <file>.
The edit command is written in fish syntax.
Lazygit's own config lives in ~/.config/lazygit/config.yml, outside the Neovim config. snacks.nvim loads it together with the synced theme. It holds:

Diffs render with delta --dark --paging=never --syntax-theme="Solarized (dark)".
Mouse events are off and auto-fetch is off.
C in the files panel commits with commitizen (git cz).

The same concerns for the keymaps here.

## 6.5 Links

gitlinker.nvim: :GitLink copies a GitHub URL for the current line, or the selected range.
