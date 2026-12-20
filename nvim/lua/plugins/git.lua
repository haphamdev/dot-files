-- Git: gitsigns for signs, blame and staging; mini.diff (craftzdog fork) for the diff overlay;
-- codediff for side-by-side diffs and history; gitlinker for links; lazygit through Snacks

vim.pack.add({
  "https://github.com/lewis6991/gitsigns.nvim",
  { src = "https://github.com/craftzdog/mini.diff", version = "feat/grouping" },
  "https://github.com/esmuellert/codediff.nvim",
  "https://github.com/linrongbin16/gitlinker.nvim",
})

local gitsigns = require("gitsigns")
gitsigns.setup({
  -- Snacks statuscolumn shows one git sign per line, the highest priority one.
  -- Rank above mini.diff (199) so gitsigns' signs, staged ones included, are the ones shown.
  sign_priority = 200,
})

require("mini.diff").setup({
  view = {
    -- The fork's grouping: whole old part above whole new part, as in `git diff`
    overlay_style = "hunk",
  },
  mappings = {
    -- Staging goes through gitsigns only; ]h/[h and ]H/[H stay as defaults
    apply = "",
    reset = "",
    textobject = "",
  },
})

local codediff = require("codediff")
codediff.setup({
  explorer = {
    width = 50,
    view_mode = "tree",
    -- j/k in the explorer also open the file under the cursor
    auto_open_on_cursor = true,
    line_stats = { enabled = true },
  },
  diff = {
    -- Only changes plus 8 context lines; `gc` in the view toggles it
    compact = true,
    compact_context_lines = 8,
    compact_sync_folds = true,
  },
  keymaps = {
    view = {
      -- Same keys as in normal buffers
      next_hunk = "]h",
      prev_hunk = "[h",
      stage_hunk = "<leader>gh",
      unstage_hunk = "<leader>gu",
      -- Default <leader>b would shadow <leader>bd / <leader>bD
      toggle_explorer = "<leader>gx",
    },
  },
})

-- Open the diff view of all changes, or close it when already in one (like `q` there)
local function toggle_codediff()
  if codediff.get_session() then
    require("codediff.ui.lifecycle").close()
  else
    vim.cmd("CodeDiff")
  end
end

require("gitlinker").setup()

-- Open the file as of the commit that last touched the cursor line, in a new tab
local function open_blamed_commit()
  local file = vim.api.nvim_buf_get_name(0)
  local lnum = vim.api.nvim_win_get_cursor(0)[1]
  local res = vim
    .system({ "git", "blame", "--porcelain", "-L", lnum .. "," .. lnum, "--", file }, {
      cwd = vim.fs.dirname(file),
      text = true,
    })
    :wait()
  if res.code ~= 0 then
    vim.notify(vim.trim(res.stderr), vim.log.levels.ERROR)
    return
  end
  -- First line: <sha> <line in that commit> <line now> ...
  -- "filename" line: the path in that commit, relative to the repo root (follows renames)
  local sha, orig_lnum = res.stdout:match("^(%x+) (%d+)")
  local path = res.stdout:match("\nfilename ([^\n]+)")
  if not sha or sha:match("^0+$") or not path then
    vim.notify("Line not committed yet", vim.log.levels.WARN)
    return
  end
  gitsigns.show(sha .. ":" .. path, { open = "tabnew" }, function(err)
    if not err then
      vim.schedule(function()
        pcall(vim.api.nvim_win_set_cursor, 0, { tonumber(orig_lnum), 0 })
      end)
    end
  end)
end

local map = vim.keymap.set

map("n", "<leader>gb", function()
  gitsigns.blame_line()
end, { desc = "Blame Line" })
map("n", "<leader>gB", function()
  gitsigns.blame()
end, { desc = "Blame Buffer" })
map("n", "<leader>go", open_blamed_commit, { desc = "Open File at Blamed Commit" })
map("n", "<leader>gs", function()
  if #(gitsigns.get_hunks() or {}) > 0 then
    gitsigns.stage_buffer()
  else
    gitsigns.reset_buffer_index()
  end
end, { desc = "Stage/Unstage Buffer" })
-- On a staged hunk this unstages it
map("n", "<leader>gh", function()
  gitsigns.stage_hunk()
end, { desc = "Stage/Unstage Hunk" })
map("n", "<leader>gd", function()
  require("mini.diff").toggle_overlay(0)
end, { desc = "Toggle Diff Overlay" })
map("n", "<leader>gD", function()
  Snacks.picker.git_diff()
end, { desc = "Git Hunks (Picker)" })

-- codediff
map("n", "<leader>gv", toggle_codediff, { desc = "Diff View (Toggle)" })
map("n", "<leader>gf", "<cmd>CodeDiff history %<cr>", { desc = "File History" })
map("n", "<leader>gl", "<cmd>CodeDiff history<cr>", { desc = "Repo History" })

-- Links for the current line or the selected lines
map({ "n", "x" }, "<leader>gy", "<cmd>GitLink<cr>", { desc = "Copy Git Link" })
map({ "n", "x" }, "<leader>gY", "<cmd>GitLink!<cr>", { desc = "Open Git Link" })

map("n", "<leader>gg", function()
  require("utils.lazygit").open()
end, { desc = "Lazygit" })
