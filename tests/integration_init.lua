-- Loaded by scripts/verify.py with isolated state/config and installed dependencies.
local config = vim.env.NVIM_TEST_CONFIG
assert(config and vim.fn.isdirectory(config) == 1, "NVIM_TEST_CONFIG is required")
vim.opt.rtp:prepend(config)
local notify = vim.notify
_G.nvim_test_startup_errors = {}
vim.notify = function(msg, level, opts)
    if level == vim.log.levels.ERROR or tostring(msg):find("deprecated", 1, true) then
        table.insert(_G.nvim_test_startup_errors, tostring(msg))
        print("NVIM_TEST_STARTUP_ERROR: " .. tostring(msg))
    end
    return notify(msg, level, opts)
end
dofile(config .. "/init.lua")
vim.notify = notify
