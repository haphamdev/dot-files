-- Global keymaps

local map = vim.keymap.set

-- x deletes a character without copying it
map("n", "x", '"_x', { desc = "Delete character without copying" })

-- jj leaves insert mode
map("i", "jj", "<Esc>", { silent = true, desc = "Exit insert mode" })

-- H and L move to the start and end of the line
map({ "n", "v", "o" }, "H", "^", { silent = true, desc = "Start of line" })
map({ "n", "v", "o" }, "L", "$", { silent = true, desc = "End of line" })

-- Splits
map("n", "<leader>v", "<Cmd>split<CR>", { desc = "Split below" })
map("n", "<leader>h", "<Cmd>vsplit<CR>", { desc = "Split right" })

-- Ctrl-u in insert mode toggles the case of the current word
map("i", "<C-u>", "<Esc>g~iwgi", { desc = "Toggle case of current word" })

-- Copy the current file's path, relative to cwd, to the clipboard
map("n", "<leader>fp", function()
  local path = vim.fn.expand("%:.")
  vim.fn.setreg("+", path)
  vim.notify("Copied: " .. path)
end, { desc = "Copy file path" })

-- Same, with the line number (path:line), or the selected lines (path:start-end)
map({ "n", "x" }, "<leader>fl", function()
  local path = vim.fn.expand("%:.")
  local first, last = vim.fn.line("v"), vim.fn.line(".")
  if first > last then
    first, last = last, first
  end
  local loc = path .. ":" .. first
  if vim.fn.mode():find("^[vV\22]") then
    if last ~= first then
      loc = loc .. "-" .. last
    end
    vim.cmd("normal! \27") -- leave visual mode
  end
  vim.fn.setreg("+", loc)
  vim.notify("Copied: " .. loc)
end, { desc = "Copy file path with line" })

-- Reload the config
map("n", "<leader>rl", function()
  for name in pairs(package.loaded) do
    local top = name:match("^[^.]+")
    if vim.list_contains({ "options", "plugins", "keymaps", "autocmds", "commands", "utils" }, top) then
      package.loaded[name] = nil
    end
  end
  vim.cmd.source(vim.env.MYVIMRC)
  vim.notify("Config reloaded")
end, { desc = "Reload config" })

-- Disable arrow keys
for _, key in ipairs({ "<Up>", "<Down>", "<Left>", "<Right>" }) do
  map({ "n", "i" }, key, "<Nop>", { desc = "Disabled" })
end

-- Quit the current window
map("n", "<leader>q", "<Cmd>quit<CR>", { desc = "Quit window" })

-- Esc also clears search highlight
map("n", "<Esc>", "<Cmd>nohlsearch<CR><Esc>", { desc = "Clear search highlight" })

-- Keep search results centered and unfolded
map("n", "n", "nzzzv", { desc = "Next search result" })
map("n", "N", "Nzzzv", { desc = "Previous search result" })

-- Indent in visual mode and keep the selection
map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })

-- Show the current line's diagnostics in a float
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })

-- Copy the selected lines to the system clipboard as a markdown code block with
-- the file path and line range. <leader>cc removes the indentation all lines share.
map("x", "<leader>cc", function()
  require("utils.codeblock").copy({ dedent = true })
end, { desc = "Copy as code block (dedented)" })
map("x", "<leader>cC", function()
  require("utils.codeblock").copy()
end, { desc = "Copy as code block" })
