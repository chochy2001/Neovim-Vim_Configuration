-- CLI sessions are opened on demand. Capture prompts before opening UI.
local M = {}
-- `start` turns a prompt into the CLI arguments that open an interactive
-- session already working on it (checked in each CLI's --help). kimi has no
-- such flag: its prompt goes through the clipboard instead.
local function positional(prompt)
    return { prompt }
end
local assistants = {
    opencode = {
        cmd = "opencode",
        yolo = "--auto",
        hint = "npm i -g opencode-ai",
        start = function(prompt)
            return { "--prompt", prompt }
        end,
    },
    codex = {
        cmd = "codex",
        yolo = "--dangerously-bypass-approvals-and-sandbox",
        hint = "npm i -g @openai/codex",
        start = positional,
    },
    claude = {
        cmd = "claude",
        yolo = "--dangerously-skip-permissions",
        hint = "install Claude Code and add claude to PATH",
        start = positional,
    },
    gemini = {
        cmd = "gemini",
        yolo = "--approval-mode=yolo",
        hint = "npm i -g @google/gemini-cli",
        start = function(prompt)
            return { "-i", prompt }
        end,
    },
    grok = {
        cmd = "grok",
        yolo = "--always-approve",
        hint = "configure your chosen grok CLI on PATH",
        start = positional,
    },
    copilot = {
        cmd = "copilot",
        yolo = "--allow-all",
        hint = "npm i -g @github/copilot",
        start = function(prompt)
            return { "-i", prompt }
        end,
    },
    cursor = {
        cmd = "cursor-agent",
        yolo = "--yolo",
        hint = vim.fn.has("win32") == 1 and "install the Cursor CLI from cursor.com/cli"
            or "curl https://cursor.com/install -fsS | bash",
        start = positional,
    },
    antigravity = {
        cmd = "agy",
        yolo = "--dangerously-skip-permissions",
        hint = "install Antigravity and enable its agy CLI",
        start = function(prompt)
            return { "-i", prompt }
        end,
    },
    muse = {
        cmd = "muse",
        yolo = "--yolo",
        hint = "install the muse CLI and add it to PATH",
        start = positional,
    },
    kimi = { cmd = "kimi", yolo = "--auto", hint = "install Kimi Code CLI and add kimi to PATH" },
}
local sessions = {}
local last_task

-- Native getregion handles character/line/block selections and UTF-8.
function M.get_visual_text()
    local first, last = vim.fn.getpos("'<"), vim.fn.getpos("'>")
    if first[2] == 0 or last[2] == 0 then
        return nil, "no visual selection"
    end
    local ok, lines = pcall(vim.fn.getregion, first, last, {
        type = vim.fn.visualmode(),
        exclusive = vim.o.selection == "exclusive",
    })
    if not ok or #lines == 0 then
        return nil, "could not read selection"
    end
    return table.concat(lines, "\n")
end
local function capture()
    local mode = vim.fn.mode()
    if mode == "v" or mode == "V" or mode == string.char(22) then
        vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
    end
    return M.get_visual_text()
end
local function available(name)
    local a = assistants[name]
    if not a then
        vim.notify("Unknown AI assistant: " .. tostring(name), vim.log.levels.ERROR)
        return
    end
    -- A command may carry flags ("grok --flag"): check only the program.
    if vim.fn.executable(a.cmd:match("^%S+")) ~= 1 then
        vim.notify("AI CLI missing: " .. a.cmd .. ". " .. a.hint, vim.log.levels.WARN)
        return
    end
    return a
end

local function float(a, dir)
    return require("toggleterm.terminal").Terminal:new({
        cmd = a.cmd .. " " .. a.yolo,
        dir = dir,
        hidden = true,
        direction = "float",
        float_opts = { border = "double" },
    })
end

-- Capture the origin before opening a selector or a terminal.
local function context(selection)
    local buf = vim.api.nvim_get_current_buf()
    local file = vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) or ""
    local root = file ~= ""
            and (vim.fs.root(buf, ".git") or vim.fs.root(buf, "AGENTS.md") or vim.fs.dirname(file))
        or vim.fn.getcwd()
    local rel = file ~= "" and (vim.fs.relpath(root, file) or file) or nil
    local where
    if rel then
        if selection then
            where = string.format("%s (lines %d-%d)", rel, vim.fn.line("'<"), vim.fn.line("'>"))
        else
            where = string.format("%s (line %d)", rel, vim.fn.line("."))
        end
    end
    return {
        buf = buf,
        file = file,
        tick = vim.api.nvim_buf_get_changedtick(buf),
        root = root,
        where = where,
        selection = selection,
    }
