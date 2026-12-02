-- AI coding assistants inside Neovim (no leaving the terminal).
-- These `keys` merge with the toggleterm.nvim spec from terminal.lua, so the
-- first press loads toggleterm (running its setup) and then opens the CLI.
-- Every assistant checks its binary at press time and shows an install hint
-- when missing, so nothing errors on machines without a given CLI.
return {
    {
        "akinsho/toggleterm.nvim",
        keys = {
            {
                "<leader>aa",
                function()
                    require("ai-terminals").toggle("opencode")
                end,
                desc = "opencode",
            },
            {
                "<leader>aa",
                function()
                    require("ai-terminals").send_visual("opencode")
                end,
                mode = "x",
                desc = "OpenCode selection",
            },
            {
                "<leader>ax",
                function()
                    require("ai-terminals").toggle("codex")
                end,
                desc = "codex",
            },
            {
                "<leader>ac",
                function()
                    require("ai-terminals").toggle("claude")
                end,
                desc = "claude",
            },
            {
                "<leader>ag",
                function()
                    require("ai-terminals").toggle("gemini")
                end,
                desc = "gemini",
            },
            {
                "<leader>ak",
                function()
                    require("ai-terminals").toggle("grok")
                end,
                desc = "grok",
            },
            {
                "<leader>ap",
                function()
                    require("ai-terminals").toggle("copilot")
                end,
                desc = "copilot CLI",
            },
            {
                "<leader>am",
                function()
                    require("ai-terminals").toggle("muse")
                end,
                desc = "muse",
            },
            {
                "<leader>au",
                function()
                    require("ai-terminals").toggle("cursor")
                end,
                desc = "Cursor",
            },
            {
                "<leader>an",
                function()
                    require("ai-terminals").toggle("antigravity")
                end,
                desc = "Antigravity",
            },
            {
                "<leader>ai",
                function()
                    require("ai-terminals").toggle("kimi")
                end,
                desc = "kimi",
            },
            {
                "<leader>ah",
                function()
                    require("ai-terminals").toggle_task()
                end,
                desc = "Hide/Reopen",
            },
            {
                "<leader>ar",
                function()
                    require("ai-terminals").resume_opencode()
                end,
                desc = "Resume OpenCode",
            },
            -- Pick any agent for the occasion, type the instruction,
            -- and the selection is sent to it (prompt also kept in clipboard)
            {
                "<leader>as",
                function()
                    require("ai-terminals").pick(false)
                end,
                desc = "Send file",
            },
            {
                "<leader>as",
                function()
                    require("ai-terminals").pick(true)
                end,
                mode = "x",
                desc = "send selection",
            },
        },
    },
}
