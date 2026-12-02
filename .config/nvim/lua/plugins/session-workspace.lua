-- Session and workspace management for multiple projects
return {
    -- Modern session management
    {
        "folke/persistence.nvim",
        event = "BufReadPre",
        opts = {
            dir = vim.fn.expand(vim.fn.stdpath("state") .. "/sessions/"),
            options = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp" },
        },
        keys = {
            {
                "<leader>qs",
                function()
                    require("persistence").load()
                end,
                desc = "Restore project session",
            },
            {
                "<leader>ql",
                function()
                    require("persistence").load({ last = true })
                end,
                desc = "Restore last session",
            },
            {
                "<leader>qd",
                function()
                    require("persistence").stop()
                end,
                desc = "Skip session autosave",
            },
        },
    },

    -- Advanced project management
    {
        "ahmedkhalf/project.nvim",
        keys = { { "<leader>fp", "<cmd>Telescope projects<cr>", desc = "Find projects" } },
        event = "VeryLazy",
        config = function()
            require("project_nvim").setup({
                manual_mode = false,
                -- "lsp" calls vim.lsp.buf_get_clients(), deprecated since Neovim 0.12
                detection_methods = { "pattern" },
                patterns = {
                    ".git",
                    "_darcs",
                    ".hg",
                    ".bzr",
                    ".svn",
                    "Makefile",
                    "package.json",
                    "pubspec.yaml",
                    "Cargo.toml",
                    "go.mod",
                    "CMakeLists.txt",
                    "build.gradle",
                    "build.gradle.kts",
                    "pom.xml",
                    "Package.swift",
                    "*.xcodeproj",
                    "*.xcworkspace",
                },
                ignore_lsp = {},
                exclude_dirs = {},
                show_hidden = false,
                silent_chdir = true,
                scope_chdir = "global",
                datapath = vim.fn.stdpath("data"),
            })

            -- Prefer the repository over build files inside nested modules.
            local project = require("project_nvim.project")
            local detect_root = project.get_project_root
            project.get_project_root = function()
                local root = require("project-root").repository(0)
                if root then
                    return root, "version control repository"
                end
                return detect_root()
            end
        end,
    },

    -- Enhanced workspace tabs
    {
        "akinsho/bufferline.nvim",
        version = "*",
        dependencies = "nvim-tree/nvim-web-devicons",
        event = "VeryLazy",
        config = function()
            require("bufferline").setup({
                options = {
                    mode = "buffers", -- "tabs" or "buffers"
                    themable = true,
                    numbers = "none", -- "none" | "ordinal" | "buffer_id" | "both"
                    close_command = "bdelete %d",
                    right_mouse_command = "bdelete %d",
                    left_mouse_command = "buffer %d",
                    middle_mouse_command = nil,
                    indicator = {
                        icon = "▎",
                        style = "icon",
                    },
                    buffer_close_icon = "×",
                    modified_icon = "●",
                    close_icon = "×",
                    left_trunc_marker = "‹",
                    right_trunc_marker = "›",
                    max_name_length = 18,
                    max_prefix_length = 15,
                    truncate_names = true,
                    tab_size = 21,
                    diagnostics = "nvim_lsp",
                    diagnostics_update_in_insert = false,
                    diagnostics_indicator = function(count, level, diagnostics_dict, context)
                        local icon = (level:match("error") and "E") or (level:match("warning") and "W") or "I"
                        return " " .. icon .. count
                    end,
                    show_buffer_icons = true,
                    show_buffer_close_icons = true,
                    show_close_icon = true,
                    show_tab_indicators = true,
                    show_duplicate_prefix = true,
                    persist_buffer_sort = true,
                    separator_style = "slant", -- "slant" | "thick" | "thin" | { 'any', 'any' }
                    enforce_regular_tabs = false,
                    always_show_bufferline = true,
                    hover = {
                        enabled = true,
                        delay = 200,
                        reveal = { "close" },
                    },
                    sort_by = "insert_after_current",
                    offsets = {
                        {
                            filetype = "neo-tree",
                            text = "File Explorer",
                            text_align = "left",
                            separator = true,
                        },
                    },
                    custom_filter = function(buf_number, buf_numbers)
                        local ft = vim.bo[buf_number].filetype
                        if ft == "oil" or ft == "help" or ft == "qf" then
                            return false
                        end
                        return true
                    end,
                },
            })

            -- Bufferline keymaps - synced with .ideavimrc

            -- Buffer navigation (matches .ideavimrc)
            vim.keymap.set("n", "<leader>bn", "<cmd>BufferLineCycleNext<cr>", { desc = "Next open file" })
            vim.keymap.set("n", "<leader>bp", "<cmd>BufferLineCyclePrev<cr>", { desc = "Previous open file" }) -- FIXED: was Pick, now Previous

            -- Buffer closing (aligned with .ideavimrc)
            vim.keymap.set("n", "<leader>bd", "<cmd>bd<cr>", { desc = "Close current file" }) -- FIXED: use bd directly like CloseContent
            vim.keymap.set("n", "<leader>bl", "<cmd>BufferLineCloseRight<cr>", { desc = "Close right files" })
            vim.keymap.set("n", "<leader>bh", "<cmd>BufferLineCloseLeft<cr>", { desc = "Close left files" })
            vim.keymap.set("n", "<leader>to", function()
                local current = vim.api.nvim_get_current_buf()
                for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
                    local buf = info.bufnr
                    if
                        buf ~= current
                        and vim.api.nvim_buf_is_valid(buf)
                        and vim.bo[buf].buftype == ""
                        and not vim.bo[buf].modified
                    then
                        vim.cmd.bdelete(buf)
                    end
                end
            end, { desc = "Close other files" })

            -- Additional bufferline commands (no conflict with .ideavimrc)
            vim.keymap.set(
                "n",
                "<leader>bP",
                "<cmd>BufferLinePick<cr>",
                { desc = "Pick open file by letter" }
            ) -- Moved to uppercase P
            vim.keymap.set("n", "<leader>bt", "<cmd>BufferLineTogglePin<cr>", { desc = "Toggle file pin" })

            -- Shift mappings that worked well
            vim.keymap.set("n", "<S-l>", "<cmd>BufferLineCycleNext<cr>", { desc = "Next open file" })
            vim.keymap.set("n", "<S-h>", "<cmd>BufferLineCyclePrev<cr>", { desc = "Previous open file" })
        end,
    },

    -- Better window management
    {
        "sindrets/winshift.nvim",
        cmd = "WinShift",
        -- keys here so the first press loads the plugin (not only in config)
        keys = {
            { "<leader>wm", "<cmd>WinShift<cr>", desc = "Move a window" },
            { "<leader>ws", "<cmd>WinShift swap<cr>", desc = "Swap two windows" },
        },
        config = function()
            require("winshift").setup({
                highlight_moving_win = true,
                focused_hl_group = "Visual",
                moving_win_options = {
                    wrap = false,
                    cursorline = false,
                    cursorcolumn = false,
                    colorcolumn = "",
                },
                keymaps = {
                    disable_defaults = false,
                    win_move_mode = {
                        ["h"] = "left",
                        ["j"] = "down",
                        ["k"] = "up",
                        ["l"] = "right",
                        ["H"] = "far_left",
                        ["J"] = "far_down",
                        ["K"] = "far_up",
                        ["L"] = "far_right",
                        ["<left>"] = "left",
                        ["<down>"] = "down",
                        ["<up>"] = "up",
                        ["<right>"] = "right",
                        ["<S-left>"] = "far_left",
                        ["<S-down>"] = "far_down",
                        ["<S-up>"] = "far_up",
                        ["<S-right>"] = "far_right",
                    },
                },
            })
            -- NOTE: `<leader>wm`/`<leader>ws` live in the spec `keys` above so
            -- the first press loads the plugin.
        end,
    },

    -- Focus mode for concentration
    {
        "folke/zen-mode.nvim",
        cmd = "ZenMode",
        opts = {
            window = {
                backdrop = 0.95,
                width = 120,
                height = 1,
                options = {
                    signcolumn = "no",
                    number = false,
                    relativenumber = false,
                    cursorline = false,
                    cursorcolumn = false,
                    foldcolumn = "0",
                    list = false,
                },
            },
            plugins = {
                options = {
                    enabled = true,
                    ruler = false,
                    showcmd = false,
                    laststatus = 0,
                },
                twilight = { enabled = true },
                gitsigns = { enabled = false },
                tmux = { enabled = false },
                kitty = {
                    enabled = false,
                    font = "+4",
                },
                alacritty = {
                    enabled = false,
                    font = "14",
                },
                wezterm = {
                    enabled = false,
                    font = "+4",
                },
            },
        },
        keys = {
            { "<leader>zz", "<cmd>ZenMode<cr>", desc = "Toggle focus mode (Zen)" },
        },
    },

    -- Twilight for current code highlighting (loads after startup idle,
    -- still available to the zen-mode integration below)
    {
        "folke/twilight.nvim",
        event = "VeryLazy",
        opts = {
            dimming = {
                alpha = 0.25,
                color = { "Normal", "#ffffff" },
                term_bg = "#000000",
                inactive = false,
            },
            context = 10,
            treesitter = true,
            expand = {
                "function",
                "method",
                "table",
                "if_statement",
            },
            exclude = {},
        },
    },
}
