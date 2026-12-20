---@type vim.lsp.Config
return {
  settings = {
    Lua = {
      -- Neovim runs LuaJIT, and its runtime holds the type definitions for `vim`
      -- require() resolves like Neovim: only lua/<name>.lua or lua/<name>/init.lua,
      -- so require("lualine") is not mistaken for lua/plugins/lualine.lua
      runtime = {
        version = "LuaJIT",
        path = { "lua/?.lua", "lua/?/init.lua" },
        pathStrict = true,
      },
      workspace = {
        checkThirdParty = false,
        library = { vim.env.VIMRUNTIME },
      },
      hint = {
        enable = true,
        paramType = true,
        setType = false,
        -- paramName = "Disable",
        -- semicolon = "Disable",
        -- arrayIndex = "Disable",
      },
      diagnostics = {
        disable = { "incomplete-signature-doc", "trailing-space" },
        unusedLocalExclude = { "_*" },
      },
    },
  },
}
