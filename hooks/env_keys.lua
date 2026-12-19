--- Configures the installed tool's executable path.
--- @param ctx {path: string, runtimeVersion: string, sdkInfo: table}
--- @return table[]
function PLUGIN:EnvKeys(ctx)
    return {
        {
            key = "PATH",
            value = ctx.path .. "/bin",
        },
    }
end
