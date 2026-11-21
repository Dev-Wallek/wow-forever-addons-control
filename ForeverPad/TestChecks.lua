-- What the test window checks by itself, by test ID: { label, met = fn(run) }.
-- Tests.lua asks each unmet check once a second while its test runs; a check
-- once met stays met for that run. A test with `auto` passes by itself when
-- all its checks are met and nothing was blocked. run.printed holds the
-- lines ImprovedForever printed since the test started.
local _, FP = ...

local function Loaded(name)
    return C_AddOns.IsAddOnLoaded(name)
end

local function On(name)
    return { label = name .. " an", met = function() return Loaded(name) end }
end

local function Off(name)
    return { label = name .. " aus", met = function() return not Loaded(name) end }
end

local TAINT_LOG = { label = "Taint-Log an (/console taintLog 1)", met = function() return GetCVar("taintLog") == "1" end }

local function Printed(label, pattern)
    return {
        label = label,
        met = function(run)
            for _, line in ipairs(run.printed) do
                if line:find(pattern) then return true end
            end
        end,
    }
end

local SCAN_DONE = Printed("Scan fertig („auction scan done“)", "auction scan done")

-- An item ImprovedForever_Auction has a price for on this realm
local function PricedItem()
    local store = ImprovedForeverAuctionDB and ImprovedForeverAuctionDB.realms
    local realm = store and store[GetNormalizedRealmName() or GetRealmName()]
    return realm and next(realm.items or {})
end

local function Price(itemID)
    local auction = ImprovedForever and ImprovedForever.Auction
    if auction and auction.Price then return auction.Price(itemID) end
end

local XBAGS = { Off("Baganator"), Off("Syndicator"), Off("ImprovedForever_Baganator"), On("XBags"),
    On("ImprovedForever_Junk"), TAINT_LOG }

local CHECKS = {
    [86] = { Off("Auctionator"), SCAN_DONE },
    [87] = { On("Auctionator"), SCAN_DONE },
    [88] = {
        auto = true,
        {
            label = "Price gibt für ein Item mit Preis „improvedforever“",
            met = function()
                local itemID = PricedItem()
                return itemID ~= nil and select(3, Price(itemID)) == "improvedforever"
            end,
        },
        { label = "Price gibt für ein unbekanntes Item nichts", met = function() return Price(1) == nil end },
    },
    [69] = { TAINT_LOG },
    [72] = { On("BagSync") },
    [90] = {
        {
            label = "Ein Wheel der Art „Cancel buffs“ ist angelegt",
            met = function()
                local wheels = ImprovedForever and ImprovedForever.MyWheels
                return wheels ~= nil and wheels.HasKind("cancel")
            end,
        },
    },
    [92] = {
        TAINT_LOG,
        {
            label = "Eckig an",
            met = function(run)
                local minimap = ImprovedForever and ImprovedForever.Minimap
                run.wasSquare = run.wasSquare or (minimap ~= nil and minimap.Settings().square
                    and GetMinimapShape() == "SQUARE")
                return run.wasSquare
            end,
        },
        {
            label = "Danach wieder rund",
            met = function(run)
                return run.wasSquare and GetMinimapShape() == "ROUND"
            end,
        },
    },
    [93] = { TAINT_LOG },
}
for id = 74, 80 do CHECKS[id] = XBAGS end

function FP.TestChecks(id)
    return CHECKS[id] or {}
end
