-- /fp probe start|stop|clear: logs into ForeverPadDB.probe every change of
-- the frame manager's focus and row, and every pad button press. Presses are
-- polled with IsKeyDown, not caught by a frame of ours, so the probe takes no
-- input away from the game.
local _, FP = ...
local P = FP.probes

local SHOULDERS = { "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER" }
local BUTTONS = { "PAD1", "PAD2", "PAD3", "PAD4", "PAD5", "PAD6", "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT",
    "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER", "PADLSTICK", "PADRSTICK", "PADBACK", "PADFORWARD",
    "PADSOCIAL", "PADPADDLE1", "PADPADDLE2", "PADPADDLE3", "PADPADDLE4" }

-- tostring errors on secret values.
local function Str(value)
    local ok, text = pcall(tostring, value)
    return ok and text or "<hidden>"
end

local function Name(frame)
    if not frame then return "nil" end
    local ok, name = pcall(function() return frame:GetName() or frame:GetDebugName() end)
    return ok and Str(name) or "<forbidden>"
end

local function FocusState()
    local manager = GamepadMode and GamepadMode.FrameControlsManager
    if not manager then return "no FrameControlsManager" end
    local shown = {}
    for i, frame in ipairs(manager.shownFrames or {}) do shown[i] = Name(frame) end
    return "focus=" .. Name(manager.focusedFrame) .. " uiFocused=" .. Str(manager.isUIFocused)
        .. " shown={" .. table.concat(shown, ",") .. "}"
end

local function Bindings()
    local parts = {}
    for i, key in ipairs(SHOULDERS) do parts[i] = key .. "=" .. Str(GetBindingAction(key, true)) end
    return table.concat(parts, " ")
end

local function NavButton()
    local ok, button = pcall(function() return SmartNavigation:GetCurrentButton() end)
    return ok and Name(button) or "?"
end

-- Shown frames that take pad buttons themselves (OnGamePadButtonDown).
local function Receivers()
    local names = {}
    local frame = EnumerateFrames()
    while frame do
        local ok, on = pcall(function() return frame:IsGamePadButtonEnabled() and frame:IsVisible() end)
        if ok and on then names[#names + 1] = Name(frame) end
        frame = EnumerateFrames(frame)
    end
    return table.concat(names, ",")
end

local watcher = CreateFrame("Frame")
local held, lastState = {}, nil

local function Watch()
    for _, button in ipairs(BUTTONS) do
        local down = IsKeyDown(button)
        if down and not held[button] then
            FP.Log("press " .. button .. " action=" .. Str(GetBindingAction(button, true)) .. " nav=" .. NavButton()
                .. " receivers={" .. Receivers() .. "} " .. FocusState())
        end
        held[button] = down
    end
    local state = FocusState() .. " " .. Bindings()
    if state ~= lastState then
        lastState = state
        FP.Log("state " .. state)
    end
end

function P.start()
    lastState = nil
    FP.Log("start " .. date("%Y-%m-%d %H:%M:%S") .. " build=" .. Str(select(4, GetBuildInfo()))
        .. " version=" .. Str(GetBuildInfo()))
    watcher:SetScript("OnUpdate", Watch)
    FP.Print("Sonde läuft. /fp probe stop, dann /reload zum Speichern.")
end

function P.stop()
    watcher:SetScript("OnUpdate", nil)
    FP.Log("stop")
    FP.Print("Sonde gestoppt, " .. #ForeverPadDB.probe .. " Zeilen. /reload zum Speichern.")
end

function P.clear()
    wipe(ForeverPadDB.probe)
    FP.Print("Log geleert.")
end
