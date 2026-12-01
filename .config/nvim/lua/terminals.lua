local M = {}
local cache = {}
local function running_job(buf)
    if not (buf and vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "terminal") then
        return
    end
    local job = vim.b[buf].terminal_job_id
    if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
        return job
    end
end

function M.toggle(name)
    local commands = {
        flutter = "flutter",
        lazygit = "lazygit",
        node = "node",
        python = vim.fn.executable("python3") == 1 and "python3" or "python",
        monitor = vim.fn.has("win32") == 1 and "tasklist"
            or (vim.fn.executable("htop") == 1 and "htop" or "top"),
    }
    local cmd = commands[name]
    if not cmd or vim.fn.executable(cmd) ~= 1 then
        vim.notify("Terminal command unavailable: " .. tostring(cmd or name), vim.log.levels.WARN)
        return
    end
    local term = cache[name]
    if term and not term:is_open() and not running_job(term.bufnr) then
        term:shutdown()
        term = nil
    end
    if not term then
        term = require("toggleterm.terminal").Terminal:new({
            cmd = cmd,
            hidden = true,
            direction = "float",
            close_on_exit = false,
        })
        cache[name] = term
    end
    term:toggle()
end
-- tmux-style split terminals. Number n is one shell that keeps running while
-- hidden. Plain :terminal windows instead of toggleterm: toggleterm puts every
-- new terminal next to the ones already open, so "bottom" could land on the right.
local splits = {} -- n -> { buf = bufnr, direction = "vertical" | "horizontal" }

local function hide(win)
    if vim.fn.winlayout()[1] == "leaf" then
        -- Keep an editor window when the terminal is the last split.
        vim.api.nvim_open_win(vim.api.nvim_create_buf(true, false), true, { split = "left", win = win })
    end
    vim.api.nvim_win_hide(win)
end

local function show(n, keep_focus)
    local from = vim.api.nvim_get_current_win()
    local term = splits[n]
    local vertical = term.direction == "vertical"
    vim.cmd(vertical and "botright vsplit" or "botright split")
    if vertical then
        vim.cmd("vertical resize " .. math.floor(vim.o.columns * 0.4))
    else
        vim.cmd("resize " .. math.floor(vim.o.lines * 0.3))
    end
    if running_job(term.buf) then
        vim.api.nvim_win_set_buf(0, term.buf)
    else
        vim.cmd.terminal()
        term.buf = vim.api.nvim_get_current_buf()
        vim.bo[term.buf].buflisted = false
        vim.bo[term.buf].bufhidden = "hide"
        vim.b[term.buf].split_terminal = n
    end
    vim.w.split_terminal_direction = term.direction
    if keep_focus then
        vim.api.nvim_set_current_win(from)
    else
        vim.cmd.startinsert()
    end
end

--- Open terminal n in a split, or hide it when it is already visible.
---@param direction "vertical"|"horizontal"
---@param n integer|nil
function M.split(direction, n)
    n = n or 1
    local term = splits[n]
    local win = term and term.buf and vim.fn.bufwinid(term.buf) or -1
    if win ~= -1 then
        local previous_direction = vim.w[win].split_terminal_direction
        hide(win)
        if previous_direction == direction then
            return
        end
    end
    splits[n] = { buf = term and term.buf, direction = direction }
    show(n)
end

--- Hide every visible split terminal, or bring back the ones it hid.
function M.toggle_all()
    local hidden = vim.t.hidden_split_terminals or {}
    local visible = {}
    for n, term in pairs(splits) do
        if vim.api.nvim_buf_is_valid(term.buf or -1) and vim.fn.bufwinid(term.buf) ~= -1 then
            table.insert(visible, n)
        end
    end
    if #visible > 0 then
        for _, n in ipairs(visible) do
            if not vim.tbl_contains(hidden, n) then
                hidden[#hidden + 1] = n
            end
            hide(vim.fn.bufwinid(splits[n].buf))
        end
        vim.t.hidden_split_terminals = hidden
        return
    end
    -- Bring them back like tmux panes: the cursor stays where it was.
    for _, n in ipairs(hidden) do
        if splits[n] and running_job(splits[n].buf) then
            show(n, true)
        end
    end
    vim.t.hidden_split_terminals = nil
end

local function select_running(prompt, on_choice)
    local items = {}
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if running_job(buf) then
            table.insert(items, buf)
        end
    end
    if #items == 0 then
        vim.notify("No running terminal", vim.log.levels.INFO)
        return
    end
    vim.ui.select(items, {
        prompt = prompt,
        format_item = function(buf)
            local n = vim.b[buf].split_terminal
            return (n and ("Terminal " .. n .. ": ") or "") .. vim.api.nvim_buf_get_name(buf)
        end,
    }, function(buf)
        if buf then
            local job = running_job(buf)
            if job then
                on_choice(buf, job)
            end
        end
    end)
end

function M.stop()
    local job = running_job(vim.api.nvim_get_current_buf())
    if job then
        vim.fn.jobstop(job)
        return
    end
    select_running("Stop terminal:", function(_, chosen_job)
        vim.fn.jobstop(chosen_job)
    end)
end

--- Pick any running terminal and jump to it.
function M.pick()
    select_running("Terminal:", function(buf)
        local win = vim.fn.bufwinid(buf)
        local visible = win ~= -1 and win or vim.fn.win_findbuf(buf)[1]
        if visible then
            vim.api.nvim_set_current_win(visible)
        else
            vim.cmd("botright vsplit")
            vim.api.nvim_win_set_buf(0, buf)
        end
        vim.cmd.startinsert()
    end)
end
return M
