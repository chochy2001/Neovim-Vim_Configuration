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

local function jump(uri, line, col)
    local pos = { line = line - 1, character = col - 1 }
    vim.lsp.util.show_document({ uri = uri, range = { start = pos, ["end"] = pos } }, "utf-8")
end

local function java_source(import_name, word)
    if not (import_name and import_name:match("^java%.") and vim.fn.executable("unzip") == 1) then
        return false
    end
    local home = vim.env.JAVA_HOME
    local archive = home and vim.fs.joinpath(home, "lib", "src.zip")
    if not archive or not vim.uv.fs_stat(archive) then
        return false
    end
    local path = import_name:gsub("%.", "/") .. ".java"
    local list = vim.system({ "unzip", "-Z1", archive, "*/" .. path }, { text = true }):wait()
    local entry = list.code == 0 and list.stdout:match("^([^\n]+)\n?$")
    if not entry then
        return false
    end
    local source = vim.system({ "unzip", "-p", archive, entry }, { text = true }):wait()
    if source.code ~= 0 then
        return false
    end
    for n, line in ipairs(vim.split(source.stdout, "\n", { plain = true })) do
        local col = line:find("%f[%w_]" .. word .. "%f[^%w_]")
        local kind = col and line:sub(1, col - 1):match("^%s*[%w%s]*%f[%w](%a+)%s+$")
        if kind and vim.tbl_contains({ "class", "interface", "enum", "record" }, kind) then
            jump("zipfile://" .. archive .. "::" .. entry, n, col)
            return true
        end
    end
    return false
end

-- Resolve an exact JVM type declaration when the server returns no location.
-- Confirm the package and declaration before jumping; other matches stay in
-- the text picker so references are never presented as definitions.
local function jvm_definition(buf, root, word, row, unchanged, search)
    if
        not vim.tbl_contains({ "java", "kotlin" }, vim.bo[buf].filetype) or not word:match("^[%a_][%w_]*$")
    then
        search()
        return
    end
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local package, import
    for _, line in ipairs(lines) do
        package = package or line:match("^%s*package%s+([%w_.]+)")
        local name = line:match("^%s*import%s+([%w_.]+)")
        if name and name:match("%.([%w_]+)$") == word then
            import = name
            break
        end
    end
    if java_source(import, word) then
        return
    end
    package = import and import:match("^(.*)%.") or package
    local path_reference = lines[row]:find('"' .. word .. '.kt"', 1, true) ~= nil
    local modifiers =
        "(?:public|internal|private|protected|open|abstract|sealed|data|enum|annotation|value|expect|actual|final|static|fun)"
    local decl = "^\\s*(?:"
        .. modifiers
        .. "\\s+)*(?:class|object|interface|typealias|record)\\s+"
        .. word
        .. "\\b"
    local args = { "rg", "--json", "-g", "*.kt", "-g", "*.java", "--", decl, "." }
    vim.system(
        args,
        { cwd = root, text = true },
        vim.schedule_wrap(function(result)
            if not unchanged() then
                return
            end
            local candidates = {}
            if result.code == 0 then
                for record in vim.gsplit(result.stdout, "\n", { plain = true, trimempty = true }) do
                    local value = vim.json.decode(record)
                    if value.type == "match" and value.data.path.text and value.data.lines.text then
                        local path = vim.fs.normalize(vim.fs.joinpath(root, value.data.path.text))
                        local ok, contents = pcall(vim.fn.readfile, path, "", 100)
                        local target_package
                        for _, line in ipairs(ok and contents or {}) do
                            target_package = line:match("^%s*package%s+([%w_.]+)")
                            if target_package then
                                break
                            end
                        end
                        if
                            target_package == package
                            or (path_reference and vim.fs.basename(path) == word .. ".kt")
                        then
                            local col = value.data.lines.text:find("%f[%w_]" .. word .. "%f[^%w_]")
                            if col then
                                candidates[#candidates + 1] = { path, value.data.line_number, col }
                            end
                        end
                    end
                end
            end
            if #candidates == 1 then
                local hit = candidates[1]
                jump(vim.uri_from_fname(hit[1]), hit[2], hit[3])
            else
                search()
            end
        end)
    )
end

local latest_definition = 0

-- Keep definition navigation usable while a server restarts or indexes.
function M.definition()
    latest_definition = latest_definition + 1
    local request = latest_definition
    local api = vim.api
    local buf, win = api.nvim_get_current_buf(), api.nvim_get_current_win()
    local cursor = api.nvim_win_get_cursor(win)
    local changedtick = api.nvim_buf_get_changedtick(buf)
    local word = vim.fn.expand("<cword>")
    local method = "textDocument/definition"
    local cwd = vim.fs.root(buf, ".git") or vim.fn.getcwd()
    local function unchanged()
        return latest_definition == request
            and api.nvim_get_current_win() == win
            and api.nvim_get_current_buf() == buf
            and api.nvim_buf_get_changedtick(buf) == changedtick
            and vim.deep_equal(api.nvim_win_get_cursor(win), cursor)
    end
    local function search()
        if word == "" or vim.fn.executable("rg") ~= 1 then
            vim.notify("No definition found", vim.log.levels.INFO)
            return
        end
        require("telescope.builtin").grep_string({
            cwd = cwd,
            search = word,
            word_match = "-w",
            prompt_title = "Text matches for " .. word,
        })
    end
    local function fallback()
        if vim.fn.executable("rg") == 1 then
            jvm_definition(buf, cwd, word, cursor[1], unchanged, search)
        else
            search()
        end
    end

    if #vim.lsp.get_clients({ bufnr = buf, method = method }) == 0 then
        if not vim.tbl_contains({ "java", "kotlin" }, vim.bo[buf].filetype) then
            vim.cmd.normal({ args = { "gd" }, bang = true })
        end
        if unchanged() then
            fallback()
        end
        return
    end
    vim.lsp.buf_request_all(buf, method, function(client)
        return vim.lsp.util.make_position_params(win, client.offset_encoding)
    end, function(results)
        if not unchanged() then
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
            fallback()
        end
    end)
end

-- User commands
vim.api.nvim_create_user_command("LspRestartDart", M.restart_dart_lsp, { desc = "Restart Dart LSP" })
vim.api.nvim_create_user_command("LspStatus", M.check_lsp_status, { desc = "Check LSP status" })

return M
