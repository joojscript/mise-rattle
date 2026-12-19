--- Builds the Rattle compiler from the downloaded source tree.
--- @param ctx {rootPath: string, runtimeVersion: string, sdkInfo: table}
function PLUGIN:PostInstall(ctx)
    local sdkInfo = ctx.sdkInfo[PLUGIN.name]
    local path = sdkInfo.path
    local source = path .. "/rattle-" .. ctx.runtimeVersion
    local build = source .. "/rattle/build/rattle"
    local bin = path .. "/bin"

    local function shell_quote(value)
        return "'" .. value:gsub("'", "'\\''") .. "'"
    end

    local command = "cd " .. shell_quote(source) .. " && ./bootstrap.sh"
    local result = os.execute(command)
    if result ~= 0 then
        error("Failed to build rattle from source")
    end

    os.execute("mkdir -p " .. shell_quote(bin))
    local move = os.execute("mv " .. shell_quote(build) .. " " .. shell_quote(bin .. "/rattle"))
    if move ~= 0 then
        error("Failed to install the rattle binary")
    end
    os.execute("chmod +x " .. shell_quote(bin .. "/rattle"))
end
