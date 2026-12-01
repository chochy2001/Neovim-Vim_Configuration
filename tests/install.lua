-- :Lazy! restore can report task failures while Neovim itself exits zero.
local plugins = require("lazy.core.config").plugins
local lockfile = assert(vim.env.NVIM_TEST_LOCKFILE)
local pins = vim.json.decode(table.concat(vim.fn.readfile(lockfile), "\n"))
local failures = 0
if vim.v.errmsg ~= "" then
    print("FAIL startup: " .. vim.v.errmsg)
    failures = failures + 1
end
for name, plugin in pairs(plugins) do
    if not plugin._.installed then
        print("FAIL plugin not installed: " .. name)
        failures = failures + 1
    elseif not pins[name] then
        print("FAIL plugin missing from lockfile: " .. name)
        failures = failures + 1
    else
        local result = vim.system({ "git", "-C", plugin.dir, "rev-parse", "HEAD" }, { text = true }):wait()
        if result.code ~= 0 or vim.trim(result.stdout) ~= pins[name].commit then
            print("FAIL plugin did not restore its lockfile revision: " .. name)
            failures = failures + 1
        end
    end
    for _, task in ipairs(plugin._.tasks or {}) do
        if task:has_errors() then
            print("FAIL " .. name .. "/" .. task.name .. ": " .. task:output(vim.log.levels.ERROR))
            failures = failures + 1
        end
    end
end
print("RESULT install: " .. failures .. " failures")
vim.cmd(failures == 0 and "qa!" or "cquit 1")
