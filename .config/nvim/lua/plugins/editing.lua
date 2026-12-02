local tagbar_bin, tagbar_universal
local function tagbar_ctags()
    local candidates = {}
    if vim.g.tagbar_ctags_bin then
        candidates = { vim.fn.expand(vim.g.tagbar_ctags_bin) }
    else
        if vim.fn.has("mac") == 1 then
            -- A launcher can put the Xcode/BSD ctags ahead of Homebrew in PATH.
            for _, prefix in ipairs({ vim.env.HOMEBREW_PREFIX or "", "/opt/homebrew", "/usr/local" }) do
                if prefix ~= "" then
                    table.insert(candidates, vim.fs.joinpath(prefix, "opt/universal-ctags/bin/ctags"))
                end
            end
        end
        vim.list_extend(
            candidates,
            { "ctags-universal", "universal-ctags", "uctags", "ctags", "ctags-exuberant" }
        )
    end
    for _, candidate in ipairs(candidates) do
        local bin = vim.fn.exepath(candidate)
        if bin ~= "" then
            local ok, result = pcall(function()
                return vim.system({ bin, "--version" }, { text = true }):wait(1000)
            end)
            if ok and result and result.code == 0 and result.stdout then
                if result.stdout:find("Universal Ctags", 1, true) then
                    return bin, true
                elseif result.stdout:find("Exuberant Ctags", 1, true) then
                    return bin, false
                end
            end
        end
    end
end

-- Editing tools: motion, surround, comments, pairs, search
return {
    -- Flash: modern jump/motion (replaces easymotion, treesitter-aware)
    {
        "folke/flash.nvim",
        event = "VeryLazy",
        opts = {},
        keys = {
            {
                "s",
                mode = { "n", "x", "o" },
                function()
                    require("flash").jump()
                end,
                desc = "Jump to visible text",
            },
            -- Visual `S` is vim-surround (wrap selection). Flash treesitter
            -- select stays on normal/operator so the two can coexist.
            {
                "S",
                mode = { "n", "o" },
                function()
                    require("flash").treesitter()
                end,
                desc = "Select syntax node",
            },
            {
                "r",
                mode = "o",
                function()
                    require("flash").remote()
                end,
                desc = "Apply operator at a search match",
            },
            {
                "R",
                mode = { "o", "x" },
                function()
                    require("flash").treesitter_search()
                end,
                desc = "Find and select syntax node",
            },
        },
    },
    -- Surround text (ysiw", cs"', ds")
    { "tpope/vim-surround", event = "VeryLazy" },
    -- Auto-close parentheses, quotes, etc.
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        config = function()
            require("nvim-autopairs").setup({})
            local cmp_ok, cmp = pcall(require, "cmp")
            if cmp_ok then
                local cmp_autopairs_ok, cmp_autopairs = pcall(require, "nvim-autopairs.completion.cmp")
                if cmp_autopairs_ok then
                    cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
                end
            end
        end,
    },
    -- Comment code (gc, gcc)
    {
        "numToStr/Comment.nvim",
        event = "VeryLazy",
        config = function()
            require("Comment").setup()
        end,
    },
    -- Tagbar uses Universal Ctags for Kotlin. Resolve it only on first use.
    {
        "preservim/tagbar",
        cmd = "TagbarToggle",
        config = function()
            tagbar_bin, tagbar_universal = tagbar_ctags()
            if tagbar_bin then
                vim.g.tagbar_ctags_bin = tagbar_bin
            end
        end,
        keys = {
            {
                "<leader>tb",
                function()
                    if not tagbar_bin or (vim.bo.filetype == "kotlin" and not tagbar_universal) then
                        vim.notify(
                            "Tagbar needs Universal Ctags. Use <leader>fs for LSP symbols.",
                            vim.log.levels.INFO
                        )
                        return
                    end
                    vim.cmd.TagbarToggle()
                end,
                desc = "Toggle file outline",
            },
        },
    },
    -- Highlight TODO/FIXME/HACK/NOTE in code
    {
        "folke/todo-comments.nvim",
        event = "VeryLazy",
        dependencies = { "nvim-lua/plenary.nvim" },
        opts = {},
        keys = {
            {
                "]t",
                function()
                    require("todo-comments").jump_next()
                end,
                desc = "Next TODO comment",
            },
            {
                "[t",
                function()
                    require("todo-comments").jump_prev()
                end,
                desc = "Previous TODO comment",
            },
            { "<leader>xt", "<cmd>Trouble todo<cr>", desc = "TODOs in Trouble" },
        },
    },
}
