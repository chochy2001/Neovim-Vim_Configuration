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
            local root_order = { f = 1, g = 2, a = 3, b = 4, p = 5, r = 6, t = 7, x = 8 }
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
                win = {
                    border = "rounded",
                    no_overlap = false,
                    width = -2,
                    height = { max = 0.5 },
                    padding = { 1, 1 },
                },
                layout = { spacing = 2 },
                sort = {
                    function(item)
                        local parent = item.node.parent
                        if parent and parent.keys == "<Space>" then
                            return root_order[item.node.key] or (item.group and 9 or 10)
                        end
                        return 0
                    end,
                    "local",
                    "order",
                    "group",
                    "alphanum",
                    "mod",
                },
                keys = { scroll_down = "<c-d>", scroll_up = "<c-u>" },
            })

            -- Which-key invalidates its buffer-local triggers on buffer and
            -- LSP changes. Refresh after those handlers, even if Neovim stays
            -- in Normal mode and never emits ModeChanged.
            local group = vim.api.nvim_create_augroup("WhichKeyRefresh", { clear = true })
            vim.api.nvim_create_autocmd({ "BufEnter", "FileType", "LspAttach", "LspDetach", "TermLeave" }, {
                group = group,
                callback = function(ev)
                    vim.schedule(function()
                        if
                            require("which-key.config").loaded
                            and vim.v.exiting == vim.NIL
                            and vim.api.nvim_get_current_buf() == ev.buf
                        then
                            local buffers = require("which-key.buf")
                            buffers.get({ buf = ev.buf, mode = "n", update = true })
                            if ev.event == "LspAttach" or ev.event == "LspDetach" then
                                buffers.clear({ buf = ev.buf, mode = "x" })
                            end
                        end
                    end)
                end,
            })

            -- Register group labels so which-key shows clear categories
            wk.add({
                { "<leader>f", group = "Find/Search" },
                { "<leader>a", group = "AI Assistants", mode = { "n", "x" } },
                { "<leader>g", group = "Git" },
                { "<leader>gs", group = "Git Stage" },
                { "<leader>gc", group = "Git Conflict" },
                { "<leader>gd", group = "Git Diff" },
                { "<leader>gb", group = "Git Blame" },
                { "<leader>gh", group = "Git History" },
                { "<leader>gn", group = "Git Hunks" },
                { "<leader>fl", group = "Flutter" },
                { "<leader>x", group = "Diagnostics" },
                { "<leader>m", group = "Marks/Harpoon" },
                { "<leader>b", group = "Buffers" },
                { "<leader>p", group = "Project" },
                { "<leader>w", group = "Windows" },
                { "<leader>t", group = "Terminal/Test" },
                { "<leader>r", group = "Run/Rename" },
                { "<leader>c", group = "Code / Copilot", mode = { "n", "x" } },
                { "<leader>d", group = "Debug" },
                { "<leader>z", group = "Fold/Zen" },
                { "<leader>q", group = "Session" },
                { "<leader>o", group = "Overseer/Oil" },
                { "<leader>s", group = "Split/Swap/Replace" },
                { "<leader>s", group = "Replace", mode = "x" },
                { "<leader>te", group = "Test" },
                { "<leader>ten", group = "Run Tests" },
            })
        end,
    },
}
