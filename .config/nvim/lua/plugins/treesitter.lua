-- Treesitter: parser management, syntax highlighting, and text objects
return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false, -- upstream explicitly does not support lazy-loading
        build = ":TSUpdate",
        config = function()
            local ts = require("nvim-treesitter")
            local supported = {}
            for _, lang in ipairs(require("treesitter-parsers")) do
                supported[lang] = true
            end
            vim.treesitter.language.register("c_sharp", "cs")
            vim.treesitter.language.register("powershell", "ps1")
            local attempted = {}

            -- Enable treesitter highlighting via FileType autocmd (required in new nvim-treesitter)
            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("TreesitterHighlight", { clear = true }),
                callback = function(ev)
                    local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
                    if not lang then
                        return
                    end
                    local ok, query = pcall(vim.treesitter.query.get, lang, "highlights")
                    if ok and query then
                        pcall(vim.treesitter.start, ev.buf)
                    end
                    if
                        not supported[lang]
                        or vim.bo[ev.buf].buftype ~= ""
                        or attempted[lang]
                        or vim.env.NVIM_OFFLINE == "1"
                        or vim.api.nvim_list_uis()[1] == nil
                    then
                        return
                    end
                    attempted[lang] = true
                    local missing = vim.tbl_filter(function(parser)
                        local loaded, available = pcall(vim.treesitter.language.add, parser)
                        return not loaded or not available
                    end, lang == "markdown" and { lang, "markdown_inline" } or { lang })
                    if #missing == 0 then
                        return
                    end
                    for _, cmd in ipairs({ "tree-sitter", "curl", "tar" }) do
                        if vim.fn.executable(cmd) ~= 1 then
                            return
                        end
                    end
                    vim.schedule(function()
                        ts.install(missing):await(vim.schedule_wrap(function(err, installed)
                            if err or not installed then
                                return -- nvim-treesitter reports the download/build error.
                            end
                            -- lazy.nvim drops runtime directories that did not exist at startup.
                            local site = vim.fs.joinpath(vim.fn.stdpath("data"), "site")
                            if not vim.tbl_contains(vim.opt.runtimepath:get(), site) then
                                vim.opt.runtimepath:append(site)
                            end
                            for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                                if
                                    vim.api.nvim_buf_is_loaded(buf)
                                    and vim.bo[buf].buftype == ""
                                    and vim.treesitter.language.get_lang(vim.bo[buf].filetype) == lang
                                then
                                    pcall(vim.treesitter.start, buf)
                                end
                            end
                        end))
                    end)
                end,
            })
        end,
    },
    -- Text objects for functions, classes, arguments, etc.
    {
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "main",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        keys = {
            { "af", mode = { "x", "o" }, desc = "Around function" },
            { "if", mode = { "x", "o" }, desc = "Inside function" },
            { "ac", mode = { "x", "o" }, desc = "Around class" },
            { "ic", mode = { "x", "o" }, desc = "Inside class" },
            { "aa", mode = { "x", "o" }, desc = "Around argument" },
            { "ia", mode = { "x", "o" }, desc = "Inside argument" },
            { "ai", mode = { "x", "o" }, desc = "Around conditional" },
            { "ii", mode = { "x", "o" }, desc = "Inside conditional" },
            { "al", mode = { "x", "o" }, desc = "Around loop" },
            { "il", mode = { "x", "o" }, desc = "Inside loop" },
            { "]f", mode = { "n", "x", "o" }, desc = "Next function" },
            { "[f", mode = { "n", "x", "o" }, desc = "Previous function" },
            { "]c", mode = { "n", "x", "o" }, desc = "Next class or diff change" },
            { "[c", mode = { "n", "x", "o" }, desc = "Previous class or diff change" },
            { "]a", mode = { "n", "x", "o" }, desc = "Next argument" },
            { "[a", mode = { "n", "x", "o" }, desc = "Previous argument" },
            { "]F", mode = { "n", "x", "o" }, desc = "Next function end" },
            { "[F", mode = { "n", "x", "o" }, desc = "Previous function end" },
            { "<leader>sa", desc = "Swap with next argument" },
            { "<leader>sA", desc = "Swap with previous argument" },
        },
        config = function()
            -- Textobject selection keymaps
            local select_ok, ts_select = pcall(require, "nvim-treesitter-textobjects.select")
            if select_ok then
                local map = vim.keymap.set
                map({ "x", "o" }, "af", function()
                    ts_select.select_textobject("@function.outer", "textobjects")
                end, { desc = "Around function" })
                map({ "x", "o" }, "if", function()
                    ts_select.select_textobject("@function.inner", "textobjects")
                end, { desc = "Inside function" })
                map({ "x", "o" }, "ac", function()
                    ts_select.select_textobject("@class.outer", "textobjects")
                end, { desc = "Around class" })
                map({ "x", "o" }, "ic", function()
                    ts_select.select_textobject("@class.inner", "textobjects")
                end, { desc = "Inside class" })
                map({ "x", "o" }, "aa", function()
                    ts_select.select_textobject("@parameter.outer", "textobjects")
                end, { desc = "Around argument" })
                map({ "x", "o" }, "ia", function()
                    ts_select.select_textobject("@parameter.inner", "textobjects")
                end, { desc = "Inside argument" })
                map({ "x", "o" }, "ai", function()
                    ts_select.select_textobject("@conditional.outer", "textobjects")
                end, { desc = "Around conditional" })
                map({ "x", "o" }, "ii", function()
                    ts_select.select_textobject("@conditional.inner", "textobjects")
                end, { desc = "Inside conditional" })
                map({ "x", "o" }, "al", function()
                    ts_select.select_textobject("@loop.outer", "textobjects")
                end, { desc = "Around loop" })
                map({ "x", "o" }, "il", function()
                    ts_select.select_textobject("@loop.inner", "textobjects")
                end, { desc = "Inside loop" })
            end

            -- Move keymaps
            local move_ok, ts_move = pcall(require, "nvim-treesitter-textobjects.move")
            if move_ok then
                local map = vim.keymap.set
                map({ "n", "x", "o" }, "]f", function()
                    ts_move.goto_next_start("@function.outer", "textobjects")
                end, { desc = "Next function" })
                map({ "n", "x", "o" }, "[f", function()
                    ts_move.goto_previous_start("@function.outer", "textobjects")
                end, { desc = "Previous function" })
                map({ "n", "x", "o" }, "]c", function()
                    -- Preserve Vim's native diff motion, including counts and operators.
                    if vim.wo.diff then
                        return "]c"
                    end
                    return "<cmd>lua require('nvim-treesitter-textobjects.move').goto_next_start('@class.outer', 'textobjects')<cr>"
                end, { expr = true, desc = "Next class or diff change" })
                map({ "n", "x", "o" }, "[c", function()
                    if vim.wo.diff then
                        return "[c"
                    end
                    return "<cmd>lua require('nvim-treesitter-textobjects.move').goto_previous_start('@class.outer', 'textobjects')<cr>"
                end, { expr = true, desc = "Previous class or diff change" })
                map({ "n", "x", "o" }, "]a", function()
                    ts_move.goto_next_start("@parameter.inner", "textobjects")
                end, { desc = "Next argument" })
                map({ "n", "x", "o" }, "[a", function()
                    ts_move.goto_previous_start("@parameter.inner", "textobjects")
                end, { desc = "Previous argument" })
                map({ "n", "x", "o" }, "]F", function()
                    ts_move.goto_next_end("@function.outer", "textobjects")
                end, { desc = "Next function end" })
                map({ "n", "x", "o" }, "[F", function()
                    ts_move.goto_previous_end("@function.outer", "textobjects")
                end, { desc = "Previous function end" })
            end

            -- Swap keymaps
            local swap_ok, ts_swap = pcall(require, "nvim-treesitter-textobjects.swap")
            if swap_ok then
                vim.keymap.set("n", "<leader>sa", function()
                    ts_swap.swap_next("@parameter.inner", "textobjects")
                end, { desc = "Swap with next argument" })
                vim.keymap.set("n", "<leader>sA", function()
                    ts_swap.swap_previous("@parameter.inner", "textobjects")
                end, { desc = "Swap with previous argument" })
            end
        end,
    },
}
