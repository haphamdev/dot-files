-- Database client (nvim-dbee): connections drawer, SQL scratchpads, paged results.
-- Depends on nui.nvim, which plugins/ui.lua already adds.
-- The backend is a Go binary. install() downloads a prebuilt one with curl (no Go
-- needed) into stdpath("data")/dbee/bin.
--
-- Connections: add them from the drawer (they're saved to
-- stdpath("state")/dbee/persistence.json), or export DBEE_CONNECTIONS as JSON:
--   [{ "name": "local pg", "type": "postgres", "url": "postgres://user:pass@localhost:5432/db?sslmode=disable" }]
-- Secrets can stay out of the file: "url": "postgres://{{ env \"PG_USER\" }}:..."

-- Fetch the binary when the plugin is first installed, and again after each update so it
-- matches the Lua side. Defined before vim.pack.add() so it also sees this plugin's events.
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("dbee_install", { clear = true }),
  callback = function(ev)
    local kind = ev.data.kind
    if ev.data.spec.name == "nvim-dbee" and (kind == "install" or kind == "update") then
      if not ev.data.active then
        vim.cmd.packadd("nvim-dbee")
      end
      require("dbee").install()
    end
  end,
})

vim.pack.add({ "https://github.com/kndndrj/nvim-dbee" })

-- Neovim 0.13 removed the BufModifiedSet event, which dbee's drawer still uses to
-- show the "●" on unsaved notes, so opening the drawer fails with "Invalid 'event'".
-- Until dbee is fixed, swap that event for ones that fire when the flag changes:
-- edits and undo (TextChanged/TextChangedI) and saving (BufWritePost).
-- Not OptionSet on "modified", the replacement the docs suggest: in 0.13.0 it
-- doesn't fire for 'modified', neither on edits nor on `:set modified`.
-- Does nothing on a Neovim that still has the event.
if vim.fn.exists("##BufModifiedSet") == 0 then
  local replacement = { "TextChanged", "TextChangedI", "BufWritePost" }
  local create_autocmd = vim.api.nvim_create_autocmd
  vim.api.nvim_create_autocmd = function(event, opts)
    if event == "BufModifiedSet" then
      event = replacement
    elseif type(event) == "table" and vim.tbl_contains(event, "BufModifiedSet") then
      event = vim.list_extend(
        vim.tbl_filter(function(e)
          return e ~= "BufModifiedSet"
        end, event),
        replacement
      )
    end
    return create_autocmd(event, opts)
  end
end

local dbee = require("dbee")
dbee.setup()

local map = vim.keymap.set

map("n", "<leader>Dt", dbee.toggle, { desc = "Toggle DB UI" })

-- Run SQL from any buffer (a .sql file, a query inside a PHP string, ...) on the
-- connection that's active in the drawer. execute() opens the UI to show the result.
local function run(lines)
  local query = vim.trim(table.concat(lines, "\n"))
  if query == "" then
    return
  end
  dbee.execute(query)
end

map("x", "<leader>De", function()
  local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
  run(lines)
end, { desc = "Execute selection" })

-- Normal mode runs the paragraph under the cursor: the lines between blank lines,
-- so a file of queries separated by blank lines runs one query at a time
map("n", "<leader>De", function()
  local first = vim.fn.search([[^\s*$]], "bnW") + 1
  local last = vim.fn.search([[^\s*$]], "nW")
  last = last == 0 and vim.fn.line("$") or last - 1
  run(vim.api.nvim_buf_get_lines(0, first - 1, last, false))
end, { desc = "Execute paragraph" })

map("n", "<leader>DE", function()
  run(vim.api.nvim_buf_get_lines(0, 0, -1, false))
end, { desc = "Execute buffer" })

-- Copy the result currently shown in the result pane, all rows
map("n", "<leader>Dy", function()
  dbee.store("csv", "yank", { from = 0, to = -1 })
end, { desc = "Yank result as CSV" })
map("n", "<leader>Dj", function()
  dbee.store("json", "yank", { from = 0, to = -1 })
end, { desc = "Yank result as JSON" })
