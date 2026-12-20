-- Tagged releases come with a prebuilt fuzzy matcher, which blink downloads on first start
vim.pack.add({
  { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("^1") },
})

local function mini_icon(ctx)
  return MiniIcons.get("lsp", ctx.kind)
end

require("blink.cmp").setup({
  -- Ctrl-n/Ctrl-p select, Ctrl-y accepts; Enter always inserts a newline
  -- Ctrl-k is left alone: the terminal uses it to move between panes
  keymap = { preset = "default", ["<C-k>"] = false },
  completion = {
    accept = { auto_brackets = { enabled = true } },
    documentation = { auto_show = true, auto_show_delay_ms = 200 },
    -- Copilot shows inline suggestions; a second ghost text would clash with it
    ghost_text = { enabled = false },
    menu = {
      draw = {
        -- Labels from language servers are colorized by Treesitter
        treesitter = { "lsp" },
        components = {
          -- Kind icons come from mini.icons, the shared icon set
          kind_icon = {
            text = function(ctx)
              return mini_icon(ctx) .. ctx.icon_gap
            end,
            highlight = function(ctx)
              local _, hl = mini_icon(ctx)
              return hl
            end,
          },
          kind = {
            highlight = function(ctx)
              local _, hl = mini_icon(ctx)
              return hl
            end,
          },
        },
      },
    },
  },
  -- Signature help pops up by itself inside a function call's arguments
  signature = { enabled = true },
  cmdline = {
    completion = {
      -- The menu opens by itself for : commands only (not / or ? searches)
      menu = {
        auto_show = function()
          return vim.fn.getcmdtype() == ":"
        end,
      },
      list = { selection = { preselect = false } },
    },
  },
})