end

function M.build_prompt(instruction, selection, where)
    local fence = string.rep(string.char(96), 3)
    local header = where and ("File: " .. where .. "\n\n") or ""
    local excerpt = selection and ("\n\n" .. fence .. "\n" .. selection .. "\n" .. fence) or ""
    return header .. instruction .. excerpt
end

-- Starting the CLI with its prompt needs a real executable: Windows npm
-- shims (.cmd/.bat/.ps1) run through a shell, which mangles multi-line arguments.
local function can_start(a)
    if not a.start then
        return false
    end
    local exe = vim.fn.exepath(a.cmd:match("^%S+"))
    local lower = exe:lower()
    return exe ~= "" and not lower:match("%.cmd$") and not lower:match("%.bat$") and not lower:match("%.ps1$")
end

local function show_task(buf)
    vim.cmd("botright vsplit")
    vim.cmd("vertical resize " .. math.floor(vim.o.columns * 0.45))
    local win = vim.api.nvim_get_current_win()
    vim.api.nvim_win_set_buf(win, buf)
    return win
end

local function toggle_buffer(buf)
    if not buf or not vim.api.nvim_buf_is_valid(buf) then
        vim.notify("No agent panel to show. Press <leader>as to open one.", vim.log.levels.INFO)
        return
    end
    last_task = buf
    local win = vim.fn.bufwinid(buf)
    if win ~= -1 then
        if #vim.api.nvim_tabpage_list_wins(0) == 1 then
            vim.api.nvim_win_set_buf(win, vim.api.nvim_create_buf(true, false))
            return
        end
        -- WinHide keeps the terminal job running and also works with 'hidden' off.
        local ok, err = pcall(vim.api.nvim_win_hide, win)
        if not ok then
            vim.notify("AI: " .. tostring(err), vim.log.levels.WARN)
        end
        return
    end
    local visible = vim.fn.win_findbuf(buf)
    if visible[1] then
        vim.api.nvim_set_current_win(visible[1])
    else
        show_task(buf)
    end
    local job = vim.b[buf].terminal_job_id
    if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
        vim.cmd.startinsert()
    end
end

function M.toggle_task()
    toggle_buffer(vim.b.ai_task and vim.api.nvim_get_current_buf() or last_task)
end

local function remember(a, root, buf, file)
    vim.b[buf].ai_task = a.cmd
    vim.b[buf].ai_source = file
    sessions[a.cmd .. "\0" .. root] = buf
    last_task = buf
end

-- Open the agent in the project root, already working on the prompt.
local function start_task(a, prompt, root, file, resume)
    local argv = vim.split(a.cmd, " ", { trimempty = true })
    table.insert(argv, a.yolo)
    if resume then
        table.insert(argv, "--continue")
    end
    if prompt then
        vim.list_extend(argv, a.start(prompt))
    end
    local buf = vim.api.nvim_create_buf(false, true)
    local win = show_task(buf)
    local ok, job = pcall(vim.fn.jobstart, argv, { term = true, cwd = root })
    if not ok or job <= 0 then
        vim.api.nvim_win_close(win, true)
        vim.api.nvim_buf_delete(buf, { force = true })
        vim.notify("Could not start " .. a.cmd .. ": " .. tostring(job), vim.log.levels.ERROR)
        return
    end
    vim.bo[buf].bufhidden = "hide"
    remember(a, root, buf, file)
    vim.cmd.startinsert()
end

