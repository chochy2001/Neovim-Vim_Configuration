local function has_ripgrep()
    if vim.fn.executable("rg") == 1 then
        return true
    end
    vim.notify("Project text search requires ripgrep (rg) on PATH", vim.log.levels.WARN)
    return false
end

local function project_grep_word()
    local word = vim.fn.expand("<cword>")
    if word == "" then
        vim.notify("Move the cursor onto a word to search", vim.log.levels.INFO)
        return
    end
    if not has_ripgrep() then
        return
    end
    require("telescope.builtin").grep_string({
        cwd = require("project-root").current(),
        search = word,
        word_match = "-w",
        additional_args = { "--case-sensitive" },
        prompt_title = "Project matches for " .. word,
    })
end

local function document_symbols()
    if #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/documentSymbol" }) == 0 then
        vim.notify(
            "No document-symbol server attached. Check :LspStatus or use <leader>fw to search a word.",
            vim.log.levels.INFO
        )
        return
    end
    require("telescope.builtin").lsp_document_symbols()
end

local function project_symbols()
    local builtin = require("telescope.builtin")
    local cwd = require("project-root").current()
    local function search_text(query)
        builtin.live_grep({
            cwd = cwd,
            default_text = query,
            prompt_title = "Project text",
            additional_args = { "--fixed-strings" },
        })
    end

    if #vim.lsp.get_clients({ bufnr = 0, method = "workspace/symbol" }) == 0 then
        if has_ripgrep() then
            search_text()
        end
        return
    end
    local actions = require("telescope.actions")
    local state = require("telescope.actions.state")
    builtin.lsp_dynamic_workspace_symbols({
        prompt_title = "Project symbols (Ctrl+g: text)",
        attach_mappings = function(_, map)
            local function open_text(prompt)
                if has_ripgrep() then
                    local query = state.get_current_line()
                    actions.close(prompt)
                    search_text(query)
                end
            end
            map({ "i", "n" }, "<C-g>", open_text)
            map({ "i", "n" }, "<CR>", function(prompt)
                if state.get_selected_entry() then
                    actions.select_default(prompt)
                elseif state.get_current_line() ~= "" then
                    open_text(prompt)
                end
            end)
            return true
        end,
    })
end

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
        cmd = { "Telescope", "ProjectGrepWord", "DocumentSymbols" },
        keys = {
            { "<leader>ff", desc = "Find Files" },
            { "<leader>fg", desc = "Find Grep" },
            { "<leader>fw", project_grep_word, desc = "Find project word" },
            { "<leader>fs", document_symbols, desc = "File symbols" },
            { "<leader>fo", desc = "Find Old Files" },
            { "<leader>fb", desc = "Find Buffers" },
            { "<leader>fh", desc = "Find Help" },
            { "<leader>fc", desc = "Find Commands" },
            { "<leader>fk", desc = "Find Keymaps" },
            { "<leader>ps", project_symbols, desc = "Find Project Symbols" },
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
                        "^%.hg[/\\]",
                        "[/\\]%.hg[/\\]",
                        "^%.svn[/\\]",
                        "[/\\]%.svn[/\\]",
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
                        "!.hg",
                        "--glob",
                        "!.svn",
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
            vim.api.nvim_create_user_command(
                "ProjectGrepWord",
                project_grep_word,
                { desc = "Search the project for the whole word under the cursor" }
            )
            vim.api.nvim_create_user_command(
                "DocumentSymbols",
                document_symbols,
                { desc = "Find classes, functions and other symbols in the current file" }
            )
            -- Unified Find/Files category with <leader>f* prefix
            vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find Files" })
            vim.keymap.set("n", "<leader>fg", function()
                if has_ripgrep() then
                    builtin.live_grep({ cwd = require("project-root").current() })
                end
            end, { desc = "Find Grep" })
            vim.keymap.set("n", "<leader>fo", builtin.oldfiles, { desc = "Find Old Files" })
            vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find Buffers" })
            vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Find Help" })
            vim.keymap.set("n", "<leader>fc", builtin.commands, { desc = "Find Commands" })
            vim.keymap.set("n", "<leader>fk", builtin.keymaps, { desc = "Find Keymaps" })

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
