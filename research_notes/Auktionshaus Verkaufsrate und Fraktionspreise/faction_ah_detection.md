# Which auction house: detection and per-AH price keys in WoW Forever

Sources checked: Forever UI source clone `Ketho/wow-ui-source-forever` at commit `bebcb6bf` (version.txt `1.60.1.70938`, 2026-11-13); local module `ImprovedForever/ImprovedForever_Auction/`; aux (vanilla) source `shirsig/aux-addon-vanilla` at `6b56d0fe`; fan guide sites (unofficial, partly unverifiable). Auctioneer, TSM and current Auctionator sources were not reachable (see Gaps).

## Does Forever have separate faction AHs plus neutral ones?

### Takeaway
Yes, by all third-party sources: three markets per game mode, Alliance (shared across its capitals), Horde (shared across its capitals), neutral (Booty Bay, Gadgetzan, Everlook, shared among themselves), with 5% cut at faction AHs and 15% at neutral ones. No official Blizzard statement found; no cross-faction AH announced.

### Cited Findings
- "split into three separate markets: Alliance, Horde, and neutral"; "The neutral Auction House is separate from the faction auction houses"; faction listings "shared between its capitals"; the three neutral towns form one neutral market (page dated 2026-11-23) — [wow.gg](https://wow.gg/guides/wow-forever-auction-house-locations)
- Cut 5% faction, 15% neutral; deposit depends on vendor value and duration, refunded on sale, lost on expiry/cancel — [wow.gg](https://wow.gg/guides/wow-forever-auction-house-locations); [warcraftforever.games](https://warcraftforever.games/guides/auction-house)
- Alliance: Stormwind/Ironforge/Darnassus share one AH; Horde: Orgrimmar/Thunder Bluff/Undercity likewise; neutral is the only cross-faction route; "Blizzard has not announced a cross-faction auction house for Forever" (updated 2026-09-19) — [warcraftforever.games](https://warcraftforever.games/guides/auction-house)
- Durations 2/8/24 h — [warcraftforever.games](https://warcraftforever.games/guides/auction-house)
- Extra auctioneers beyond the classic nine: "Auctioneer Quickcoin" (NPC 258878) at a non-permanent trading camp in Redridge Mountains and the Barrens; a Black Market "Madam Swyndle" (263326) in Powderfuse Port with game-supplied listings, no buyout, no player listings — [wow.gg](https://wow.gg/guides/wow-forever-auction-house-locations); Quickcoin locations confirmed (Redridge x2, Barrens) but no market/faction stated — [Wowhead Forever NPC 258878](https://www.wowhead.com/forever/npc=258878)
- One guide claims the client names the neutral house "Blackwater Auction House" — [ConquestCapped](https://conquestcapped.com/guides/wow-forever/wow-forever-auction-house/), [wowfah](https://wowfah.com/guides/blackwater-auction-house-wow-forever) (unverified; localized text anyway, unusable for detection)
- Search summary of further fan pages: neutral is the only link between factions (in-game test 2026-11-16 claimed) — [ahledger](https://ahledger.com/guides/neutral-auction-house), [wowfah](https://wowfah.com/guides/wow-forever-auction-house-guide)
- Classic Era reference: neutral AHs at Booty Bay, Gadgetzan, Everlook with 15% cut — [warcraft.wiki.gg Auction House](https://warcraft.wiki.gg/wiki/Neutral_Auction_House)

### Inferences
- A store keyed only by realm (what `Auction.lua` does now: `store.realms[realm].items[...]`, lines 116-193) mixes three independent price pools; neutral prices are usually higher (15% cut, smaller market) and would distort faction medians.
- The 5%/15% cut difference also matters for the module's profit receipt (`AuctionSellClassic.lua` ~805), so the sell screen needs the AH type too, not just the store.
- Trading-camp auctioneer (Quickcoin) market is unknown: it could be a faction pool, the neutral pool, or its own. Unknown auctioneers must fall back to a safe default.

### Gaps
- No Blizzard/official source on Forever's AH structure; all structure facts come from fan sites (some look auto-generated). Verify in game: post a cheap item at a faction AH, look for it at a neutral AH.
- Which market Quickcoin (258878) serves, and its cut.

## Which auction API does Forever use?

### Takeaway
The modern `C_AuctionHouse` API (Blizzard_AuctionHouseUI, commodities, `ReplicateItems`), not the 1.12 `AuctionFrame`/`QueryAuctionItems`. There is no API in it that names the AH or its type.

### Cited Findings
- `Blizzard_AuctionHouseUI` is the only auction UI addon in the source; its toc loads `Shared\`, `[Family]` and a game-specific `Camelot\Blizzard_AuctionData.lua` (`[AllowLoadGameType camelot]`) — [Blizzard_AuctionHouseUI.toc](https://github.com/Ketho/wow-ui-source-forever/blob/master/Interface/AddOns/Blizzard_AuctionHouseUI/Blizzard_AuctionHouseUI.toc)
- `AuctionHouseDocumentation.lua` lists only `C_AuctionHouse` functions (`CalculateItemDeposit`, `CalculateCommodityDeposit`, `ReplicateItems`, `GetReplicateItemInfo`, `PostItem`, `PostCommodity`, …); none returns an AH id, faction, cut or deposit rate. Enums: SortOrder, Error, ExtraColumn, Filter, Notification, TimeLeftBand, FilterCategory, AuctionStatus, ItemCommodityStatus — no AH-type enum — [AuctionHouseDocumentation.lua](https://github.com/Ketho/wow-ui-source-forever/blob/master/Interface/AddOns/Blizzard_APIDocumentationGenerated/AuctionHouseDocumentation.lua)
- `AUCTION_HOUSE_SHOW` has no payload (`SynchronousEvent = true`, no `Payload`) — same file, line ~1237
- No hit for "neutral", "faction", "DepositRate", "cut" in `Blizzard_AuctionHouseUI` or the AH API docs (grep of the clone)
- `QueryAuctionItems`, `GetAuctionItemInfo`, `GetAuctionHouseDepositRate` appear nowhere in the Forever source (grep of the clone)
- The local module already uses `C_AuctionHouse` (`Auction.lua:15`, `AuctionSellClassic.lua:28`, `CalculateItemDeposit`/`CalculateCommodityDeposit` at ~664-668) — local code, `ImprovedForever_Auction/`

### Inferences
- The deposit rate is not exposed as a number, but `C_AuctionHouse.CalculateItemDeposit(loc, duration, qty)` is server-side and should already reflect the AH's rate. Comparing it to the item's vendor price could reveal the AH type — but Classic's faction/neutral deposit rates differ (aux uses 5% vs 25% of vendor price, see below), and Forever's exact deposit formula is not published (wow.gg gives no percentage). Needs an in-game probe before relying on it.

### Gaps
- Forever's deposit formula/rates per AH type (only "depends on vendor value and duration" found).
- Whether `CalculateItemDeposit` differs between faction and neutral AH in Forever (in-game test).

## Detecting the AH type language-independently

### Takeaway
Best: `UnitFactionGroup("npc")` on `AUCTION_HOUSE_SHOW` (nil/neutral auctioneer = neutral AH; else "Alliance"/"Horde", non-localized tokens), as aux does; backed by an auctioneer creature-ID table from `UnitGUID("npc")`. Avoid zone/subzone text. Map ID works as a coarse check but is unverified for Forever.

### Cited Findings
- aux (vanilla) decides the deposit rate from the auctioneer's faction: `local deposit_factor = UnitFactionGroup'npc' and .05 or .25` (`tabs/post/core.lua:364`) — i.e. a neutral auctioneer returns no faction group in 1.12 — [aux-addon-vanilla](https://github.com/shirsig/aux-addon-vanilla/blob/master/tabs/post/core.lua)
- `UnitFactionGroup` returns the English tokens "Alliance"/"Horde"/"Neutral" (first return) plus a localized name (second return) — [warcraft.wiki.gg API_UnitFactionGroup](https://warcraft.wiki.gg/wiki/API_UnitFactionGroup)
- Auctioneer NPC IDs as given for Forever (one per city): Stormwind Auctioneer Fitch 8719, Ironforge Lympkin 9859, Darnassus Golothas 8723, Orgrimmar Wabang 8724, Thunder Bluff Stampi 8674, Undercity Leeka 8672, Booty Bay Kresky 9858, Gadgetzan Beardo 8661, Everlook Grizzlin 9857; trading camp Quickcoin 258878 — [wow.gg](https://wow.gg/guides/wow-forever-auction-house-locations)
- Classic: Booty Bay has several auctioneers (Graves, Kresky, O'reely), Gadgetzan Beardo, Everlook Grizzlin — [warcraft.wiki.gg Auctioneer](https://warcraft.wiki.gg/wiki/Auctioneer); Auctioneer Graves is NPC 15677 — [Wowhead Classic](https://www.wowhead.com/classic/cn/npc=15677)
- Project rule: German client, recognise by IDs/names of frames, never by labels — project `CLAUDE.md`

### Inferences
Options, best first:
1. **`UnitFactionGroup("npc")` at `AUCTION_HOUSE_SHOW`.** Pro: one line, no table, covers every auctioneer incl. new ones (Quickcoin) and all cities' extra auctioneers; locale-free tokens. Con: behaviour in Forever unverified (Classic Era goblin NPCs may return nil or "Neutral" — treat both as neutral); fails if the AH is opened without an "npc" unit (none known in Forever; check `UnitExists("npc")`). Gives the faction of the auctioneer, which equals the market at the nine classic AHs; for Quickcoin unknown.
2. **Creature ID from `UnitGUID("npc")`** (`select(6, strsplit("-", guid))`, Creature GUID field 6). Pro: exact, locale-free, can map special auctioneers to their own key. Con: needs a complete ID table; sources list only one ID per city while cities have several auctioneers (Booty Bay has three, Stormwind/Orgrimmar several in Classic) — IDs above are fan-sourced and unverified against Wowhead Forever. Use as an override table on top of option 1, not alone.
3. **`C_Map.GetBestMapForUnit("player")`** → zone uiMapID. Pro: locale-free. Con: in Classic Era the towns Booty Bay/Gadgetzan/Everlook have no own uiMap (likely returns Stranglethorn/Tanaris/Winterspring), which still works because no faction AH exists in those zones; but Quickcoin's zones (Redridge, Barrens) give no answer, and Forever's map IDs are unverified. Inferred from Classic Era, not checked.
4. **Deposit/cut probe via `CalculateItemDeposit`.** Pro: measures the real economic difference. Con: rate unknown for Forever, needs an item with a vendor price in the bag; fragile.
5. **`GetRealZoneText`/`GetSubZoneText`/`GetMinimapZoneText`.** Localized ("Beutebucht"); rejected by project rule.
- Player faction alone (`UnitFactionGroup("player")`) is wrong at neutral AHs and is what aux uses for its store key (see next section).

### Gaps
- What `UnitFactionGroup("npc")` returns for Forever's neutral auctioneers (nil vs "Neutral") and for Quickcoin — one in-game print at each answers it.
- Full list of auctioneer creature IDs per city for Forever (Wowhead Forever pages not fetched per NPC; only 258878 checked).
- Forever uiMapIDs for the neutral towns.

## How existing addons key data per AH

### Takeaway
aux keys by `realm|playerFaction` and ignores the neutral AH for storage (it only uses the auctioneer's faction for the deposit). Auctioneer, TSM and current Auctionator code could not be read here.

### Cited Findings
- aux: `local key = format('%s|%s', GetCVar'realmName', UnitFactionGroup'player')`, with a hard-coded override `if GetCVar'realmName' == 'Nordanaar' then key = format('%s|%s', GetCVar'realmName', 'Horde') end` (a private server whose AH is merged across factions), stored in `aux.faction[key]` (`aux-addon.lua:94-99`) — [aux-addon-vanilla](https://github.com/shirsig/aux-addon-vanilla/blob/master/aux-addon.lua)
- Local module keys by realm only: `GetNormalizedRealmName()`, falling back to the last known realm when the client returns an empty name (`Auction.lua:157-193`) — local code

### Inferences
- aux's player-faction key shows the common shortcut and its flaw: neutral scans pollute the faction pool. A key of `realm .. "-" .. ahType` with `ahType ∈ {"Alliance","Horde","Neutral"}` (Auctioneer-style "Realm-Faction") stores each fact once per market and fits the existing `store.realms[...]` shape: either nest (`realms[realm].ah[type].items`) or flatten the key. Existing data was scanned at whatever AH the user used; it cannot be split after the fact, so it would be adopted into the player's faction key (like the existing `Adopt` for unnamed buckets).
- Auctioneer's known convention (from memory, not verified here): serverKey "Realm-Alliance"/"Realm-Horde"/"Realm-Neutral". Treat as unverified.

### Gaps
- Auctioneer (Norganna) source: no public GitHub repo found via search; not quoted.
- TSM: closed/obfuscated distribution; not checked.
- Current Auctionator (plusmouse): main repo not found on GitHub under the tried names (`TheMouseNest/Auctionator`, `Auctionator/Auctionator` not cloneable; `plusmouse` lists only side projects); not quoted.

## Connected realms / cross-realm AH

### Takeaway
No evidence of connected realms or cross-realm AH in Forever; markets are per game mode (Normal/PvP/RP/RP-PvP) and region. Realm name remains the outer key.

### Cited Findings
- No cross-realm trading described; each game mode (Normal/PvE, PvP, RP, RP-PvP) has its own economy; "Markets in different regions are also separate"; Hardcore "not yet available as of November 21, 2026" — [wow.gg](https://wow.gg/guides/wow-forever-auction-house-locations)
- Beta scans came from one realm ("Classic Beta PvP 2"); connected realms not mentioned — [warcraftforever.games](https://warcraftforever.games/guides/auction-house)
- `GetAutoCompleteRealms` lists realms connected to the player's realm (retail API) — [warcraft.wiki.gg](https://warcraft.wiki.gg/wiki/API_GetAutoCompleteRealms)

### Inferences
- If Forever ever connects realms, keying by realm name splits one market into several; `GetAutoCompleteRealms()` (if present in Forever, unchecked) could pick a stable root (e.g. first sorted name). Not needed now.

### Gaps
- Whether a Forever "realm" maps 1:1 to a game mode, and whether `GetAutoCompleteRealms` exists/returns anything in Forever; the module already sees `GetNormalizedRealmName()` return empty at times (`Auction.lua:168-188`).
