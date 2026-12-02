local failures = {}
local function test(name, fn)
    local ok, err = pcall(fn)
    if ok then
        print("PASS " .. name)
    else
        table.insert(failures, name .. ": " .. tostring(err))
        print("FAIL " .. failures[#failures])
    end
end
local function eq(expected, actual)
    assert(
        vim.deep_equal(expected, actual),
        "expected " .. vim.inspect(expected) .. ", got " .. vim.inspect(actual)
    )
end
local errors = _G.nvim_test_startup_errors or {}
if vim.v.errmsg ~= "" then
    errors[#errors + 1] = vim.v.errmsg
end
local notify = vim.notify
vim.notify = function(msg, level, opts)
    -- Errors, and deprecation warnings: they become errors in the next release.
    if level == vim.log.levels.ERROR or tostring(msg):find("deprecated", 1, true) then
        table.insert(errors, tostring(msg))
    end
    notify(msg, level, opts)
end
local config = require("lazy.core.config")
local native_validate = vim.validate
test("Tagbar gives a fallback when the ctags version probe has no result", function()
    local bin = vim.fn.exepath(vim.v.progpath)
    assert(bin ~= "", "Cannot find this Neovim executable for the ctags probe fixture")
    local previous_bin = vim.g.tagbar_ctags_bin
    local system, previous_notify = vim.system, vim.notify
    local attempts, message = 0, nil
    vim.g.tagbar_ctags_bin = bin
    vim.system = function(args, ...)
        if args[1] == bin and args[2] == "--version" then
            attempts = attempts + 1
            return { wait = function() end }
        end
        return system(args, ...)
    end
    vim.notify = function(msg, level, opts)
        if level == vim.log.levels.INFO then
            message = msg
        end
        previous_notify(msg, level, opts)
    end
    local error_count = #errors
    local ok, err = pcall(vim.api.nvim_feedkeys, vim.keycode("<leader>tb"), "mx", false)
    local drained = false
    vim.schedule(function()
        drained = true
    end)
    local completed = vim.wait(1000, function()
        return drained
    end)
    vim.g.tagbar_ctags_bin = previous_bin
    vim.system, vim.notify = system, previous_notify
    assert(ok, err)
    assert(completed, "Scheduled plugin notifications did not run")
    eq(1, attempts)
    eq(error_count, #errors)
    assert(message and message:find("<leader>fs", 1, true), "Missing the LSP symbols fallback")
end)
test("all configured plugins load", function()
    local names = vim.tbl_keys(config.plugins)
    table.sort(names)
    require("lazy").load({ plugins = names })
    vim.wait(500)
    for _, name in ipairs(names) do
        local p = config.plugins[name]
        assert(p._.loaded, name .. " failed to load")
    end
end)
test("compatibility adapter preserves Neovim APIs", function()
    assert(vim.validate == native_validate, "vim.validate was replaced globally")
    local colors = require("git-conflict.colors")
    assert(colors.shade_color(0x808080, -50) == "#404040")
end)
test("long Telescope paths show the full basename and distinguish source sets", function()
    local make_entry = require("telescope.make_entry").gen_from_vimgrep({ cwd = vim.fn.getcwd() })
    local filename = "PoliticasKioscoContractTest.kt"
    local sep = package.config:sub(1, 1)
    local results = {}
    for _, source_set in ipairs({ "main", "test" }) do
        local relative = table.concat({
            "applicationmodule", "src", source_set, "java", "companynamespace", "kiosco", filename,
        }, sep)
        local entry = make_entry(relative .. ":12:7: matched text")
        local display = entry.display(entry)
        assert(display:find(filename, 1, true), display)
        assert(display:find(source_set, 1, true), display)
        assert(not display:find("applicationmodule", 1, true), display)
        assert(display:find(":12:7:", 1, true), display)
        eq(vim.fs.normalize(vim.fs.joinpath(vim.fn.getcwd(), relative)), vim.fs.normalize(entry.path))
        results[source_set] = display
    end
    assert(results.main ~= results.test, "same-name files collapsed into the same result")
end)
test("Telescope ignores exact directory names with either path separator", function()
    local patterns = require("telescope.config").values.file_ignore_patterns
    local function ignored(path)
        return vim.iter(patterns):any(function(pattern)
            return path:find(pattern) ~= nil
        end)
    end
    for _, sep in ipairs({ "/", "\\" }) do
        for _, name in ipairs({ ".git", ".hg", ".svn", "node_modules" }) do
            assert(ignored(name .. sep .. "sample.txt"), name)
            assert(ignored("nested" .. sep .. name .. sep .. "sample.txt"), name)
        end
        assert(not ignored("src" .. sep .. "agit" .. sep .. "sample.txt"))
        assert(not ignored("src" .. sep .. "node_modules_notes" .. sep .. "sample.txt"))
        assert(not ignored("src" .. sep .. "my_node_modules.md"))
    end
end)
test("class text objects preserve native diff motions in diff windows", function()
    local previous = vim.api.nvim_get_current_tabpage()
    vim.cmd.tabnew()
    local tab = vim.api.nvim_get_current_tabpage()
    local function fixture(value)
        vim.api.nvim_buf_set_lines(0, 0, -1, false, { "first", "second", value, "last" })
        vim.cmd.diffthis()
    end
    local ok, err = pcall(function()
        fixture("left")
        vim.cmd.vnew()
        fixture("right")
        vim.cmd.diffupdate()
        vim.api.nvim_win_set_cursor(0, { 1, 0 })
        vim.api.nvim_feedkeys("]c", "mx", false)
        eq(3, vim.fn.line("."))
        vim.api.nvim_win_set_cursor(0, { 4, 0 })
        vim.api.nvim_feedkeys("v[c", "mx", false)
        eq(3, vim.fn.line("."))
        eq("v", vim.fn.mode())
        vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
    end)
    vim.api.nvim_set_current_tabpage(tab)
    vim.cmd("tabclose!")
    vim.api.nvim_set_current_tabpage(previous)
    assert(ok, tostring(err))
end)
test("project file, word and text search use the current file's nearest repository root", function()
    local dir = vim.fn.tempname()
    vim.fn.mkdir(dir .. "/.git", "p")
    vim.fn.mkdir(dir .. "/nested/.hg", "p")
    vim.fn.mkdir(dir .. "/nested/src", "p")
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].buftype = ""
    vim.api.nvim_buf_set_name(buf, dir .. "/nested/src/source.txt")
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "searchTarget" })
    local builtin = require("telescope.builtin")
    local grep, live_grep, find_files = builtin.grep_string, builtin.live_grep, builtin.find_files
    local executable = vim.fn.executable
    local args, live_args, file_roots = nil, nil, {}
    builtin.grep_string = function(opts)
        args = opts
    end
    builtin.live_grep = function(opts)
        live_args = opts
    end
    builtin.find_files = function(opts)
        file_roots[#file_roots + 1] = vim.uv.fs_realpath(opts and opts.cwd or vim.fn.getcwd())
    end
    vim.fn.executable = function(exe)
        return exe == "rg" and 1 or executable(exe)
    end
    local ok, err = pcall(vim.api.nvim_buf_call, buf, function()
        vim.api.nvim_win_set_cursor(0, { 1, 0 })
        vim.cmd.ProjectGrepWord()
        local command_args = assert(args, "ProjectGrepWord did not open the picker")
        args = nil
        vim.api.nvim_feedkeys(vim.keycode("<leader>fw"), "mx", false)
        eq(command_args, args)
        vim.api.nvim_feedkeys(vim.keycode("<leader>fg"), "mx", false)
        vim.api.nvim_feedkeys(vim.keycode("<leader>ff"), "mx", false)
        vim.api.nvim_feedkeys(vim.keycode("<leader>."), "mx", false)
    end)
    builtin.grep_string, builtin.live_grep = grep, live_grep
    builtin.find_files = find_files
    vim.fn.executable = executable
    local expected_root = vim.uv.fs_realpath(dir .. "/nested")
    local actual_root = args and vim.uv.fs_realpath(args.cwd)
    local live_root = live_args and vim.uv.fs_realpath(live_args.cwd)
    vim.api.nvim_buf_delete(buf, { force = true })
    vim.fn.delete(dir, "rf")
    assert(ok, tostring(err))
    assert(expected_root, "could not resolve the fixture directory")
    eq(expected_root, actual_root)
    assert(live_args, "Space f g did not open live grep")
    eq(expected_root, live_root)
    eq({ expected_root, expected_root }, file_roots)
    eq("searchTarget", args.search)
    eq("-w", args.word_match)
    eq({ "--case-sensitive" }, args.additional_args)
end)
test("document symbols only use clients that support the current buffer", function()
    local builtin = require("telescope.builtin")
    local get_clients, symbols, notify = vim.lsp.get_clients, builtin.lsp_document_symbols, vim.notify
    local eligible = false
    local calls, messages = 0, {}
    vim.lsp.get_clients = function(opts)
        eq({ bufnr = 0, method = "textDocument/documentSymbol" }, opts)
        return eligible and { {} } or {}
    end
    builtin.lsp_document_symbols = function()
        calls = calls + 1
    end
    vim.notify = function(msg, level)
        messages[#messages + 1] = { msg, level }
    end
    local ok, err = pcall(function()
        vim.cmd.DocumentSymbols()
        eq(0, calls)
        eq(1, #messages)
        eq(vim.log.levels.INFO, messages[1][2])
        assert(messages[1][1]:find(":LspStatus", 1, true))
        eligible = true
        vim.cmd.DocumentSymbols()
        eq(1, calls)
        eq(1, #messages)
        vim.api.nvim_feedkeys(vim.keycode("<leader>fs"), "mx", false)
        eq(2, calls)
        eq(1, #messages)
    end)
    vim.lsp.get_clients, builtin.lsp_document_symbols, vim.notify = get_clients, symbols, notify
    assert(ok, tostring(err))
end)
test("shortcut search finds a named action in another mode and shows the keys safely", function()
    local running = false
    local function record_action()
        running = true
    end
    local key = "<F12>"
    local buf = vim.api.nvim_get_current_buf()
    local desc = "Terminal audit action"
    local notify = vim.notify
    local notice
    vim.keymap.set("n", key, record_action, { buffer = buf, desc = "Normal audit action" })
    vim.keymap.set("t", key, record_action, { buffer = buf, desc = desc })
    vim.notify = function(msg)
        notice = msg
    end
    local actions = require("telescope.actions")
    local state = require("telescope.actions.state")
    local ok, err = pcall(function()
        vim.api.nvim_feedkeys(vim.keycode("<leader>fk"), "mx", false)
        assert(vim.bo.filetype == "TelescopePrompt", "Find shortcuts did not open")
        local picker = state.get_current_picker(vim.api.nvim_get_current_buf())
        eq("Find Shortcuts by Action", picker.prompt_title)
        picker:set_prompt(desc, false)
        assert(vim.wait(3000, function()
            local entry = state.get_selected_entry()
            return entry and entry.desc == desc and entry.mode == "t"
        end), "The English name did not find the Terminal mapping")
        vim.api.nvim_feedkeys(vim.keycode("<CR>"), "mx", false)
        eq(buf, vim.api.nvim_get_current_buf())
        eq(desc .. "\n<F12> (Terminal)", notice)
        assert(not running, "Find shortcuts executed a mapping")
        vim.cmd.FindShortcuts()
        vim.api.nvim_feedkeys("", "x", false)
        local from_command = state.get_current_picker(vim.api.nvim_get_current_buf())
        eq("Find Shortcuts by Action", from_command.prompt_title)
        actions.close(vim.api.nvim_get_current_buf())
        eq(buf, vim.api.nvim_get_current_buf())
    end)
    if vim.bo.filetype == "TelescopePrompt" then
        actions.close(vim.api.nvim_get_current_buf())
    end
    vim.notify = notify
    vim.keymap.del("n", key, { buffer = buf })
    vim.keymap.del("t", key, { buffer = buf })
    assert(ok, tostring(err))
end)
test("project symbols open a selection or fall back to the same project and query", function()
    local builtin = require("telescope.builtin")
    local actions = require("telescope.actions")
    local state = require("telescope.actions.state")
    local saved = {
        clients = vim.lsp.get_clients,
        executable = vim.fn.executable,
        symbols = builtin.lsp_dynamic_workspace_symbols,
        grep = builtin.live_grep,
        close = actions.close,
        select = actions.select_default,
        entry = state.get_selected_entry,
        line = state.get_current_line,
    }
    local supported, selected, query = true, false, ""
    local maps, search, chose, closed = {}, nil, 0, 0
    vim.lsp.get_clients = function(opts)
        if not opts or opts.method ~= "workspace/symbol" then
            return saved.clients(opts)
        end
        eq({ bufnr = 0, method = "workspace/symbol" }, opts)
        return supported and { {} } or {}
    end
    vim.fn.executable = function(exe)
        return exe == "rg" and 1 or saved.executable(exe)
    end
    builtin.lsp_dynamic_workspace_symbols = function(opts)
        assert(opts.attach_mappings(1, function(modes, key, callback)
            eq({ "i", "n" }, modes)
            maps[key] = callback
        end))
    end
    builtin.live_grep = function(opts)
        search = opts
    end
    actions.close = function()
        closed = closed + 1
    end
    actions.select_default = function()
        chose = chose + 1
    end
    state.get_selected_entry = function()
        return selected and {} or nil
    end
    state.get_current_line = function()
        return query
    end
    local ok, err = pcall(function()
        local root = require("project-root").current()
        local function open()
            vim.api.nvim_feedkeys(vim.keycode("<leader>ps"), "mx", false)
        end
        open()
        maps["<CR>"](1)
        eq(nil, search)
        eq(0, closed)
        selected, query = true, "porcentaje"
        maps["<CR>"](1)
        eq(1, chose)
        eq(nil, search)
        maps["<C-g>"](1)
        eq(1, closed)
        eq(root, search.cwd)
        eq(query, search.default_text)
        eq({ "--fixed-strings" }, search.additional_args)
        selected, query = false, "CicloBrilloKiosco"
        open()
        maps["<CR>"](1)
        eq(2, closed)
        eq(root, search.cwd)
        eq(query, search.default_text)
        supported = false
        open()
        eq(2, closed)
        eq(root, search.cwd)
        eq(nil, search.default_text)
    end)
    vim.lsp.get_clients, vim.fn.executable = saved.clients, saved.executable
    builtin.lsp_dynamic_workspace_symbols, builtin.live_grep = saved.symbols, saved.grep
    actions.close, actions.select_default = saved.close, saved.select
    state.get_selected_entry, state.get_current_line = saved.entry, saved.line
    assert(ok, tostring(err))
end)
test("gd ignores a superseded definition response at the same cursor position", function()
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_name(buf, vim.fn.tempname())
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "symbol", "old definition", "new definition" })
    local uri = vim.uri_from_bufnr(buf)
    local callbacks, jumps = {}, {}
    local client = { offset_encoding = "utf-8" }
    local get_clients = vim.lsp.get_clients
    local get_client_by_id = vim.lsp.get_client_by_id
    local request_all = vim.lsp.buf_request_all
    local show_document = vim.lsp.util.show_document
    vim.lsp.get_clients = function(filter)
        if filter and filter.bufnr == buf and filter.method == "textDocument/definition" then
            return { client }
        end
        return get_clients(filter)
    end
    vim.lsp.get_client_by_id = function(id)
        return id == 1 and client or get_client_by_id(id)
    end
    vim.lsp.buf_request_all = function(_, _, _, callback)
        callbacks[#callbacks + 1] = callback
    end
    vim.lsp.util.show_document = function(location)
        jumps[#jumps + 1] = location.range.start.line
    end
    local ok, err = pcall(vim.api.nvim_buf_call, buf, function()
        local definition = vim.fn.maparg("gd", "n", false, true).callback
        definition()
        definition()
        eq(2, #callbacks)
        for index, callback in ipairs(callbacks) do
            local pos = { line = index, character = 0 }
            callback({ [1] = { result = { uri = uri, range = { start = pos, ["end"] = pos } } } })
        end
    end)
    vim.lsp.get_clients = get_clients
    vim.lsp.get_client_by_id = get_client_by_id
    vim.lsp.buf_request_all = request_all
    vim.lsp.util.show_document = show_document
    vim.api.nvim_buf_delete(buf, { force = true })
    assert(ok, tostring(err))
    eq({ 2 }, jumps)
end)
test("Dropbar forgets only the symbol request that completed", function()
    local client = { _dropbar_request_id = 9 }
    local get_client_by_id = vim.lsp.get_client_by_id
    vim.lsp.get_client_by_id = function(id)
        return id == 999 and client or get_client_by_id(id)
    end
    local ok, err = pcall(function()
        local function event(kind, method, id)
            vim.api.nvim_exec_autocmds("LspRequest", {
                data = { client_id = 999, request_id = id, request = { type = kind, method = method } },
            })
        end
        event("pending", "textDocument/documentSymbol", 9)
        event("complete", "textDocument/definition", 9)
        event("complete", "textDocument/documentSymbol", 8)
        eq(9, client._dropbar_request_id)
        event("complete", "textDocument/documentSymbol", 9)
        eq(nil, client._dropbar_request_id)
    end)
    vim.lsp.get_client_by_id = get_client_by_id
    assert(ok, tostring(err))
end)
test("Overseer templates resolve", function()
    local completed = false
    require("overseer.template").list({ dir = vim.fn.getcwd() }, function(templates, report)
        assert(type(templates) == "table", vim.inspect(report))
        completed = true
    end)
    assert(
        vim.wait(10000, function()
            return completed
        end),
        "template discovery timed out"
    )
end)
test("Overseer discovers the Gradle wrapper above the current file", function()
    local root = vim.fn.tempname() .. " project"
    local nested = vim.fs.joinpath(root, "app", "src")
    vim.fn.mkdir(nested, "p")
    if vim.fn.has("win32") == 1 then
        vim.fn.writefile({ "@echo off", "if \"%1\"==\"test\" exit /b 0", "exit /b 9" }, root .. "/gradlew.bat")
    else
        vim.fn.writefile({ 'test "$1" = test' }, root .. "/gradlew")
    end
    local completed, task, failure
    require("overseer").run_task({
        name = "gradlew test",
        autostart = false,
        search_params = { dir = nested, filetype = "kotlin" },
    }, function(result, err)
        task, failure, completed = result, err, true
    end)
    local found = vim.wait(10000, function()
        return completed
    end)
    local expected = vim.uv.fs_realpath(root)
    local actual = task and vim.uv.fs_realpath(task.cwd)
    local status
    if task then
        task:start()
        vim.wait(5000, function()
            return task:is_complete()
        end)
        status = task.status
        task:dispose()
    end
    vim.fn.delete(root, "rf")
    assert(found and task, failure or "Gradle task was not discovered")
    eq(expected, actual)
    eq("SUCCESS", status)
end)
test("completion sources are registered", function()
    vim.api.nvim_exec_autocmds("InsertEnter", {})
    local cmp = require("cmp")
    local found = {}
    for _, source in pairs(cmp.core.sources) do
        found[source.name] = true
    end
    for _, name in ipairs({ "buffer", "luasnip" }) do
        assert(found[name], name)
    end
    -- cmp-nvim-lsp registers a source only for an attached LSP client.
    assert(type(require("cmp_nvim_lsp")._on_insert_enter) == "function")
end)
test("Mason only enables explicitly configured servers", function()
    assert(require("mason-lspconfig.settings").current.automatic_enable == false)
    assert(not vim.lsp.is_enabled("dartls"), "Dart must remain owned by flutter-tools")
end)
test("diagnostic signs and statusline show visible icons", function()
    local signs = vim.diagnostic.config().signs.text
    local want = require("icons").diagnostic_signs()
    for severity, text in pairs(want) do
        assert(signs[severity] == text, "sign " .. severity .. " is " .. vim.inspect(signs[severity]))
        assert(vim.trim(text) ~= "", "blank sign for severity " .. severity)
    end
    local branch = require("lualine").get_config().sections.lualine_b[1]
    assert(branch.icon == require("icons").git_branch and branch.icon ~= "", "branch icon missing")
end)
local checked_defer = [=[
local function checked_defer(callback, delay)
    vim.defer_fn(function()
        local ok, err = xpcall(callback, debug.traceback)
        if not ok then
            print("FAIL child Neovim: " .. tostring(err))
            vim.cmd("cquit 1")
        end
    end, delay)
end
]=]
test("Markdown renders formatted and toggles back to raw", function()
    -- Rendering is redrawn from the main loop, which only runs after startup:
    -- drive a second Neovim with this same isolated config, as a user would.
    local path, out = vim.fn.tempname() .. ".md", vim.fn.tempname()
    vim.fn.writefile({ "# Title", "", "- item", "", "| a | b |", "|---|---|", "| 1 | 2 |" }, path)
    local script = string.format(
        [[
vim.cmd.normal({ args = { "G" }, bang = true })
local ns = vim.api.nvim_create_namespace("render-markdown.nvim")
local function marks()
    return #vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, {})
end
checked_defer(function()
    local rendered = marks()
    vim.api.nvim_feedkeys(vim.keycode("<leader>tm"), "mx", false)
    checked_defer(function()
        vim.fn.writefile({ rendered .. " " .. marks() }, %q)
        vim.cmd("qa!")
    end, 500)
end, 1500)
]],
        out
    )
    local result = vim.system({
        vim.v.progpath,
        "--headless",
        "-u",
        "tests/integration_init.lua",
        path,
        "-c",
        "lua " .. checked_defer .. script,
    }):wait(60000)
    print((result.stdout or "") .. (result.stderr or ""))
    assert(result.code == 0, "nvim exited with " .. tostring(result.code))
    local rendered, raw = vim.fn.readfile(out)[1]:match("^(%d+) (%d+)$")
    assert(tonumber(rendered) > 0, "markdown was not rendered")
    assert(tonumber(raw) == 0, "<leader>tm did not show raw markdown")
    vim.fn.delete(path)
    vim.fn.delete(out)
end)
test("the selection agent edits while hidden and reopens the same job", function()
    -- A fake `codex` on PATH records its arguments and rewrites the file like
    -- a real agent (write a temp file, rename it over the original).
    local dir = vim.fn.tempname()
    local bin, repo = dir .. "/bin", dir .. "/repo"
    vim.fn.mkdir(bin, "p")
    vim.fn.mkdir(repo .. "/src", "p")
    assert(vim.system({ "git", "-C", repo, "init", "-q" }):wait().code == 0)
    vim.fn.writefile({ "# Rules for agents" }, repo .. "/src/AGENTS.md")
    local file = repo .. "/src/app.lua"
    vim.fn.writefile({ "local x = 1", "local function add(a, b)", "return a+b end", "return add" }, file)
    local args, out = dir .. "/args.txt", dir .. "/out.json"
    local release, other = dir .. "/release", repo .. "/src/other.lua"
    local direct_args = dir .. "/direct.txt"
    vim.fn.writefile({ "return 42" }, other)
    local windows = vim.fn.has("win32") == 1
    if windows then
        -- npm shims are .cmd: the config must fall back to the clipboard.
        vim.fn.writefile({ "@echo off", "ping -n 30 127.0.0.1 >nul" }, bin .. "/codex.cmd")
    else
        vim.fn.writefile({
            "#!/bin/sh",
            -- Write then rename: the test polls for the file and must never
            -- read it half written (it did on the Ubuntu runner).
            'printf "%s\\n" "$PWD" "$@" > "$AGENT_ARGS.tmp"',
            'mv "$AGENT_ARGS.tmp" "$AGENT_ARGS"',
            'until test -f "$AGENT_RELEASE"; do sleep 0.1; done',
            'printf "local x = 1\\nlocal function add(a, b)\\n    return a + b\\nend\\nreturn add\\n" > "$AGENT_FILE.tmp"',
            'mv "$AGENT_FILE.tmp" "$AGENT_FILE"',
            "sleep 30",
        }, bin .. "/codex")
        vim.fn.setfperm(bin .. "/codex", "rwxr-xr-x")
        vim.fn.writefile({
            "#!/bin/sh",
            'printf "%s\\n" "$OPENCODE_CLI_CONFIG_CONTENT" "$PWD" "$@" > "$AGENT_DIRECT_ARGS.tmp"',
            'mv "$AGENT_DIRECT_ARGS.tmp" "$AGENT_DIRECT_ARGS"',
            "sleep 30",
        }, bin .. "/opencode")
        vim.fn.setfperm(bin .. "/opencode", "rwxr-xr-x")
    end
    local script = string.format(
        [==[
checked_defer(function()
    local r = {}
    vim.cmd.cd(%q)
    vim.cmd("Neotree show")
    vim.wait(3000, function() return vim.fn.bufwinid(vim.fn.bufnr("neo-tree filesystem")) ~= -1 or #vim.tbl_filter(function(w) return vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "neo-tree" end, vim.api.nvim_list_wins()) > 0 end)
    r.tree = #vim.tbl_filter(function(w) return vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "neo-tree" end, vim.api.nvim_list_wins()) > 0
    vim.cmd("Neotree close")
    vim.cmd.edit(%q)
    vim.api.nvim_buf_set_lines(0, 0, 1, false, { "local x = 2" })
    vim.cmd("normal! 2GVj")
    vim.ui.input = function(_, cb) cb("Refactor this") end
    require("telescope")
    vim.ui.select = function(_, _, cb) cb("codex") end
    vim.api.nvim_feedkeys(vim.keycode("<leader>as"), "mx", false)
    if %s then
        r.register = vim.fn.getreg("a")
    else
        vim.wait(8000, function() return vim.fn.filereadable(%q) == 1 end)
        r.args = vim.fn.readfile(%q)
        local layout = vim.fn.winlayout()
        local last = layout[1] == "row" and layout[2][#layout[2]]
        local agent = vim.api.nvim_win_get_buf(last[2])
        r.agent_right = last[1] == "leaf" and vim.bo[agent].buftype == "terminal"
        local job = vim.b[agent].terminal_job_id
        local function toggle()
            vim.cmd.stopinsert()
            vim.api.nvim_feedkeys(vim.keycode("<leader>ah"), "mx", false)
        end
        toggle()
        r.hidden = vim.fn.bufwinid(agent) == -1 and vim.fn.jobwait({ job }, 0)[1] == -1
        vim.cmd.edit(%q)
        r.navigated = vim.api.nvim_buf_get_name(0):match("other%%.lua$") ~= nil
        local source_path = %q
        r.saved = vim.fn.readfile(source_path)[1]
        vim.fn.writefile({}, %q)
        local src = vim.fn.bufnr(source_path)
        vim.wait(8000, function() return vim.api.nvim_buf_get_lines(src, 2, 3, false)[1] == "    return a + b" end)
        r.reloaded = vim.api.nvim_buf_get_lines(src, 0, -1, false)
        r.edited_while_hidden = vim.fn.bufwinid(agent) == -1
        toggle()
        r.resumed = vim.api.nvim_get_current_buf() == agent
            and vim.b.terminal_job_id == job
            and vim.fn.jobwait({ job }, 0)[1] == -1
        toggle()
        vim.ui.input = function(_, cb) cb("Explain this file") end
        vim.api.nvim_feedkeys(vim.keycode("<leader>aa"), "mx", false)
        local direct_args = %q
        assert(vim.wait(5000, function() return vim.fn.filereadable(direct_args) == 1 end))
        r.direct = vim.fn.readfile(direct_args)
        local function ask(keys)
            toggle()
            vim.fn.delete(direct_args)
            vim.api.nvim_feedkeys(vim.keycode(keys), "mx", false)
            assert(vim.wait(5000, function() return vim.fn.filereadable(direct_args) == 1 end), keys)
            return vim.fn.readfile(direct_args)
        end
        vim.ui.select = function(items, _, cb)
            r.picker_opened = vim.tbl_contains(items, "opencode")
            cb("opencode")
        end
        r.normal_picker = ask("<leader>as")
        r.visual_open = ask("V<leader>aa")
    end
    local jobs = {}
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        local job = vim.bo[buf].buftype == "terminal" and vim.b[buf].terminal_job_id
        if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
            vim.fn.jobstop(job)
            jobs[#jobs + 1] = job
        end
    end
    if #jobs > 0 then vim.fn.jobwait(jobs, 3000) end
    vim.fn.writefile({ vim.json.encode(r) }, %q)
    vim.cmd("qa!")
end, 1500)
]==],
        repo,
        file,
        tostring(windows),
        args,
        args,
        other,
        file,
        release,
        direct_args,
        out
    )
    local env = {
        AGENT_ARGS = args,
        AGENT_FILE = file,
        AGENT_RELEASE = release,
        AGENT_DIRECT_ARGS = direct_args,
        PATH = bin .. (windows and ";" or ":") .. vim.env.PATH,
    }
    local result = vim.system(
        { vim.v.progpath, "--headless", "-u", "tests/integration_init.lua", "-c", "lua " .. checked_defer .. script },
        { env = env }
    ):wait(60000)
    print((result.stdout or "") .. (result.stderr or ""))
    assert(result.code == 0, "nvim exited with " .. tostring(result.code))
    local r = vim.json.decode(vim.fn.readfile(out)[1])
    assert(r.tree, "the file tree did not open")
    if windows then
        assert(r.register:find("Refactor this", 1, true), "prompt not in register a: " .. r.register)
        assert(r.register:find("src/app.lua (lines 2-3)", 1, true), r.register)
    else
        local argv = table.concat(r.args, "\n")
        eq(vim.fs.normalize(vim.uv.fs_realpath(repo)), vim.fs.normalize(vim.uv.fs_realpath(r.args[1])))
        eq("--dangerously-bypass-approvals-and-sandbox", r.args[2])
        assert(argv:find("Refactor this", 1, true), "instruction missing: " .. argv)
        assert(argv:find("File: src/app.lua (lines 2-3)", 1, true), "location missing: " .. argv)
        assert(argv:find("local function add(a, b)\nreturn a+b end", 1, true), "selection missing: " .. argv)
        assert(r.agent_right, "agent did not open on the right")
        assert(r.saved == "local x = 2", "the source buffer was not saved before starting the agent")
        assert(r.hidden, "hide did not preserve the running agent")
        assert(r.navigated and r.edited_while_hidden, "the editor could not navigate independently")
        assert(r.resumed, "reopening did not return to the same running agent")
        local function opencode_args(args)
            local config = vim.json.decode(args[1])
            eq("autoaccept", config.session.permissions)
            eq("launch", config.session.new_location)
            assert(vim.json.encode(config.keybinds["session.tab.previous"]):find("ctrl+left", 1, true))
            assert(vim.json.encode(config.keybinds["session.tab.next"]):find("ctrl+right", 1, true))
            eq(vim.uv.fs_realpath(repo), vim.uv.fs_realpath(args[2]))
            eq(vim.uv.fs_realpath(repo), vim.uv.fs_realpath(args[3]))
            eq("--prompt", args[4])
            return table.concat(args, "\n", 5)
        end
        local direct_prompt = opencode_args(r.direct)
        assert(direct_prompt:find("File: src/other.lua (line 1)", 1, true), direct_prompt)
        assert(direct_prompt:find(other, 1, true), direct_prompt)
        assert(direct_prompt:find("Explain this file", 1, true), direct_prompt)
        assert(r.picker_opened, "normal <leader>as did not open the agent picker")
        eq(direct_prompt, opencode_args(r.normal_picker))
        local visual_prompt = opencode_args(r.visual_open)
        assert(visual_prompt:find("File: src/other.lua (lines 1-1)", 1, true), visual_prompt)
        assert(visual_prompt:find("return 42", 1, true), visual_prompt)
    end
    vim.fn.delete(dir, "rf")
end)
test("RunFile preserves literal template words in paths", function()
    local dir = vim.fn.tempname() .. " space's $file $dir"
    vim.fn.mkdir(dir, "p")
    local path = dir .. "/test.js"
    vim.fn.writefile({ "console.log('runner-dispatch-ok')" }, path)
    -- The fixture tests shell dispatch. Starting vtsls here races its
    -- attachment against the immediate cleanup of the temporary buffer.
    vim.cmd("noautocmd edit " .. vim.fn.fnameescape(path))
    vim.cmd("noautocmd setfiletype javascript")
    local utils = require("code_runner.utils")
    local dispatch, rendered = utils.runMode, nil
    utils.runMode = function(_, command)
        rendered = command
    end
    local ok, err = pcall(vim.cmd.RunFile)
    utils.runMode = dispatch
    assert(ok, err)
    assert(rendered, "RunFile did not dispatch a command")
    local output = vim.fn.system(rendered)
    assert(vim.v.shell_error == 0 and output:find("runner%-dispatch%-ok"), output)
    vim.cmd.bwipeout()
    vim.fn.delete(path)
    vim.fn.delete(dir, "d")
end)

test("terminal keys open, hide, restore and stop live split jobs", function()
    eq("", vim.fn.maparg("<Esc><Esc>", "t"))
    eq(vim.keycode("<C-\\><C-n>"), vim.keycode(vim.fn.maparg("jj", "t")))
    vim.cmd("silent! only")
    -- A shell may exit as soon as a headless ConPTY closes stdin. Use a
    -- process with an independent timer so hiding and quitting are distinct.
    local shell = vim.o.shell
    local node = vim.fn.exepath("node")
    assert(node ~= "", "the terminal fixture requires Node")
    local release = vim.fn.tempname()
    vim.env.NVIM_TEST_TERMINAL_RELEASE = release
    vim.o.shell = '"' .. node .. '" -e "setInterval(function(){'
        .. "if(require('fs').existsSync(process.env.NVIM_TEST_TERMINAL_RELEASE)) process.exit(0)"
        .. '},50)"'
    local function press(keys)
        if vim.bo.buftype == "terminal" then
            vim.cmd.stopinsert()
            vim.cmd.wincmd("p")
        end
        vim.api.nvim_feedkeys(vim.keycode(keys), "mx", false)
        vim.cmd.stopinsert()
        vim.wait(200)
    end
    local function is_term(win)
        return vim.bo[vim.api.nvim_win_get_buf(win)].buftype == "terminal"
    end
    local function terms()
        return vim.tbl_filter(is_term, vim.api.nvim_tabpage_list_wins(0))
    end
    local first, second
    local select = vim.ui.select
    local ok, err = xpcall(function()
        press(" tv")
        print("Terminal fixture: opened right")
        -- Right split: the screen becomes a row whose last cell is the terminal.
        local layout = vim.fn.winlayout()
        assert(layout[1] == "row", "<leader>tv layout: " .. vim.inspect(layout))
        local right = layout[2][#layout[2]]
        assert(right[1] == "leaf" and is_term(right[2]), "<leader>tv did not open on the right")
        first = vim.api.nvim_win_get_buf(right[2])
        -- Move like the user would after jj, without typing into the shell
        -- (keys fed in terminal mode go to the shell, not to Neovim).
        vim.cmd.stopinsert()
        vim.cmd.wincmd("h")
        press("2 th")
        print("Terminal fixture: opened bottom")
        -- Bottom split: a column whose last cell is a full-width terminal.
        layout = vim.fn.winlayout()
        assert(layout[1] == "col", "2<leader>th did not split at the bottom: " .. vim.inspect(layout))
        local bottom = layout[2][#layout[2]]
        assert(bottom[1] == "leaf" and is_term(bottom[2]), "bottom cell is not a terminal")
        eq(vim.o.columns, vim.api.nvim_win_get_width(bottom[2]))
        assert(vim.api.nvim_win_get_buf(bottom[2]) ~= first, "2<leader>th reused terminal 1")
        eq(2, #terms())
        local function jobs()
            local out = {}
            for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                local job = vim.bo[buf].buftype == "terminal" and vim.b[buf].terminal_job_id
                if job then
                    out[buf] = { status = vim.fn.jobwait({ job }, 0)[1], win = vim.fn.bufwinid(buf) }
                end
            end
            return vim.inspect(out)
        end
        press(" ta")
        print("Terminal fixture: hid both")
        assert(#terms() == 0, "<leader>ta left terminals visible: " .. jobs())
        local job = vim.b[first].terminal_job_id
        assert(vim.fn.jobwait({ job }, 0)[1] == -1, "hidden terminal 1 stopped running: " .. jobs())
        local before = vim.api.nvim_get_current_win()
        press(" tv")
        eq(1, #terms())
        press(" ta")
        eq(0, #terms())
        press(" ta")
        print("Terminal fixture: restored both")
        eq(2, #terms())
        eq(before, vim.api.nvim_get_current_win()) -- restored without stealing focus
        press(" th")
        eq("horizontal", vim.w[vim.fn.bufwinid(first)].split_terminal_direction)
        eq(job, vim.b[first].terminal_job_id)
        press(" tv")
        eq("vertical", vim.w[vim.fn.bufwinid(first)].split_terminal_direction)
        press(" tv") -- same key hides terminal 1 again
        print("Terminal fixture: hid first")
        local left = terms()
        assert(#left == 1, "<leader>tv did not hide terminal 1: " .. vim.inspect({
            windows = #left,
            mode = vim.api.nvim_get_mode().mode,
            current = vim.bo.buftype,
            jobs = vim.tbl_map(function(win)
                local job = vim.b[vim.api.nvim_win_get_buf(win)].terminal_job_id
                return job and vim.fn.jobwait({ job }, 0)[1]
            end, left),
        }))
        second = vim.api.nvim_win_get_buf(left[1])
        local second_job = vim.b[second].terminal_job_id
        local terminals = require("terminals")
        local select = vim.ui.select
        local pick_second
        vim.ui.select = function(_, _, choose)
            pick_second = function()
                choose(second)
            end
        end
        press(" tl")
        print("Terminal fixture: opened pick")
        local listed
        vim.ui.select = function(items, _, choose)
            listed = vim.tbl_contains(items, first) and vim.tbl_contains(items, second)
            choose(second)
        end
        press(" rs")
        print("Terminal fixture: selected stop")
        local status = vim.fn.jobwait({ second_job }, 3000)[1]
        local stopped = status >= 0 or status == -3
        vim.ui.select = select
        local before_pick = vim.api.nvim_get_current_win()
        local stale_ok, stale_error = pcall(pick_second)
        local stale_ignored = vim.api.nvim_get_current_win() == before_pick
        print("Terminal fixture: handled stale item")

        -- A terminal can become the only window after closing the editor split.
        vim.cmd.only()
        vim.api.nvim_win_set_buf(0, first)
        local hide_ok, hide_error = pcall(terminals.toggle_all)
        print("Terminal fixture: hid sole window")
        local hidden = hide_ok and vim.fn.bufwinid(first) == -1 and vim.fn.jobwait({ job }, 0)[1] == -1
        local editor = vim.api.nvim_get_current_win()
        if hidden then
            terminals.toggle_all()
        end
        local restored = vim.fn.bufwinid(first) ~= -1 and vim.api.nvim_get_current_win() == editor
        print("Terminal fixture: restored sole window")
        local exit_status
        vim.api.nvim_create_autocmd("TermClose", {
            buffer = first,
            once = true,
            callback = function()
                exit_status = vim.v.event.status
            end,
        })
        vim.fn.writefile({}, release)
        local released = vim.wait(5000, function()
            return exit_status ~= nil
        end) and exit_status == 0
        print("Terminal fixture: released first job")
        assert(listed and stopped, "the stop picker did not list and stop the requested split job")
        assert(stale_ok, tostring(stale_error))
        assert(stale_ignored, "selecting a stopped terminal changed focus")
        assert(hidden, tostring(hide_error))
        assert(restored, "the terminal did not reopen without stealing focus")
        assert(released, "the remaining terminal did not exit cleanly")
    end, debug.traceback)
    vim.ui.select = select
    vim.fn.writefile({}, release)
    vim.cmd("silent! only")
    for _, buf in ipairs({ first, second }) do
        if vim.api.nvim_buf_is_valid(buf) then
            local terminal_job = vim.b[buf].terminal_job_id
            if terminal_job and vim.fn.jobwait({ terminal_job }, 0)[1] == -1 then
                vim.fn.jobstop(terminal_job)
                vim.fn.jobwait({ terminal_job }, 3000)
            end
            vim.api.nvim_buf_delete(buf, { force = true })
        end
    end
    vim.o.shell = shell
    vim.env.NVIM_TEST_TERMINAL_RELEASE = nil
    vim.fn.delete(release)
    assert(ok, tostring(err))
end)
test("Flutter keys explain themselves before a Dart file is open", function()
    local warned, errors = {}, {}
    local notify = vim.notify
    vim.notify = function(msg, level)
        table.insert(level == vim.log.levels.ERROR and errors or warned, tostring(msg))
    end
    local ok, err = pcall(vim.api.nvim_feedkeys, vim.keycode(" flr"), "mx", false)
    vim.notify = notify
    assert(ok, tostring(err))
    eq({}, errors)
    assert(#warned == 1 and warned[1]:find(".dart", 1, true), vim.inspect(warned))
end)
test("<leader>gbl blames the line, not the whole file like <leader>gbb", function()
    local line, file = vim.fn.maparg(" gbl", "n", false, true), vim.fn.maparg(" gbb", "n", false, true)
    assert(line.callback, "<leader>gbl should call gitsigns.blame_line")
    assert(file.rhs and file.rhs:find("Git blame", 1, true), vim.inspect(file))
end)
test("IdeaVim actions match Neovim or have a documented difference", function()
    -- Each IntelliJ action has the meaning its key must have in Neovim, as a
    -- Lua pattern over the Neovim mapping description. Renaming a key on one
    -- side only, or pointing it at another action, fails here.
    local meaning = {
        ActivateDebugToolWindow = "debug",
        ActivateProblemsViewToolWindow = "diagnostic|list",
        ActivateProjectToolWindow = "neotree|oil|project|explore",
        ActivateRunToolWindow = "overseer",
        ActivateTODOToolWindow = "todo",
        ActivateTerminalToolWindow = "terminal",
        ActivateVersionControlToolWindow = "git",
        Annotate = "blame",
        ["ChangesView.Revert"] = "reset",
        CheckinProject = "commit",
        CloseAllEditorsButActive = "close other files",
        CloseAllToTheLeft = "close left",
        CloseAllToTheRight = "close right",
        CloseContent = "close|quit",
        CollapseAllRegions = "collapse all",
        CollapseRegion = "collapse",
        ["Compare.LastVersion"] = "diff",
        ["Compare.SameVersion"] = "diff",
        CompileDirty = "build",
        Debug = "debug",
        ["Diff.ApplyLeftSide"] = "ours",
        ["Diff.ApplyRightSide"] = "theirs",
        ["Diff.NextConflict"] = "conflict|next",
        ["Diff.PreviousConflict"] = "conflict|previous",
        EditBreakpoint = "break condition",
        EvaluateExpression = "debug console",
        ExpandAllRegions = "expand all",
        ExpandCollapseToggleAction = "toggle fold",
        ExpandRegion = "expand",
        FileStructurePopup = "outline|tagbar|symbols",
        FindInPath = "search project text",
        FindUsages = "references",
        ["Flutter.DeviceSelector"] = "device",
        ["Flutter.Toolbar.ReloadAction"] = "hot reload",
        ["Flutter.Toolbar.RestartAction"] = "hot restart",
        ["Git.Add"] = "toggle hunk staging",
        ["Git.Fetch"] = "fetch",
        GotoAction = "commands|find shortcuts",
        GotoDeclaration = "definition",
        GotoFile = "find project files",
        GotoImplementation = "implementation",
        GotoNextBookmark = "next file bookmark",
        GotoNextError = "next diagnostic",
        GotoPreviousBookmark = "previous file bookmark",
        GotoPreviousError = "previous diagnostic",
        GotoSymbol = "symbol",
        GotoTypeDeclaration = "type definition",
        HelpTopics = "help",
        HideActiveWindow = "close|runner",
        ["LocalHistory.ShowHistory"] = "undo",
        ManageRecentProjects = "project",
        MaximizeEditorInSplit = "maximize",
        NextTab = "next",
        ParameterInfo = "signature",
        PinActiveTabToggle = "pin",
        PreviousTab = "previous",
        RecentFiles = "recent files",
        ReformatCode = "format",
        RenameElement = "rename",
        ReplaceInPath = "replace",
        Rerun = "last",
        Resume = "resume debug",
        Run = "run|test|start",
        RunAnything = "run task",
        RunClass = "run file|test",
        SelectInProjectView = "reveal",
        ShowHoverInfo = "hover",
        ShowBookmarks = "file bookmarks",
        ShowIntentionActions = "code actions",
        SplitHorizontally = "split horizontal",
        SplitVertically = "split vertical",
        StepInto = "step into",
        StepOut = "step out",
        StepOver = "step over",
        Stop = "stop|terminate|quit",
        Switcher = "open files|open buffers|pick",
        Synchronize = "build",
        ToggleBookmark = "bookmark current file",
        ToggleDistractionFreeMode = "zen",
        ToggleLineBreakpoint = "toggle breakpoint",
        Unsplit = "close current split",
        UnsplitAll = "close all other splits",
        ["Vcs.Push"] = "push",
        ["Vcs.RollbackChangedLines"] = "reset",
        ["Vcs.Show.Local.Changes"] = "diff|local",
        ["Vcs.Show.Log"] = "history",
        ["Vcs.ShowTabbedFileHistory"] = "history",
        ["Vcs.UpdateProject"] = "pull",
        VcsShowCurrentChangeMarker = "preview",
        VcsShowNextChangeMarker = "next git hunk",
        VcsShowPrevChangeMarker = "previous git hunk",
        ["io.flutter.OpenDevToolsAction"] = "devtools",
    }
    local documented_differences = {
        ["<leader>gbr"] = { action = "Git.Branches", desc = "open remote source link" },
        ["<leader>gdf"] = { action = "ActivateVersionControlToolWindow", desc = "toggle diff file list" },
        ["<leader>oi"] = { action = "editRunConfigurations", desc = "choose task action" },
    }
    -- Keys whose Neovim side is a built-in without a description, or that
    -- only exist in the IDE.
    local builtin = { gr = true, K = true, ["<S-l>"] = true, ["<S-h>"] = true, ["<leader>rr"] = true }
    -- LSP keys are buffer-local and appear on LspAttach.
    local buf = vim.api.nvim_create_buf(true, false)
    vim.api.nvim_exec_autocmds("LspAttach", { buffer = buf, data = { client_id = 0 } })
    local desc = {}
    for _, map in ipairs(vim.list_extend(vim.api.nvim_get_keymap("n"), vim.api.nvim_buf_get_keymap(buf, "n"))) do
        desc[map.lhs] = (map.desc or ""):lower()
    end
    vim.api.nvim_buf_delete(buf, { force = true })
    local verified = {}
    for _, row in ipairs(vim.fn.readfile("tests/ideavim-actions.tsv")) do
        local id = row:match("^([^#%s]%S*)\t")
        if id then
            verified[id] = true
        end
    end
    local problems, seen = {}, {}
    for number, line in ipairs(vim.fn.readfile(".ideavimrc")) do
        local cmd, lhs, rest = line:match("^%s*(%a*map)%s+(%S+)%s+(.*)$")
        if cmd then
            assert(not seen[cmd .. lhs], ".ideavimrc:" .. number .. " maps " .. lhs .. " twice")
            seen[cmd .. lhs] = true
            local action = rest:match("^<Action>%(([^)]+)%)")
            if action then
                assert(
                    not cmd:find("noremap"),
                    ".ideavimrc:" .. number .. ": <Action> needs map, not noremap"
                )
                if not verified[action] then
                    table.insert(problems, action .. " is not in tests/ideavim-actions.tsv (verify it first)")
                end
                local key = lhs:gsub("^<leader>", " ")
                local want = meaning[action]
                local difference = documented_differences[lhs]
                if difference and difference.action == action then
                    want = difference.desc
                end
                if not want then
                    table.insert(problems, action .. " has no expected meaning in this test")
                elseif not builtin[lhs] then
                    local got = desc[key]
                    local ok = false
                    for alt in want:gmatch("[^|]+") do
                        ok = ok or (got and got:find(alt, 1, true) ~= nil)
                    end
                    if not ok then
                        table.insert(problems, lhs .. " -> " .. action .. " but Neovim: " .. tostring(got))
                    end
                end
            end
        end
    end
    assert(#problems == 0, table.concat(problems, "\n"))
end)
test("practice page cheat sheet lists only real Neovim keys", function()
    -- The page shows every WORKFLOW.md shortcut (built by build_practice.py).
    -- maparg() reads key notation like Neovim does (<A-j> is <M-j>).
    local buf = vim.api.nvim_create_buf(true, false)
    vim.api.nvim_exec_autocmds("LspAttach", { buffer = buf, data = { client_id = 0 } })
    local builtin = { K = "n", ["<C-space>"] = "i", ["<C-\\><C-n>"] = "t" }
    local modes = { Normal = "n", Visual = "x", Operator = "o", Insert = "i", Terminal = "t" }
    local previous = vim.api.nvim_get_current_tabpage()
    vim.cmd.tabnew()
    local tab = vim.api.nvim_get_current_tabpage()
    local ok, err = pcall(function()
        local panels = {}
        local editor = vim.api.nvim_get_current_win()
        for _, entry in ipairs({ { "neo-tree", "Neotree filesystem focus" }, { "oil", "Oil" } }) do
            vim.api.nvim_set_current_win(editor)
            vim.cmd(entry[2])
            assert(vim.wait(3000, function()
                return vim.bo.filetype == entry[1]
            end), entry[1] .. " buffer did not open")
            panels[entry[1]] = vim.api.nvim_get_current_buf()
        end
        local data = vim.json.decode(table.concat(vim.fn.readfile("practice/exercises.json"), "\n"))
        local missing, unnamed, count = {}, {}, 0
        for _, group in ipairs(data.shortcuts) do
            for _, row in ipairs(group.rows) do
                local keys = {}
                local from, to = row.key:match("^(<leader>)%d %- <leader>%d$"), row.key:match("(%d)$")
                if from then
                    for n = tonumber(row.key:match("(%d) %-")), tonumber(to) do
                        table.insert(keys, "<leader>" .. n)
                    end
                else
                    keys = vim.split(row.key, " / ", { plain = true })
                end
                local context = row.mode:match("^Normal %((.-) buffer%)$")
                local target = context and assert(panels[context], "Unknown panel " .. context) or buf
                for _, key in ipairs(keys) do
                    for _, name in ipairs(vim.split(context and "Normal" or row.mode, "/", { plain = true })) do
                        count = count + 1
                        local mode = assert(modes[name], "Unknown shortcut mode: " .. name)
                        local mapped = vim.api.nvim_buf_call(target, function()
                            local map = vim.fn.maparg(key, mode, false, true)
                            if
                                (vim.startswith(key, "<leader>") or vim.startswith(key, "<space>"))
                                and not vim.tbl_isempty(map)
                                and (not map.desc or map.desc == "")
                            then
                                table.insert(unnamed, key .. " (" .. row.mode .. ")")
                            end
                            if context then
                                return map.buffer == 1
                            end
                            return builtin[key] == mode or not vim.tbl_isempty(map)
                        end)
                        if not mapped then
                            table.insert(missing, key .. " (" .. group.title .. ", " .. row.mode .. ")")
                        end
                    end
                end
            end
        end
        assert(count > 150, "too few shortcuts checked: " .. count)
        assert(#missing == 0, "WORKFLOW.md keys not mapped in Neovim: " .. table.concat(missing, ", "))
        assert(#unnamed == 0, "WORKFLOW.md leader keys without action names: " .. table.concat(unnamed, ", "))
        print(("Checked %d shortcut/mode entries from WORKFLOW.md"):format(count))
    end)
    if vim.api.nvim_tabpage_is_valid(tab) then
        vim.api.nvim_set_current_tabpage(tab)
        vim.cmd("tabclose!")
    end
    vim.api.nvim_set_current_tabpage(previous)
    vim.api.nvim_buf_delete(buf, { force = true })
    assert(ok, tostring(err))
end)
test("opening code files triggers no deprecated API", function()
    -- project.nvim's LSP root detection called vim.lsp.buf_get_clients().
    for _, file in ipairs({ ".config/nvim/lua/icons.lua", "README.md", "scripts/verify.py" }) do
        vim.cmd.edit(file)
        -- project.nvim's BufEnter hook waits for VimEnter, which tests run
        -- before: call the root detection it runs on every buffer.
        require("project_nvim.project").get_project_root()
        vim.wait(100)
    end
    vim.cmd("silent! %bwipeout!")
    -- Nvim's own deprecations and plugin warnings are echoed to :messages,
    -- not sent to vim.notify.
    local messages = vim.fn.execute("messages")
    assert(not messages:find("deprecated", 1, true), messages)
    assert(not messages:find("Failed to find executable", 1, true), messages)
end)
test("no undocumented key prefixes in editor modes or after LSP attachment", function()
    -- These Normal-mode operators deliberately accept a suffix or motion.
    local allowed_normal = {
        gb = "block comment",
        gc = "line comment",
        yS = "surround with newlines",
        ys = "surround",
    }
    local buf = vim.api.nvim_create_buf(false, false)
    vim.api.nvim_exec_autocmds("LspAttach", { buffer = buf, data = { client_id = 0 } })
    local violations = {}
    for _, mode in ipairs({ "n", "x", "o", "i", "t", "s" }) do
        local lhs_set = {}
        local maps = vim.list_extend(vim.api.nvim_get_keymap(mode), vim.api.nvim_buf_get_keymap(buf, mode))
        for _, map in ipairs(maps) do
            if not vim.startswith(map.lhs, "<Plug>") then
                lhs_set[map.lhs] = true
            end
        end
        local keys = vim.tbl_keys(lhs_set)
        table.sort(keys)
        for i = 1, #keys - 1 do
            local short, next_key = keys[i], keys[i + 1]
            if vim.startswith(next_key, short) and not (mode == "n" and allowed_normal[short]) then
                table.insert(violations, string.format("%s %q is a prefix of %q", mode, short, next_key))
            end
        end
    end
    vim.api.nvim_buf_delete(buf, { force = true })
    assert(#violations == 0, "undocumented prefix conflicts:\n" .. table.concat(violations, "\n"))
end)
test("no configuration errors or deprecations were notified", function()
    assert(#errors == 0, table.concat(errors, "\n"))
end)
print(string.format("RESULT integration: %d failures", #failures))
vim.cmd(#failures == 0 and "qa!" or "cquit 1")
