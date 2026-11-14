local addonName, FP = ...

function FP.Print(text)
    print("|cff33ff99ForeverPad|r " .. text)
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" and name == addonName then
        ForeverPadDB = ForeverPadDB or {}
    elseif event == "PLAYER_LOGIN" then
        FP.Print("geladen.")
    end
end)
