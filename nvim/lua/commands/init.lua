-- :ToggleFormatter turns format-on-save off or back on for the current buffer
vim.api.nvim_create_user_command("ToggleFormatter", function()
  vim.b.disable_autoformat = not vim.b.disable_autoformat
  local state = vim.b.disable_autoformat and "off" or "on"
  vim.notify("Format on save " .. state .. " for this buffer")
end, { desc = "Toggle format on save for the current buffer" })
