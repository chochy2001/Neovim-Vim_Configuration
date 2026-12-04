vim.schedule(function()
    local ok, err = pcall(function()
        assert(vim.v.vim_did_enter == 1, "VimEnter did not run")
        -- Headless instances do not have a UIEnter event. Run the same
        -- VeryLazy autocmd here before any of the picker keys are pressed.
        if not vim.g.did_very_lazy then
            vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
        end
        local plugins = require("lazy.core.config").plugins
        for _, name in ipairs({ "telescope.nvim", "vim-fugitive", "copilot.vim" }) do
            assert(not plugins[name]._.loaded, name .. " loaded before its first use")
        end
        local copilot_version = vim.api.nvim_exec2("Copilot version", { output = true }).output
        assert(copilot_version:find("copilot.vim ", 1, true), ":Copilot did not run before InsertEnter")
        local module = "verify-lazy-reload-fixture"
        local path = vim.fs.joinpath(vim.fn.stdpath("config"), "lua", module .. ".lua")
        assert(#vim.loader.find(module) == 0)
        vim.fn.writefile({ "return { added_after_startup = true }" }, path)
        assert(#vim.loader.find(module) == 0, "The fixture did not reproduce the stale index")
        vim.api.nvim_exec_autocmds("User", { pattern = "LazyReload", modeline = false })
        assert(require(module).added_after_startup, "Spec reload did not refresh the Lua index")
        vim.fn.delete(path)
        assert(
            vim.wait(2000, function()
                return require("which-key.config").loaded
            end),
            "Which-key did not initialize"
        )
        local function menu()
            return require("which-key.buf").get({
                buf = vim.api.nvim_get_current_buf(),
                mode = "n",
                update = true,
            })
        end
        local function check_find_menu()
            local tree = menu().tree
            local group = assert(tree:find(" f"), "Find is missing from Which-key")
            assert(not group.keymap, "Space f has an action that intercepts the submenu")
            for key, label in pairs({
                [" fw"] = "Find cursor word",
                [" fs"] = "Find file symbols",
                [" fg"] = "Search project text",
                [" fk"] = "Find shortcuts",
                [" fc"] = "Find Ex commands",
                [" fm"] = "Format document",
            }) do
                local node = assert(tree:find(key), vim.inspect(key) .. " is missing from Which-key")
                assert(node.keymap and require("which-key.view").item(node).desc == label, label)
            end
        end
        local right = assert(menu().tree:find(" l"), "Space l is missing from Which-key")
        assert(
            require("which-key.view").item(right).desc == "Go to right split",
            "Space l has the wrong label"
        )
        check_find_menu()
        local router = require("noice.message.router")
        local dismiss = router.dismiss
        local dismissed = false
        router.dismiss = function()
            dismissed = true
        end
        vim.api.nvim_feedkeys(vim.keycode("<leader>xm"), "mx", false)
        router.dismiss = dismiss
        assert(dismissed, "Dismiss messages did not call Noice")

        local workflow = table.concat(vim.fn.readfile("WORKFLOW.md"), "\n")
        local commands = assert(workflow:match("\n## Useful Commands\n(.-)\n## "), "Missing Useful Commands")
        local command_count = 0
        for command in commands:gmatch("\n| `:(%a%w*)") do
            assert(vim.fn.exists(":" .. command) == 2, ":" .. command .. " is not available")
            command_count = command_count + 1
        end
        assert(command_count > 0, "No documented Ex commands were checked")

        for _, mode_keys in ipairs({
            {
                "n",
                { "<leader>gsb", "<leader>gdl", "<leader>gbt", "[x", "]x", "<leader>sa", "<leader>sA", "zK" },
            },
            { "x", { "ih", "af", "]f", "<leader>as", "<leader>sr" } },
            { "o", { "ih", "if", "[a" } },
            { "t", { "jj" } },
        }) do
            for _, key in ipairs(mode_keys[2]) do
                assert(
                    not vim.tbl_isempty(vim.fn.maparg(key, mode_keys[1], false, true)),
                    key .. " absent on startup"
                )
            end
        end
        for _, key in ipairs({ ">", "<", "<leader>u", "<leader>ce", "<leader>sr" }) do
            assert(
                vim.tbl_isempty(vim.fn.maparg(key, "s", false, true)),
                key .. " intercepts input in Select mode"
            )
        end

        -- Render the actual popup on a compact terminal, including its footer.
        local columns, lines = vim.o.columns, vim.o.lines
        local state = require("which-key.state")
        local view = require("which-key.view")
        local rendered, render_error = pcall(function()
            vim.o.columns, vim.o.lines = 60, 20
            local mode = menu()
            for _, suffix in ipairs({ "f", "a", "t", "fl", "x", "d" }) do
                local node = assert(mode.tree:find(" " .. suffix))
                state.state = { mode = mode, node = node, filter = {}, show = true }
                view.show()
                local panel = assert(view.view, "Could not render group " .. suffix)
                local visible_rows = vim.api.nvim_win_get_height(panel.win) - 1
                local width = vim.api.nvim_win_get_width(panel.win)
                local rows = vim.api.nvim_buf_get_lines(panel.buf, 0, visible_rows, false)
                for _, row in ipairs(rows) do
                    assert(
                        vim.fn.strdisplaywidth((row:gsub("%s+$", ""))) <= width,
                        "Clipped row in " .. suffix .. ": " .. row
                    )
                end
                local text = table.concat(rows, "\n")
                for _, child in ipairs(node:children()) do
                    local label = view.item(child).desc
                    assert(
                        text:find(label, 1, true),
                        "Entry outside visible group " .. suffix .. ": " .. label
                    )
                end
            end
        end)
        state.state = nil
        view.hide()
        vim.o.columns, vim.o.lines = columns, lines
        assert(rendered, render_error)

        local getchar, execute = state.getchar, state.execute
        local navigated, navigation_error = pcall(function()
            state.execute = function(_, key)
                error("Which-key executed an action while navigating or closing: " .. tostring(key))
            end
            for _, suffix in ipairs({ "b", "r", "p", "gs", "gc", "gd", "gb", "gh", "gn", "fl", "ten" }) do
                local keys = vim.split(suffix, "")
                local reached = false
                state.getchar = function()
                    if #keys > 0 then
                        return true, table.remove(keys, 1)
                    end
                    reached = state.state.node.keys == "<Space>" .. suffix
                    return true, vim.keycode("<Esc>")
                end
                assert(state.start({ keys = " ", mode = "n" }) and reached, "Could not open group " .. suffix)
            end
        end)
        state.getchar, state.execute, state.state = getchar, execute, nil
        view.hide()
        assert(navigated, navigation_error)

        assert(not plugins["telescope.nvim"]._.loaded, "search menu loaded Telescope")
        vim.api.nvim_feedkeys(vim.keycode("<leader>fp"), "mx", false)
        assert(vim.bo.filetype == "TelescopePrompt", "project picker did not open on its first keypress")
        require("telescope.actions").close(vim.api.nvim_get_current_buf())
        assert(vim.bo.filetype ~= "TelescopePrompt", "project picker did not close")
        check_find_menu()

        vim.cmd.enew()
        -- Reproduce the order from a bare interactive launch even in a headless test.
        vim.o.showtabline = 1
        vim.cmd.Dashboard()
        assert(
            vim.wait(2000, function()
                return vim.bo.filetype == "dashboard" and not vim.bo.modifiable
            end),
            "Dashboard did not open"
        )
        vim.o.showtabline = 2 -- Bufferline finishes loading after Dashboard saves the old value.
        local dir = vim.fn.tempname()
        vim.fn.mkdir(dir, "p")
        for _, name in ipairs({ "First.txt", "Second.txt" }) do
            local path = vim.fs.joinpath(dir, name)
            vim.fn.writefile({ name }, path)
            vim.cmd.edit(vim.fn.fnameescape(path))
        end
        -- Evaluating Bufferline also sets showtabline, so check visibility first.
        assert(vim.o.showtabline == 2, "Leaving Dashboard hid the open files")
        local line = vim.api.nvim_eval_statusline(vim.o.tabline, { use_tabline = true, maxwidth = 80 }).str
        assert(line:find("First.txt", 1, true) and line:find("Second.txt", 1, true), line)
        vim.api.nvim_feedkeys(vim.keycode("<leader>bn"), "mx", false)
        assert(vim.fn.expand("%:t") == "First.txt", "Buffer Next did not switch files")
        check_find_menu()
        local first = vim.api.nvim_get_current_buf()
        local second = vim.fn.bufnr("Second.txt")
        vim.api.nvim_buf_set_lines(second, 0, -1, false, { "Unsaved changes" })
        local other = vim.fs.joinpath(dir, "Third.txt")
        vim.fn.writefile({ "Third" }, other)
        vim.cmd.edit(vim.fn.fnameescape(other))
        local third = vim.api.nvim_get_current_buf()
        vim.api.nvim_feedkeys(vim.keycode("<leader>to"), "mx", false)
        assert(vim.api.nvim_get_current_buf() == third, "Close other files closed the current file")
        assert(vim.fn.buflisted(first) == 0, "Close other files kept an unmodified file")
        assert(
            vim.fn.buflisted(second) == 1 and vim.bo[second].modified,
            "Close other files lost unsaved changes"
        )
        assert(vim.v.errmsg == "", vim.v.errmsg)
    end)
    if not ok then
        io.stdout:write("FAIL startup: " .. tostring(err) .. "\n")
    end
    -- Noice may own the message UI by this point. Report to the verifier directly.
    io.stdout:write(("RESULT startup: %d failures\n"):format(ok and 0 or 1))
    io.stdout:flush()
    vim.cmd(ok and "qa!" or "cquit 1")
end)
