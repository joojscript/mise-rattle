#!/usr/bin/env lua

local failures = 0

local function fail(message)
    failures = failures + 1
    io.stderr:write("FAIL: " .. message .. "\n")
end

local function assert_equal(actual, expected, message)
    if actual ~= expected then
        fail((message or "values differ") .. " (expected " .. tostring(expected) .. ", got " .. tostring(actual) .. ")")
    end
end

local function assert_match(actual, pattern, message)
    if not tostring(actual):match(pattern) then
        fail((message or "value did not match") .. " (value: " .. tostring(actual) .. ")")
    end
end

local function assert_error(callback, pattern, message)
    local ok, err = pcall(callback)
    if ok then
        fail(message or "expected an error")
    elseif pattern and not tostring(err):match(pattern) then
        fail((message or "unexpected error") .. " (error: " .. tostring(err) .. ")")
    end
end

local function load_hook(name)
    local chunk, err = loadfile("hooks/" .. name .. ".lua")
    assert(chunk, err)
    chunk()
end

local function test_available()
    local old_preload = package.preload.http
    local old_json = package.preload.json
    package.preload.http = function()
        return {
            get = function(request)
                assert_equal(request.url, "https://api.github.com/repos/anthropics/rattle/commits?per_page=100", "commit API URL")
                return { status_code = 200, body = "fixture" }, nil
            end,
        }
    end
    package.preload.json = function()
        return {
            decode = function(body)
                assert_equal(body, "fixture", "response body passed to JSON decoder")
                return {
                    { sha = "abc123", commit = { message = "Initial commit\nDetails" } },
                    { sha = "def456", commit = { message = "Second commit" } },
                }
            end,
        }
    end

    PLUGIN = {}
    load_hook("available")
    local versions = PLUGIN:Available({ args = {} })
    assert_equal(#versions, 2, "available version count")
    assert_equal(versions[1].version, "abc123", "first version SHA")
    assert_equal(versions[1].note, "Initial commit", "first version note")
    assert_equal(versions[2].version, "def456", "second version SHA")

    package.preload.http = function()
        return {
            get = function()
                return nil, "network unavailable"
            end,
        }
    end
    package.loaded.http = nil
    assert_error(function()
        PLUGIN:Available({ args = {} })
    end, "network unavailable", "available reports HTTP errors")

    package.preload.http = old_preload
    package.preload.json = old_json
end

local function test_pre_install()
    PLUGIN = {}
    RUNTIME = { osType = "Linux", archType = "amd64" }
    load_hook("pre_install")
    local result = PLUGIN:PreInstall({ version = "abc123", runtimeVersion = "abc123" })
    assert_equal(result.version, "abc123", "pre-install version")
    assert_equal(result.url, "https://github.com/anthropics/rattle/archive/abc123.tar.gz", "source archive URL")
    assert_match(result.note, "abc123", "pre-install note")

    RUNTIME = { osType = "Darwin", archType = "arm64" }
    assert_error(function()
        PLUGIN:PreInstall({ version = "abc123", runtimeVersion = "abc123" })
    end, "Linux amd64", "pre-install rejects unsupported hosts")
end

local function test_env_keys()
    PLUGIN = {}
    load_hook("env_keys")
    local env = PLUGIN:EnvKeys({ path = "/mise/rattle/abc123" })
    assert_equal(#env, 1, "environment entry count")
    assert_equal(env[1].key, "PATH", "environment key")
    assert_equal(env[1].value, "/mise/rattle/abc123/bin", "environment path")
end

local function test_post_install()
    local commands = {}
    local original_execute = os.execute
    os.execute = function(command)
        table.insert(commands, command)
        return 0
    end

    PLUGIN = { name = "rattle" }
    load_hook("post_install")
    PLUGIN:PostInstall({
        runtimeVersion = "abc123",
        sdkInfo = { rattle = { path = "/mise/rattle/abc123" } },
    })
    os.execute = original_execute

    assert_equal(#commands, 4, "post-install command count")
    assert_equal(commands[1], "cd '/mise/rattle/abc123/rattle-abc123' && ./bootstrap.sh", "bootstrap command")
    assert_equal(commands[2], "mkdir -p '/mise/rattle/abc123/bin'", "bin directory command")
    assert_equal(commands[3], "mv '/mise/rattle/abc123/rattle-abc123/rattle/build/rattle' '/mise/rattle/abc123/bin/rattle'", "binary move command")
    assert_equal(commands[4], "chmod +x '/mise/rattle/abc123/bin/rattle'", "chmod command")
end

test_available()
test_pre_install()
test_env_keys()
test_post_install()

if failures > 0 then
    io.stderr:write(tostring(failures) .. " test assertion(s) failed\n")
    os.exit(1)
end

print("All plugin tests passed")
