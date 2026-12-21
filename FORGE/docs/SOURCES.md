# 0.22.0 • 21 December 2026

- WowAddons and Petit Oeil contributors, https://wowaddons.gg/data, observations under https://creativecommons.org/licenses/by/4.0/ with client data separately covered in WORLD-LICENSE.txt. WorldData.lua is a transformed subset using one observed position per NPC and zone near the coordinate medians. Fallback names may be French. Regenerate with python tools/world22.py PATH_TO_SQLITE from FORGE using the pinned SHA-256. Source documentation at https://docs.wowaddons.gg/guides/data-pack
- Data by Umbral Market — https://umbralmarket.com/forever and https://umbralmarket.com/forever/developers.txt. Bridge uses houses, items and history from v1. The feed exposes TSM regional data. Raw exports are excluded from this archive. Community house mapping at https://us.forums.blizzard.com/en/blizzard/t/wow-forever-auction-api-what-do-the-5-sets-of-auction-house/60822
- Region and game rule flags cross-checked against the local API dump and https://github.com/obelisk2u/ForeverTracker/blob/main/docs/RESEARCH_FOREVER_API.md. Optional TSM_API DBMarket reference compared with https://github.com/masterred92/DwarfExplorersBible. Local search and filters are FORGE code.

# 0.18–0.20 • 21 December 2026
- WoWSims Forever contributors, MIT. See WOWSIMS-LICENSE.txt. Same pinned repository and JSON hashes as 0.11.0, https://github.com/wowsims/forever/tree/a7ab36f97602f194a3e91378d6ad7e82f8ed7527 . Read proc rate kind, confidence and units in proto/ui.proto, hand and weapon type in proto/common.proto, and numeric piece requirements in sim/**/item_sets*.go and sim/common/forever/items_sets.go. Reindexed factual item details with original Python and Lua. No simulator runtime or source code imported. EquipmentData.lua contains 2,082 weapon records, 1,217 set memberships, 198 sets, known thresholds for 168 sets, and 963 effect records. Stored coverage includes items outside the scored catalog. Only measured or game-file proc rates with known units are shown numerically.
- MoreDrops.lua uses pinned db.json, fixed gear, positive required levels, bind-on-pickup and matching instance plus NPC. BRD groups NPCs 9027–9032 under Ring of Law and 9438 / 9476 under The Vault. A grouped item has a representative source when two entries overlap. Guard Fengus is 14321. Encounter context cross-check at https://www.warcrafttavern.com/forever/guides/blackrock-depths/ . No loot probabilities inferred.
- Run python tools/equipment18.py /path/to/pinned/forever then python tools/drops19.py /path/to/pinned/forever/assets/database/db.json inside FORGE. The latter uses lupa.lua51 and the original unextended Data.lua, Pack.lua and GearFacts.lua.
- Map identifiers in Intelligence.lua come from info.map in the 2026-12-19 AykDungeonQuests snapshot referenced below. Client API signatures checked against the existing community forever-api.txt. No online requests from the addon. Treat live map ID equivalence and English name matching as unverified. Class and skill heuristics are FORGE design choices.

# 0.17.0 • Workflow review
Uses the existing 0.16.2 community data pack, training records, guides and location tables. No new external data or code. Compared the trainer reminder workflow with the project description at https://www.curseforge.com/wow/addons/whats-training. The four-level window, specialization rules and deferral behavior are FORGE choices. In-client verification remains necessary.

# 0.16.2 • Waylaid crate item numbers
Matched all 30 titles to item numbers from the existing WowAddons and Petit Oeil WoW Forever Community Data Pack, https://wowaddons.gg/data. Same SQLite SHA-256 as tools/upgrade_data.py. Selected item IDs for name_en matching Waylaid Crate followed by a colon. Cross-checked the 96 ingredient item IDs. The 0.16.0 quantities are unchanged. Existing pack licence and client data exceptions in COMMUNITY-LICENSE.txt apply. Community observations use https://creativecommons.org/licenses/by/4.0/.
- Local forever-api.txt for container item IDs, bag indices, item counts, bag tooltips and item-load events.
- https://www.wowhead.com/forever/item=248683/waylaid-crate-apprentice-ore and https://www.wowhead.com/forever/item=248682/waylaid-crate-apprentice-herbs for spot checks.
- https://www.curseforge.com/wow/addons/cratefillercalculator for workflow comparison. No external code imported.

