return {
    -- Fugitive: Git commands core
    {
        "tpope/vim-fugitive",
        dependencies = { "tpope/vim-rhubarb" },
        cmd = {
            "Git",
            "G",
            "Gdiffsplit",
            "Gread",
            "Gwrite",
            "Ggrep",
            "GMove",
            "GDelete",
            "GBrowse",
            "GRemove",
            "GRename",
            "Glgrep",
            "Gedit",
        },
        ft = { "fugitive" },
        keys = {
            -- Git Core (2 keys)
            { "<leader>gss", "<cmd>Git<cr>", desc = "Git Status" },
            { "<leader>gcc", "<cmd>Git commit<cr>", desc = "Git Commit" },
            { "<leader>gf", "<cmd>Git fetch<cr>", desc = "Git Fetch" },

            -- Git Blame & Branches (gb*)
            { "<leader>gbb", "<cmd>Git blame<cr>", desc = "Show blame for file" }, -- Moved from gv
            -- The current line's commit in a popup (<leader>gbb blames the whole file).
            {
                "<leader>gbl",
                function()
                    require("gitsigns").blame_line({ full = true })
                end,
                desc = "Show blame for line",
            },
            { "<leader>gbr", "<cmd>GBrowse<cr>", desc = "Open remote source link" }, -- Moved from gb
            { "<leader>gbc", "<cmd>Git diff HEAD~1<cr>", desc = "Diff against previous commit" }, -- Moved from gcb

            -- Git History (gh*)
            { "<leader>ghh", "<cmd>Git log --oneline<cr>", desc = "Show commit history" }, -- Moved from gl
            { "<leader>ghd", "<cmd>Git log --graph --oneline --all<cr>", desc = "Show commit history graph" }, -- Moved from gC

            -- Git Diff (gd*) - kept separate from LSP gd without leader
            { "<leader>gdd", "<cmd>Gdiffsplit<cr>", desc = "Git Diff" }, -- Moved from gds
        },
    },

    -- vim-rhubarb: GitHub integration
    {
        "tpope/vim-rhubarb",
        lazy = true,
    },

    -- GitSigns: Hunk operations and stage/reset
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        -- Stubs only: the first press loads gitsigns; config() owns the
        -- actions (hunk navigation also honours diff mode there).
        keys = {
            { "<leader>gsa", desc = "Toggle hunk staging" },
            { "<leader>gsr", desc = "Reset current hunk" },
            { "<leader>gsu", desc = "Toggle hunk staging" },
            { "<leader>gsp", desc = "Preview current hunk" },
            { "<leader>gnn", desc = "Next Git hunk" },
            { "<leader>gnp", desc = "Previous Git hunk" },
            { "<leader>gsb", desc = "Reset file changes" },
            { "<leader>gdl", desc = "Diff local changes" },
            { "<leader>gbt", desc = "Toggle inline blame" },
            { "ih", mode = { "o", "x" }, desc = "Select hunk" },
        },
        config = function()
            require("gitsigns").setup({
                signs = {
                    add = { text = "│" },
                    change = { text = "│" },
                    delete = { text = "_" },
                    topdelete = { text = "‾" },
                    changedelete = { text = "~" },
                    untracked = { text = "┆" },
                },
                signcolumn = true,
                numhl = false,
                linehl = false,
                word_diff = false,
                watch_gitdir = { follow_files = true },
                auto_attach = true,
                attach_to_untracked = false,
                current_line_blame = false,
                current_line_blame_opts = {
                    virt_text = true,
                    virt_text_pos = "eol",
                    delay = 1000,
                    ignore_whitespace = false,
                    virt_text_priority = 100,
                },
                current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
                sign_priority = 6,
                update_debounce = 100,
                status_formatter = nil,
                max_file_length = 40000,
                preview_config = {
                    border = "single",
                    style = "minimal",
                    relative = "cursor",
                    row = 0,
                    col = 1,
                },
            })

            local gs = require("gitsigns")
            local opts = { silent = true }

            -- ============================================
            -- NEW SYSTEM: Git Stage (gs*) - NO UPPERCASE
            -- ============================================

            -- Stage operations (gsa, gsr, gsu, gsp, gsb)
            vim.keymap.set(
                "n",
                "<leader>gsa",
                gs.stage_hunk,
                vim.tbl_extend("force", opts, { desc = "Toggle hunk staging" })
            )
            vim.keymap.set(
                "n",
                "<leader>gsr",
                gs.reset_hunk,
                vim.tbl_extend("force", opts, { desc = "Reset current hunk" })
            )
            vim.keymap.set(
                "n",
                "<leader>gsu",
                gs.stage_hunk,
                vim.tbl_extend("force", opts, { desc = "Toggle hunk staging" })
            )
            vim.keymap.set(
                "n",
                "<leader>gsp",
                gs.preview_hunk,
                vim.tbl_extend("force", opts, { desc = "Preview current hunk" })
            )
            vim.keymap.set(
                "n",
                "<leader>gsb",
                gs.reset_buffer,
                vim.tbl_extend("force", opts, { desc = "Reset file changes" })
            )

            -- Hunk navigation (gnn, gnp)
            vim.keymap.set("n", "<leader>gnn", function()
                if vim.wo.diff then
                    return "]c"
                end
                vim.schedule(function()
                    gs.nav_hunk("next")
                end)
                return "<Ignore>"
            end, vim.tbl_extend("force", opts, { expr = true, desc = "Next Git hunk" }))

            vim.keymap.set("n", "<leader>gnp", function()
                if vim.wo.diff then
                    return "[c"
                end
                vim.schedule(function()
                    gs.nav_hunk("prev")
                end)
                return "<Ignore>"
            end, vim.tbl_extend("force", opts, { expr = true, desc = "Previous Git hunk" }))

            -- Git Diff Local (gdl)
            vim.keymap.set(
                "n",
                "<leader>gdl",
                gs.diffthis,
                vim.tbl_extend("force", opts, { desc = "Diff local changes" })
            )

            -- Toggle blame line
            vim.keymap.set(
                "n",
                "<leader>gbt",
                gs.toggle_current_line_blame,
                vim.tbl_extend("force", opts, { desc = "Toggle inline blame" })
            )

            -- Text object for visual mode
            vim.keymap.set(
                { "o", "x" },
                "ih",
                ":<C-U>Gitsigns select_hunk<CR>",
                { desc = "Git: Select Hunk" }
            )
        end,
    },

    -- Diffview: Visual diff tool
    {
        "sindrets/diffview.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        cmd = {
            "DiffviewOpen",
            "DiffviewClose",
            "DiffviewToggleFiles",
            "DiffviewFocusFiles",
            "DiffviewRefresh",
            "DiffviewFileHistory",
        },
        -- keys here so the first press loads the plugin (not only in config)
        keys = {
            { "<leader>gdo", "<cmd>DiffviewOpen<cr>", desc = "Open diff view" },
            { "<leader>gdq", "<cmd>DiffviewClose<cr>", desc = "Close diff view" },
            { "<leader>gdh", "<cmd>DiffviewFileHistory<cr>", desc = "Show file history" },
            { "<leader>gdf", "<cmd>DiffviewToggleFiles<cr>", desc = "Toggle diff file list" },
        },
        config = function()
            require("diffview").setup({
                diff_binaries = false,
                enhanced_diff_hl = false,
                git_cmd = { "git" },
                use_icons = true,
                show_help_hints = true,
                watch_index = true,
                icons = {
                    folder_closed = require("icons").folder_closed,
                    folder_open = require("icons").folder_open,
                },
                signs = {
                    fold_closed = require("icons").fold_closed,
                    fold_open = require("icons").fold_open,
                    done = "✓",
                },
                view = {
                    default = {
                        layout = "diff2_horizontal",
                        disable_diagnostics = true,
                    },
                    merge_tool = {
                        layout = "diff3_horizontal",
                        disable_diagnostics = true,
                    },
                    file_history = {
                        layout = "diff2_horizontal",
                        disable_diagnostics = true,
                    },
                },
            })
            -- NOTE: `gdo/gdq/gdh/gdf` live in the spec `keys` above so the
            -- first press loads the plugin (not duplicated here).
        end,
    },

    -- Neogit: Magit-like interface
    {
        "NeogitOrg/neogit",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "sindrets/diffview.nvim",
            "nvim-telescope/telescope.nvim",
        },
        cmd = "Neogit",
        keys = {
            { "<leader>gp", "<cmd>Neogit push<cr>", desc = "Git Push" },
            { "<leader>gl", "<cmd>Neogit pull<cr>", desc = "Git Pull" },
        },
        config = function()
            require("neogit").setup({
                disable_hint = false,
                disable_context_highlighting = false,
                sort_branches = "-committerdate",
                commit_editor = { kind = "split" },
                integrations = {
                    telescope = true,
                    diffview = true,
                },
                signs = {
                    section = { ">", "v" },
                    item = { ">", "v" },
                    hunk = { "", "" },
                },
            })

            -- Neogit does not need additional keymaps (we use gp/gl defined above)
        end,
    },

    -- Git Conflict: Merge conflict resolution
    {
        "akinsho/git-conflict.nvim",
        version = "*",
        event = { "BufReadPre", "BufNewFile" },
        keys = {
            { "<leader>gco", "<Plug>(git-conflict-ours)", desc = "Keep ours in conflict" },
            { "<leader>gct", "<Plug>(git-conflict-theirs)", desc = "Keep theirs in conflict" },
            { "<leader>gcb", "<Plug>(git-conflict-both)", desc = "Keep both in conflict" },
            { "<leader>gcn", "<Plug>(git-conflict-none)", desc = "Keep neither in conflict" },
            { "[x", "<Plug>(git-conflict-prev-conflict)", desc = "Previous conflict" },
            { "]x", "<Plug>(git-conflict-next-conflict)", desc = "Next conflict" },
        },
        config = function()
            require("compat.git-conflict").load().setup({
                -- false: plugin defaults (`ct`/`cb`/`c0`) steal native vim
                -- operators on conflict buffers. Use <leader>gc* instead.
                default_mappings = false,
                default_commands = true,
                disable_diagnostics = false,
                list_opener = "copen",
                highlights = {
                    incoming = "DiffAdd",
                    current = "DiffText",
                },
            })
        end,
    },
}