local function prepare(name, source)
    vim.ui.input({ prompt = "AI (" .. name .. ") instruction: " }, function(instruction)
        if not instruction or instruction == "" then
            return
        end
        local prompt = M.build_prompt(instruction, source.selection, source.where)
        -- Register a also works over SSH without a clipboard provider.
        vim.fn.setreg("a", prompt)
        local a = available(name)
        if not a then
            return
        end
        if
            source.where
            and (
                not vim.api.nvim_buf_is_loaded(source.buf)
                or vim.api.nvim_buf_get_changedtick(source.buf) ~= source.tick
            )
        then
            vim.notify(
                "The source buffer changed. Select the code again before sending it.",
                vim.log.levels.WARN
            )
            return
        end
        local saved, err = pcall(vim.api.nvim_buf_call, source.buf, function()
            if source.where then
                vim.cmd("silent update")
            end
        end)
        if not saved then
            vim.notify("Could not save the source buffer: " .. tostring(err), vim.log.levels.WARN)
            return
        end
        if can_start(a) then
            start_task(a, prompt, source.root, source.file)
            return
        end
        local clipboard = vim.fn.has("clipboard") == 1 and pcall(vim.fn.setreg, "+", prompt)
        local term = float(a, source.root)
        term.close_on_exit = false
        term:open()
        local buf = term.bufnr
        if not (buf and vim.api.nvim_buf_is_valid(buf) and term.job_id and term.job_id > 0) then
            vim.notify("Could not open " .. a.cmd .. ". Prompt saved in register a.", vim.log.levels.WARN)
            return
        end
        remember(a, source.root, buf, source.file)
        -- No initial-prompt flag (or a Windows shim): never guess when the TUI
        -- is ready with a timer, it could submit half a prompt.
        vim.notify(
            clipboard and "Prompt copied. Paste in the CLI when ready, review, then submit."
                or 'Prompt in register a. In terminal-normal mode use "ap, review, then submit.',
            vim.log.levels.INFO
        )
    end)
end
local function live_session(a, root)
    local buf = sessions[a.cmd .. "\0" .. root]
    local job = buf and vim.api.nvim_buf_is_valid(buf) and vim.b[buf].terminal_job_id
    if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
        return buf
    end
end

function M.toggle(name)
    local a = available(name)
    if not a then
        return
    end
    if vim.b.ai_task == a.cmd then
        M.toggle_task()
        return
    end
    local source = context()
    local buf = live_session(a, source.root)
    if buf and (not source.where or vim.b[buf].ai_source == source.file) then
        toggle_buffer(buf)
    elseif source.where then
        prepare(name, source)
    elseif can_start(a) then
        start_task(a, nil, source.root)
    else
        local term = float(a, source.root)
        term:open()
        if term.bufnr and term.job_id and term.job_id > 0 then
            remember(a, source.root, term.bufnr)
        end
    end
end

function M.resume_opencode()
    local a = available("opencode")
    if not a then
        return
    end
    local source = context()
    local buf = live_session(a, source.root)
    if buf then
        local windows = vim.fn.win_findbuf(buf)
        if windows[1] then
            vim.api.nvim_set_current_win(windows[1])
            vim.cmd.startinsert()
        else
            toggle_buffer(buf)
        end
    elseif can_start(a) then
        start_task(a, nil, source.root, source.file, true)
    else
        vim.notify("Run opencode --continue in the project terminal to resume.", vim.log.levels.INFO)
    end
end

local function selected_context()
    local selection, err = capture()
    if not selection then
        vim.notify("AI: " .. err, vim.log.levels.WARN)
        return
    end
    return context(selection)
end

function M.send_visual(name)
    local source = selected_context()
    if source then
        prepare(name, source)
    end
end

function M.send_visual_pick()
    local mode = vim.fn.mode()
    local visual = mode == "v" or mode == "V" or mode == string.char(22)
    local source
    if visual then
        source = selected_context()
    else
        source = context()
    end
    if source then
        vim.ui.select(M.names(), { prompt = "Choose AI assistant (YOLO):" }, function(choice)
            if choice then
                prepare(choice, source)
            end
        end)
    end
end

function M.has_command(cmd)
    for _, a in pairs(assistants) do
        if a.cmd:match("^%S+") == cmd then
            return true
        end
    end
    return false
end
function M.names()
    local names = vim.tbl_keys(assistants)
    table.sort(names)
    return names
end
return M