# 0.16.1 • AH and portfolio
Primary client references were the existing WoW Forever Community Data Pack forever-api.txt and the project’s 0.16.0 code. See COMMUNITY-LICENSE.txt. Check C_AuctionHouse, AuctionInfo, ItemSearchResultInfo, BrowseResultInfo and commodity price and purchase events on the installed client. No third-party code or game database was added. Auctionator private EventBus and scan frame integration originates in 0.16.0. User recording shows version 360. Verify compatibility in-game.
- https://warcraft.wiki.gg/wiki/API%3AC_AuctionHouse.GetReplicateItemInfo for stack quantity, total buyout and item ID field positions, checked against the local API reference.
- https://www.curseforge.com/wow/addons/foreverflip for workflow comparison. No imported pricing model.

# 0.16.0 • Gameplay references, reviewed 20 December 2026
Paths.lua contains independently written guidance and skill checkpoints. Item IDs and ingredient counts for linked recipes come from the existing community pack. Use the character's own skill window to check availability. Gathering tips are zone suggestions.
- https://www.wow-professions.com/forever/alchemy-leveling-guide
- https://www.wow-professions.com/forever/engineering-leveling-guide
- https://www.wow-professions.com/forever/enchanting-leveling-guide
- https://www.wow-professions.com/forever/tailoring-leveling-guide
- https://www.wow-professions.com/forever/leatherworking-leveling-guide
- https://www.wow-professions.com/forever/herbalism-leveling-guide
- https://www.wow-professions.com/forever/skinning-leveling-guide
- https://www.wow-professions.com/forever/blacksmithing-leveling-guide
Crates.lua uses factual bundle quantities and tier labels cross-referenced to local material IDs. Check live tooltips after patches.
- https://theforeverera.com/en/merchants-favor/
- https://www.wowhead.com/forever/item=248683/waylaid-crate-apprentice-ore
- https://www.wowhead.com/forever/item=11138/small-glowing-shard
Workflow comparisons and future research. These are not verified client results.
- https://www.curseforge.com/wow/addons/cratefillercalculator
- https://www.curseforge.com/wow/addons/foreverflip
- https://www.curseforge.com/wow/addons/forever-auction-sniper
- https://www.curseforge.com/wow/addons/ah-trader
- https://www.curseforge.com/wow/addons/whats-training
- https://www.curseforge.com/wow/addons/gearquest-forever
- https://www.curseforge.com/wow/addons/pawn
Training priorities, rebound rules, savings budgets and price comparisons are FORGE heuristics. No imported score or sale probability.

# 0.15.4
Auctionator build 359 scan integration reference https://www.curseforge.com/wow/addons/auctionator/files/10115300
Invoice fields https://warcraft.wiki.gg/wiki/API_GetInboxInvoiceInfo . Verify on Forever.

# 0.15.3
ForeverFlip https://www.curseforge.com/wow/addons/foreverflip • referens för prisverifiering och försäljningshistorik. https://github.com/Goblin-Engineering-Company/Haul/blob/main/Libs/GECTemplate-1.0/GECTemplate-Bridge-Auctionator.lua • sekundär referens för frivillig GetAuctionAgeByItemID. Verifiera enhet och tillgänglighet i Forever. Inga externa koddelar importerades. Recept från befintlig Pack.lua. Trösklar är egna antaganden.

# 0.15.2 · Market terminal

Feature references, independently implemented from descriptions, no copied addon code or art.
- PaxtionHouse Forever, time-of-week price heatmap and flip searches. https://www.curseforge.com/wow/addons/paxtionhouse-forever
- Plunder Per Hour, timed activities and separate estimates for loot. https://www.curseforge.com/wow/addons/plunder-per-hour
- Auction Flip, resale and vendor comparisons. https://www.curseforge.com/wow/addons/auction-flip
- Blizzard UI reference mirror, live client. https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/AuctionHouseDocumentation.lua

FORGE compares the current unit quote with the median of earlier observed hours over 28 days. Full item searches take precedence over manual cached observations in the same hour. At least three earlier hours across two local dates are needed. A 50 percent premium flags a spike. A thin low is at most 5 percent of units or one unit, followed by a rise of at least 35 percent. Thresholds are heuristics. Neither manipulation nor actual turnover can be inferred. Estimated resale uses the lower of the post-fee baseline and personal net median when available, or a higher known vendor exit. No deposit losses or guaranteed resale. No server API requests beyond manual searches through Auctionator.

# 0.15.1 · Auction invoices

Reference for seller versus pending invoice and invoice fields including count, bid and consignment fee: https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_MailFrame/MailFrame.lua. This is a reference for the live UI, not verification of the Forever client. No third-party code bundled. No sender, buyer, subject or message body stored by the receipt feature.

