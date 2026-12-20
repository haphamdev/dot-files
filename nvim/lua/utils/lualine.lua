-- Lualine components

local root = require("utils.root")

local M = {}

-- Project root name, shown only when it differs from cwd
M.root_dir = {
  function()
    return "󱉭 " .. vim.fs.basename(root.get())
  end,
  cond = function()
    return vim.bo.buftype == "" and root.get() ~= vim.fn.getcwd()
  end,
}

-- Path relative to the project root, shortened to the last folders
M.pretty_path = {
  function()
    local path = vim.api.nvim_buf_get_name(0)
    if path == "" then
      return "[No Name]"
    end
    local rel = vim.fs.relpath(root.get(), path) or vim.fn.fnamemodify(path, ":~")
    local parts = vim.split(rel, "/", { plain = true })
    if #parts > 4 then
      parts = { parts[1], "…", unpack(parts, #parts - 2) }
    end
    local out = table.concat(parts, "/")
    if vim.bo.modified then
      out = out .. " ●"
    end
    if vim.bo.readonly then
      out = out .. " 󰌾"
    end
    return out
  end,
}

-- Macro recording register, since cmdheight 0 hides "recording @q"
M.recording = {
  function()
    return "recording @" .. vim.fn.reg_recording()
  end,
  cond = function()
    return vim.fn.reg_recording() ~= ""
  end,
}

return M
