-- Lists the results the test window (/fp tests) saved: luajit tools/test_results.lua [file]
-- The file defaults to every account's SavedVariables/ForeverPad.lua under wow_addons/../../WTF
-- (FP_SAVED names one instead). The game writes it on /reload or logout.
local files = {}
local given = arg[1] or os.getenv("FP_SAVED")
if given then
    files[1] = given
else
    local list = io.popen('ls wow_addons/../../WTF/Account/*/SavedVariables/ForeverPad.lua 2>/dev/null')
    for path in list:lines() do files[#files + 1] = path end
    list:close()
end
if #files == 0 then
    print("no ForeverPad.lua found; pass its path")
    os.exit(1)
end

for _, path in ipairs(files) do
    ForeverPadDB = nil
    dofile(path)
    local results = ForeverPadDB and ForeverPadDB.tests or {}
    local ids = {}
    for id in pairs(results) do ids[#ids + 1] = id end
    table.sort(ids)
    print(path .. ": " .. #ids .. " result(s)")
    for _, id in ipairs(ids) do
        local r = results[id]
        print(string.format("%3d %-4s %s%s%s", id, r.state, r.at, r.how and (" (" .. r.how .. ")") or "",
            (r.note or "") ~= "" and ("  note: " .. r.note) or ""))
        for _, label in ipairs(r.met or {}) do print("      met: " .. label) end
        for _, line in ipairs(r.blocked or {}) do print("      blocked: " .. line) end
        for _, line in ipairs(r.shots or {}) do print("      shot: " .. line) end
    end
end
