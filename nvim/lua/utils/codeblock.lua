-- Copy the visual selection to the system clipboard as a markdown code block,
-- headed by the file path (relative to the project root) and the line range.
local M = {}

-- Remove the leading whitespace every non-blank line starts with
local function dedent(lines)
  local prefix
  for _, line in ipairs(lines) do
    if line:find("%S") then
      local indent = line:match("^%s*")
      if not prefix then
        prefix = indent
      else
        local i = 1
        while i <= #prefix and prefix:sub(i, i) == indent:sub(i, i) do
          i = i + 1
        end
        prefix = prefix:sub(1, i - 1)
      end
    end
  end
  if not prefix or prefix == "" then
    return lines
  end
  return vim.tbl_map(function(line)
    return line:sub(1, #prefix) == prefix and line:sub(#prefix + 1) or line:gsub("^%s+$", "")
  end, lines)
end

---@param opts? { dedent?: boolean }
function M.copy(opts)
  opts = opts or {}
  local first, last = vim.fn.line("v"), vim.fn.line(".")
  if first > last then
    first, last = last, first
  end
  vim.cmd("normal! \27") -- leave visual mode

  local lines = vim.api.nvim_buf_get_lines(0, first - 1, last, false)
  if opts.dedent then
    lines = dedent(lines)
  end

  local file = vim.api.nvim_buf_get_name(0)
  local path = file == "" and "[No Name]"
    or vim.fs.relpath(require("utils.root").get(0), file)
    or vim.fn.fnamemodify(file, ":~")
  local range = first == last and tostring(first) or first .. "-" .. last

  -- A fence longer than any backtick run inside the code
  local longest = 2
  for _, line in ipairs(lines) do
    for run in line:gmatch("`+") do
      longest = math.max(longest, #run)
    end
  end
  local fence = string.rep("`", longest + 1)

  local text = table.concat({
    "`" .. path .. ":" .. range .. "`",
    fence .. vim.bo.filetype,
    table.concat(lines, "\n"),
    fence,
  }, "\n") .. "\n"
  vim.fn.setreg("+", text)
  vim.notify(("Copied %s:%s as a code block"):format(path, range))
end

return M