# 0.15.0 · Trading

Vendor pack facts and bind-on-pickup filters derived from the reviewed WoW Forever Community Data Pack by WowAddons and Petit Oeil contributors, https://wowaddons.gg/data under CC BY 4.0, https://creativecommons.org/licenses/by/4.0/. See COMMUNITY-LICENSE.txt. Rebuild with python tools/tradefacts.py /path/to/wowforever.sqlite. Only common reagents with at least six observed vendors, no recorded limit on selected rows, consistent pack count and positive price are considered. No discounts or travel costs. Pack prices and restrictions need client checks.

Feature research from the project pages at https://www.curseforge.com/wow/addons/tradeskill-master (crafting queue and material sourcing), https://www.curseforge.com/wow/addons/craftsim (craft optimization and shopping) and https://www.curseforge.com/wow/addons/auctionator (listings and shopping searches). Independent implementation. Optional API.v1.MultiSearch is checked at runtime. Reference signature from https://github.com/JedborgWoW/Auctionator-3.3.5a/blob/main/Source/API/v1/README.md, a different client branch. No external addon code bundled.

The planner uses bags first, compares remaining costs locally through up to five intermediate levels and carries surplus forward. It does not solve a global minimum or value unused surplus. Quotes reflect Auctionator listings. Price history is capped at twelve changed observations per item. Median-based alerts do not measure market depth, completed sales or turnover.

# 0.14.0 · Quest locations

The existing WoW Forever 1.60.1.71542 dungeon snapshot from https://wowaddons.gg/api/dungeon-quests (AykDungeonQuests metadata, 2026-12-19) supplies factual starter, objective, hand-in, prerequisite and zone identifiers and positions. No third-party guide prose or code included. The FORGE traversal treats pre lists as alternatives and all lists as cumulative. Unknown prerequisites and special server restrictions may still apply.

Derived entrance, NPC and fallback objective locations from the WoW Forever Community Data Pack by WowAddons and Petit Oeil contributors, https://wowaddons.gg/data under CC BY 4.0, https://creativecommons.org/licenses/by/4.0/. Positions are approximate. One sample per objective and zone when using observed positions. Stormwind Stockade uses the Elwynn overview position from https://classcompass.io/forever/dungeons/stormwind-stockade. Rebuild with python tools/locations.py dq.json data.db from FORGE using the reviewed source snapshots.

340 unique dungeon quests, 261 pickup pins, 148 with recorded dependencies, 233 with an objective area or position (53 with pins), 324 with turn-in information (256 with pins). All 29 instances have at least one entrance observation. The Blackrock Spire wings share an entrance. Counts describe the bundled data only.

# 0.12.0 · Interface

Art/Keep.tga is an original AI-generated moonlit fortress illustration shared by all expanded dungeon cards. It does not depict a specific instance. Existing Orc, Undead and portrait trim artwork retained. Player portrait from the game client. No new external data service.

