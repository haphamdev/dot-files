-- Autocommands

-- All autocmds in this group will be cleared before sourcing to avoid duplication
local group = vim.api.nvim_create_augroup("user_autocmds", { clear = true })

-- Yanked text flashes briefly
vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Only the active window shows the cursorline
vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
  group = group,
  callback = function()
    vim.wo.cursorline = true
  end,
})
vim.api.nvim_create_autocmd("WinLeave", {
  group = group,
  callback = function()
    vim.wo.cursorline = false
  end,
})

-- Autosave: write modified files 2s after the last normal-mode change (u, dd, p, ...)
-- or after leaving insert mode, and right away when switching buffers or when
-- Neovim loses focus. Each write runs format-on-save. Only real files: special
-- buffers like oil (where a write would apply file operations) and help are skipped.
local autosave_delay_ms = 2000
local autosave_timers = {} ---@type table<integer, uv.uv_timer_t>

local function autosave(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  local bo = vim.bo[buf]
  if
    bo.buftype == ""
    and bo.modifiable
    and not bo.readonly
    and bo.modified
    and vim.api.nvim_buf_get_name(buf) ~= ""
  then
    vim.api.nvim_buf_call(buf, function()
      vim.cmd("silent! update")
    end)
  end
end

local function cancel_autosave(buf)
  local timer = autosave_timers[buf]
  if timer then
    timer:stop()
  end
end

vim.api.nvim_create_autocmd({ "TextChanged", "InsertLeave" }, {
  group = group,
  callback = function(ev)
    local timer = autosave_timers[ev.buf] or vim.uv.new_timer()
    autosave_timers[ev.buf] = timer
    timer:start(
      autosave_delay_ms,
      0,
      vim.schedule_wrap(function()
        -- Back in insert mode by now: the next InsertLeave schedules a new save
        if not vim.api.nvim_get_mode().mode:find("^i") then
          autosave(ev.buf)
        end
      end)
    )
  end,
})

-- Typing again cancels a pending save, so formatting never moves text mid-insert
vim.api.nvim_create_autocmd("InsertEnter", {
  group = group,
  callback = function(ev)
    cancel_autosave(ev.buf)
  end,
})

vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost" }, {
  group = group,
  -- Let the write fire BufWritePre, where conform formats
  nested = true,
  callback = function(ev)
    cancel_autosave(ev.buf)
    autosave(ev.buf)
  end,
})

vim.api.nvim_create_autocmd("BufWipeout", {
  group = group,
  callback = function(ev)
    local timer = autosave_timers[ev.buf]
    if timer then
      timer:stop()
      timer:close()
      autosave_timers[ev.buf] = nil
    end
  end,
})

-- Autoload: 'autoread' (on by default) reloads files changed outside Neovim, but
-- only when Neovim checks; check on focus, buffer switch, and after idling
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "TermLeave" }, {
  group = group,
  callback = function()
    if vim.fn.getcmdwintype() == "" then
      vim.cmd("checktime")
    end
  end,
})
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = group,
  callback = function(ev)
    vim.notify("Reloaded " .. vim.fn.fnamemodify(ev.file, ":t") .. " (changed outside Neovim)")
  end,
})

-- Started with a folder (nvim .): make it the working directory and show an empty
-- buffer instead of oil. <leader>e then opens oil there. Only at startup: :e dir
-- still opens oil.
vim.api.nvim_create_autocmd("VimEnter", {
  group = group,
  callback = function()
    -- By now oil has renamed the folder's buffer (and so the argument) to oil:///path/
    local arg = (vim.fn.argv(0) --[[@as string]]):gsub("^oil://", "")
    if vim.fn.argc() ~= 1 or vim.fn.isdirectory(arg) == 0 then
      return
    end
    vim.fn.chdir(vim.fn.fnamemodify(arg, ":p"))
    local dir_buf = vim.api.nvim_get_current_buf()
    vim.cmd.enew()
    if vim.api.nvim_buf_is_valid(dir_buf) then
      vim.api.nvim_buf_delete(dir_buf, { force = true })
    end
  end,
})

-- Started with no file or folder: q quits from the empty start screen. The key
-- is removed as soon as that buffer is typed in or left, so q records macros again.
vim.api.nvim_create_autocmd("VimEnter", {
  group = group,
  callback = function()
    local buf = vim.api.nvim_get_current_buf()
    if vim.fn.argc() > 0 or vim.api.nvim_buf_get_name(buf) ~= "" or vim.bo[buf].modified then
      return
    end
    vim.keymap.set("n", "q", "<Cmd>quit<CR>", { buffer = buf, desc = "Quit" })
    local tick = vim.api.nvim_buf_get_changedtick(buf)
    vim.api.nvim_create_autocmd({ "InsertEnter", "TextChanged", "BufLeave" }, {
      group = group,
      buffer = buf,
      callback = function(ev)
        -- TextChanged can fire once at startup without a real change
        if ev.event == "TextChanged" and vim.api.nvim_buf_get_changedtick(buf) == tick then
          return
        end
        pcall(vim.keymap.del, "n", "q", { buffer = buf })
        return true -- remove this autocmd
      end,
    })
  end,
})
