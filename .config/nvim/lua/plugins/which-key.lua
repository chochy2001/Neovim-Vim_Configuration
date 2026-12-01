-- Which-key: shows available keybindings as you type
return {
    {
        "folke/which-key.nvim",
        event = { "VimEnter", "VeryLazy" },
        cmd = "WhichKey",
        config = function()
            vim.o.timeout = true
            vim.o.timeoutlen = 500

            local wk = require("which-key")
            wk.setup({
                preset = "modern",
                delay = 100,
                triggers = {
                    { "<auto>", mode = "nxso" },
                    { "<leader>", mode = { "n", "x" } },
                    { "<leader>a", mode = { "n", "x" } },
                },
                defer = function()
                    return false
                end,
                plugins = { spelling = { enabled = true } },
                win = { border = "rounded", no_overlap = false, height = { max = 0.45 } },
                keys = { scroll_down = "<c-d>", scroll_up = "<c-u>" },
            })

            -- Register group labels so which-key shows clear categories
            wk.add({
                { "<leader>f", group = "Find/Search" },
                { "<leader>a", group = "AI Assistants" },
                { "<leader>g", group = "Git" },
                { "<leader>gs", group = "Git Stage" },
                { "<leader>gc", group = "Git Conflict" },
                { "<leader>gd", group = "Git Diff" },
                { "<leader>gb", group = "Git Blame" },
                { "<leader>gh", group = "Git History" },
                { "<leader>fl", group = "Flutter" },
                { "<leader>x", group = "Diagnostics" },
                { "<leader>m", group = "Marks/Harpoon" },
                { "<leader>b", group = "Buffers" },
                { "<leader>w", group = "Windows" },
                { "<leader>t", group = "Terminal/Test" },
                { "<leader>r", group = "Run/Rename" },
                { "<leader>c", group = "Copilot AI" },
                { "<leader>d", group = "Debug" },
                { "<leader>z", group = "Fold/Zen" },
                { "<leader>q", group = "Session" },
                { "<leader>o", group = "Overseer/Oil" },
                { "<leader>s", group = "Split/Swap" },
                { "<leader>l", group = "LSP" },
                { "<leader>te", group = "Test" },
            })
        end,
    },
}
