-- The command list's entries (D-9), from four sources: slash commands,
-- settings categories, addon compartment functions and LibDataBroker
-- objects, grouped by the addon they belong to.
local _, FP = ...

local function Title(addon)
    local title = C_AddOns.GetAddOnMetadata(addon, "Title") or addon
    return (title:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

-- Loaded addons by lowercase name.
local function LoadedAddons()
    local loaded = {}
    for i = 1, C_AddOns.GetNumAddOns() do
        local name = C_AddOns.GetAddOnInfo(i)
        if C_AddOns.IsAddOnLoaded(i) then loaded[name:lower()] = name end
    end
    return loaded
end

-- The loaded addon a name stands for: the same name, or the longest addon
-- name it starts with (TitanUI is Titan's).
local function AddonNamed(loaded, text)
    text = text:lower()
    if loaded[text] then return loaded[text] end
    local best
    for lower, name in pairs(loaded) do
        if text:sub(1, #lower) == lower and (not best or #lower > #best) then best = name end
    end
    return best
end

local function Aliases(key)
    local aliases, i = {}, 1
    while _G["SLASH_" .. key .. i] do
        aliases[#aliases + 1] = _G["SLASH_" .. key .. i]
        i = i + 1
    end
    return aliases
end

-- SlashCmdList key -> owning addon. AceConsole registers every command
-- from its own code, so issecurevariable names the addon whose copy of the
-- library loaded; those are matched by AceConfig app, by name, then by a
-- handler shared with a matched one. Unmatched ones are a library's.
local function SlashOwners(loaded)
    local owners, ace = {}, {}
    for key in pairs(SlashCmdList) do
        local secure, addon = issecurevariable(SlashCmdList, key)
        if not secure then owners[key] = addon end
    end
    local console = LibStub and LibStub("AceConsole-3.0", true)
    local config = LibStub and LibStub("AceConfigCmd-3.0", true)
    for command, key in pairs(console and console.commands or {}) do
        local app = config and config:GetChatCommandOptions(command)
        owners[key] = (app and AddonNamed(loaded, app)) or AddonNamed(loaded, command)
        ace[key] = true
    end
    for key in pairs(ace) do
        if not owners[key] then
            for other in pairs(ace) do
                if owners[other] and SlashCmdList[other] == SlashCmdList[key] then owners[key] = owners[other] end
            end
        end
    end
    local hidden = {}
    for key in pairs(ace) do
        if not owners[key] then hidden[#hidden + 1] = Aliases(key)[1] or key end
    end
    return owners, hidden
end

-- Returns groups sorted by title, each { title, entries = { { kind, text, ... } } },
-- and the hidden library commands.
function FP.Commands()
    local loaded, byAddon = LoadedAddons(), {}
    local function Add(addon, entry)
        byAddon[addon] = byAddon[addon] or {}
        table.insert(byAddon[addon], entry)
    end

    local owners, hidden = SlashOwners(loaded)
    for key, addon in pairs(owners) do
        local aliases = Aliases(key)
        if aliases[1] then Add(addon, { kind = "slash", text = aliases[1], key = key, aliases = aliases }) end
    end

    pcall(function()
        for _, category in ipairs(SettingsPanel:GetCategoryList():GetAllCategories()) do
            local secure, addon = issecurevariable(category, "name")
            if not secure then
                local id = category:GetID()
                Add(addon, { kind = "settings", text = category:GetName(), id = id, openable = type(id) == "number" })
            end
        end
    end)

    for _, addon in pairs(loaded) do
        local func = C_AddOns.GetAddOnMetadata(addon, "AddonCompartmentFunc")
        if func then Add(addon, { kind = "compartment", text = strtrim(func) }) end
    end

    local ldb = LibStub and LibStub("LibDataBroker-1.1", true)
    if ldb then
        for name, object in ldb:DataObjectIterator() do
            if object.OnClick then Add(AddonNamed(loaded, name) or name, { kind = "ldb", text = name }) end
        end
    end

    local groups = {}
    for addon, entries in pairs(byAddon) do
        table.sort(entries, function(a, b) return a.kind .. tostring(a.text) < b.kind .. tostring(b.text) end)
        groups[#groups + 1] = { title = loaded[addon:lower()] and Title(addon) or addon, entries = entries }
    end
    table.sort(groups, function(a, b) return a.title:lower() < b.title:lower() end)
    table.sort(hidden)
    return groups, hidden
end
