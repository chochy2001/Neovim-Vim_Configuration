vim.schedule(function()
    local ok, err = pcall(function()
        assert(vim.v.vim_did_enter == 1, "VimEnter did not run")
        -- Headless instances do not have a UIEnter event. Run the same
        -- VeryLazy autocmd here before any of the picker keys are pressed.
        if not vim.g.did_very_lazy then
            vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
        end
        local plugins = require("lazy.core.config").plugins
        for _, name in ipairs({ "telescope.nvim", "vim-fugitive" }) do
            assert(not plugins[name]._.loaded, name .. " loaded before its first use")
        end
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
            local group = assert(tree:find(" f"), "Find/Search is missing from Which-key")
            assert(not group.keymap, "Space f has an action that intercepts the submenu")
            for key, label in pairs({
                [" fw"] = "Find project word",
                [" fs"] = "File symbols",
                [" fc"] = "Find Commands",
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

        -- Render the actual popup on a compact terminal, including its footer.
        local columns, lines = vim.o.columns, vim.o.lines
        local state = require("which-key.state")
        local view = require("which-key.view")
        local rendered, render_error = pcall(function()
            vim.o.columns, vim.o.lines = 60, 20
            local mode = menu()
            local node = assert(mode.tree:find(" f"))
            state.state = { mode = mode, node = node, filter = {}, show = true }
            view.show()
            local panel = assert(view.view, "Find/Search popup did not open")
            local visible_rows = vim.api.nvim_win_get_height(panel.win) - 1
            local text = table.concat(vim.api.nvim_buf_get_lines(panel.buf, 0, visible_rows, false), "\n")
            for _, child in ipairs(node:children()) do
                local label = view.item(child).desc
                assert(text:find(label, 1, true), "Find/Search entry outside the visible panel: " .. label)
            end
        end)
        state.state = nil
        view.hide()
        vim.o.columns, vim.o.lines = columns, lines
        assert(rendered, render_error)

        assert(not plugins["telescope.nvim"]._.loaded, "search menu loaded Telescope")
        vim.api.nvim_feedkeys(vim.keycode("<leader>fp"), "mx", false)
        assert(vim.bo.filetype == "TelescopePrompt", "project picker did not open on its first keypress")
        require("telescope.actions").close(vim.api.nvim_get_current_buf())
        assert(vim.bo.filetype ~= "TelescopePrompt", "project picker did not close")
        check_find_menu()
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
