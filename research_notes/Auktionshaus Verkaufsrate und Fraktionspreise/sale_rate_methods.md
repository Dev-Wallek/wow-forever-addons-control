# How AH addons detect or estimate sale rate, and what works client-side in WoW Forever

## 1. TSM: SaleRate, SoldPerDay, Region Sale Avg, AuctionDB (DBMarket, DBMinBuyout, DBHistorical)

### Takeaway
TSM's sell-through numbers come in two kinds. The region numbers (DBRegionSaleRate, DBRegionSoldPerDay, DBRegionSaleAvg) are built on TSM's servers from many users' uploaded Accounting data and reach the game through the TSM Desktop App. `SaleRate` and `NumExpires` come only from the player's own Accounting log. DBMarket is a price, not a sales measure: a trimmed mean of the cheapest listings, smoothed over 14 days.

### Cited Findings
- DBRegionSaleRate: "the Sale Rate of a particular item averaged across all Auction Houses in your Region", e.g. 0.4 = sells about 40% of the times it is posted. Labelled "via TSM App". — [TSM value sources](https://support.tradeskillmaster.com/custom-strings/which-value-sources-can-i-use-and-what-do-they-mean)
- DBRegionSoldPerDay: "the volume of an item that is sold on average per Auction House per day in your Region". Labelled "via TSM App". — [TSM value sources](https://support.tradeskillmaster.com/custom-strings/which-value-sources-can-i-use-and-what-do-they-mean)
- SaleRate (Accounting, internal): the player's own sale rate, e.g. 0.4 = 40% of own postings sold. NumExpires: "the number of times an item has expired or been cancelled from the Auction House since the last time it was sold". — [TSM value sources](https://support.tradeskillmaster.com/custom-strings/which-value-sources-can-i-use-and-what-do-they-mean)
- DBRegionSaleAvg: "collected from TSM Accounting data via the TSM Desktop Application" (average sale/purchase price in the region). — [TSM price sources](https://support.tradeskillmaster.com/custom-strings/which-price-sources-can-i-use-and-what-do-they-mean)
- TSM Accounting records a purchase or sale only when the mail carrying it is collected from the mailbox. — [TSM: missing sales data](https://support.tradeskillmaster.com/en_US/addon/why-am-i-missing-sales-or-purchase-data-on-my-items)
- A user claims the sell rate is computed from sale data that TSM users upload through the Desktop App. Another user reports the region sell rate is missing for about 95% of looted transmog items and shows only 0.5 or 1.0 when present, which points to sparse samples. These are user posts, not official statements. — [Blizzard EU forum](https://eu.forums.blizzard.com/en/wow/t/tsm-region-sell-rate-problem/5448)
- Region Sale Average and Region Sold Per Day get extra charts with a paid Premium subscription. — [TSM blog](https://blog.tradeskillmaster.com)
- DBMarket, per scan: take at most the cheapest 30% of auctions. Past the 15% mark, a step of 20% or more between consecutive prices cuts off that auction and all above it. Then drop prices more than 1.5 standard deviations from the mean and average the rest. Each day's scan values are merged into one daily value with a simple average. The final value is a weighted average of the previous 14 days plus today, with a half-life of "a little over 2 days" (weights shown only as a graph). Individual auctions are discarded and only date + value are kept. — [TSM AuctionDB Market Value](https://support.tradeskillmaster.com/tsm-addon-documentation/auctiondb-market-value)
- DBMinBuyout: the lowest auction on the realm as of the last pricing update (about every 30 min). DBRecent: the latest snapshot only, not averaged. DBHistorical: the 60-day average of DBMarket. DBRegionMarketAvg and DBRegionHistorical: the same values across the region. avgSell, avgBuy and maxSell come from the player's own Accounting. — [TSM price sources](https://support.tradeskillmaster.com/custom-strings/which-price-sources-can-i-use-and-what-do-they-mean)

### Inferences
- No TSM sell-through value can be computed in-game for the whole market. Without the Desktop App, TSM offers only the player's own SaleRate and NumExpires.
- TSM's SaleRate is sales / (sales + expires + cancels) per item, from the player's own log. Its documented example (0.4 = 40% of postings sold) points to this, but the exact formula is not published.
- The local module already uses the DBMarket cut (30% / 15% / 20% step / 1.5 SD), with an extra MAD pre-filter (see section 6).

### Gaps
- No exact public formula for DBRegionSaleRate or SoldPerDay: whether it is weighted by postings, uses a time window, or sets a minimum sample.
- Whether the TSM Desktop App or region data exists for WoW Forever realms: not found. Assume none.
- The exact DBMarket weights per day: published only as a graph.

## 2. Auctionator price history; Journalator and TSM Accounting for own sales

### Takeaway
Auctionator keeps per-day price history but does not estimate the market's sales. Journalator, by the same authors, logs the player's own postings, sales, expiries and cancellations and shows the player's own sale rate and success/failure counts in tooltips. Own-sales tracking rests on mail invoices (`GetInboxInvoiceInfo`) and AH events.

### Cited Findings
- With tooltips on, Journalator shows the last purchase price, the sale price, auction failures/successes and the personal sale rate. It has "sales percentage stats for the last month". It works on Retail, SoM and Wrath. — [Journalator CurseForge](https://www.curseforge.com/wow/addons/journalator); [Journalator GitHub](https://github.com/Auctionator/Journalator)
- Journalator tracks AH sales and postings, vendor trades, crafting orders, quest rewards, drops, trades and mail, and has an "expired/cancelled items" view. The README does not describe how it detects them. — [Journalator GitHub](https://github.com/Auctionator/Journalator)
- `GetInboxInvoiceInfo(index)` → `invoiceType, itemName, playerName, bid, buyout, deposit, consignment, moneyDelay, etaHour, etaMin, count, commerceAuction`. invoiceType is buyer, seller or seller_temp_invoice (2.1.0). playerName is nil when there were several buyers or sellers. During the one-hour payment delay, the "Sale Pending" mail already holds bid, buyout, deposit and consignment, while `GetInboxHeaderInfo` reports 0 money for it. — [warcraft.wiki.gg GetInboxInvoiceInfo](https://warcraft.wiki.gg/wiki/API:GetInboxInvoiceInfo)
- GLogger, another addon, parses AH invoices into sale price, returned deposit, AH cut and net profit. — [search result: GLogger CurseForge](https://www.curseforge.com/wow/addons/glogger/files/7761190)

### Inferences
- Own sell-through = sold / posted per item. Postings come from `PostItem`/`PostCommodity` (the module already calls these) or `AUCTION_HOUSE_AUCTION_CREATED`. Sales come from seller invoices (mail, readable as soon as the "Sale Pending" mail arrives) or from `OWNED_AUCTIONS_UPDATED` diffs. Expiries come from `AuctionHouseAuctionsExpired` or expired-auction mail. Cancels come from `AUCTION_CANCELED`. This can be done fully client-side.
- Own data is small but sparse. It covers only items the player sells and shows the player's own pricing, not market demand.

### Gaps
- Auctionator's storage layout (per-day keys, high/low fields, retention) is unverified: the GitHub source paths I tried returned 404. Whether Auctionator stores available quantity per day is unconfirmed.
- Journalator's exact detection (mail vs. events vs. chat) and its sale-rate formula are not documented in the README. Reading its source is needed.

## 3. Auctioneer (Classic/Forever): Stat-Purchased, Stat-Simple, BeanCounter; disappearing-auction heuristic

### Takeaway
Auctioneer is the only well-known suite that estimates market sales from scans alone. Auc-Stat-Purchased infers purchases from auctions that disappear from consecutive scans before their time-left could have run out. It needs frequent scans. An actively maintained "Auctioneer (Forever)" build exists (GPLv2, updated 26 Nov 2026), so its Lua source is the definitive reference for this client.

### Cited Findings
- Auctioneer (Forever) on CurseForge: author crediar, credits Norganna's AddOns team, game version 1.60.1 (Forever), Auctioneer Suite 4.0.11, released 26 Nov 2026, GPLv2, about 245K downloads. — [CurseForge Auctioneer (Forever)](https://www.curseforge.com/wow/addons/auctioneer-forever)
- Auc-Stat-Purchased: "infers purchase prices from items that disappear before they could have expired. It needs frequent auction house scans." — [CurseForge Auctioneer (Forever)](https://www.curseforge.com/wow/addons/auctioneer-forever); same wording on [WoWInterface](https://www.wowinterface.com/downloads/fileinfo.php?id=7879&so=oldest&page=31)
- Auc-Stat-Simple: averages price data and keeps daily exponential moving averages over 3, 7 and 14 periods. — [CurseForge Auctioneer (Forever)](https://www.curseforge.com/wow/addons/auctioneer-forever)
- BeanCounter tracks the player's bids, postings and mail for profitability. Auc-Stat-Sales shows historical real purchase/sale prices from BeanCounter data. Other stat modules: Market (default), Histogram (median, IQR), iLevel, StdDev, WOWEcon. — [CurseForge Auctioneer (Forever)](https://www.curseforge.com/wow/addons/auctioneer-forever); [Legacy WoW](https://legacy-wow.com/?p=11254)
- Changelog: "Fix auction duration problem in BeanCounter in Classic". — [CurseForge Auctioneer changelog](https://www.curseforge.com/wow/addons/Auctioneer?page=39)
- aux (Classic AH addon) condenses each day's scanned prices (midnight to midnight) into one value, "similarly to retail Auctioneer's stat-simple". — [aux-addon GitHub](https://github.com/nehswu/aux-addon)
- The legacy `GetAuctionItemTimeLeft` returns a coarse band 1–4 (1 = under 30 min … 4 = over 12 h). `C_AuctionHouse.GetReplicateItemTimeLeft(index)` replaces it (added 8.3.0). Addons estimate exact countdowns from repeated observations because the UI shows only Short/Medium/Long/Very Long. — [warcraft.wiki.gg GetReplicateItemTimeLeft](https://warcraft.wiki.gg/wiki/API:C_AuctionHouse.GetReplicateItemTimeLeft); [wowprogramming GetAuctionItemTimeLeft](https://wowprogramming.com/docs/api/GetAuctionItemTimeLeft.html); [CurseForge BlackMarket](https://www.curseforge.com/wow/addons/blackmarket)

### Inferences (algorithm as generally implemented; not verified against Stat-Purchased source)
- Fingerprint each auction across scans, since `GetReplicateItemInfo` gives no auction ID (see section 5), by itemID + count + minBid + buyout + owner. Record its time-left band at each scan. If it is missing in the next scan while its band said it still had time (band > Short, or seen under Short less than 30 min ago), count it as probably sold at its buyout, or at its bid if it had one. If its band could have run out, count it as expired, not sold.
- Pitfalls:
  - **Cancellations** look exactly like sales. Undercut-and-repost bots inflate "sold" heavily. A same-owner repost of the same item at a lower price within one scan interval is a strong cancel signal.
  - **Bids**: an auction with a high bidder that vanishes on expiry was sold at the bid, not the buyout. An auction bought out before expiry counts as a sale at the buyout.
  - **Band width**: with Long/Very Long bands (several hours), any vanishing within the band counts. Precision grows with scan frequency, so sparse scans (one per AH visit) produce few certain cases.
  - **Scan gaps**: if two scans are more than the band's maximum apart, every vanished auction is ambiguous and should be dropped, not counted.
  - **Identical stacks** (same seller, same price, same count) cannot be told apart, so count by multiset difference.
  - **Partial commodity buys** (modern API): a commodity listing can shrink in quantity without vanishing. Count the quantity drop as sold units.
- Result: an upper bound on sales, biased by cancels, with useful relative ranking (fast vs. slow sellers) once there are many scans.

### Gaps
- The exact Stat-Purchased logic (thresholds, cancel handling, data layout) is unread: I found no web mirror of `Auc-Stat-Purchased`. The source sits in the Auctioneer (Forever) download (GPLv2) and would be the next thing to read.
- No measured accuracy data for the disappearing-auction method was found.

## 4. Other heuristics: market quantity vs. distinct sellers, listing churn, price-floor stability

### Takeaway
No source documents these as named algorithms. Building blocks that a full scan can provide: quantity up, number of listings, number of distinct owners, quantity change between days, and how long the price floor holds. They are proxies, not measured sales.

### Cited Findings
- The full-scan row includes `owner`, `ownerFullName`, `count`, `minBid`, `buyoutPrice`, `bidAmount`, `highBidder`, `saleStatus`, `itemID`, and time-left via a separate call. — [Forever AuctionHouseDocumentation.lua](https://github.com/Ketho/wow-ui-source-forever/blob/HEAD/Interface/AddOns/Blizzard_APIDocumentationGenerated/AuctionHouseDocumentation.lua)
- Item search results carry `owners`, `totalNumberOfOwners`, `quantity`, `timeLeftSeconds`, `containsOwnerItem`. Commodity results carry `numOwnerItems`, `timeLeftSeconds`, `auctionID`, `owners`. — same source

### Inferences
- **Depletion rate**: daily drop of quantity up = (qty_yesterday + new listings − qty_today). New listings are unknown, so the result is a lower bound only when listings are tracked by fingerprint.
- **Distinct sellers**: many sellers with small stacks points to a liquid market. One seller holding most of the stock suggests a reseller or a slow item.
- **Floor stability**: when the cheapest price rises between scans without the item being re-listed, the cheap units were bought (or cancelled). The time a floor auction survives is a cheap "time-to-sell at floor" proxy.
- **"Few" flag**: the module's existing "few" flag (under 3 listings or 10 units) already marks thin markets.

### Gaps
- No addon documentation or forum evaluation of these proxies against real sales was found.

## 5. Which auction API WoW Forever exposes (classic globals vs. C_AuctionHouse)

### Takeaway
Forever uses the modern `C_AuctionHouse` API (commodities, ReplicateItems), not the classic `QueryAuctionItems`/`GetAuctionItemInfo` globals. The UI source ships `Blizzard_AuctionHouseUI` and `AuctionHouseDocumentation.lua`. The full scan (`ReplicateItems`) carries owner and time left but no auction ID. Searches give `timeLeftSeconds`, which is better than classic's four bands.

### Cited Findings
- Forever's UI source contains `Blizzard_AuctionHouseUI` and `Blizzard_APIDocumentationGenerated/AuctionHouseDocumentation.lua`. — [Ketho/wow-ui-source-forever](https://github.com/Ketho/wow-ui-source-forever)
- `C_AuctionHouse.ReplicateItems()` (no args). `GetNumReplicateItems()`. `GetReplicateItemInfo(index)` → `name, texture, count, qualityID, usable, level, levelType, minBid, minIncrement, buyoutPrice, bidAmount, highBidder, bidderFullName, owner, ownerFullName, saleStatus, itemID, hasAllInfo` (no auctionID). `GetReplicateItemTimeLeft(index)` → `timeLeft`. `GetReplicateItemLink(index)`. — [Forever AuctionHouseDocumentation.lua](https://github.com/Ketho/wow-ui-source-forever/blob/HEAD/Interface/AddOns/Blizzard_APIDocumentationGenerated/AuctionHouseDocumentation.lua)
- `QueryOwnedAuctions(sorts)`. `GetOwnedAuctionInfo(i)` → OwnedAuctionInfo with `status`, `timeLeft`, `timeLeftSeconds`, `quantity`. — same source
- Events: `REPLICATE_ITEM_LIST_UPDATE`, `AUCTION_HOUSE_AUCTION_CREATED(auctionID)`, `OWNED_AUCTIONS_UPDATED`, `AUCTION_CANCELED(auctionID)`, `AUCTION_HOUSE_PURCHASE_COMPLETED(auctionID)`, `AUCTION_HOUSE_AUCTIONS_EXPIRED`, `AUCTION_HOUSE_THROTTLED_SYSTEM_READY`, `ITEM_SEARCH_RESULTS_UPDATED(itemKey, newAuctionID)`, `COMMODITY_SEARCH_RESULTS_UPDATED(itemID)`, `AUCTION_HOUSE_SHOW_NOTIFICATION`, `AUCTION_HOUSE_SHOW_ERROR`, `AUCTION_HOUSE_NEW_RESULTS_RECEIVED`. There is no "auction sold" event for the seller. — same source
- The local module uses these calls: `ReplicateItems`, `GetNumReplicateItems`, `GetReplicateItemInfo`, `SendSearchQuery`, `GetItemSearchResultInfo`, `GetCommoditySearchResultInfo`, `QueryOwnedAuctions`, `GetOwnedAuctions`, `PostItem`, `PostCommodity`, `CancelAuction`, `IsThrottledMessageSystemReady`. It does not call `GetReplicateItemTimeLeft`. — local: `ImprovedForever/ImprovedForever_Auction/*.lua` (grep)
- The module's own comment treats a full scan as limited to once per 15 minutes by the server. — local: `Auction.lua` header (`REPLICATE_EVERY = 15 * 60`)

### Inferences
- The classic `QueryAuctionItems(getAll)`, `GetAuctionItemInfo`, `AUCTION_ITEM_LIST_UPDATE` path does not apply to Forever. Use `ReplicateItems` + `REPLICATE_ITEM_LIST_UPDATE`.
- One full scan every 15 minutes or more, in practice only while the player has the AH open, gives low time resolution for the disappearing-auction method. Expect solid "sold" counts mainly for listings that vanish while still in the longer bands, which is exactly where cancels also land.
- Commodity search results carry `auctionID` and `timeLeftSeconds`, so targeted per-item searches (the module's Sell/Buy tabs) allow exact tracking of individual commodity listings between two searches minutes apart: a strong but narrow signal.
- Own sales: no seller event. Use `OWNED_AUCTIONS_UPDATED` diffs (sold status or quantity drop) plus mail invoices (`GetInboxInvoiceInfo`, invoiceType "seller"/"seller_temp_invoice"). Possibly also the system chat line on sale (not verified for Forever).

### Gaps
- What `Enum.AuctionHouseTimeLeftBand` values mean in Forever (minute bounds), and Forever's auction durations (the module mentions "the game's three" durations): not verified in the enum doc.
- Whether `owner` is filled for every row of a Forever replicate scan (on retail it is often empty until `hasAllInfo`): not verified.
- The exact server throttle for `ReplicateItems` on Forever: only the module's own 15-min assumption, no Blizzard source.

## 6. Storage: how addons keep history compact; what the local module stores

### Takeaway
The common pattern is to fold all of a day's scans into one value per item and day, then keep a short rolling window (TSM: 14-day weighting, 60-day historical; Auctioneer Simple: EMAs 3/7/14). The local module already stores one compact string per item and day. A sales estimate fits the same pattern as one or two extra numbers in that string, while the per-auction fingerprints of the last scan are kept only temporarily.

### Cited Findings
- TSM discards individual auctions after the daily merge and keeps only date + market value. — [TSM AuctionDB Market Value](https://support.tradeskillmaster.com/tsm-addon-documentation/auctiondb-market-value)
- Auctioneer Stat-Simple converts daily data to EMAs of order 3, 7 and 14. — [CurseForge Auctioneer (Forever)](https://www.curseforge.com/wow/addons/auctioneer-forever)
- aux condenses a day's scans into one value per item. — [aux-addon GitHub](https://github.com/nehswu/aux-addon)
- Local module: `ImprovedForeverAuctionDB.realms[realm].items[itemID][day] = "lowest:now:qty[:f]"` or `"-"` (searched, none up), kept for `keepDays = 30`. One full scan as the AH opens (at most every 15 min, chunked 2000 rows per frame), plus single-item searches. "now" = TSM-like cut with a MAD pre-filter. `A.MarketPrice` = median of the daily "now" values. `A.TrendText` compares the last day with the median of the earlier days. The scan's per-item lists are discarded after summarising (`scan.byItem = nil`), and it keeps no owners, time left or per-auction identity. — local: `/home/wallek/Projects/wow_forever_addons_controler_support/ImprovedForever/ImprovedForever_Auction/Auction.lua` (lines ~1–60, 196–340, 590–640)

### Inferences
- **Cheapest design that fits the module**: keep last scan's fingerprint multiset per item in a transient, realm-level table: `itemID → {fingerprint → count, band}`, replaced each scan and never accumulated. On the next scan, compute the vanished-early units and add them as a 5th field `sold` to today's string, e.g. `lowest:now:qty:sold`. A store of `sold` and `qty` per day gives "sold/day" and "sell-through ≈ sold / (sold + qty)" from the same 30 days. The extra cost is about 1 number per item-day, plus one scan's fingerprints (about the size of one scan's item rows; could be pruned to items with ≥ N listings).
- **Own sell-through**: one counter tuple per item (posted, sold, expired, cancelled), as TSM's NumExpires/SaleRate does. It needs no per-event log unless a history view is wanted.

### Gaps
- TSM's internal SavedVariables string compression format and Auctionator's exact history layout were not verified from source.
