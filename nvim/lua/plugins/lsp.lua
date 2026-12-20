vim.pack.add({
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
  "https://github.com/neovim/nvim-lspconfig",
})

-- Mason puts its bin folder on PATH, so servers and formatters are found by name
require("mason").setup()

-- Installs missing tools on start; never updates the ones already installed
require("mason-tool-installer").setup({
  ensure_installed = {
    -- servers
    "lua-language-server",
    "vtsls",
    "eslint-lsp",
    "oxlint",
    "tailwindcss-language-server",
    "css-lsp",
    "rust-analyzer",
    "copilot-language-server",
    "vue-language-server",
    "intelephense",
    "fish-lsp",
    -- formatters
    "prettier",
    "prettierd",
    "oxfmt",
    "stylua",
    "shfmt",
  },
  auto_update = false,
  run_on_start = true,
})

-- Every server gets blink.cmp's completion capabilities, and is told the client
-- handles file renames (oil uses this to update imports)
vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities({
    workspace = {
      fileOperations = {
        didRename = true,
        willRename = true,
      },
    },
  }),
})

-- Diagnostics look: underlined, refreshed only after leaving insert mode, worst severity first
local icons = require("utils.icons").diagnostics
local severity = vim.diagnostic.severity
vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  virtual_text = {
    spacing = 4,
    prefix = "●",
    source = "if_many",
  },
  signs = {
    text = {
      [severity.ERROR] = icons.Error,
      [severity.WARN] = icons.Warn,
      [severity.HINT] = icons.Hint,
      [severity.INFO] = icons.Info,
    },
  },
  -- ]d/[d (Neovim defaults) and ]e/[e open the diagnostic float on each jump
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
    end,
  },
})

vim.keymap.set("n", "]e", function()
  vim.diagnostic.jump({ count = 1, severity = severity.ERROR })
end, { desc = "Next error" })
vim.keymap.set("n", "[e", function()
  vim.diagnostic.jump({ count = -1, severity = severity.ERROR })
end, { desc = "Previous error" })

-- TypeScript: jump to the real source (.js/.ts) instead of the .d.ts declaration file
local function ts_source_definition(client)
  local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
  client:exec_cmd({
    title = "Go to source definition",
    command = "typescript.goToSourceDefinition",
    arguments = { params.textDocument.uri, params.position },
  }, { bufnr = 0 }, function(err, result)
    if err or not result or vim.tbl_isempty(result) then
      vim.notify("No source definition found", vim.log.levels.WARN)
      return
    end
    vim.lsp.util.show_document(result[1], client.offset_encoding, { focus = true })
  end)
end

-- Buffer-local LSP keymaps; buffers without a server keep the Vim meaning of these keys
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp_keymaps", { clear = true }),
  callback = function(ev)
    local map = function(lhs, rhs, desc, mode)
      vim.keymap.set(mode or "n", lhs, rhs, { buffer = ev.buf, desc = desc })
    end

    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client:supports_method("textDocument/definition") then
      map("gd", function()
        Snacks.picker.lsp_definitions()
      end, "Go to definition")
    end

    -- gD: source definition when vtsls serves this buffer, declaration elsewhere
    map("gD", function()
      local ts = vim.lsp.get_clients({ bufnr = 0, name = "vtsls" })[1]
      if ts then
        ts_source_definition(ts)
      else
        Snacks.picker.lsp_declarations()
      end
    end, "Go to source definition / declaration")

    -- Override Neovim's defaults, which fill the quickfix list, with the picker
    map("grr", function()
      Snacks.picker.lsp_references()
    end, "References")
    map("gri", function()
      Snacks.picker.lsp_implementations()
    end, "Implementations")
    map("grt", function()
      Snacks.picker.lsp_type_definitions()
    end, "Type definitions")
    map("<leader>ss", function()
      Snacks.picker.lsp_symbols()
    end, "Document symbols")
    map("<leader>sS", function()
      Snacks.picker.lsp_workspace_symbols()
    end, "Workspace symbols")
    map("<leader>cr", vim.lsp.buf.rename, "Rename")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "x" })
    map("<leader>uh", function()
      local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf })
      vim.lsp.inlay_hint.enable(not enabled, { bufnr = ev.buf })
    end, "Toggle inlay hints")
  end,
})

-- nvim-lspconfig supplies each server's defaults (cmd, filetypes, root markers);
-- after/lsp/<name>.lua adds per-server settings on top, merged by Neovim.
-- Vue: vue_ls handles the HTML/CSS parts of .vue files; vtsls handles the TypeScript
-- through the @vue/typescript-plugin (see after/lsp/vtsls.lua)
vim.lsp.enable({
  "eslint",
  "oxlint",
  "lua_ls",
  "cssls",
  "vtsls",
  "tailwindcss",
  "rust_analyzer",
  "vue_ls",
  "intelephense",
  "fish_lsp",
})
