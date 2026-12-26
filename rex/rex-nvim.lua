-- rex-nvim.lua: helpers for working with Neovim inside Rex blocks.
--
--   local nvim = require("rex-nvim")
--   nvim.is_nvim(block_id)

local rex = rex ---@diagnostic disable-line: undefined-global
local M = {}

local TERMINAL_BLOCK = "com.superlogical.terminal"

-- True when the block's foreground program is Neovim. Returns false for a
-- block that isn't a terminal or when Rex can't describe its process.
function M.is_nvim(block_id)
	if block_id == nil then
		return false
	end
	local ok, proc = pcall(rex.block.call, TERMINAL_BLOCK, "process", { block_id = block_id })
	require("log").log("[is_nvim] block:", block_id, "ok:", ok, "proc:", proc)
	if not ok or type(proc) ~= "table" or type(proc.foreground) ~= "table" then
		return false
	end
	return tostring(proc.foreground.argv0) == "nvim"
end

return M