# 0.11.0 · Gear facts
- [WoWSims Forever](https://github.com/wowsims/forever) by the WoWSims team, MIT, see WOWSIMS-LICENSE.txt. Data snapshot at https://github.com/wowsims/forever/tree/a7ab36f97602f194a3e91378d6ad7e82f8ed7527/assets/database (db.json and leftover_db.json). Reindexed selected fixed gear stats, class restrictions, quest and vendor references. Calculated weapon DPS from damage range and speed. No simulator code or model used.
- WoW Forever Community Data Pack by WowAddons and Petit Oeil contributors, https://wowaddons.gg/petit-oeil/wowforever-donnees.zip under CC BY 4.0 as detailed below. Cross-referenced quest access, vendor observations, selected NPC loot and positions, dungeon entrances. Enforcer Pauldrons / quest 1488 cross-check at https://questing.wiki/wow-forever/quests/1488/ .
- Rebuild from FORGE via python tools/upgrade_data.py /path/to/db.json /path/to/leftover_db.json /path/to/wowforever.sqlite. Exact inputs checked with SHA-256. Review source changes, requirements and stat mappings before updating hashes. Existing dungeon and crafting sources below still apply.

# Snapshot 2026-12-20
Data from the WoW Forever Community Data Pack by WowAddons (https://wowaddons.gg/data) and its Petit Oeil community contributors, under CC BY 4.0 https://creativecommons.org/licenses/by/4.0/ for community observations. See COMMUNITY-LICENSE.txt. Filtered and reformatted for a private local addon. Blizzard game data is separate and remains Blizzard's. No bundled archive or third-party addon code.
- https://wowaddons.gg/petit-oeil/wowforever-donnees.zip (2026-12-20): recipes with positive output and named materials, selected NPC loot records. Numeric spell, output, skill and item fields. Quantities are planning values.
- https://wowaddons.gg/api/dungeon-quests (AykDungeonQuests metadata, 2026-12-19, 1.60.1.71542): dungeon associations, factual names, start points, requirements and selected rewards. No prose, routes or notes imported. Per-quest level field follows this source where observations conflict (e.g. 1014). Some chains, rewards and class requirements may be missing. Quest status is never exported.
- https://azerothcompass.com/en/wow-forever/dungeons/ plus the slug in tools/observed.json for selected observed drops. Supplemented by selected Petit Oeil loot rows (tools/bosses.txt). Existing five SFK rows from original pack, see ARCHITECTURE.md. No inferred drop rates.
- https://www.wow-professions.com/forever/blacksmithing-leveling-guide and /forever/first-aid-leveling-guide. Chosen route estimates, original summaries. Recipe IDs and inputs cross-checked against SQLite. Imperial recipes have separate prerequisites.
- Offline rebuild from FORGE with Python 3.12: python tools/compile.py /path/to/pack.zip /path/to/dq.json. Pinned input hashes. Review new sources before updating pins. No external calls at runtime.

## 0.9.1 · 2026-12-20

- Additional encounter and equipment facts from https://classcompass.io/forever/dungeons and the 28 linked pages. See tools/encounters.json for the slug of each source under that URL, including the shared Blackrock Spire page. Mapped to the 29 FORGE codes, separated the two Spire wings, grouped by source, retained multiple sources for shared items, and merged with prior observations by instance, source and item ID. No guides, graphics, tooltip prose or drop rates imported.
- Hall of Thanes checked against the supplied screenshot, https://www.method.gg/wow-forever/dungeons/hall-of-thanes and https://www.wowhead.com/forever/item=270231 and https://www.wowhead.com/forever/item=270229. The display name Magmatus follows the in-game reference. Some references use Infurnus. See also https://db.icy-veins.com/wow-forever/items/271096 for the Faldrim NPC association.
- Additional checks and grouping for https://www.method.gg/wow-forever/dungeons/shapers-terrace and https://www.method.gg/wow-forever/dungeons/blackmaw-hold. Clawbert and Blackmaw Behemoth use one group. Highland Horror quest item excluded from equipment. These are private test data. Presence in the list does not guarantee current availability or usability.
- IBM Plex Sans Medium, unmodified TTF from https://raw.githubusercontent.com/IBM/plex/master/packages/plex-sans/fonts/complete/ttf/IBMPlexSans-Medium.ttf. IBM Corp., SIL Open Font License 1.1, see Fonts/OFL.txt.
- Art/Orc.tga and Art/Undead.tga are generated scene illustrations converted to uncompressed 24-bit TGA. Character portraits and item icons use the installed client.

## Training 0.9.2
Out of Games Forever factual level, name, rank, listed copper cost and source only. No guide prose. tools/training.py takes a directory with pages saved as 869.html through 877.html plus wowforever.sqlite from WowAddons. Unique name + level match in trainers for candidate IDs only. Prices can differ (Charge R2 10000 vs 7600 copper). Excludes talent, talent_rank and uncertain new source. Recheck before updating.
- https://outof.games/realms/forever/guides/869-warrior-spells-by-level-in-wow-forever-every-rank-and-training-cost/
- https://outof.games/realms/forever/guides/870-paladin-spells-by-level-in-wow-forever-every-rank-and-training-cost/
- https://outof.games/realms/forever/guides/871-hunter-spells-by-level-in-wow-forever-every-rank-and-training-cost/
- https://outof.games/realms/forever/guides/872-rogue-spells-by-level-in-wow-forever-every-rank-and-training-cost/
- https://outof.games/realms/forever/guides/873-priest-spells-by-level-in-wow-forever-every-rank-and-training-cost/
- https://outof.games/realms/forever/guides/874-shaman-spells-by-level-in-wow-forever-every-rank-and-training-cost/
- https://outof.games/realms/forever/guides/875-mage-spells-by-level-in-wow-forever-every-rank-and-training-cost/
- https://outof.games/realms/forever/guides/876-warlock-spells-by-level-in-wow-forever-every-rank-and-training-cost/
- https://outof.games/realms/forever/guides/877-druid-spells-by-level-in-wow-forever-every-rank-and-training-cost/
0.9.4: Training column 7 references local client textures by WowAddons icon ID or Out of Games icon basename. No game images bundled. See tools/training.py.
