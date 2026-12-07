# Multi-AH tooltip display, in-AH "other houses" display, and audit of ImprovedForever_Auction

Paths below are relative to `ImprovedForever/ImprovedForever_Auction/` (working tree is on branch `test/all`, HEAD 529e4e8). Local code is cited as `file:line`; local files are primary sources and need no URL.

## What does ImprovedForever_Auction store today, where is it keyed, and how does it hook tooltips?

### Takeaway
One SavedVariable `ImprovedForeverAuctionDB`, keyed only by realm name (`GetNormalizedRealmName()`), never by faction or by auction house; per item one packed string per day `"lowest:now:qty[:f]"`. The tooltip hook is `TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, ...)` adding up to 4 `AddDoubleLine`s. Alliance, Horde and Neutral prices seen by the same account on the same realm all land in the same bucket and overwrite each other per day.

### Cited Findings
- SavedVariable: `## SavedVariables: ImprovedForeverAuctionDB` (account-wide, no per-character SV) — `ImprovedForever_Auction.toc:13`.
- Layout comment: `realms[realm].items[itemID][day] = "lowest:now:quantity" (":f": few listed)`, day = `floor(time()/86400)` — `Auction.lua:116-122`.
- Realm key = `GetNormalizedRealmName()`; when empty, falls back to `store.lastRealm` or the newest-scanned realm, else `"?"`; unnamed buckets `""`/`"?"` are merged into the named one (`Adopt`) — `Auction.lua:124-193`.
- Per-realm fields besides `items`: `scannedAt`, `replicateAt` (full-scan throttle, 15 min), `myPrices[itemID]` (last hand-set price), `belowVendor[itemID] = {units, lowest, each, count}`, `bargains[itemID] = {usual, now, kept, listings={{price,count},...}}` — `Auction.lua:149-150, 435-440, 497-510, 543-553, 588-603, 745-756`.
- Write path: `A.Record(itemID, lowest, now, qty, few)` overwrites today's entry ("the day's last whole view"); `"-"` = searched today, none listed — `Auction.lua:195-218`.
- "now" = robust market estimate (TSM-AuctionDB-like: MAD outlier cut, cheapest 30% window, 1.5 SD trim; under 3 listings or 10 units → lowest, flagged "few") — `Auction.lua:220-290`.
- Derived values: `A.History` (days in chart window), `A.MarketPrice` (median of daily "now" over `chartDays`=14), `A.TrendText` (latest vs median of earlier days, ±5% = steady, ≥4 days needed), `A.UnitNet` (market × (1−cut)), `A.Latest`, `A.Price(itemID)` → `now, usual, daysSince` for other modules — `Auction.lua:299-368`.
- Retention: `keepDays = 30`, pruned at login — `Auction.lua:40, 371-382, 837`.
- Scan sources: full scan `C_AuctionHouse.ReplicateItems` on `AUCTION_HOUSE_SHOW` (setting `scan`), read 2000 entries/frame via `GetReplicateItemInfo` (buyout/count → unit price); another addon's full scan is also read when none in 15 min; single-item searches (`SendSearchQuery` / `SendSellSearchQuery`) from Buy/Sell tabs also call `A.Record` — `Auction.lua:430-631, 633-743, 903-939`.
- AH cut hard-coded `AH_CUT = 0.05` — `Auction.lua:19`. (Neutral houses in Classic take 15%, see next section, so `UnitNet`, `Floor` and "sells better here" are off at a neutral house.)
- Tooltip hook: `TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, ...)` wrapped in `pcall`; only `GameTooltip` and `ItemRefTooltip`; skips secret values — `Auction.lua:843-882`.
- Tooltip lines (all `AddDoubleLine`, left colour 0.79/0.64/0.35): "Auction: usually [×N]", "Auction: lately" (trend), "Auction: now … (N days ago)" (only when ≠ lowest and not few), "Auction: lowest … (few listed)" or "none listed"; bag stacks show stack total with unit price in grey brackets (stack from `C_Container.GetContainerItemInfo` of the tooltip owner) — `Auction.lua:840-876`.
- Money formatting: `A.Money` with `|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:2:0|t` etc. — `Auction.lua:75-100`. Age formatting: `A.Ago(time)` → "N min ago" / "N h ago" / "N days ago" — `Auction.lua:392-399`; tooltip age uses day difference "(yesterday)" / "(N days ago)" — `Auction.lua:870-871`.
- No modifier-key expansion in the tooltip; no faction or house dimension anywhere (`grep faction|Neutral|Horde|Alliance` over the module: no hits).
- Price chart: `IF.AuctionChart.New(parent, label)`, `chart:Draw({itemID, lowestNow, price, searching})`; draws daily "now" line, usual-price line, daily-lowest dots, today's lowest, a dashed own price; data from `A.History` / `A.MarketPrice` — `AuctionChart.lua:1-7, 111, 146`. Used by Sell (`AuctionSellClassic.lua:422`, label "Yours") and Buy detail (`AuctionBuyClassic.lua:767-770`, label "Pay", height 140).
- Buy list rows: lowest price, quantity, trend, deal badges (`Deal()`: lowest vs usual ±5%) — `AuctionBuyClassic.lua:1089-1097, 1850-1870`. Buy detail info line: "Lowest X · now Y · usually Z · a vendor sells it for W" joined with "   ·   " — `AuctionBuyClassic.lua:1942-1960`. Sell info line: "Lowest X · usually Y" — `AuctionSellClassic.lua:789-799`. Buy tab header shows "scanned <A.Ago>" — `AuctionBuyClassic.lua:1894`.
- Buy versions tooltip (gear): `AddLine("Listed: N versions")` + `AddDoubleLine(" ", price (count))` per version, capped at `MAX_VERSIONS` — `AuctionBuyClassic.lua:1215-1235`.
- Gamepad tooltip control already present: our window follows the game's CVar `GamepadDisableTooltips`; R3 click toggles it, R3 hold opens the Wiki — `AuctionBuyClassic.lua:1308-1316, 2497-2500`.
- Real SavedVariables (user's account, file dated 26 Nov): 1,926,256 bytes, 239,362 lines; two realm buckets `""` (lines 4–~21759) and `"CAMWOWEU4Realm1PvE"` (21761–239359). Inside the named realm, `bargains` spans lines 21778–203570 (~76% of the file), `belowVendor` 203570–204376, `items` 204376–239359. Day strings in the file have four numeric fields (`"1180:1181:9:1186"`), i.e. an older format (plan S-69's `buy5` field) than the current `Unpack` (4th field = `"f"`) — read from `WTF/Account/1185442096#1/SavedVariables/ImprovedForever_Auction.lua`.
- Plan S-69 describes `lowest:market:qty:buy5` and `Price` returning `buy5`; the working tree has neither (current `A.Price` returns `now`) — `ImprovedForever/plans/auction-skillup-prices.md` vs `Auction.lua:198-204, 360-368`.

