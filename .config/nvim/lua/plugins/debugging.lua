-- Debug Adapter Protocol (DAP) for visual debugging
return {
    {
        "mfussenegger/nvim-dap",
        dependencies = {
            -- UI for DAP
            {
                "rcarriga/nvim-dap-ui",
                dependencies = { "nvim-neotest/nvim-nio" },
                opts = {},
                config = function(_, opts)
                    local dap = require("dap")
                    local dapui = require("dapui")
                    dapui.setup(opts)
                    dap.listeners.after.event_initialized["dapui_config"] = function()
                        dapui.open()
                    end
                    dap.listeners.before.event_terminated["dapui_config"] = function()
                        dapui.close()
                    end
                    dap.listeners.before.event_exited["dapui_config"] = function()
                        dapui.close()
                    end
                end,
            },
            -- Virtual text for variable values
            { "theHamsta/nvim-dap-virtual-text", opts = {} },
        },
        keys = {
            {
                "<leader>db",
                function()
                    require("dap").toggle_breakpoint()
                end,
                desc = "Toggle breakpoint",
            },
            {
                "<leader>dB",
                function()
                    require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
                end,
                desc = "Set break condition",
            },
            {
                "<leader>dc",
                function()
                    require("dap").continue()
                end,
                desc = "Start/resume debug",
            },
            {
                "<leader>do",
                function()
                    require("dap").step_over()
                end,
                desc = "Step over line",
            },
            {
                "<leader>di",
                function()
                    require("dap").step_into()
                end,
                desc = "Step into call",
            },
            {
                "<leader>dO",
                function()
                    require("dap").step_out()
                end,
                desc = "Step out of call",
            },
            {
                "<leader>dr",
                function()
                    require("dap").repl.toggle()
                end,
                desc = "Debug console",
            },
            {
                "<leader>dl",
                function()
                    require("dap").run_last()
                end,
                desc = "Debug last run",
            },
            {
                "<leader>dx",
                function()
                    require("dap").terminate()
                end,
                desc = "Stop debugging",
            },
            {
                "<leader>du",
                function()
                    require("dapui").toggle()
                end,
                desc = "Toggle debug panels",
            },
        },
        config = function()
            local dap = require("dap")

            -- C/C++ adapter (codelldb or lldb-vscode)
            if vim.fn.executable("codelldb") == 1 then
                dap.adapters.codelldb = {
                    type = "server",
                    port = "${port}",
                    executable = {
                        command = "codelldb",
                        args = { "--port", "${port}" },
                    },
                }
                dap.configurations.cpp = {
                    {
                        name = "Launch (codelldb)",
                        type = "codelldb",
                        request = "launch",
                        program = function()
                            local sep = vim.fn.has("win32") == 1 and "\\" or "/"
                            return vim.fn.input("Executable: ", vim.fn.getcwd() .. sep, "file")
                        end,
                        cwd = "${workspaceFolder}",
                        stopOnEntry = false,
                    },
                }
                dap.configurations.c = dap.configurations.cpp
            end

            -- DAP breakpoint signs (use extmarks via highlight groups)
            local dap_signs = {
                DapBreakpoint = { text = "●", texthl = "DiagnosticError" },
                DapBreakpointCondition = { text = "◐", texthl = "DiagnosticWarn" },
                DapStopped = { text = "▶", texthl = "DiagnosticInfo", linehl = "Visual" },
            }
            for name, opts in pairs(dap_signs) do
                vim.fn.sign_define(name, opts)
            end
        end,
    },
}
