return {
  "nvim-neo-tree/neo-tree.nvim",
  keys = {
    {
      "<leader>e",
      "<cmd>Neotree toggle float reveal<cr>",
      desc = "Reveal current file in Neotree float window",
    },
  },
  opts = {
    window = {
      mappings = {
        -- Remove neo-tree's "s" (open_vsplit) so flash.nvim's "s" works in the tree
        ["s"] = "none",
      },
    },
  },
}
