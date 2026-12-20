vim.pack.add({ "https://github.com/nvim-mini/mini.pairs" })

-- Defaults, plus command mode (off by default)
require("mini.pairs").setup({
  modes = { insert = true, command = true, terminal = false },
})
