-- Snacks picker keymaps (snacks is set up in plugins/ui.lua)
-- Inside a file picker: Alt-h toggles hidden files, Alt-i toggles git-ignored files

local root = require("utils.root")

vim.keymap.set("n", "<leader><space>", function()
  Snacks.picker.files({ cwd = root.get() })
end, { desc = "Find files (root dir)" })

-- Open buffers, most recently used first. The current one is left out, so the
-- previous buffer is on top and selected: <leader>, <CR> flips between two buffers.
vim.keymap.set("n", "<leader>,", function()
  Snacks.picker.buffers({ current = false })
end, { desc = "Buffers" })

-- Recently opened files, limited to the project root or the cwd
vim.keymap.set("n", "<leader>fr", function()
  Snacks.picker.recent({ filter = { cwd = root.get() } })
end, { desc = "Recent files (root dir)" })
vim.keymap.set("n", "<leader>fR", function()
  Snacks.picker.recent({ filter = { cwd = true } })
end, { desc = "Recent files (cwd)" })

-- Live grep
vim.keymap.set("n", "<leader>sg", function()
  Snacks.picker.grep({ cwd = root.get() })
end, { desc = "Grep (root dir)" })
vim.keymap.set("n", "<leader>sG", function()
  Snacks.picker.grep()
end, { desc = "Grep (cwd)" })

-- Grep the word under the cursor, or the visual selection
vim.keymap.set({ "n", "x" }, "<leader>sw", function()
  Snacks.picker.grep_word({ cwd = root.get() })
end, { desc = "Grep word or selection (root dir)" })
vim.keymap.set({ "n", "x" }, "<leader>sW", function()
  Snacks.picker.grep_word()
end, { desc = "Grep word or selection (cwd)" })

-- Reopen the last picker with its query, results, and selection
vim.keymap.set("n", "<leader>sR", function()
  Snacks.picker.resume()
end, { desc = "Resume last picker" })

-- Diagnostics
vim.keymap.set("n", "<leader>sd", function()
  Snacks.picker.diagnostics()
end, { desc = "Diagnostics" })
vim.keymap.set("n", "<leader>sD", function()
  Snacks.picker.diagnostics_buffer()
end, { desc = "Buffer diagnostics" })

-- Notification history (every toast, searchable)
vim.keymap.set("n", "<leader>n", function()
  Snacks.picker.notifications()
end, { desc = "Notification history" })
