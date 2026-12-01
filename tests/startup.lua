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
        local tree = require("which-key.buf").get({
            buf = vim.api.nvim_get_current_buf(),
            mode = "n",
            update = true,
        }).tree
        local right = assert(tree:find(" l"), "Space l is missing from Which-key")
        assert(
            require("which-key.view").item(right).desc == "Go to right split",
            "Space l has the wrong label"
        )
        vim.api.nvim_feedkeys(vim.keycode("<leader>fp"), "mx", false)
        assert(vim.bo.filetype == "TelescopePrompt", "project picker did not open on its first keypress")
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
