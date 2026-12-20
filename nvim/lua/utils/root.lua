-- Project root detection, like LSP: project files first, .git as the fallback, cwd last

local M = {}

-- Nested list = same priority; the nearest match wins within it
M.markers = {
  { "package.json", "go.mod", "Cargo.toml", "pyproject.toml", "Makefile", "lua" },
  ".git",
}

local cache = {} ---@type table<integer, string>

---@param buf? integer
---@return string
function M.get(buf)
  buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
  if cache[buf] then
    return cache[buf]
  end

  local root
  -- An attached LSP client knows the project root best
  local path = vim.api.nvim_buf_get_name(buf)
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    local dir = client.root_dir
    if dir and path ~= "" and vim.fs.relpath(dir, path) then
      root = dir
      break
    end
  end

  root = root or vim.fs.root(buf, M.markers) or vim.fn.getcwd()
  cache[buf] = root
  return root
end

-- Forget cached roots when they may have changed
vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach", "BufFilePost", "BufWritePost", "DirChanged" }, {
  group = vim.api.nvim_create_augroup("utils_root", { clear = true }),
  callback = function()
    cache = {}
  end,
})

return M
