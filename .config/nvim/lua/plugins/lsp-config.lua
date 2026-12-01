-- LSP configuration using Neovim 0.12 native API (vim.lsp.config / vim.lsp.enable)
local function java_major(home)
    local java = vim.fs.joinpath(home, "bin", vim.fn.has("win32") == 1 and "java.exe" or "java")
    if vim.fn.executable(java) ~= 1 then
        return
    end
    -- A normal JDK includes its version on disk. Avoid starting
    -- a JVM just to configure Java support while opening other files.
    local has_release, release = pcall(vim.fn.readfile, vim.fs.joinpath(home, "release"))
    if has_release then
        for _, line in ipairs(release) do
            local major = line:match('^JAVA_VERSION="(%d+)')
            if major then
                return tonumber(major)
            end
        end
    end
end

local function java_home_for_jdtls(is_mac)
    local homes = { vim.env.JDTLS_JAVA_HOME or "", vim.env.JAVA_HOME or "" }
    if is_mac then
        table.insert(homes, "/Applications/Android Studio.app/Contents/jbr/Contents/Home")
    end
    local java_path = vim.fn.exepath("java")
    local java_real = java_path ~= "" and vim.uv.fs_realpath(java_path)
    if java_real then
        table.insert(homes, vim.fs.dirname(vim.fs.dirname(java_real)))
    end
    local seen = {}
    for _, home in ipairs(homes) do
        if home ~= "" and not seen[home] then
            seen[home] = true
            local major = java_major(home)
            if major and major >= 21 then
                return home
            end
            local executable = vim.fs.joinpath(home, "bin", vim.fn.has("win32") == 1 and "java.exe" or "java")
            if not major and vim.fn.executable(executable) == 1 then
                local result = vim.system(
                    { executable, "-XshowSettings:properties", "-version" },
                    { text = true }
                )
                    :wait(2000)
                local output = (result.stderr or "") .. (result.stdout or "")
                local resolved = output:match("[\r\n]%s*java%.home%s*=%s*([^\r\n]+)")
                local detected = tonumber(output:match('version "(%d+)')) or 0
                if result.code == 0 and detected >= 21 and resolved then
                    local real_home = vim.trim(resolved)
                    local real_exe =
                        vim.fs.joinpath(real_home, "bin", vim.fn.has("win32") == 1 and "java.exe" or "java")
                    if vim.fn.executable(real_exe) == 1 then
                        return real_home
                    end
                end
            end
        end
    end
end

-- JetBrains 271+ tries to open one exclusively locked database per project.
-- A Neovim instance can use its own index without contending with another
-- editor (or a command-line client) working on the same checkout.
local kotlin_indices = {}
local function kotlin_before_init(params, config)
    local root = config.root_dir or ""
    kotlin_indices[root] = kotlin_indices[root] or vim.fn.tempname()
    params.initializationOptions = vim.tbl_extend("force", params.initializationOptions or {}, {
        indexDir = kotlin_indices[root],
    })
end

local sql_config
local function start_postgres(dispatchers, config)
    local env = {}
    local project_config = vim.fs.joinpath(config.root_dir, "postgres-language-server.jsonc")
    if not (vim.env.PGLS_CONFIG_PATH or vim.uv.fs_stat(project_config)) then
        if not sql_config then
            sql_config = vim.fn.tempname() .. ".jsonc"
            vim.fn.writefile({ '{"db":{"disableConnection":true}}' }, sql_config)
        end
        env.PGLS_CONFIG_PATH = sql_config
    end
    return vim.lsp.rpc.start({ "postgres-language-server", "lsp-proxy" }, dispatchers, {
        cwd = config.root_dir,
        env = env,
    })
end

