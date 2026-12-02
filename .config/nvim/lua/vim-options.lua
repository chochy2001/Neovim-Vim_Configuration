vim.g.mapleader = " "
vim.opt.background = "dark"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.termguicolors = true
vim.opt.guifont = "JetBrainsMono NFM:h11"
-- System clipboard: unnamedplus works on Linux, macOS and Windows
vim.opt.clipboard = "unnamedplus"
vim.opt.scrolloff = 8
vim.opt.synmaxcol = 2000
vim.opt.cursorline = true
vim.opt.colorcolumn = "80"
vim.opt.laststatus = 3 -- one statusline for all splits (modern)
vim.opt.signcolumn = "yes"
vim.opt.showmode = false -- lualine shows mode
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.fillchars:append({ eob = " ", fold = " ", foldopen = "▾", foldclose = "▸" })

vim.opt.swapfile = false
vim.opt.encoding = "utf-8"
vim.opt.fileencoding = "utf-8"

-- Persistent undo across sessions (cross-platform: uses stdpath state dir)
do
    local undodir = vim.fn.stdpath("state") .. "/undo"
    if vim.fn.isdirectory(undodir) == 0 then
        pcall(vim.fn.mkdir, undodir, "p")
    end
    vim.opt.undodir = undodir
    vim.opt.undofile = true
end

-- Better shell on Windows: prefer pwsh/powershell over cmd when available;
-- Unix keeps the user's $SHELL. Improves toggleterm and :! commands.
if vim.fn.has("win32") == 1 then
    -- pwsh preferred; plain Windows PowerShell 5.1 needs the same quoting
    -- flags or `:!` and terminal escaping misbehave.
    if vim.fn.executable("pwsh") == 1 then
        vim.opt.shell = "pwsh"
    elseif vim.fn.executable("powershell") == 1 then
        vim.opt.shell = "powershell"
    end
    if vim.o.shell:lower():match("pwsh") or vim.o.shell:lower():match("powershell") then
        vim.opt.shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command"
        vim.opt.shellquote = ""
        vim.opt.shellxquote = ""
    end
end

-- GUI font (for Neovide, nvim-qt, or other GUI clients)
if vim.g.neovide or vim.fn.has("gui_running") == 1 then
    local face = vim.fn.has("win32") == 1 and "JetBrainsMono NFM" or "JetBrainsMono Nerd Font"
    vim.opt.guifont = face .. ":h13"
end

-- Folding with ufo.nvim (treesitter-based smart folding)
vim.opt.foldcolumn = "1"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true

