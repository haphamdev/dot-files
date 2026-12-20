-- UI plugins with short setups

vim.pack.add({
  "https://github.com/folke/tokyonight.nvim",
  "https://github.com/nvim-mini/mini.icons",
  "https://github.com/folke/snacks.nvim",
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/folke/noice.nvim",
  "https://github.com/b0o/incline.nvim",
})

-- Colorscheme
vim.cmd.colorscheme("tokyonight-moon")

-- Icons: mini.icons is the single icon source, also standing in for nvim-web-devicons
require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

-- Window labels: file icon and name in each window's top-right corner, [+] when unsaved.
-- The global statusline shows only one file, so each split names its own.
require("incline").setup({
  -- Hide the current window's tag when the cursor is on its line
  hide = { cursorline = "focused_win" },
  -- Look like virtual text: no background, dim gray; dimmer in other windows
  highlight = {
    groups = {
      InclineNormal = { group = "Comment", default = false },
      InclineNormalNC = { group = "NonText", default = false },
    },
  },
  render = function(props)
    local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
    if name == "" then
      name = "[No Name]"
    end
    local icon, icon_hl = MiniIcons.get("file", name)
    return {
      -- Colored icon in the current window, gray elsewhere
      { icon, group = props.focused and icon_hl or "NonText" },
      " ",
      name,
      -- Unsaved marker stands out against the gray
      vim.bo[props.buf].modified and { " [+]", group = "DiagnosticWarn" } or "",
    }
  end,
})

-- Snacks: notifier, indent guides, statuscolumn, word highlighting, smooth scroll
-- Keep the original vim.notify so noice takes over notifications, as LazyVim does
local notify = vim.notify
require("snacks").setup({
  notifier = { enabled = true },
  indent = { enabled = true },
  statuscolumn = { enabled = true },
  -- Highlights the word under the cursor everywhere (needs a language server)
  words = { enabled = true },
  scroll = { enabled = true },
  -- Keymaps live in plugins/picker.lua
  picker = { enabled = true },
  -- Theme synced from the colorscheme; also loads ~/.config/lazygit/config.yml.
  -- Keymap and the window-remembering open() live in plugins/git.lua and utils/lazygit.lua.
  lazygit = {
    config = {
      -- `e` opens the file in the window lazygit was launched from (overrides the preset's new tab)
      os = {
        edit = require("utils.lazygit").edit_command(),
        editAtLine = require("utils.lazygit").edit_command({ at_line = true }),
      },
    },
    theme = {
      activeBorderColor = { fg = "WarningMsg", bold = true },
    },
  },
})
vim.notify = notify

-- Jump between occurrences of the word under the cursor
vim.keymap.set("n", "]]", function()
  Snacks.words.jump(vim.v.count1)
end, { desc = "Next reference" })
vim.keymap.set("n", "[[", function()
  Snacks.words.jump(-vim.v.count1)
end, { desc = "Previous reference" })

-- Delete buffers without closing their windows
vim.keymap.set("n", "<leader>bd", function()
  Snacks.bufdelete()
end, { desc = "Delete buffer" })
vim.keymap.set("n", "<leader>bD", function()
  Snacks.bufdelete({
    filter = function(buf)
      return not vim.bo[buf].modified
    end,
  })
end, { desc = "Delete all saved buffers" })

-- Dismiss notifications
vim.keymap.set("n", "<leader>un", function()
  Snacks.notifier.hide()
end, { desc = "Dismiss all notifications" })

-- Floating : command line, message routing, and notifications (LazyVim's settings)
require("noice").setup({
  lsp = {
    override = {
      ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
      ["vim.lsp.util.stylize_markdown"] = true,
    },
  },
  routes = {
    -- Write and undo/redo messages go to the small corner view
    {
      filter = {
        event = "msg_show",
        any = {
          { find = "%d+L, %d+B" },
          { find = "; after #%d+" },
          { find = "; before #%d+" },
        },
      },
      view = "mini",
    },
  },
  presets = {
    bottom_search = true,
    command_palette = true,
    long_message_to_split = true,
  },
})

-- Full message history, including messages that were not shown as toasts
vim.keymap.set("n", "<leader>snh", function()
  require("noice").cmd("history")
end, { desc = "Noice history" })
