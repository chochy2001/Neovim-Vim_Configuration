-- Require the stable API used by this configuration.
if vim.fn.has("nvim-0.12") ~= 1 then
    error("This configuration requires Neovim 0.12 or later")
end
vim.loader.enable()
require("vim-options")

-- NVIM_OFFLINE disables automatic plugin/tool/parser downloads.
-- Existing installed plugins remain usable; explicit update commands still work.
local install_plugins = vim.env.NVIM_OFFLINE ~= "1" or vim.env.NVIM_TEST_PLUGIN_INSTALL == "1"
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    assert(install_plugins, "lazy.nvim is missing; install plugins once without NVIM_OFFLINE=1")
    assert(vim.fn.executable("git") == 1, "lazy.nvim bootstrap needs git on PATH")
    local parent = vim.fs.dirname(lazypath)
    vim.fn.mkdir(parent, "p")
    local staging = assert(vim.uv.fs_mkdtemp(vim.fs.joinpath(parent, ".bootstrap-XXXXXX")))
    local function git(args)
        local result = vim.system(vim.list_extend({ "git" }, args), { text = true }):wait()
        assert(result.code == 0, "lazy.nvim bootstrap failed: " .. (result.stderr or ""))
    end
    local ok, err = pcall(function()
        git({
            "clone",
            "--filter=blob:none",
            "--branch=stable",
            "https://github.com/folke/lazy.nvim.git",
            staging,
        })
        local lockfile = vim.fs.joinpath(vim.fn.stdpath("config"), "lazy-lock.json")
        if vim.fn.filereadable(lockfile) == 1 then
            local lock = vim.json.decode(table.concat(vim.fn.readfile(lockfile), "\n"))
            local revision = vim.tbl_get(lock, "lazy.nvim", "commit")
            if revision then
                git({ "-C", staging, "checkout", "--detach", revision })
            end
        end
        local renamed, rename_error = vim.uv.fs_rename(staging, lazypath)
        assert(renamed or vim.uv.fs_stat(lazypath), rename_error)
    end)
    if vim.uv.fs_stat(staging) then
        vim.fn.delete(staging, "rf")
    end
    assert(ok, err)
end
vim.opt.rtp:prepend(lazypath)
require("lsp-utils")
vim.api.nvim_create_autocmd("User", {
    pattern = "LazyReload",
    desc = "Refresh the Lua module index after lazy.nvim reloads specs",
    callback = function()
        -- A reloaded spec can reference modules added since this session started.
        vim.loader.reset()
    end,
})
require("lazy").setup("plugins", {
    install = { missing = install_plugins },
    checker = { enabled = false },
    change_detection = { notify = false },
})
