-- Lazygit inside Neovim: `e` on a file opens it in the window lazygit was launched from,
-- instead of a new tab (Snacks' nvim-remote preset) or a nested Neovim.

local M = {}

-- Window lazygit was launched from; files opened with `e` go here
local origin_win = nil

-- Open lazygit, remembering the current window
function M.open()
  origin_win = vim.api.nvim_get_current_win()
  Snacks.lazygit()
end

-- Focus the launch window. If it was closed meanwhile, --remote uses the current window.
function M.focus_origin()
  if origin_win and vim.api.nvim_win_is_valid(origin_win) then
    pcall(vim.api.nvim_set_current_win, origin_win)
  end
end

-- Talk to the Neovim that started lazygit ($NVIM is its RPC socket)
local server = 'nvim --server "$NVIM"'

-- Build lazygit's os.edit / os.editAtLine command, in fish syntax: lazygit runs it with $SHELL.
-- lazygit fills in {{filename}} (already quoted) and {{line}}.
---@param opts? { at_line?: boolean }
---@return string
function M.edit_command(opts)
  local at_line = opts and opts.at_line

  -- Outside Neovim: just run nvim on the file
  local outside = at_line and "nvim +{{line}} -- {{filename}}" or "nvim -- {{filename}}"

  -- Inside Neovim: quit lazygit, focus the launch window, open the file there
  local inside = {
    server .. ' --remote-send "q"',
    server .. [[ --remote-send '<Cmd>lua require("utils.lazygit").focus_origin()<CR>']],
    server .. " --remote {{filename}}",
  }
  if at_line then
    inside[#inside + 1] = server .. ' --remote-send ":{{line}}<CR>"'
  end

  return ('begin; if test -z "$NVIM"; %s; else; %s; end; end'):format(outside, table.concat(inside, "; "))
end

return M
