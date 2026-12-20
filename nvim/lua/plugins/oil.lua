-- File explorer: directories are buffers; rename, move, and delete by editing text, then :w

vim.pack.add({ "https://github.com/stevearc/oil.nvim" })

local oil = require("oil")

oil.setup({
  -- Replace netrw
  default_file_explorer = true,
  -- Only the icon before the name; permissions, size and date are drawn on the
  -- right by utils/oil_details.lua (so they can no longer be edited to chmod)
  columns = { "icon" },
  view_options = { show_hidden = true },
  -- Renaming a file asks the LSP to update imports and saves those edits
  lsp_file_methods = {
    enabled = true,
    autosave_changes = true,
  },
  float = {
    max_width = 0.6, -- 60% of the screen
    border = "rounded",
    -- <C-p> preview splits the float; below keeps both at full width
    preview_split = "below",
  },
  keymaps = {
    ["h"] = { "actions.parent", mode = "n" },
    ["l"] = { "actions.select", mode = "n" },
    ["q"] = { "actions.close", mode = "n" },
  },
})

require("utils.oil_details").setup()

-- Closing the oil float also closes its preview. Oil closes the preview only on
-- entering another buffer, so it stays when the window below shows the same folder.
vim.api.nvim_create_autocmd("WinClosed", {
  callback = function(ev)
    local win = tonumber(ev.match)
    if not (win and vim.api.nvim_win_is_valid(win) and vim.w[win].is_oil_win) then
      return
    end
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if w ~= win and vim.w[w].oil_preview then
        pcall(vim.api.nvim_win_close, w, true)
      end
    end
  end,
})

vim.keymap.set("n", "<leader>e", function()
  -- Opens with the preview on; <C-p> hides it. From an oil buffer, open the same
  -- folder (oil's default would be its parent)
  oil.open_float(oil.get_current_dir(), { preview = {} })
end, { desc = "File explorer (oil)" })
