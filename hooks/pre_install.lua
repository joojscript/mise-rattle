--- Returns source checkout information for a specific commit.
--- Rattle currently publishes no release archives; mise extracts this checkout
--- and PostInstall builds the compiler using its checked-in bootstrap script.
--- @param ctx {version: string, runtimeVersion: string}
--- @return table
function PLUGIN:PreInstall(ctx)
    if RUNTIME.osType ~= "Linux" or RUNTIME.archType ~= "amd64" then
        error(
            "rattle currently supports installation only on Linux amd64; the upstream project does not publish binaries for this platform"
        )
    end

    local version = ctx.version
    return {
        version = version,
        url = "https://github.com/anthropics/rattle/archive/" .. version .. ".tar.gz",
        note = "Downloading rattle source at " .. version,
    }
end
