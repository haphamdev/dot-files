-- Vim options

-- Leader keys (set before plugins load)
vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- Keyboard-only
vim.opt.mouse = ""

-- Yanks stay out of the system clipboard
vim.opt.clipboard = ""

-- Indentation: 2 spaces
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.smartindent = true

-- Treat hyphen as part of a word (foo-bar is one word)
vim.opt.iskeyword:append("-")

-- Line numbers: hybrid
vim.opt.number = true
vim.opt.relativenumber = true

-- Cursor and scrolling
vim.opt.cursorline = true
vim.opt.wrap = false
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 8

-- Sign column always shown, so text does not shift
vim.opt.signcolumn = "yes"

-- Maximize vertical space: no command line, one global statusline
vim.opt.cmdheight = 0
vim.opt.laststatus = 3

-- Rounded borders on floating windows
vim.opt.winborder = "rounded"

-- Popup menu
vim.opt.pumheight = 10
vim.opt.pumblend = 10

-- Briefly flash matching brackets
vim.opt.showmatch = true
vim.opt.matchtime = 2

-- Quitting with unsaved changes asks Yes / No / Cancel instead of failing with E37/E162
vim.opt.confirm = true

-- Show file name in terminal title
vim.opt.title = true

-- Diagonal fill in empty diff areas; no ~ on the lines past the end of a buffer
vim.opt.fillchars:append({ diff = "╱", eob = " " })

-- Search: case-insensitive unless the pattern has capitals
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- :find searches subfolders
vim.opt.path:append("**")

-- Command-line completion
vim.opt.wildmode = "longest:full,full"
vim.opt.wildignore:append({
  -- dependencies and build output (JS, PHP, Go)
  "*/node_modules/*",
  "*/vendor/*",
  "*/dist/*",
  "*/build/*",
  "*/coverage/*",
  "*/.git/*",
  -- compiled and generated files
  "*.o",
  "*.obj",
  "*.so",
  "*.dylib",
  "*.exe",
  "*.test",
  "*.pyc",
  "*.class",
  "*.jar",
  "*.min.js",
  "*.map",
  -- OS clutter
  "*/.DS_Store",
})

-- No swap or backup-on-write files
vim.opt.swapfile = false
vim.opt.writebackup = false

-- Persistent undo in ~/.cache/nvim/undodir
local undodir = vim.fn.stdpath("cache") .. "/undodir"
vim.fn.mkdir(undodir, "p")
vim.opt.undodir = undodir
vim.opt.undofile = true

-- Snappier timing
vim.opt.updatetime = 300
vim.opt.timeoutlen = 500
vim.opt.ttimeoutlen = 0

-- New splits open below and to the right
vim.opt.splitbelow = true
vim.opt.splitright = true

-- Folds from Treesitter, everything starts unfolded
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99
