vim.pack.add({ "https://github.com/haphamdev/rex.nvim" })

-- Ctrl+hjkl moves between Neovim windows, then into the next Rex pane at the
-- edge. The Rex side is rex/nvim_nav.lua, linked from this plugin's folder.
require("rex").setup()
