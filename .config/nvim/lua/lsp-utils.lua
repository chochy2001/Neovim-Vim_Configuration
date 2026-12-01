-- LSP management utilities
local M = {}

-- Restart Dart LSP when there are issues
M.restart_dart_lsp = function()
    if vim.bo.filetype ~= "dart" then
        vim.notify("Open a Dart buffer before restarting its LSP", vim.log.levels.WARN)
        return
    end
    require("flutter-tools.lsp").restart()
end

-- Check LSP status
M.check_lsp_status = function()
    local clients = vim.lsp.get_clients()
    if #clients == 0 then
        vim.notify("No active LSP clients", vim.log.levels.WARN)
        return
    end
    for _, client in ipairs(clients) do
        vim.notify(string.format("LSP: %s (id: %d)", client.name, client.id), vim.log.levels.INFO)
    end
end

-- Keep definition navigation usable while a server restarts or indexes.
function M.definition()
    local api = vim.api
    local buf, win = api.nvim_get_current_buf(), api.nvim_get_current_win()
    local cursor = api.nvim_win_get_cursor(win)
    local word = vim.fn.expand("<cword>")
    local method = "textDocument/definition"
    local function search()
        if word == "" or vim.fn.executable("rg") ~= 1 then
            vim.notify("No definition found", vim.log.levels.INFO)
            return
        end
        require("telescope.builtin").grep_string({
            cwd = vim.fs.root(buf, ".git") or vim.fn.getcwd(),
            search = word,
            word_match = "-w",
            prompt_title = "Text matches for " .. word,
        })
    end

    if #vim.lsp.get_clients({ bufnr = buf, method = method }) == 0 then
        vim.cmd.normal({ args = { "gd" }, bang = true })
        if vim.deep_equal(api.nvim_win_get_cursor(win), cursor) then
            search()
        end
        return
    end
    vim.lsp.buf_request_all(buf, method, function(client)
        return vim.lsp.util.make_position_params(win, client.offset_encoding)
    end, function(results)
        if
            api.nvim_get_current_win() ~= win
            or api.nvim_get_current_buf() ~= buf
            or not vim.deep_equal(api.nvim_win_get_cursor(win), cursor)
        then
            return
        end
        local items, seen, target, encoding = {}, {}
        for id, reply in pairs(results) do
            local client = vim.lsp.get_client_by_id(id)
            if client and reply.result and reply.result ~= vim.NIL then
                local locations = vim.islist(reply.result) and reply.result or { reply.result }
                for _, location in ipairs(locations) do
                    local item = vim.lsp.util.locations_to_items({ location }, client.offset_encoding)[1]
                    if item then
                        local key = table.concat({ item.filename, item.lnum, item.col }, ":")
                        if not seen[key] then
                            seen[key] = true
                            items[#items + 1] = item
                            target, encoding = location, client.offset_encoding
                        end
                    end
                end
            end
        end
        if #items == 1 then
            vim.lsp.util.show_document(target, encoding, { focus = true })
        elseif #items > 1 then
            vim.fn.setqflist({}, " ", { title = "Definitions for " .. word, items = items })
            vim.cmd("botright copen")
        else
            search()
        end
    end)
end

-- User commands
vim.api.nvim_create_user_command("LspRestartDart", M.restart_dart_lsp, { desc = "Restart Dart LSP" })
vim.api.nvim_create_user_command("LspStatus", M.check_lsp_status, { desc = "Check LSP status" })

return M
