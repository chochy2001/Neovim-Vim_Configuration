local TAG = require("overseer.constants").TAG

return {
    name = "SwiftPM and Gradle",
    generator = function(opts, cb)
        local templates = {}
        local function add(name, cwd, cmd, tag)
            templates[#templates + 1] = {
                name = name,
                tags = { tag },
                builder = function()
                    return { cmd = cmd, cwd = cwd }
                end,
            }
        end

        local swift = vim.fs.root(opts.dir, "Package.swift")
        if swift and vim.fn.executable("swift") == 1 then
            add("swift build", swift, { "swift", "build" }, TAG.BUILD)
            add("swift test", swift, { "swift", "test" }, TAG.TEST)
        end

        local windows = vim.fn.has("win32") == 1
        local wrapper = windows and "gradlew.bat" or "gradlew"
        local gradle = vim.fs.root(opts.dir, wrapper)
        if gradle then
            local path = vim.fs.joinpath(gradle, wrapper)
            local cmd
            if windows then
                cmd = { "cmd.exe", "/d", "/c", "gradlew.bat" }
            elseif vim.fn.executable(path) == 1 then
                cmd = { path }
            elseif vim.fn.executable("sh") == 1 then
                cmd = { "sh", path }
            end
            if cmd then
                add("gradlew assemble", gradle, vim.list_extend(vim.deepcopy(cmd), { "assemble" }), TAG.BUILD)
                add("gradlew test", gradle, vim.list_extend(vim.deepcopy(cmd), { "test" }), TAG.TEST)
            end
        end

        cb(templates)
    end,
}
