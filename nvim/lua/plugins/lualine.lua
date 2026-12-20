-- Statusline: one global bar

vim.pack.add({ "https://github.com/nvim-lualine/lualine.nvim" })

local lualine = require("lualine")
local c = require("utils.lualine")

lualine.setup({
  options = {
    theme = "auto",
    globalstatus = true,
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch" },
    lualine_c = {
      c.root_dir,
      { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
      c.pretty_path,
    },
    lualine_x = {
      c.recording,
      "diagnostics",
      {
        "diff",
        -- Counts from gitsigns, which already tracks the hunks
        source = function()
          local s = vim.b.gitsigns_status_dict
          if s then
            return { added = s.added, modified = s.changed, removed = s.removed }
          end
        end,
      },
    },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
})

-- Refresh when a macro starts or stops; reg_recording() is cleared only after RecordingLeave
vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
  group = vim.api.nvim_create_augroup("lualine_recording", { clear = true }),
  callback = function()
    vim.schedule(function()
      lualine.refresh({ place = { "statusline" } })
    end)
  end,
})
