-- Small highlights: TODO-style comments and color codes

vim.pack.add({
  "https://github.com/folke/todo-comments.nvim",
  "https://github.com/brenoprata10/nvim-highlight-colors",
})

-- TODO, FIXME, HACK, NOTE, ... with defaults
require("todo-comments").setup()

-- Paint color codes as backgrounds
require("nvim-highlight-colors").setup({
  render = "background",
  enable_hex = true,
  enable_short_hex = true,
  enable_rgb = true,
  enable_hsl = true,
  enable_ansi = true,
  enable_var_usage = true,
  enable_named_colors = false,
  enable_tailwind = false,
})

-- Turn off Neovim's LSP document colors, so colors aren't painted twice
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("no_lsp_document_color", { clear = true }),
  callback = function(ev)
    vim.lsp.document_color.enable(false, { bufnr = ev.buf })
  end,
})
