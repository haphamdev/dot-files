-- log.lua: append timestamped lines to /tmp/rex-log/logs.txt.
--
--   local logger = require("log")
--   logger.log("view:", view, 42)   -- tables are dumped
--   logger.dump(tbl)                -- table -> readable string

local rex = rex ---@diagnostic disable-line: undefined-global
local M = {}

local LOG_DIR = "/tmp/rex-log"
local LOG_FILE = LOG_DIR .. "/logs.txt"

-- Turn any value into a readable string, expanding tables a few levels deep.
function M.dump(v, depth)
	depth = depth or 0
	if type(v) ~= "table" or depth > 3 then
		return tostring(v)
	end
	local parts = {}
	for k, x in pairs(v) do
		table.insert(parts, tostring(k) .. "=" .. M.dump(x, depth + 1))
	end
	return "{" .. table.concat(parts, ", ") .. "}"
end

-- Accepts any values and creates the folder on first use.
function M.log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		table.insert(parts, M.dump((select(i, ...))))
	end
	local line = os.date("%Y-%m-%d %H:%M:%S") .. " " .. table.concat(parts, " ") .. "\n"

	local f = io.open(LOG_FILE, "a")
	if f == nil then
		-- Folder probably missing (e.g. /tmp was cleared): create it and retry.
		rex.exec({ "/bin/mkdir", "-p", LOG_DIR }, { timeout = 5 })
		f = io.open(LOG_FILE, "a")
	end
	if f == nil then
		rex.log("log: cannot open " .. LOG_FILE)
		return
	end
	f:write(line)
	f:close()
end

return M
