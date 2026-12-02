return {
    "vim-test/vim-test",
    dependencies = {
        -- vimux drives tmux; without tmux installed (always on Windows) it
        -- only prints "Failed to find executable tmux" when it loads.
        { "preservim/vimux", cond = vim.fn.executable("tmux") == 1 },
    },
    -- keys here so the first press loads the plugin (not only in config)
    keys = {
        { "<leader>tenn", desc = "Run nearest test" },
        { "<leader>tenf", desc = "Run file tests" },
        { "<leader>tena", desc = "Run all tests" },
        { "<leader>tenl", desc = "Rerun last test" },
    },
    config = function()
        -- Test commands: keep only the essentials
        vim.keymap.set("n", "<leader>tenn", "<cmd>TestNearest<cr>", { desc = "Run nearest test" })
        vim.keymap.set("n", "<leader>tenf", "<cmd>TestFile<cr>", { desc = "Run file tests" })
        vim.keymap.set("n", "<leader>tena", "<cmd>TestSuite<cr>", { desc = "Run all tests" })
        vim.keymap.set("n", "<leader>tenl", "<cmd>TestLast<cr>", { desc = "Rerun last test" })
        -- TestVisit removed due to infrequent use
        -- vimux requires a live tmux server; use the embedded neovim
        -- terminal on Windows or whenever tmux is absent (all OS).
        local in_tmux = vim.env.TMUX ~= nil and vim.env.TMUX ~= ""
        if vim.fn.has("win32") == 1 or not in_tmux then
            vim.g["test#strategy"] = "neovim"
        else
            vim.g["test#strategy"] = "vimux"
        end
    end,
}
