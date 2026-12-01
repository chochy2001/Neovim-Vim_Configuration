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
        vim.api.nvim_feedkeys(vim.keycode("<leader>fp"), "mx", false)
        assert(vim.bo.filetype == "TelescopePrompt", "project picker did not open on its first keypress")
        assert(vim.v.errmsg == "", vim.v.errmsg)
    end)
    if not ok then
        print("FAIL startup: " .. tostring(err))
    end
    print(("RESULT startup: %d failures"):format(ok and 0 or 1))
    vim.cmd(ok and "qa!" or "cquit 1")
end)
