local M = {}

function M.repository(source)
    return vim.fs.root(source, { { ".git", ".hg", ".svn" } })
end

function M.current()
    local cwd = vim.fn.getcwd()
    return (vim.bo.buftype == "" and M.repository(0)) or M.repository(cwd) or cwd
end

return M
