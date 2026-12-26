-- rex_nav: move between Neovim windows and Rex panes with Ctrl+hjkl.
-- Will move to its own plugin later.

local M = {}

-- Ask Rex to move focus to the neighbouring pane.
-- direction: "left" | "down" | "up" | "right"
function M.rex_focus(direction)
  vim.system({ "rex", "focus", direction }, { text = true }, function(res)
    if res.code ~= 0 then
      vim.schedule(function()
        vim.notify("rex focus " .. direction .. " failed: " .. (res.stderr or ""), vim.log.levels.ERROR)
      end)
    end
  end)
end

-- Is the current Neovim window at the edge in this direction?
-- winnr("h") is the number of the window to the left, or the current
-- window's own number when there is none, so equal numbers mean "edge".
local wincmd_keys = { left = "h", down = "j", up = "k", right = "l" }

function M.at_edge(direction)
  return vim.fn.winnr() == vim.fn.winnr(wincmd_keys[direction])
end

-- Move to the Neovim window in this direction; at the edge, hand the move to
-- Rex. Outside Rex (no $REX_BLOCK) the edge is just the edge.
function M.navigate(direction)
  if not M.at_edge(direction) then
    vim.cmd("wincmd " .. wincmd_keys[direction])
  elseif vim.env.REX_BLOCK then
    M.rex_focus(direction)
  end
end

for key, direction in pairs({ ["<C-h>"] = "left", ["<C-j>"] = "down", ["<C-k>"] = "up", ["<C-l>"] = "right" }) do
  vim.keymap.set("n", key, function()
    M.navigate(direction)
  end, { desc = "Go to window/pane " .. direction })
end

return M