-- Navigate vim panes with Ctrl+hjkl
vim.keymap.set("n", "<C-k>", "<C-w>k", { silent = true, desc = "Go to window above" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { silent = true, desc = "Go to window below" })
vim.keymap.set("n", "<C-h>", "<C-w>h", { silent = true, desc = "Go to left window" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { silent = true, desc = "Go to right window" })

-- Core keymaps - synced with .ideavimrc
vim.keymap.set("i", "jj", "<Esc>", { desc = "Return to Normal mode" })
vim.keymap.set("t", "jj", "<C-\\><C-n>", { silent = true, desc = "Terminal: return to Normal mode" })

-- Clear search highlight - synced with IntelliJ
vim.keymap.set("n", "<leader><leader>", "<cmd>nohl<cr>", { desc = "Clear search highlight" })

vim.keymap.set("n", "<leader>fm", function()
    require("formatting").format()
end, { desc = "Format document", silent = true })

-- Move lines up/down - synced with IntelliJ
vim.keymap.set("n", "<A-j>", ":m .+1<CR>==", { desc = "Move line down" })
vim.keymap.set("n", "<A-k>", ":m .-2<CR>==", { desc = "Move line up" })
vim.keymap.set("x", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
vim.keymap.set("x", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Indentation in visual mode - synced with IntelliJ
vim.keymap.set("x", ">", ">gv", { desc = "Indent and keep selection" })
vim.keymap.set("x", "<", "<gv", { desc = "Unindent and keep selection" })

-- Center screen on search movements - synced with IntelliJ
vim.keymap.set("n", "n", "nzz", { desc = "Next search result (centered)" })
vim.keymap.set("n", "N", "Nzz", { desc = "Previous search result (centered)" })
vim.keymap.set("n", "*", "*zz", { desc = "Search word under cursor forward (centered)" })
vim.keymap.set("n", "#", "#zz", { desc = "Search word under cursor backward (centered)" })
vim.keymap.set("n", "g*", "g*zz", { desc = "Search partial word forward (centered)" })
vim.keymap.set("n", "g#", "g#zz", { desc = "Search partial word backward (centered)" })

-- Case conversion in visual mode - synced with IntelliJ
vim.keymap.set("x", "<leader>u", "gu", { desc = "Convert to lowercase" })
vim.keymap.set("x", "<leader>U", "gU", { desc = "Convert to uppercase" })

-- Split navigation - synced with IntelliJ
vim.keymap.set("n", "<space>l", "<C-w>l", { desc = "Go to right split" })
vim.keymap.set("n", "<space>h", "<C-w>h", { desc = "Go to left split" })

-- Window navigation with leader - synced with IntelliJ
vim.keymap.set("n", "<leader>wh", "<C-w>h", { desc = "Go to left window" })
vim.keymap.set("n", "<leader>wj", "<C-w>j", { desc = "Go to bottom window" })
vim.keymap.set("n", "<leader>wk", "<C-w>k", { desc = "Go to top window" })
vim.keymap.set("n", "<leader>wl", "<C-w>l", { desc = "Go to right window" })

-- Folding commands - synced with IntelliJ
vim.keymap.set("n", "<leader>za", "za", { desc = "Toggle fold" })
vim.keymap.set("n", "<leader>zR", "zR", { desc = "Expand all folds" })
vim.keymap.set("n", "<leader>zM", "zM", { desc = "Collapse all folds" })
vim.keymap.set("n", "<leader>zr", "zr", { desc = "Expand one fold level" })
vim.keymap.set("n", "<leader>zm", "zm", { desc = "Collapse one fold level" })

-- Split/Window management - synced with IntelliJ
vim.keymap.set("n", "<leader>sv", "<cmd>vsplit<cr>", { desc = "Split Vertical" })
vim.keymap.set("n", "<leader>sh", "<cmd>split<cr>", { desc = "Split Horizontal" })
vim.keymap.set("n", "<leader>sc", "<cmd>close<cr>", { desc = "Close Current Split" })
vim.keymap.set("n", "<leader>so", "<cmd>only<cr>", { desc = "Close All Other Splits" })
vim.api.nvim_create_user_command("Q", "quit<bang>", {
    bang = true,
    desc = "Close the current window",
})
vim.keymap.set("n", "<leader>_", "<C-w>_", { desc = "Maximize height" })

vim.keymap.set("n", "<C-q>", function()
    local current = vim.api.nvim_get_current_buf()
    if vim.bo[current].buftype ~= "" or not vim.bo[current].buflisted then
        return
    end
    if vim.bo[current].modified then
        vim.notify("Save the file before closing it", vim.log.levels.WARN)
        return
    end

    local function is_file(buf)
        return buf ~= current and vim.fn.buflisted(buf) == 1 and vim.bo[buf].buftype == ""
    end
    local alternate = vim.fn.bufnr("#")
    if not is_file(alternate) then
        alternate = nil
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
            if is_file(buf) then
                alternate = buf
                break
            end
        end
    end
    alternate = alternate or vim.api.nvim_create_buf(true, false)

    -- Move each view to another buffer before deleting the old one, so an
    -- editor window never disappears and leaves Neo-tree on its own.
    for _, win in ipairs(vim.fn.win_findbuf(current)) do
        vim.api.nvim_win_set_buf(win, alternate)
    end
    if vim.fn.buflisted(current) == 1 then
        vim.cmd.bdelete(current)
    end
end, { desc = "Close current file" })

-- AI agents (claude, codex, opencode, muse, cursor, agy...) edit files from
-- terminals, herdr panes and other apps: reload open buffers from disk
-- without ever overwriting unsaved edits (see lua/external-changes.lua).
require("external-changes").setup()

vim.keymap.set("n", "gd", function()
    require("lsp-utils").definition()
end, { desc = "Go to definition" })