### Inferences
- Adding houses means one new key level between realm and item. Simplest compatible shape: `realms[realm].houses[house].items[...]` with `house ∈ {"A","H","N"}`, migrating today's `items` into the player's faction house (the account cannot tell which house old data came from; neutral data mixed in is unrecoverable).
- The biggest storage cost today is `bargains` (full listing lists per item), not prices. Tripling it per house would roughly triple the file; storing bargains only for the house currently open (transient, not saved) or capping listings would save more than any price-string tweak.
- The legacy 4-field day strings are parsed by current `Unpack` as `few = (field4 == "f")` → false, so they still read correctly; the stale 4th field is wasted bytes until pruned after 30 days.

### Gaps
- Not checked in game which realm name `GetNormalizedRealmName()` returns at a neutral AH vs faction AH (same realm; the name is the realm, not the house).

## How do established addons render compact multi-source price lines, modifier expansion, faction icons and age?

### Takeaway
Forever already has a port of OribosExchange that keeps separate prices for every Forever house (rulesets × Alliance/Horde/Neutral) but shows only the player's house in the tooltip, one `AddDoubleLine` per source, a coloured "As of X ago" line and Shift for stack totals. Commercial Forever price addons (HammerPrice, LifeOnAzeroth) offer per-line toggles and "show only while Shift held". No surveyed addon puts several houses on one line; that would be our own design.

