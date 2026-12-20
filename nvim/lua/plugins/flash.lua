vim.pack.add({ "https://github.com/folke/flash.nvim" })

-- Defaults: also adds labels to f/t/F/T, which then work across lines
local flash = require("flash")
flash.setup()

local map = vim.keymap.set

map({ "n", "x", "o" }, "s", function()
  flash.jump()
end, { desc = "Flash" })
map({ "n", "x", "o" }, "S", function()
  flash.treesitter()
end, { desc = "Flash Treesitter" })
-- Act on text elsewhere without moving, e.g. yr<jump>iw
map("o", "r", function()
  flash.remote()
end, { desc = "Remote Flash" })
map({ "o", "x" }, "R", function()
  flash.treesitter_search()
end, { desc = "Treesitter Search" })
-- Toggle flash labels during a / or ? search
map("c", "<C-s>", function()
  flash.toggle()
end, { desc = "Toggle Flash Search" })
-- Incremental selection: <C-space> grows to the next Treesitter node, <BS> shrinks
map({ "n", "x", "o" }, "<C-space>", function()
  flash.treesitter({
    actions = {
      ["<C-space>"] = "next",
      ["<BS>"] = "prev",
    },
  })
end, { desc = "Treesitter Incremental Selection" })
