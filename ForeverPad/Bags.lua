-- Forever's gamepad radial "bags" entry toggles Baganator's backpack. The
-- radial calls ToggleBackpack_Combined through its own reference, which
-- opens the game's bags; Baganator keeps those under a hidden parent, so they
-- open unseen and swallow the next Escape.
local _, FP = ...

local BAG_FRAMES = { "ContainerFrameCombinedBags" }
for i = 1, 6 do BAG_FRAMES[#BAG_FRAMES + 1] = "ContainerFrame" .. i end

-- Closes the game's bags that are open but unseen; returns their names.
-- They are never visible here, so no OnHide handler of theirs runs.
function FP.CloseHiddenBags()
    local closed = {}
    for _, name in ipairs(BAG_FRAMES) do
        local frame = _G[name]
        if frame and frame:IsShown() and not frame:IsVisible() then
            frame:Hide()
            closed[#closed + 1] = name
        end
    end
    return closed
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function()
    if not C_AddOns.IsAddOnLoaded("Baganator") then return end
    hooksecurefunc("OpenBackpack", function()
        -- Closed on every path, so the game's backpack always counts as shut
        -- and each radial press reaches OpenBackpack again.
        FP.CloseHiddenBags()
        -- ponytail: the radial has no hookable entry point, so its file in the stack is the signal;
        -- swap for a hook if Forever ever exposes one.
        if debugstack(2, 6, 0):find("GamepadRadial") then
            -- Baganator's replacement of ToggleAllBags ignores a second call in the same frame.
            ToggleAllBags()
        end
    end)
end)