### Cited Findings
- WoW Forever has separate auction houses per ruleset and faction: OribosExchange-Forever ships "Separate prices for every Forever auction house: PvP, Normal, Roleplay, Roleplay PvP × Alliance, Horde, Neutral" — [OribosExchange-Forever README](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/OribosExchange/README.md).
- It picks the house "from the realm ID (or the realm-name ruleset) and the player's faction"; data comes from Blizzard's Forever auction API, hourly, as the "4-day median of the daily lowest listings" plus a region median — [README](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/OribosExchange/README.md).
- Its tooltip (via LibExtraTip): a blank line, then "As of %s ago:" coloured by age tier (green ≤3 h, yellow ≤24 h, orange ≤3 d, red beyond), then `AddDoubleLine(realmName, coins)` and `AddDoubleLine(regionName, coins)`, then "Last seen %s ago" when `days > 1`; Shift multiplies by stack size and marks the label "xN"; the line updates on Shift press without re-hover — [OribosExchange.lua](https://raw.githubusercontent.com/ZiiMs/OribosExchange-Forever/main/OribosExchange/OribosExchange.lua) (lines 425-500), [README](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/OribosExchange/README.md).
- Its data per item is a packed binary string (price size byte, region price, `days` byte where 251 = ">250 days", 252 = "sold by vendors", market price), scaled by `priceScale` — [OribosExchange.lua](https://raw.githubusercontent.com/ZiiMs/OribosExchange-Forever/main/OribosExchange/OribosExchange.lua) (lines 18-32, 359-375).
- Coins via `C_CurrencyInfo.GetCoinTextureString` "so only the used coins are shown" — [README](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/OribosExchange/README.md).
- BootyBayBroker Bag Check (Forever flavour) prices "each item … at your faction's auction house and at the Blackwater neutral house side by side" (web tool, not a tooltip) — [CurseForge: BootyBayBroker Bag Check](https://www.curseforge.com/wow/addons/bootybaybroker-companion).
- HammerPrice (Forever): tooltip sections (Auction house, Ledger, Crafting, Vendor/disenchant, Inventory) reorderable, each line toggleable; "Holding Shift shows the values for the whole stack"; tooltips "can show nothing until Shift is held"; Ledger shows each item's "sell rate" — [CurseForge: HammerPrice](https://www.curseforge.com/wow/addons/hammerprice).
- LifeOnAzeroth: Market adds "a couple of lines" (typical price, stack price, "how many sell per day"); user picks which lines and order; Market "opens on your own ruleset and faction, and every other house is one click away" — [CurseForge: LifeOnAzeroth Market](https://www.curseforge.com/wow/addons/lifeonazeroth-market).
- aux (Classic): one `AddLine` per value ("Value:", "Today:" with % of historical, "Vendor:", "Disenchant:"), each behind a setting; Shift = stack quantity; `GetCoinTextureString` when `money_icons` is on — [aux core/tooltip.lua](https://raw.githubusercontent.com/shirsig/aux-addon/master/core/tooltip.lua).
- aux keys price history per `GetRealmName() .. '|' .. UnitFactionGroup('player')` (`aux.faction[key]`) and stores each item as one delimited string: `next_push#daily_min_buyout#value@time;value@time;…` (11 daily points) — [aux-addon.lua](https://raw.githubusercontent.com/shirsig/aux-addon/master/aux-addon.lua) (lines 92-94), [core/history.lua](https://raw.githubusercontent.com/shirsig/aux-addon/master/core/history.lua) (lines 7, 98-105).
- TSM value sources for sale rate: `DBRegionSaleRate` (0.4 = sells 40% of postings), `DBRegionSoldPerDay`, personal `SaleRate` from Accounting — [TSM: Which Value Sources can I use](https://support.tradeskillmaster.com/custom-strings/which-value-sources-can-i-use-and-what-do-they-mean).
- Escape sequences: `|Tpath:height[:width[:offsetX:offsetY[:texW:texH:l:r:t:b[:r:g:b]]]]|t` (path or FileDataID) and `|A:atlas:height:width[:offsetX:offsetY[:r:g:b]]|a` — [warcraft.wiki.gg: UI escape sequences](https://warcraft.wiki.gg/wiki/UI_escape_sequences). The page does not state which clients support `|A`.
- Neutral houses: Booty Bay, Gadgetzan, Everlook; Classic cut 5% faction vs 15% neutral, higher deposits — [warcraft.wiki.gg: Auction House](https://warcraft.wiki.gg/wiki/Neutral_Auction_House) (via search summary; not fetched in full).
- Faction atlases already used by our own code with a runtime existence check: `AllianceSymbol`, `HordeSymbol`, `poi-town`, `CrossedFlags` through `IF.HasAtlas(name)` — `ImprovedForever_Immersion/ZoneBanner.lua:64-84`.
- Forever's `C_AuctionHouse` (149 documented names) has no function for house type, faction or cut; only `SupportsCopperValues`, deposit calculators, etc. — [Forever AuctionHouseDocumentation.lua](https://raw.githubusercontent.com/Ketho/wow-ui-source-forever/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/AuctionHouseDocumentation.lua).

### Inferences
- A one-line multi-house row fits `AddDoubleLine`: left "Auction" label, right `|A:AllianceSymbol:12:12|a 1g20  |A:HordeSymbol:12:12|a 1g05  N 98s`, the player's current/own house first or highlighted, missing houses omitted. With coin icons each price costs ~3 textures; for three houses, a compact text money form ("1g20s") or `GetCoinTextureString` with only used coins keeps the line under tooltip width.
- Age compactness options seen: a single header age line (OE) vs per-value "(N days ago)" (ours). For several houses with different ages, grey or dim a stale house's price and add a short suffix ("3d") rather than a separate line.
- `IF.HasAtlas` lets the code fall back to coloured letters (A/H/N) when an atlas is missing on Forever, so icon choice can be verified at runtime instead of assumed.

### Gaps
- Auctionator's and TSM's tooltip source could not be read: `github.com/Auctionator/Auctionator` returned 404 / API "Not Found" in this session; TSM is closed source. Their exact tooltip layouts are not cited here.
- Auctioneer's tooltip code not examined (time budget).
- Not verified in a Forever client: `AllianceSymbol` / `HordeSymbol` atlas presence (code only checks at runtime), `Interface\TargetingFrame\UI-PVP-Alliance` / `UI-PVP-Horde` textures (64×64 with padding, need texcoords), any neutral/goblin icon. Forever's UI source repo holds code, not art, so atlas names cannot be confirmed from it.
- "Blackwater" as the neutral house's name on Forever comes only from the BootyBayBroker page; not confirmed elsewhere.
- Neutral cut on Forever (15% like Classic?) not confirmed; no API returns it.

## Gamepad context: how can detail expansion work without hovering Shift?

### Takeaway
Two working routes exist in our codebase already: Forever's emulated modifiers (`GamePadEmulateShift/Ctrl/Alt` CVars map a held pad button to a modifier, so `IsShiftKeyDown()` works) and our own R3 toggle of `GamepadDisableTooltips` in the auction window. A setting ("tooltip: compact / all houses") is the robust default since the user's emulated-Shift binding is unknown.

### Cited Findings
- Our core reads `GamePadEmulateShift`, `GamePadEmulateCtrl`, `GamePadEmulateAlt` to know which held pad button acts as a modifier (`B.ModifierOf`) — `ImprovedForever/Binds.lua:159-168`; same in `ImprovedForever_Immersion/NpcDialog.lua:1736-1739` (LT/RT checked against the three CVars, `IsShiftKeyDown` etc.).
- User's config: `SET GamePadEmulateCtrl "none"`; no `GamePadEmulateShift` line in `Config.wtf`/`config-cache.wtf` (so the client default applies, value unknown) — read from `WTF/Config.wtf`.
- Forever's frame manager resets modifiers when it focuses a frame (`GamepadMode.ResetModifiers()`), and turns hover events off while the UI has focus (`C_GamePad.SetAllowHoverEventsWithFreeLook(not isUIFocused)`) — [Forever FrameControlsManager.lua](https://raw.githubusercontent.com/Ketho/wow-ui-source-forever/forever/Interface/AddOns/Blizzard_GamepadSharedUtility/FrameControlsManager.lua) (lines ~96-98, 897-901).
- Our auction window: tooltips follow CVar `GamepadDisableTooltips`, R3 click toggles it, mouse always shows them — `AuctionBuyClassic.lua:1308-1316, 2497-2500`.
- OE refreshes its tooltip when Shift is pressed or released without re-hovering (pattern to copy: `MODIFIER_STATE_CHANGED` → re-set the tooltip) — [README](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/OribosExchange/README.md). Our BindEditor registers `MODIFIER_STATE_CHANGED` already — `ImprovedForever/BindEditor.lua:571-572`.

### Inferences
- Design: compact line always; expanded block (per-house usual/now/lowest/age/sale rate) when `IsShiftKeyDown()` (covers keyboard and emulated pad Shift) or when a setting forces it. Inside our auction window, an existing button (e.g. R3 click cycling off → compact → full) avoids depending on emulated modifiers.
- Do not add a new pad binding for this through Forever's frame manager (taint rules in project CLAUDE.md); a setting plus `IsShiftKeyDown()` needs no binding.

### Gaps
- Forever's default value of `GamePadEmulateShift` (and whether Forever's gamepad UI repurposes the trigger) was not found in the source fetched.

## Storage: compact per-house per-item layout with timestamp and sale-rate stats

### Takeaway
Keep the module's proven shape (one packed string per item per day) and add the house as a table level, not as a per-row field: `realms[realm].houses[h].items[itemID][day] = "lowest:now:qty[:f]"`. Sale-rate counters belong in the same day string (or a parallel per-house table) so each fact is stored once; transient lists (bargains) should not be persisted per house.

### Cited Findings
- Current per-day packed strings and 30-day retention — `Auction.lua:116-122, 201-212, 371-382`.
- aux: one string per item per faction key with `#`/`;`/`@` delimiters, 11 daily points — [aux core/history.lua](https://raw.githubusercontent.com/shirsig/aux-addon/master/core/history.lua).
- OE: binary-packed strings per item (variable price width, a `days` byte) for compactness of a large shipped dataset — [OribosExchange.lua](https://raw.githubusercontent.com/ZiiMs/OribosExchange-Forever/main/OribosExchange/OribosExchange.lua) (lines 359-375).
- Measured: today's SV is 1.93 MB, ~76% of its lines are `bargains` listing tables, prices (`items`) ~15% — from the user's `ImprovedForever_Auction.lua` (line ranges above).

### Inferences
- Option A (recommended, smallest change): `houses = { A = {items, scannedAt, replicateAt, myPrices?}, H = {...}, N = {...} }` per realm. Each house's days stored once; readers (`A.History`, `A.Latest`, `A.MarketPrice`, tooltip) take a house argument defaulting to the current/own one. `myPrices` likely per house (neutral cut differs). `replicateAt` per house only if the 15-minute throttle is per house (unknown).
- Option B: one string per item across houses, `items[itemID][day] = "A:lowest:now:qty|H:…|N:…"`. Saves the three table headers but every write must parse and rebuild the other houses' parts, and a house never visited still costs separators. Not worth it.
- Option C: per item a single rolling string (aux-style) instead of a day-keyed table: saves the Lua table overhead per item (~16k item-days currently), at the cost of rewriting the string on each record. Measure before choosing.
- Sale-rate (whatever method the sale-rate notes choose) is per house per day; append it as fields to the same day string (`lowest:now:qty:sold:posted`), so no second key structure.
- Size control: drop `bargains`/`belowVendor` from SavedVariables (rebuild on next scan) or keep them only for the last-opened house; this outweighs any price-layout tweak.

### Gaps
- No measurement of the Lua SV size for the three options; realistic volume would need a stub run on the user's file.

## Staleness and the in-AH "other houses" display

### Takeaway
Show age per house compactly ("3d", greyed when stale) and, inside our Buy/Sell screens, add one line under the chart/info line listing the other houses' usual prices with age, plus optional faint lines in the chart.

### Cited Findings
- OE: age as one coloured header line with tier colours (green/yellow/orange/red) and "Last seen N ago" — [OribosExchange.lua](https://raw.githubusercontent.com/ZiiMs/OribosExchange-Forever/main/OribosExchange/OribosExchange.lua) (lines 425-500).
- Ours: per-line "(yesterday)" / "(N days ago)" in tooltip; "scanned N min ago" in the Buy header — `Auction.lua:870-875`, `AuctionBuyClassic.lua:1894`.
- Buy detail info line (`dInfo`) and Sell info line (`left.info`) are single text lines joined by "   ·   " — `AuctionBuyClassic.lua:1942-1960`, `AuctionSellClassic.lua:789-799`; the chart takes one item and draws one house's series — `AuctionChart.lua:1-7, 111, 146`.
- LifeOnAzeroth's Market window puts other houses "one click away" rather than in-line — [CurseForge: LifeOnAzeroth Market](https://www.curseforge.com/wow/addons/lifeonazeroth-market).

### Inferences
- In-AH option 1 (cheapest): second info line under `dInfo` / `left.info`: "Elsewhere: [H] usually 1g05 (2d) · [N] 98s (5d)", with the delta to the current house in green/red like `Deal()` (`AuctionBuyClassic.lua:1089-1097`).
- In-AH option 2: `chart:Draw` gains an optional `others = { house → color }` drawing each other house's usual price as a thin coloured horizontal line (the chart already draws a "usual" line), keeping the chart readable on a pad screen.
- Option 3: a shoulder/stick toggle switching the chart's house; more code, needs a free pad button in the detail screen.
- Compact age rule: "" for today, "1d"…"Nd", and dim the price when older than e.g. `chartDays`.

### Gaps
- Which pad buttons are free in the Buy detail and Sell screens was not audited.
