return {
    -- NOTE: telescope-file-browser.nvim was removed: the extension was
    -- never loaded (neo-tree + oil already cover file browsing).
    {
        "nvim-telescope/telescope.nvim",
        tag = "v0.2.2",
        dependencies = {
            "ahmedkhalf/project.nvim",
            "nvim-lua/plenary.nvim",
            -- Nested: load with telescope, not at startup
            {
                "nvim-telescope/telescope-fzf-native.nvim",
                build = (function()
                    if vim.fn.executable("make") == 1 then
                        return "make"
                    end
                    if vim.fn.executable("cmake") == 1 then
                        return "cmake -S. -Bbuild -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release"
                    end
                    return nil
                end)(),
                cond = function()
                    return vim.fn.executable("make") == 1 or vim.fn.executable("cmake") == 1
                end,
            },
            "nvim-telescope/telescope-ui-select.nvim",
        },
        -- Load on demand (command or any finder key) instead of at startup
        cmd = { "Telescope", "ProjectGrepWord" },
        keys = {
            { "<leader>ff", desc = "Find Files" },
            { "<leader>fg", desc = "Find Grep" },
            { "<leader>fw", "<cmd>ProjectGrepWord<cr>", desc = "Find word under cursor in project" },
            { "<leader>fo", desc = "Find Old Files" },
            { "<leader>fb", desc = "Find Buffers" },
            { "<leader>fh", desc = "Find Help" },
            { "<leader>fc", desc = "Find Commands" },
            { "<leader>fk", desc = "Find Keymaps" },
            { "<leader>ps", desc = "Find Project Symbols" },
            { "<leader>.", desc = "Quick Find Files" },
        },
        config = function()
            require("telescope").setup({
                defaults = {
                    path_display = {
                        "smart",
                        "filename_first",
                        shorten = { len = 4, exclude = { -1, -2 } },
                    },
                    file_ignore_patterns = {
                        "^%.git[/\\]",
                        "[/\\]%.git[/\\]",
                        "^node_modules[/\\]",
                        "[/\\]node_modules[/\\]",
                    },
                    vimgrep_arguments = {
                        "rg",
                        "--color=never",
                        "--no-heading",
                        "--with-filename",
                        "--line-number",
                        "--column",
                        "--smart-case",
                        "--hidden",
                        "--glob",
                        "!.git",
                        "--glob",
                        "!node_modules",
                    },
                    -- Enable treesitter syntax highlighting in preview
                    preview = {
                        treesitter = true,
                    },
                },
                pickers = {
                    find_files = {
                        previewer = true,
                    },
                    live_grep = {
                        previewer = true,
                    },
                },
                extensions = {
                    ["ui-select"] = {
                        require("telescope.themes").get_dropdown({}),
                    },
                },
            })
            local builtin = require("telescope.builtin")
            vim.api.nvim_create_user_command("ProjectGrepWord", function()
                local word = vim.fn.expand("<cword>")
                if word == "" then
                    vim.notify("Move the cursor onto a word to search", vim.log.levels.INFO)
                    return
                end
                if vim.fn.executable("rg") ~= 1 then
                    vim.notify("ProjectGrepWord requires ripgrep (rg) on PATH", vim.log.levels.WARN)
                    return
                end
                local cwd = vim.fn.getcwd()
                local root = vim.bo.buftype == "" and vim.fs.root(0, ".git")
                builtin.grep_string({
                    cwd = root or vim.fs.root(cwd, ".git") or cwd,
                    search = word,
                    word_match = "-w",
                    additional_args = { "--case-sensitive" },
                    prompt_title = "Project matches for " .. word,
                })
            end, { desc = "Search the Git project for the whole word under the cursor" })
            -- Unified Find/Files category with <leader>f* prefix
            vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find Files" })
            vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Find Grep" })
            vim.keymap.set("n", "<leader>fo", builtin.oldfiles, { desc = "Find Old Files" })
            vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find Buffers" })
            vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Find Help" })
            vim.keymap.set("n", "<leader>fc", builtin.commands, { desc = "Find Commands" })
            vim.keymap.set("n", "<leader>fk", builtin.keymaps, { desc = "Find Keymaps" })

            -- Project/Symbol search - synced with .ideavimrc
            vim.keymap.set("n", "<leader>ps", function()
                if #vim.lsp.get_clients({ bufnr = 0, method = "workspace/symbol" }) == 0 then
                    vim.notify(
                        "No LSP workspace symbols in this buffer. Use <leader>fg for text search.",
                        vim.log.levels.INFO
                    )
                    return
                end
                builtin.lsp_dynamic_workspace_symbols()
            end, { desc = "Find Project Symbols" })

            -- REMOVED: <leader><leader> conflicts with clear search highlight from .ideavimrc
            -- REMOVED: <leader>fd unnecessary duplicate

            -- Additional mappings that work well
            vim.keymap.set("n", "<leader>.", builtin.find_files, { desc = "Quick Find Files" })

            -- Load extensions
            require("telescope").load_extension("ui-select")
            require("telescope").load_extension("projects")
            -- Load fzf if available
            pcall(function()
                require("telescope").load_extension("fzf")
            end)
        end,
    },
}
