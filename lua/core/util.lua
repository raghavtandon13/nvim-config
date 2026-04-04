local M = {}

function M.root(bufnr)
  bufnr = bufnr or 0
  local markers = { ".git", "Makefile", ".root", "package.json", "Cargo.toml", "go.mod" }
  local name = vim.api.nvim_buf_get_name(bufnr)
  local path = name ~= "" and vim.fs.dirname(name) or vim.uv.cwd()
  return vim.fs.root(path, markers) or vim.uv.cwd()
end

function M.root_name(bufnr)
  return vim.fs.basename(M.root(bufnr))
end

function M.feedkeys(keys, mode)
  local resolved = vim.api.nvim_replace_termcodes(keys, true, false, true)
  vim.api.nvim_feedkeys(resolved, mode or "m", false)
end

return M
