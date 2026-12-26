vim.pack.add({ "https://github.com/folke/which-key.nvim" })

-- Shows the keys that can follow a prefix (like <leader>) after a short pause.
-- Icons come from mini.icons.
local wk = require("which-key")

wk.setup({
  preset = "helix",
  spec = {
    {
      mode = { "n", "x" },
      { "<leader>a", group = "ai" },
      { "<leader>b", group = "buffer" },
      { "<leader>c", group = "code" },
      { "<leader>D", group = "database" },
      { "<leader>f", group = "file/find" },
      { "<leader>g", group = "git" },
      { "<leader>s", group = "search" },
      { "<leader>sn", group = "noice" },
      { "<leader>u", group = "ui" },
      { "[", group = "prev" },
      { "]", group = "next" },
      { "g", group = "goto" },
      { "gr", group = "lsp" },
      { "z", group = "fold" },
    },
  },
})

-- Keymaps set only for the current buffer (LSP keys, oil keys, ...)
vim.keymap.set("n", "<leader>?", function()
  wk.show({ global = false })
end, { desc = "Buffer keymaps (which-key)" })