return {
    -- nvim-lspconfig provides server definitions in lsp/ directory
    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = { "hrsh7th/cmp-nvim-lsp", "mason-org/mason.nvim" },
        config = function()
            local capabilities = require("cmp_nvim_lsp").default_capabilities()
            local jdtls_markers = vim.lsp.config.jdtls.root_markers

            local function configure_jdtls()
                local path = vim.api.nvim_buf_get_name(0)
                if path == "" or path:match("^zipfile://") or vim.lsp.is_enabled("jdtls") then
                    return
                end
                if vim.fn.executable("jdtls") == 1 then
                    local home = java_home_for_jdtls(vim.fn.has("mac") == 1)
                    if home then
                        local project_home = vim.env.JAVA_HOME
                        local settings
                        if project_home and project_home ~= "" and project_home ~= home then
                            local major = java_major(project_home)
                            if major and major >= 9 then
                                -- Register the shell's JDK separately so JDT LS
                                -- can choose a Gradle-compatible daemon JVM.
                                settings = {
                                    java = {
                                        configuration = {
                                            runtimes = { { name = "JavaSE-" .. major, path = project_home } },
                                        },
                                    },
                                }
                            end
                        end
                        vim.lsp.config("jdtls", {
                            capabilities = capabilities,
                            settings = settings,
                            init_options = { settings = settings },
                            cmd_env = {
                                JAVA_HOME = home,
                                JAVA_TOOL_OPTIONS = vim.trim(
                                    (vim.env.JAVA_TOOL_OPTIONS or "")
                                        .. " -Djava.import.generatesMetadataFilesAtProjectRoot=false"
                                ),
                            },
                            root_dir = function(buf, on_dir)
                                -- Source archives are read-only references, not project Java buffers.
                                local path = vim.api.nvim_buf_get_name(buf)
                                if path ~= "" and not path:match("^zipfile://") then
                                    on_dir(vim.fs.root(buf, jdtls_markers) or vim.fs.dirname(path))
                                end
                            end,
                        })
                        vim.lsp.enable("jdtls")
                    end
                end
            end
            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("JavaLspSetup", { clear = true }),
                pattern = "java",
                callback = configure_jdtls,
            })

            local function configure_servers()
                -- Platform detection
                local is_win = vim.fn.has("win32") == 1
                local is_mac = vim.fn.has("mac") == 1
                -- Only enable servers whose binary was actually configured, so
                -- vim.lsp.enable() never tries to start a missing server (all OS).
                local enabled = {}

                -- 1. Lua LSP (for Neovim configuration)
                -- Install with `:MasonInstall lua-language-server`
                if vim.fn.executable("lua-language-server") == 1 then
                    vim.lsp.config("lua_ls", {
                        capabilities = capabilities,
                        settings = {
                            Lua = {
                                runtime = { version = "LuaJIT" },
                                diagnostics = { globals = { "vim" } },
                                workspace = {
                                    library = { vim.env.VIMRUNTIME },
                                    checkThirdParty = false,
                                    ignoreDir = { ".git", "tmp", "node_modules", ".dart_tool", "build" },
                                },
                                telemetry = { enable = false },
                            },
                        },
                    })
                    table.insert(enabled, "lua_ls")
                end

                -- 2. Dart LSP is owned by flutter-tools.nvim (outline, widget
                -- guides, closing labels). Do NOT vim.lsp.enable("dartls") here:
                -- flutter-tools always vim.lsp.start()s dartls, and a second
                -- client would duplicate the Flutter integration.

                -- 3. C/C++ LSP
                if vim.fn.executable("clangd") == 1 then
                    vim.lsp.config("clangd", {
                        capabilities = capabilities,
                        cmd = {
                            "clangd",
                            "--background-index",
                            "--clang-tidy",
                            "--header-insertion=iwyu",
                            "--completion-style=detailed",
                            "--function-arg-placeholders=1",
                        },
                        filetypes = { "c", "cpp", "objc", "objcpp" },
                    })
                    table.insert(enabled, "clangd")
                end

                -- 4. Swift LSP (macOS only)
                if is_mac and vim.fn.executable("sourcekit-lsp") == 1 then
                    vim.lsp.config("sourcekit", {
                        capabilities = capabilities,
                        cmd = { "sourcekit-lsp" },
                        filetypes = { "swift" },
                    })
                    table.insert(enabled, "sourcekit")
                end

                -- Prefer the JetBrains server, with the legacy server for older installations.
                local kotlin = vim.fn.exepath("kotlin-lsp")
                if kotlin == "" then
                    kotlin = vim.fn.exepath("intellij-server")
                end
                if kotlin ~= "" then
                    vim.lsp.enable("kotlin_language_server", false)
                    vim.lsp.config("kotlin_lsp", {
                        capabilities = capabilities,
                        cmd = { kotlin, "--stdio" },
                        before_init = kotlin_before_init,
                    })
                    table.insert(enabled, "kotlin_lsp")
                elseif vim.fn.executable("kotlin-language-server") == 1 then
                    vim.lsp.config("kotlin_language_server", { capabilities = capabilities })
                    table.insert(enabled, "kotlin_language_server")
                end

                -- 6. JSON LSP
                if vim.fn.executable("vscode-json-language-server") == 1 then
                    vim.lsp.config("jsonls", {
                        capabilities = capabilities,
                        cmd = { "vscode-json-language-server", "--stdio" },
                        settings = { json = { validate = { enable = true } } },
                        before_init = function(_, config)
                            local ok, schemastore = pcall(require, "schemastore")
                            if ok then
                                config.settings.json.schemas = schemastore.json.schemas()
                            end
                        end,
                    })
                    table.insert(enabled, "jsonls")
                end

                -- 7. YAML LSP
                if vim.fn.executable("yaml-language-server") == 1 then
                    vim.lsp.config("yamlls", {
                        capabilities = capabilities,
                        settings = {
                            yaml = {
                                keyOrdering = false,
                                format = { enable = true },
                                hover = true,
                                completion = true,
                                validate = true,
                                schemas = {
                                    ["https://json.schemastore.org/pubspec.json"] = "pubspec.yaml",
                                    ["https://json.schemastore.org/chart.json"] = "Chart.yaml",
                                },
                            },
                        },
                    })
                    table.insert(enabled, "yamlls")
                end

                -- 8. Go LSP (10 backend repos; install: `:MasonInstall gopls`)
                if vim.fn.executable("gopls") == 1 then
                    vim.lsp.config("gopls", {
                        capabilities = capabilities,
                        cmd = { "gopls" },
                        filetypes = { "go", "gomod", "gowork", "gotmpl" },
                        root_markers = { "go.mod", "go.work", ".git" },
                        settings = {
                            gopls = {
                                analyses = { unusedparams = true },
                                staticcheck = true,
                                -- Go is formatted with gofmt via none-ls; gofumpt in gopls is redundant here.
                                gofumpt = false,
                            },
                        },
                    })
                    table.insert(enabled, "gopls")
                end

                -- 9. Python LSP (install: `:MasonInstall pyright`)
                if vim.fn.executable("pyright-langserver") == 1 then
                    vim.lsp.config("pyright", {
                        capabilities = capabilities,
                        filetypes = { "python" },
                        root_markers = {
                            "pyproject.toml",
                            "setup.py",
                            "setup.cfg",
                            "requirements.txt",
                            "Pipfile",
                            ".git",
                        },
                        settings = {
                            python = {
                                analysis = {
                                    autoSearchPaths = true,
                                    useLibraryCodeForTypes = true,
                                    diagnosticMode = "openFilesOnly",
                                },
                            },
                        },
                    })
                    table.insert(enabled, "pyright")
                end

                -- 10. TypeScript/JavaScript LSP (install: `:MasonInstall vtsls`)
                if vim.fn.executable("vtsls") == 1 then
                    vim.lsp.config("vtsls", {
                        capabilities = capabilities,
                        filetypes = {
                            "javascript",
                            "javascriptreact",
                            "typescript",
                            "typescriptreact",
                        },
                        root_markers = { "package.json", "tsconfig.json", "jsconfig.json", ".git" },
                    })
                    table.insert(enabled, "vtsls")
                end

                -- 11. Astro LSP for the Astro landings
                -- (install: `:MasonInstall astro-language-server`)
                -- NOTE: cmd is pinned to Mason's copy on purpose. lspconfig's
                -- default prefers `<root>/node_modules/.bin/astro-ls`, which
                -- crashes when a project's tree is incomplete (seen live:
                -- missing `ajv/dist/core`); Mason's copy always works.
                local astro_mason = vim.fn.stdpath("data")
                    .. "/mason/bin/astro-ls"
                    .. (is_win and ".cmd" or "")
                if vim.fn.executable(astro_mason) == 1 or vim.fn.executable("astro-ls") == 1 then
                    vim.lsp.config("astro", {
                        capabilities = capabilities,
                        cmd = vim.fn.executable(astro_mason) == 1 and { astro_mason, "--stdio" }
                            or { "astro-ls", "--stdio" },
                        filetypes = { "astro" },
                        root_markers = { "package.json", "astro.config.mjs", "astro.config.mts", ".git" },
                    })
                    table.insert(enabled, "astro")
                end

                -- 12. PHP LSP for CapMenu / Opus / Inventario QR backends
                -- (install: `:MasonInstall intelephense`)
                if vim.fn.executable("intelephense") == 1 then
                    vim.lsp.config("intelephense", {
                        capabilities = capabilities,
                        cmd = { "intelephense", "--stdio" },
                        filetypes = { "php" },
                        root_markers = { "composer.json", ".git" },
                    })
                    table.insert(enabled, "intelephense")
                end

                -- 13. Bash (hundreds of .sh scripts in the fleet)
                if vim.fn.executable("bash-language-server") == 1 then
                    vim.lsp.config("bashls", {
                        capabilities = capabilities,
                        cmd = { "bash-language-server", "start" },
                        filetypes = { "sh", "bash" },
                        settings = {
                            -- Don't warn when shellcheck isn't installed
                            bashIde = { shellcheckPath = vim.fn.exepath("shellcheck") },
                        },
                    })
                    table.insert(enabled, "bashls")
                end

                -- 14. Dockerfile
                if vim.fn.executable("docker-langserver") == 1 then
                    vim.lsp.config("dockerls", {
                        capabilities = capabilities,
                        cmd = { "docker-langserver", "--stdio" },
                        filetypes = { "dockerfile" },
                        root_markers = { "Dockerfile", ".git" },
                    })
                    table.insert(enabled, "dockerls")
                end

                -- 15. HTML / CSS (landings + Flutter web)
                if vim.fn.executable("vscode-html-language-server") == 1 then
                    vim.lsp.config("html", {
                        capabilities = capabilities,
                        cmd = { "vscode-html-language-server", "--stdio" },
                        filetypes = { "html" },
                        -- Embedded CSS lint in vscode-html crashes on some
                        -- Flutter web index.html files (validProperties null).
                        settings = {
                            html = { validate = { scripts = true, styles = false } },
                        },
                    })
                    table.insert(enabled, "html")
                end
                if vim.fn.executable("vscode-css-language-server") == 1 then
                    vim.lsp.config("cssls", {
                        capabilities = capabilities,
                        cmd = { "vscode-css-language-server", "--stdio" },
                        filetypes = { "css", "scss", "less" },
                    })
                    table.insert(enabled, "cssls")
                end

                -- 16. TOML (Cargo.toml, pyproject, many lock-adjacent configs)
                if vim.fn.executable("taplo") == 1 then
                    vim.lsp.config("taplo", {
                        capabilities = capabilities,
                        cmd = { "taplo", "lsp", "stdio" },
                        filetypes = { "toml" },
                    })
                    table.insert(enabled, "taplo")
                end

                -- 17. Rust (omnimon/macmon). rust-analyzer ships with rustup
                -- (`rustup component add rust-analyzer`) and formats through
                -- rustfmt, so no none-ls source is needed.
                if vim.fn.executable("rust-analyzer") == 1 then
                    vim.lsp.config("rust_analyzer", {
                        capabilities = capabilities,
                        cmd = { "rust-analyzer" },
                        filetypes = { "rust" },
                        root_markers = { "Cargo.toml", "rust-project.json", ".git" },
                    })
                    table.insert(enabled, "rust_analyzer")
                end

                if vim.fn.executable("OmniSharp") == 1 or vim.fn.executable("omnisharp") == 1 then
                    vim.lsp.config("omnisharp", {
                        capabilities = vim.tbl_deep_extend("force", capabilities, {
                            workspace = { workspaceFolders = false },
                        }),
                    })
                    table.insert(enabled, "omnisharp")
                end
                for name, binary in pairs({
                    ruby_lsp = "ruby-lsp",
                    lemminx = "lemminx",
                    svelte = "svelteserver",
                }) do
                    if vim.fn.executable(binary) == 1 then
                        vim.lsp.config(name, { capabilities = capabilities })
                        table.insert(enabled, name)
                    end
                end
                if vim.fn.executable("postgres-language-server") == 1 then
                    vim.lsp.config("postgres_lsp", {
                        capabilities = capabilities,
                        cmd = start_postgres,
                        root_markers = { "postgres-language-server.jsonc", ".git" },
                    })
                    table.insert(enabled, "postgres_lsp")
                end

                -- Enable only the servers configured above
                vim.lsp.enable(enabled)
                if vim.bo.filetype == "java" then
                    configure_jdtls()
                end
            end
            configure_servers()
            -- Mason adds its bin directory before the executable guards run.
            -- Repeat after first-time installs so the new server uses our settings.
            require("mason-registry"):on("package:install:success", vim.schedule_wrap(configure_servers))

            -- LSP keymaps on attach
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
                callback = function(ev)
                    local opts = { buffer = ev.buf, silent = true }

                    -- Code Actions & Refactoring
                    vim.keymap.set(
                        "n",
                        "<leader>rn",
                        vim.lsp.buf.rename,
                        vim.tbl_extend("force", opts, { desc = "Rename Symbol" })
                    )
                    vim.keymap.set(
                        { "n", "v" },
                        "<leader>ca",
                        vim.lsp.buf.code_action,
                        vim.tbl_extend("force", opts, { desc = "Code Action" })
                    )

                    -- Navigation (docs/WORKFLOW/IdeaVim: gd/gi — not 0.12 CTRL-] / gri)
                    vim.keymap.set(
                        "n",
                        "gi",
                        vim.lsp.buf.implementation,
                        vim.tbl_extend("force", opts, { desc = "Go to Implementation" })
                    )
                    vim.keymap.set(
                        "n",
                        "go",
                        vim.lsp.buf.type_definition,
                        vim.tbl_extend("force", opts, { desc = "Go to Type Definition" })
                    )
                    vim.keymap.set(
                        "n",
                        "gs",
                        vim.lsp.buf.signature_help,
                        vim.tbl_extend("force", opts, { desc = "Signature Help" })
                    )

                    vim.keymap.set("n", "<leader>fm", function()
                        require("formatting").format(ev.buf)
                    end, vim.tbl_extend("force", opts, { desc = "Format document" }))
                end,
            })

            -- Configure diagnostics
            vim.diagnostic.config({
                virtual_text = {
                    prefix = "●",
                    source = "if_many",
                },
                float = {
                    source = true,
                    border = "rounded",
                },
                signs = {
                    text = require("icons").diagnostic_signs(),
                },
                underline = true,
                update_in_insert = false,
                severity_sort = true,
            })
        end,
    },

    -- SchemaStore for better JSON support
    {
        "b0o/schemastore.nvim",
        lazy = true,
    },

    -- Mason: auto-install LSP servers, formatters, and debuggers
    -- NOTE (2026): upstream moved williamboman/* -> mason-org/* (v2.x, active)
    {
        "mason-org/mason.nvim",
        -- All commands registered so lazy loads mason on any of them
        -- (including headless `:MasonInstall <pkg>` usage)
        cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonUninstallAll", "MasonUpdate", "MasonLog" },
        build = ":MasonUpdate",
        opts = {
            ui = { border = "rounded" },
        },
    },
    {
        "mason-org/mason-lspconfig.nvim",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
        opts = { automatic_enable = false },
        config = function(_, opts)
            require("mason-lspconfig").setup(opts)
            if vim.env.NVIM_OFFLINE == "1" then
                return
            end
            local by_filetype = {
                lua = { "lua_ls", "lua-language-server" },
                c = { "clangd", "clangd" },
                json = { "jsonls", "json-lsp" },
                yaml = { "yamlls", "yaml-language-server" },
                go = { "gopls", "gopls" },
                python = { "pyright", "pyright" },
                typescript = { "vtsls", "vtsls" },
                astro = { "astro", "astro-language-server" },
                php = { "intelephense", "intelephense" },
                sh = { "bashls", "bash-language-server" },
                dockerfile = { "dockerls", "dockerfile-language-server" },
                html = { "html", "html-lsp" },
                css = { "cssls", "css-lsp" },
                toml = { "taplo", "taplo" },
                kotlin = { "kotlin_lsp", "kotlin-lsp" },
                java = { "jdtls", "jdtls" },
                ruby = { "ruby_lsp", "ruby-lsp" },
                sql = { "postgres_lsp", "postgres-language-server" },
                xml = { "lemminx", "lemminx" },
                svelte = { "svelte", "svelte-language-server" },
            }
            -- Mason's macOS OmniSharp manifest still references the old
            -- net6.0 filenames. Use the official standalone build there.
            if vim.fn.has("mac") == 0 then
                by_filetype.cs = { "omnisharp", "omnisharp" }
            end
            by_filetype.cpp = by_filetype.c
            by_filetype.objc = by_filetype.c
            by_filetype.objcpp = by_filetype.c
            by_filetype.jsonc = by_filetype.json
            by_filetype.javascript = by_filetype.typescript
            by_filetype.javascriptreact = by_filetype.typescript
            by_filetype.typescriptreact = by_filetype.typescript
            by_filetype.scss = by_filetype.css
            by_filetype.less = by_filetype.css

            local requested = {}
            local registry = require("mason-registry")
            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("MasonProjectLanguages", { clear = true }),
                callback = function(ev)
                    local entry = by_filetype[vim.bo[ev.buf].filetype]
                    if not entry or vim.bo[ev.buf].buftype ~= "" or #vim.api.nvim_list_uis() == 0 then
                        return
                    end
                    local server, package = unpack(entry)
                    if vim.lsp.is_enabled(server) or requested[package] or registry.is_installed(package) then
                        return
                    end
                    requested[package] = true
                    local function install()
                        local ok, pkg = pcall(registry.get_package, package)
                        if not ok then
                            vim.notify("Check :Mason for " .. package, vim.log.levels.WARN)
                        elseif not (pkg:is_installed() or pkg:is_installing()) then
                            pkg:install(
                                {},
                                vim.schedule_wrap(function(success)
                                    if not success then
                                        vim.notify(
                                            "Installation failed for " .. package .. ". See :MasonLog.",
                                            vim.log.levels.WARN
                                        )
                                    end
                                end)
                            )
                        end
                    end
                    vim.schedule(function()
                        if registry.has_package(package) then
                            install()
                        else
                            registry.refresh(vim.schedule_wrap(install))
                        end
                    end)
                end,
            })
        end,
    },

    -- Auto-install formatters/linters on startup (community standard
    -- companion to mason-lspconfig, which only covers LSP servers)
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        event = "VeryLazy",
        dependencies = { "mason-org/mason.nvim" },
        opts = {
            ensure_installed = vim.env.NVIM_OFFLINE == "1" and {} or {
                "stylua",
                "prettier",
                -- NOTE: no "black"/"clang-format": Mason needs `python3` on
                -- PATH (absent on stock Windows with Store Python).
                -- Provision them with `uv tool install black` and
                -- `uv tool install clang-format`
                -- instead; none-ls picks them up from PATH.
            },
            auto_update = false,
            run_on_start = vim.env.NVIM_OFFLINE ~= "1",
            start_delay = 3000,
            debounce_hours = 24,
        },
    },

    -- LSP progress indicator
    {
        "j-hui/fidget.nvim",
        event = "LspAttach",
        opts = {
            notification = {
                window = { winblend = 0 },
            },
        },
    },
}
