return {
    "stevearc/oil.nvim",
    -- Load on demand (command or keys) instead of at startup; first press
    -- loads the plugin and re-feeds the key to the real mapping in config()
    cmd = "Oil",
    keys = {
        { "<leader>-", desc = "Open folder in Oil" },
        { "<leader>oe", desc = "Open folder in Oil" },
    },
    config = function()
        local oil_ok, oil = pcall(require, "oil")
        if not oil_ok then
            vim.notify("Oil.nvim failed to load", vim.log.levels.WARN)
            return
        end

        -- Robust oil configuration
        local setup_ok = pcall(oil.setup, {
            -- Minimal configuration to avoid errors
            default_file_explorer = false,
            columns = {
                "icon",
                "permissions",
                "size",
                "mtime",
            },
            buf_options = {
                buflisted = false,
                bufhidden = "hide",
            },
            win_options = {
                wrap = false,
                signcolumn = "no",
                cursorcolumn = false,
                foldcolumn = "0",
                spell = false,
                list = false,
                conceallevel = 3,
                concealcursor = "nvic",
            },
            -- trash requires the external `trash` CLI on Linux/macOS; fall back
            -- to permanent delete on systems without it (e.g. stock Windows)
            delete_to_trash = vim.fn.executable("trash") == 1,
            skip_confirm_for_simple_edits = false,
            prompt_save_on_select_new_entry = true,
            cleanup_delay_ms = 2000,
            lsp_file_methods = {
                timeout_ms = 1000,
                autosave_changes = false,
            },
            constrain_cursor = "editable",
            watch_for_changes = false,
            keymaps = {
                ["g?"] = "actions.show_help",
                ["<CR>"] = "actions.select",
                ["<leader>ov"] = {
                    "actions.select",
                    opts = { vertical = true },
                    desc = "Open entry in vertical split",
                },
                ["<leader>oh"] = {
                    "actions.select",
                    opts = { horizontal = true },
                    desc = "Open entry in horizontal split",
                },
                ["<C-t>"] = { "actions.select", opts = { tab = true }, desc = "Open entry in new tab" },
                ["<C-p>"] = "actions.preview",
                ["<C-c>"] = "actions.close",
                ["gr"] = { "actions.refresh", nowait = true },
                ["-"] = "actions.parent",
                ["_"] = "actions.open_cwd",
                ["`"] = "actions.cd",
                ["~"] = { "actions.cd", opts = { scope = "tab" }, desc = "Set tab working directory" },
                ["gs"] = "actions.change_sort",
                ["gx"] = "actions.open_external",
                ["g."] = "actions.toggle_hidden",
                ["g\\"] = "actions.toggle_trash",
            },
            view_options = {
                show_hidden = false,
                is_hidden_file = function(name, bufnr)
                    return vim.startswith(name, ".")
                end,
                is_always_hidden = function(name, bufnr)
                    return false
                end,
                sort = {
                    { "type", "asc" },
                    { "name", "asc" },
                },
            },
        })

        if not setup_ok then
            vim.notify("Error configuring Oil.nvim", vim.log.levels.ERROR)
            return
        end

        -- Keymap with error handling using leader
        vim.keymap.set("n", "<leader>-", function()
            local toggle_ok = pcall(oil.toggle_float)
            if not toggle_ok then
                vim.notify("Error opening Oil.nvim", vim.log.levels.ERROR)
            end
        end, { desc = "Open folder in Oil" })

        -- Clearer alternative without conflicts
        vim.keymap.set("n", "<leader>oe", function()
            local toggle_ok = pcall(oil.toggle_float)
            if not toggle_ok then
                vim.notify("Error opening Oil.nvim", vim.log.levels.ERROR)
            end
        end, { desc = "Open folder in Oil" })
    end,
}
