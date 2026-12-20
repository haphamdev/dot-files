-- Oil details (permissions, size, date) as right-aligned virtual text, so the
-- icon and name stay on the left. Display only: editing lines works as usual.
-- Only lines on screen are read; results are cached until the buffer changes.
-- Details are hidden on narrow windows and on lines whose name would reach them.
local M = {}

local MIN_WIN_WIDTH = 60
local ns = vim.api.nvim_create_namespace("oil_details")
local cache = {} ---@type table<integer, { tick: integer, dir: string, chunks: table<string, table|false> }>

local function set_highlights()
  for name, link in pairs({
    OilDetailRead = "DiagnosticWarn",
    OilDetailWrite = "DiagnosticError",
    OilDetailExec = "String",
    OilDetailNone = "NonText",
    OilDetailSize = "Comment",
    OilDetailDate = "NonText",
  }) do
    vim.api.nvim_set_hl(0, name, { link = link, default = true })
  end
end

local perm_hl = { r = "OilDetailRead", w = "OilDetailWrite", ["-"] = "OilDetailNone" }

local function permission_chunks(mode, chunks)
  local bits = "rwxrwxrwx"
  for i = 1, 9 do
    local on = bit.band(mode, bit.lshift(1, 9 - i)) ~= 0
    local char = on and bits:sub(i, i) or "-"
    chunks[#chunks + 1] = { char, perm_hl[char] or "OilDetailExec" }
  end
end

local function size_text(stat)
  if stat.type == "directory" then
    return "-"
  end
  local size = stat.size
  if size >= 1e9 then
    return ("%.1fG"):format(size / 1e9)
  elseif size >= 1e6 then
    return ("%.1fM"):format(size / 1e6)
  elseif size >= 1e3 then
    return ("%.1fk"):format(size / 1e3)
  end
  return tostring(size)
end

local current_year = os.date("%Y")

local function date_text(sec)
  if os.date("%Y", sec) ~= current_year then
    return os.date("%b %d  %Y", sec)
  end
  return os.date("%b %d %H:%M", sec)
end

---@return table|false chunks, or false when the file cannot be read
local function details(path)
  local stat = vim.uv.fs_stat(path) or vim.uv.fs_lstat(path)
  if not stat then
    return false
  end
  local chunks = {}
  permission_chunks(stat.mode, chunks)
  chunks[#chunks + 1] = { ("  %6s"):format(size_text(stat)), "OilDetailSize" }
  chunks[#chunks + 1] = { "  " .. date_text(stat.mtime.sec) .. " ", "OilDetailDate" }
  return chunks
end

local function chunks_width(chunks)
  local width = 0
  for _, chunk in ipairs(chunks) do
    width = width + vim.api.nvim_strwidth(chunk[1])
  end
  return width
end

function M.setup()
  set_highlights()
  vim.api.nvim_create_autocmd("ColorScheme", { callback = set_highlights })
  vim.api.nvim_create_autocmd("BufWipeout", {
    callback = function(ev)
      cache[ev.buf] = nil
    end,
  })

  local oil = require("oil")
  local win_ok = {} ---@type table<integer, { textoff: integer, width: integer }>

  vim.api.nvim_set_decoration_provider(ns, {
    on_win = function(_, win, buf)
      win_ok[win] = nil
      if vim.bo[buf].filetype ~= "oil" then
        return false
      end
      local width = vim.api.nvim_win_get_width(win)
      if width < MIN_WIN_WIDTH then
        return false
      end
      local tick = vim.api.nvim_buf_get_changedtick(buf)
      local c = cache[buf]
      if not c or c.tick ~= tick then
        local dir = oil.get_current_dir(buf)
        if not dir then
          return false
        end
        cache[buf] = { tick = tick, dir = dir, chunks = {} }
      end
      win_ok[win] = { textoff = vim.fn.getwininfo(win)[1].textoff, width = width }
    end,

    on_line = function(_, win, buf, row)
      local w = win_ok[win]
      if not w then
        return
      end
      local entry = oil.get_entry_on_line(buf, row + 1)
      if not entry then
        return -- a new line, not on disk yet
      end
      local c = cache[buf]
      local chunks = c.chunks[entry.name]
      if chunks == nil then
        chunks = details(c.dir .. entry.name)
        c.chunks[entry.name] = chunks
      end
      if not chunks then
        return
      end
      -- Skip the line when the name would run into the details
      local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ""
      local text_width = vim.api.nvim_strwidth((line:gsub("^/%d+ ", "")))
      if w.textoff + text_width + 2 + chunks_width(chunks) > w.width then
        return
      end
      vim.api.nvim_buf_set_extmark(buf, ns, row, 0, {
        virt_text = chunks,
        virt_text_pos = "right_align",
        ephemeral = true,
      })
    end,
  })
end

return M
