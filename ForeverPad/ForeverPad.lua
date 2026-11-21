local addonName, FP = ...

-- Subcommands of /fp probe, filled by Probe.lua: probes[name](arg).
FP.probes = {}

local MAX_LOG = 3000

function FP.Print(text)
    print("|cff33ff99ForeverPad|r " .. text)
end

function FP.Log(text)
    local log = ForeverPadDB.probe
    if #log < MAX_LOG then
        log[#log + 1] = string.format("%.2f %s", GetTime() % 1000, text)
    elseif #log == MAX_LOG then
        log[#log + 1] = "log full"
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
-- Logged always: these say whether taint blocked an action, with the guilty addon.
events:RegisterEvent("ADDON_ACTION_BLOCKED")
events:RegisterEvent("ADDON_ACTION_FORBIDDEN")
events:SetScript("OnEvent", function(_, event, name, func)
    if event == "ADDON_LOADED" and name == addonName then
        ForeverPadDB = ForeverPadDB or {}
        ForeverPadDB.probe = ForeverPadDB.probe or {}
    elseif event == "PLAYER_LOGIN" then
        FP.Log("login")
        FP.Print("geladen.")
        -- The chat line "Interface action failed" appeared without an ADDON_ACTION_* event reaching us.
        if DisplayInterfaceActionBlockedMessage then
            hooksecurefunc("DisplayInterfaceActionBlockedMessage", function()
                FP.Log("blocked message shown\n" .. debugstack(2, 8, 0))
            end)
        end
    elseif event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then
        FP.Log(event .. " addon=" .. tostring(name) .. " func=" .. tostring(func))
    end
end)

SLASH_FOREVERPAD1 = "/fp"
SlashCmdList.FOREVERPAD = function(msg)
    local command, name, arg = strsplit(" ", strtrim(msg), 3)
    if command == "tests" then
        FP.ToggleTests()
        return
    end
    local probe = command == "probe" and FP.probes[(name or ""):lower()]
    if probe then
        probe(arg)
        return
    end
    local names = {}
    for key in pairs(FP.probes) do names[#names + 1] = key end
    table.sort(names)
    FP.Print("/fp tests | /fp probe " .. table.concat(names, " | "))
end
