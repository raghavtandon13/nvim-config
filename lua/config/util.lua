local M = {}

M.root_markers = { '.git', 'Makefile', '.root' }

--- The project root of a buffer, or the buffer's own directory when it has none.
---@param buf? integer
---@return string
function M.project_root(buf)
    buf = buf or 0
    return vim.fs.root(buf, M.root_markers) or vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ':p:h')
end

--- Name of the project root folder, e.g. "relaycore".
---@param buf? integer
---@return string
function M.project_name(buf) return vim.fn.fnamemodify(M.project_root(buf), ':t') end

return M
