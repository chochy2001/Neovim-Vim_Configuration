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
                desc = "Open OpenCode",
            },
            {
                "<leader>aa",
                function()
                    require("ai-terminals").send_visual("opencode")
                end,
                mode = "x",
                desc = "Send selection to OpenCode",
            },
            {
                "<leader>ax",
                function()
                    require("ai-terminals").toggle("codex")
                end,
                desc = "Open Codex",
            },
            {
                "<leader>ac",
                function()
                    require("ai-terminals").toggle("claude")
                end,
                desc = "Open Claude Code",
            },
            {
                "<leader>ag",
                function()
                    require("ai-terminals").toggle("gemini")
                end,
                desc = "Open Gemini",
            },
            {
                "<leader>ak",
                function()
                    require("ai-terminals").toggle("grok")
                end,
                desc = "Open Grok",
            },
            {
                "<leader>ap",
                function()
                    require("ai-terminals").toggle("copilot")
                end,
                desc = "Open Copilot CLI",
            },
            {
                "<leader>am",
                function()
                    require("ai-terminals").toggle("muse")
                end,
                desc = "Open Muse",
            },
            {
                "<leader>au",
                function()
                    require("ai-terminals").toggle("cursor")
                end,
                desc = "Open Cursor Agent",
            },
            {
                "<leader>an",
                function()
                    require("ai-terminals").toggle("antigravity")
                end,
                desc = "Open Antigravity",
            },
            {
                "<leader>ai",
                function()
                    require("ai-terminals").toggle("kimi")
                end,
                desc = "Open Kimi",
            },
            {
                "<leader>ah",
                function()
                    require("ai-terminals").toggle_task()
                end,
                desc = "Toggle agent panel",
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
                desc = "Pick agent for file",
            },
            {
                "<leader>as",
                function()
                    require("ai-terminals").pick(true)
                end,
                mode = "x",
                desc = "Send selection to agent",
            },
        },
    },
}
