--- Returns versions available from the upstream repository.
--- @param ctx {args: string[]}
--- @return table[]
function PLUGIN:Available(ctx)
    local http = require("http")
    local json = require("json")

    local resp, err = http.get({
        url = "https://api.github.com/repos/anthropics/rattle/commits?per_page=100",
    })
    if err ~= nil then
        error("Failed to fetch rattle versions: " .. err)
    end
    if resp.status_code ~= 200 then
        error("GitHub API returned status " .. resp.status_code .. ": " .. resp.body)
    end

    local commits = json.decode(resp.body)
    local versions = {}
    for _, commit in ipairs(commits) do
        local sha = commit.sha
        table.insert(versions, {
            version = sha,
            note = commit.commit.message:match("^[^\n]*"),
        })
    end
    return versions
end
