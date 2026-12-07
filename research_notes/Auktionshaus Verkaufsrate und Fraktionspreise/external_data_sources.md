# External auction data sources for WoW Forever (prices per house, sales velocity)

Researched 2026-11-28. Earlier notes in this folder (sale_rate_methods.md, faction_ah_detection.md, tooltip_display_and_module.md) were not redone. Main primary sources: the OribosExchange-Forever repo (code, workflow, its own API research doc) and the LifeOnAzeroth-Addon repo (Lua and companion source), both read through raw.githubusercontent.com.

## 1. Does Blizzard's Game Data API expose Forever auction houses?

### Takeaway
Yes, since 2026-11-06, but undocumented: namespace `dynamic-forever-{region}`, path `/data/wow/ruleset/{rulesetId}/auctions/{houseId}` (+ `/commodities`), normal client-credentials OAuth. Houses are region-wide per ruleset × faction (IDs 110-125), not per connected realm and not 2/6/7 like Classic Era. Data refreshes about hourly; listings carry `time_left`, which allows server-side sold estimates by diffing hourly snapshots.

### Cited Findings
- Endpoints, as probed by the OE author with "a normal Battle.net client-credentials token": `POST https://oauth.battle.net/token grant_type=client_credentials`; `GET https://{us,eu,kr,tw}.api.blizzard.com/data/wow/ruleset/index?namespace=dynamic-forever-{region}`; `.../data/wow/ruleset/{rulesetId}/auctions/index`; `.../auctions/{houseId}`; `.../auctions/{houseId}/commodities` — [OE docs/research/forever-auction-api.md](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/docs/research/forever-auction-api.md)
- Blizzard "started serving Forever auctions on 2026-11-06" (stated about NaowhForever's feed) — [same doc](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/docs/research/forever-auction-api.md)
- Rulesets: "1 PvP, 2 Normal, 3 Roleplay, 15 Roleplay PvP (3 and 15 absent in KR/TW). The house index is identical under every ruleset… The ruleset path is only an entry point." — [same doc](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/docs/research/forever-auction-api.md)
- "Every region lists the same fifteen house IDs, 110-125 without 122. 112, 115 and 118 are empty." Mapping: 110 PvP Alliance, 113 PvP Horde, 116 PvP Neutral, 111 Normal Alliance, 114 Normal Horde, 117 Normal Neutral, 119/120/121 Roleplay A/H/N, 123/124/125 Roleplay PvP A/H/N; "confirmed on US, EU and KR" by matching lowest prices of each house's 300 most-listed items — [same doc](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/docs/research/forever-auction-api.md)
- OE's builder fetches every house under ruleset 2 only: `/data/wow/ruleset/2/auctions/${blizzardId}` and `.../commodities`, namespace appended as `?namespace=dynamic-forever-${apiRegion}`, freshness from the `last-modified` header — [tools/forever-data/build.js](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/tools/forever-data/build.js) (lines ~694-735)
- Fields: "`buyout`, `quantity`, `unit_price`, `time_left`. Bid-only listings have no buyout… `bonus_lists` or `context` appear on about 36% of listings" — [OE research doc](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/docs/research/forever-auction-api.md)
- Size: US "15 houses, 93 MB and 5.6 s for all listings plus commodities (30 requests)"; biggest house "142,409 listings, 73,500 commodities, 3,507 unique items, 19 MB"; "roughly 250 MB per full four-region build" — [same doc](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/docs/research/forever-auction-api.md)
- Freshness: "`Last-Modified` was 04:13 UTC when read at 04:41… An hourly build would always take fresh data." — [same doc](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/docs/research/forever-auction-api.md)
- "Blizzard has not documented the Forever auction namespace. The endpoints and the fifteen house IDs were confirmed against live data on 2026-11-10; treat them as best-effort." — [tools/forever-data/README.md](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/tools/forever-data/README.md)
- Web searches for "dynamic-forever" and Forever auction API threads on the Blizzard API forum returned nothing official; only Classic namespaces (`dynamic-classic1x-{region}`, `dynamic-classic-{region}`) and hourly refresh for retail commodities are documented — [Blizzard forum: commodities change 9.2.7](https://us.forums.blizzard.com/en/blizzard/t/immediate-change-to-auction-apis-for-commodities-with-927/31522), [TBC Anniversary auction API thread](https://us.forums.blizzard.com/en/blizzard/t/tbc-classic-anniversary-thunderstrike-auction-api/58703)
- "Blizzard returns current listings, not history." — [tools/forever-data/README.md](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/tools/forever-data/README.md)

### Inferences
- Forever houses are shared across all realms of a ruleset in a region (one Alliance/Horde/Neutral house per ruleset), so "per realm" data is really "per ruleset × faction". Our module's house key should be `region + ruleset + faction(auctioneer)`, not realm name.
- The neutral house is called "Blackwater" in third-party tools (LoA `NS.FACTIONS = { A = "Alliance", H = "Horde", B = "Blackwater" }`, [Core.lua](https://github.com/sanredz/LifeOnAzeroth-Addon/blob/HEAD/LifeOnAzeroth_Market/Core.lua) line 150), consistent with the earlier BootyBayBroker finding.
- With `time_left` buckets per listing and hourly snapshots, a server can tell "gone while time remained" (likely sold or cancelled) from "gone at expiry". This is what LifeOnAzeroth does (section 3).

### Gaps
- Whether listings carry a stable auction `id` (retail's API does; OE's doc does not list it). Not verified; needs one API call with own credentials.
- Exact `time_left` values (retail uses SHORT/MEDIUM/LONG/VERY_LONG) not confirmed for Forever.
- No official Blizzard announcement or docs page found; endpoint stability is unguaranteed.

## 2. OribosExchange-Forever: house mapping, data shipping, freshness, licence

### Takeaway
OE is an LGPL-3.0 port by ZiiMs. A GitHub Action, dispatched hourly at :37 UTC by a Railway cron, pulls all Forever houses from Blizzard's API, keeps a rolling 4-day history in an Actions cache, writes per-region Lua data files (`data.{us,eu,kr,tw}.lua`, ~0.7-1.5 MB each), and publishes a new versioned GitHub release. It ships prices only (4-day median of daily lows, region median, days since last seen), with no sales or velocity data.

### Cited Findings
- Repo created 2026-11-06, last push 2026-11-28T11:38Z; licence LGPL-3.0 (GitHub API `spdx_id`). Commits every hour: "Refresh Forever price data (1.3.20261106-forever2.20261128113848)" etc. — [GitHub ZiiMs/OribosExchange-Forever](https://github.com/ZiiMs/OribosExchange-Forever) (commits list read via api.github.com)
- Data files: `OribosExchange/dynamic/data.eu.lua` 1,480,152 B, `data.us.lua` 1,472,967 B, `data.kr.lua` 778,105 B, `data.tw.lua` 736,747 B — repo tree via GitHub API
- Header of data.eu.lua: "WoW Forever (euf) price data from Blizzard's Forever auction data. -- Data as of 2026-11-28T11:22:05.000Z", with `houseGuids` (realm ID → slot 0-11) and `houseByRuleset = { ["Normal"]={["alliance"]=3,["horde"]=4,["neutral"]=5}, ["PvP"]={…0,1,2}, ["Roleplay"]={…6,7,8}, ["Roleplay PvP"]={…9,10,11} }` — [data.eu.lua](https://raw.githubusercontent.com/ZiiMs/OribosExchange-Forever/main/OribosExchange/dynamic/data.eu.lua)
- House selection: "The addon asks for the current realm (`GetRealmID()`), the player's faction (`UnitFactionGroup("player")`) and the realm name (`GetRealmName()`). `houseGuids` maps both the realm ID (e.g. `33134`) and its base ID (e.g. `366`) to the auction house. If the ID is not known… the ruleset is read from the realm name… Only the file for the client's region is used (`GetCurrentRegion()`)." Lua: `exact = houseGuids[id]; if exact == nil then exact = houseGuids[id % 16384] end` — [tools/forever-data/README.md](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/tools/forever-data/README.md), [build.js](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/tools/forever-data/build.js) lines ~913-918
- History: "`history.json` keeps, for each region, house and item, the last four daily lows and the day it was last seen… `market`: the median of the available daily lows (the 4-day median); `days`: days since the item was last seen… `region`: the median across the region's houses." Kept in an `actions/cache` entry, gitignored — [tools/forever-data/README.md](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/tools/forever-data/README.md)
- Builder takes the lowest unit price per item per snapshot (`unit_price`, else `buyout / quantity`) and the daily low is `Math.min` over the day's snapshots — [build.js](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/tools/forever-data/build.js) lines ~711-760
- Workflow: Railway cron dispatches "every hour at :37 UTC"; it commits data, bumps the TOC version to `1.3.20261106-forever2.<UTC timestamp>`, zips and runs `gh release create … --latest`; credentials `BLIZZARD_CLIENT_ID`/`BLIZZARD_CLIENT_SECRET` from repo secrets — [.github/workflows/refresh-data.yml](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/.github/workflows/refresh-data.yml)
- "A refresh fails instead of publishing when any region produces no data or the oldest auction house is over six hours old" — [README.md](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/README.md)
- Distribution: GitHub releases, intended for WowUp ("Add this repository as a GitHub source in WowUp"); "If you also publish to CurseForge/WoWUp, upload that release zip there." — [README.md](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/README.md)
- Public in-game API for other addons: "`OEMarketInfo(itemId, table)` and `OETooltip()`" — [README.md](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/README.md)
- Earlier source was Undermine Exchange ("`--source undermine` keeps the old Undermine Exchange download path as a fallback"; NOTICE still says "Auction-house statistics are provided by Undermine Exchange") — [tools/forever-data/README.md](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/tools/forever-data/README.md), [NOTICE](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/NOTICE)
- Vendor items are not detectable from Blizzard's feed; first run has only one day of history — [tools/forever-data/README.md](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/tools/forever-data/README.md)
- NaowhForever (another Forever addon) has a release feed from the same API (`Tools/build/auction_feed.py` → `NaowhForever_AuctionData/Prices.lua`, tagged "every evening at 20:30 UTC") plus an in-game `C_AuctionHouse.ReplicateItems()` scan "per realm and faction"; "Blizzard allows one full scan every 15 minutes" — as described in [OE research doc](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/docs/research/forever-auction-api.md) (NaowhForever source not read directly)

### Inferences
- OE data is at most ~1-2 h behind the API when the user updates the addon, but in-game it is only as fresh as the user's last addon update + `/reload`/restart; OE has no in-game fetch.
- OE gives no sold-per-day; its `days` ("last seen") is the only activity signal.
- Our module could read OE's prices at runtime via `OEMarketInfo` (optional dependency) instead of bundling data. Only the player's own house is exposed that way per README; other houses' slots exist in the blob but reading them would mean using OE internals (not checked whether `OEMarketInfo` takes a house argument).

### Gaps
- Whether OE is also on CurseForge (README only suggests uploading there).
- `OEMarketInfo` signature/fields not read in detail.

## 3. How HammerPrice, LifeOnAzeroth, BootyBayBroker compute "sells per day"

### Takeaway
LifeOnAzeroth (LoA) is the only one whose method is visible. Its server reads every house hourly (by inference from Blizzard's API) and counts listings that disappeared before running out as "sold" (cancels included). The addon turns that into sold per day over the last 3 days, and a 7-day sell rate split by price band. HammerPrice uses crowd-sourced player scans through its desktop app, method undisclosed. BootyBayBroker discloses nothing. Undermine Exchange's public API offers no sales estimates.

### Cited Findings
- LoA: "Every auction house in every region is read once an hour"; companion app because "Addons can't go online"; app "only talks to lifeonazeroth.com"; data goes into a "Life on Azeroth: Data" addon, loaded with `/reload` — [LoA README](https://github.com/sanredz/LifeOnAzeroth-Addon/blob/HEAD/README.md). Companion's API base: `https://forever-live.sanredz.workers.dev/v1` — [companion/Sync.cs](https://github.com/sanredz/LifeOnAzeroth-Addon/blob/HEAD/companion/Sync.cs) line 35
- LoA site "About the numbers": "Everything comes from what the game already shows in public."; "Every auction house in every region, read about once an hour. Prices are typical prices, the middle of what is listed"; "When an auction disappears it may have sold, expired or been cancelled. The game doesn't say which, so sales are estimates."; "Auctions that disappeared before running out since the last update: most of them sold." — [lifeonazeroth.com](https://lifeonazeroth.com/) (page source, `renderAbout` and bazaar help text)
- LoA sell rate tooltip text: "Finished auctions on this auction house that sold instead of running out, by their price against the typical price in the last hour they were listed. A cancelled auction counts as sold." Shown as "Sell rate, last 7 days", overall and per price step vs typical price — [Core.lua](https://github.com/sanredz/LifeOnAzeroth-Addon/blob/HEAD/LifeOnAzeroth_Market/Core.lua) lines 225-246
- LoA sold per day (`V.flow`): per hourly step within the last 3 days (gaps over 2 h skipped), sold `n = min(sold[i], max(0, qty[i-1] - qty[i]))`, summed and scaled `out / hours * 24`; without server sold counts it falls back to the quantity drop and labels the line "Left the AH per day" instead of "Sold per day" — [Value.lua](https://github.com/sanredz/LifeOnAzeroth-Addon/blob/HEAD/LifeOnAzeroth_Market/Value.lua) lines ~105-140, [Tooltip.lua](https://github.com/sanredz/LifeOnAzeroth-Addon/blob/HEAD/LifeOnAzeroth_Market/Tooltip.lua) lines 57-59
- LoA tooltip line options: `perDay` "Sold per day", `chance` "Sell rate" ("Share of finished auctions that sold, last 7 days") — [Tooltip.lua](https://github.com/sanredz/LifeOnAzeroth-Addon/blob/HEAD/LifeOnAzeroth_Market/Tooltip.lua) lines 16-17
- LoA licence: "All rights reserved… You may not copy, modify, redistribute, sell, or publish the code… in whole or in part, without written permission" — [LICENSE](https://github.com/sanredz/LifeOnAzeroth-Addon/blob/HEAD/LICENSE)
- HammerPrice: full scan "The server allows one full scan per account every 15 minutes"; companion app "uploads scans to the Hammerprice network and downloads other players' prices"; market value = network price or the account's 14-day history; Ledger "Shows each item's sell rate"; no method or Blizzard API mentioned; MIT; owner sidoh10 — [CurseForge: HammerPrice](https://www.curseforge.com/wow/addons/hammerprice)
- BootyBayBroker: items "priced from BootyBayBroker's regional auction data for your realm and faction"; "No auction house scans and no desktop app"; Forever: "your faction's auction house and at the Blackwater neutral house side by side"; MIT; no sales/velocity or method stated — [CurseForge: BootyBayBroker Bag Check](https://www.curseforge.com/wow/addons/bootybaybroker-companion). bootybaybroker.com returned HTTP 403 to fetches.
- Undermine Exchange public API: "for the latest version of World of Warcraft (Retail, not Classic)"; 14-day hourly price/quantity history; snapshots "roughly hourly"; API key via Patreon login, some endpoints paid, 3,000 points/hour; no sales estimates — [undermine.exchange/api.html](https://undermine.exchange/api.html). OE's build.js nonetheless had a working Undermine path for Forever houses (realm-list JSON, per-house binary files) — [build.js](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/tools/forever-data/build.js) lines ~36, 220-510, 1077-1119

### Inferences
- LoA's "disappeared before running out" almost certainly uses the API's `time_left` bucket from the previous snapshot (an auction gone while its bucket said hours remained). Inference: the server code is not public (Cloudflare Worker).
- Accuracy: LoA states only that sales are estimates. Cancels count as sold, so undercut-and-repost churn inflates sold counts. Bucketed `time_left` makes the "expired vs. sold" call fuzzy near the end of the SHORT bucket. Hourly granularity misses list-and-buy within the hour.
- The quantity cap `min(sold, qty drop)` guards against over-counting when relists replace gone listings, but it undercounts when new listings arrive in the same hour.

### Gaps
- LoA server-side algorithm (thresholds, auction identity across snapshots) unknown.
- HammerPrice and BootyBayBroker methods unknown; no docs found.
- No saddlebag-like or TSM-like Forever service with documented methods found.

## 4. Auctioneer (Forever) Auc-Stat-Purchased

### Takeaway
Not installed locally (the AddOns folder holds only ImprovedForever*, Spoken*, ForeverTestPad and a few others). Its source could not be fetched: CurseForge blocks automated downloads (403) and no GitHub mirror was found. Only the description from the earlier notes holds: it infers purchases from auctions that vanish from frequent in-game scans before they could have expired.

### Cited Findings
- Description: "infers purchase prices from items that disappear before they could have expired. It needs frequent auction house scans." Auctioneer (Forever) by crediar, GPLv2 — [CurseForge Auctioneer (Forever)](https://www.curseforge.com/wow/addons/auctioneer-forever) (via the earlier notes; refetch returned 403)
- Local check: `Interface/AddOns` lists AddonSleuth, EzDemonTrainer, ForeverSmartGraphics, ForeverTestPad, ImprovedForever*, SpeedyAutoLoot, SpikeSpotter, Spoken*, WorcOut; no Auctioneer (directory listing, 2026-11-28).

### Inferences
- An in-game Stat-Purchased approach sees only the player's house and only while they scan (max one `ReplicateItems` per 15 min). It cannot match a server that diffs all houses hourly.

### Gaps
- Stat-Purchased source: install the addon (user downloads it from CurseForge) and read `Auc-Stat-Purchased/*.lua` locally.

## 5. Licences: can our open addon reuse this data or pipeline?

### Takeaway
OE's code and pipeline (LGPL-3.0) can be reused or forked with attribution and the same licence for derived files. Its bundled data is generated from Blizzard's API and redistributed by OE, and Blizzard's API terms are what govern it. LoA is all-rights-reserved: no reuse of code or data. HammerPrice/BootyBayBroker addons are MIT, but their data comes from private services with no stated terms. Cleanest route: run our own copy of the OE-style pipeline (own Battle.net client, own scheduled build), or read OE at runtime as an optional dependency.

### Cited Findings
- OE: "Licensed under the GNU Lesser General Public License v3.0… The original addon is also distributed under LGPL-3.0"; "Price data comes from Blizzard's Forever auction API; this project is not affiliated with Blizzard Entertainment." — [OE README](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/README.md), [NOTICE](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/NOTICE)
- LoA: not open source; no copying or redistribution — [LoA LICENSE](https://github.com/sanredz/LifeOnAzeroth-Addon/blob/HEAD/LICENSE)
- HammerPrice MIT ([CurseForge](https://www.curseforge.com/wow/addons/hammerprice)); BootyBayBroker MIT ([CurseForge](https://www.curseforge.com/wow/addons/bootybaybroker-companion)), with data from their own networks/sites.
- Undermine Exchange API: no reuse licence stated, Patreon-keyed, partly paid — [undermine.exchange/api.html](https://undermine.exchange/api.html)
- Credentials needed for an own pipeline: a client from "https://develop.battle.net/access/clients" with client-credentials access — [OE tools/forever-data/README.md](https://github.com/ZiiMs/OribosExchange-Forever/blob/main/tools/forever-data/README.md)

### Inferences
- A sold-per-day feed of our own would need: hourly fetch of 12 houses × 4 regions (~250 MB per run per OE's figure; EU/US alone ~half), diffing consecutive snapshots by auction identity (if an `id` exists) or by item+price+quantity+time_left, and a rolling history store, i.e. a server/CI job that the user runs and pays for. OE's pipeline (GitHub Actions + external cron + Actions cache) is a working template.
- Bundled data cannot be refreshed in-game; any external feed reaches the player only through an addon update or a companion app writing SavedVariables/Lua files, as OE (releases) and LoA (exe) do.
- Mixing LGPL-3.0 code from OE into our addon: keep OE-derived files under LGPL-3.0 with notice; our own module can keep its licence if it only calls OE's API (inference, not legal advice).

### Gaps
- Blizzard Developer API Terms of Use (redistribution of API-derived data in addons, rate limits) not read in this pass.
- ImprovedForever's own licence was not checked against LGPL compatibility here.
