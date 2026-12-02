-- Diagnostics list with Trouble v3
return {
    {
        "folke/trouble.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        cmd = "Trouble",
        keys = {
            { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Project diagnostics" },
            {
                "<leader>xX",
                "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
                desc = "File diagnostics",
            },
            -- Workspace / document views (synced with .ideavimrc xw/xd)
            { "<leader>xw", "<cmd>Trouble diagnostics toggle<cr>", desc = "Project diagnostics" },
            {
                "<leader>xd",
                "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
                desc = "File diagnostics",
            },
            { "<leader>xl", "<cmd>Trouble loclist toggle<cr>", desc = "Show location list" },
            { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Show quickfix list" },
            { "gR", "<cmd>Trouble lsp_references toggle<cr>", desc = "Show symbol references" },
            {
                "<leader>xn",
                function()
                    vim.diagnostic.jump({ count = 1, float = true })
                end,
                desc = "Next diagnostic",
            },
            {
                "<leader>xp",
                function()
                    vim.diagnostic.jump({ count = -1, float = true })
                end,
                desc = "Previous diagnostic",
            },
        },
        opts = {},
    },
}
