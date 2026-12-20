vim.pack.add({ "https://github.com/stevearc/conform.nvim" })

-- Neovim has no filetype for .mdx files; without one they would not be formatted
vim.filetype.add({ extension = { mdx = "mdx" } })

-- oxfmt only runs in projects set up for it: an oxfmt config file, or a Vite+
-- vite.config that imports vite-plus. Other projects keep prettier.
local function has_oxfmt_config(dirname)
  if vim.fs.root(dirname, { ".oxfmtrc.json", ".oxfmtrc.jsonc", "oxfmt.config.ts", "oxfmt.config.mts" }) then
    return true
  end
  local vite = vim.fs.find({ "vite.config.ts", "vite.config.js" }, { path = dirname, upward = true })[1]
  if vite then
    for line in io.lines(vite) do
      if line:find("vite-plus", 1, true) then
        return true
      end
    end
  end
  return false
end

local web = { "oxfmt", "prettierd", "prettier", stop_after_first = true }

require("conform").setup({
  formatters_by_ft = {
    javascript = web,
    typescript = web,
    javascriptreact = web,
    typescriptreact = web,
    json = web,
    css = web,
    scss = web,
    less = web,
    html = web,
    markdown = web,
    mdx = web,
    yaml = web,
    lua = { "stylua" },
    sh = { "shfmt" },
    fish = { "fish_indent" },
    -- Uses the project's vendor/bin/pint, or a global pint
    php = { "pint" },
  },
  formatters = {
    oxfmt = {
      condition = function(_, ctx)
        return has_oxfmt_config(ctx.dirname)
      end,
    },
  },
  -- :ToggleFormatter sets vim.b.disable_autoformat (see lua/commands/init.lua)
  format_on_save = function(buf)
    if vim.b[buf].disable_autoformat then
      return
    end
    return { timeout_ms = 1000, lsp_format = "fallback" }
  end,
})

-- Format now: the whole buffer, or the selected lines in visual mode
vim.keymap.set({ "n", "x" }, "<leader>cf", function()
  require("conform").format({ timeout_ms = 1000, lsp_format = "fallback" })
end, { desc = "Format" })
