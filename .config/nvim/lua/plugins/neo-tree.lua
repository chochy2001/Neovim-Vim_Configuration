return {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
        "MunifTanjim/nui.nvim",
    },
    cmd = "Neotree",
    init = function()
        local first = vim.fn.argv(0)
        if type(first) ~= "string" or vim.fn.isdirectory(first) ~= 1 then
            return
        end
        vim.g.loaded_netrwPlugin = 1
        vim.api.nvim_create_autocmd("VimEnter", {
            once = true,
            callback = function()
                require("lazy").load({ plugins = { "neo-tree.nvim" } })
                require("neo-tree.setup.netrw").hijack()
            end,
        })
    end,
    keys = {
        { "<leader>pv", "<cmd>Neotree filesystem toggle<cr>", desc = "Toggle NeoTree filesystem" },
        { "<leader>bf", "<cmd>Neotree buffers reveal float<cr>", desc = "NeoTree buffers" },
        -- IntelliJ-like navigation between tree and editor
        { "<leader>fr", "<cmd>Neotree filesystem reveal<cr>", desc = "Reveal in tree" },
        { "<leader>pe", "<cmd>Neotree filesystem focus<cr>", desc = "Focus NeoTree (Project Explore)" },
        { "<leader>pf", "<cmd>Neotree filesystem focus<cr>", desc = "Project Focus" },
        { "<leader>wt", "<cmd>Neotree filesystem focus<cr>", desc = "Window: Focus tree" },
    },
    config = function()
        -- Configuration with error handling
        vim.g.neo_tree_remove_legacy_commands = 1
        local status_ok, neo_tree = pcall(require, "neo-tree")
        if not status_ok then
            vim.notify("Neo-tree failed to load", vim.log.levels.ERROR)
            return
        end

        -- Ensure nvim-web-devicons is available
        if not pcall(require, "nvim-web-devicons") then
            vim.notify("nvim-web-devicons is not available", vim.log.levels.WARN)
        end

        neo_tree.setup({
            close_if_last_window = true,
            popup_border_style = "rounded",
            enable_git_status = true,
            enable_diagnostics = true,
            use_popups_for_input = false,

            -- Safe filesystem configuration
            filesystem = {
                filtered_items = {
                    visible = true,
                    hide_dotfiles = false,
                    hide_gitignored = false,
                    hide_hidden = false,
                    never_show = { ".DS_Store", "thumbs.db" },
                },
                follow_current_file = {
                    enabled = true,
                    leave_dirs_open = false,
                },
                group_empty_dirs = true,
                hijack_netrw_behavior = "open_default",
                use_libuv_file_watcher = false, -- Disabled to avoid errors
            },

            -- Safe window configuration
            window = {
                position = "left",
                width = function()
                    local columns = vim.o.columns
                    return math.min(94, math.floor(columns * (columns < 100 and 0.58 or 0.72)))
                end,
                mapping_options = {
                    noremap = true,
                    nowait = true,
                },
                mappings = {
                    ["<space>"] = "none",
                    ["<2-LeftMouse>"] = "open",
                    ["<cr>"] = "open",
                    ["h"] = "close_node",
                    ["l"] = "open",
                    ["<esc>"] = "cancel",
                    -- IntelliJ-like navigation
                    ["<leader>fe"] = "focus_preview",
                    ["o"] = "open",
                    ["P"] = { "toggle_preview", config = { use_float = true } },
                    ["S"] = "open_split",
                    ["s"] = "open_vsplit",
                    ["t"] = "open_tabnew",
                    ["w"] = "open_with_window_picker",
                    ["C"] = "close_node",
                    ["z"] = "close_all_nodes",
                    ["a"] = {
                        "add",
                        config = {
                            show_path = "none",
                        },
                    },
                    ["A"] = "add_directory",
                    ["d"] = "delete",
                    ["r"] = "rename",
                    ["y"] = "copy_to_clipboard",
                    ["x"] = "cut_to_clipboard",
                    ["p"] = "paste_from_clipboard",
                    ["c"] = "copy",
                    ["m"] = "move",
                    ["q"] = "close_window",
                    ["R"] = "refresh",
                    ["?"] = "show_help",
                    ["<"] = "prev_source",
                    [">"] = "next_source",
                    ["i"] = "show_file_details",
                },
            },

            -- ROBUST default component configuration
            default_component_configs = {
                container = {
                    enable_character_fade = false,
                },
                file_size = { width = 9, required_width = 66 },
                last_modified = { width = 16, required_width = 80, format = "%y-%m-%d %H:%M" },
                type = { enabled = false },
                indent = {
                    indent_size = 1,
                    padding = 1,
                    with_markers = true,
                    indent_marker = "│",
                    last_indent_marker = "└",
                    highlight = "NeoTreeIndentMarker",
                    with_expanders = nil,
                    expander_collapsed = "",
                    expander_expanded = "",
                    expander_highlight = "NeoTreeExpander",
                },
                icon = {
                    folder_closed = "▸",
                    folder_open = "▾",
                    folder_empty = "▹",
                    folder_empty_open = "▾",
                    default = "·",
                    highlight = "NeoTreeFileIcon",
                },
                modified = {
                    symbol = "[+]",
                    highlight = "NeoTreeModified",
                },
                name = {
                    trailing_slash = false,
                    use_git_status_colors = true,
                    highlight = "NeoTreeFileName",
                },
                git_status = {
                    symbols = {
                        added = "+",
                        modified = "~",
                        deleted = "-",
                        renamed = "R",
                        untracked = "?",
                        ignored = "!",
                        unstaged = "U",
                        staged = "S",
                        conflict = "C",
                    },
                },
            },
        })

        -- <leader>pv/pe/pf/fr/bf live in spec `keys` (first press loads neo-tree).

        -- Auto-commands to improve navigation (safe version)
        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("NeotreeNavigation", { clear = true }),
            pattern = "neo-tree",
            callback = function(ev)
                -- Check that the buffer is valid
                if not vim.api.nvim_buf_is_valid(ev.buf) then
                    return
                end

                -- Only map in neo-tree buffers using leader
                local opts = { buffer = ev.buf, silent = true, noremap = true }
                pcall(function()
                    vim.keymap.set(
                        "n",
                        "<leader>we",
                        "<C-w>l",
                        vim.tbl_extend("force", opts, { desc = "Window: Focus editor" })
                    )
                end)
            end,
        })
    end,
}
