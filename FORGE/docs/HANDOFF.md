# 0.21.0 • 21 December 2026

Use FORGE-0.21.0-Personal-Alpha.zip. This is a private extension of 0.20.0. Preserve WTF and the existing Bridge. The user wants quiet, character-wide advice with a subtle JARVIS tone, one obvious action and no extra tab hierarchy. In-game text is English and the user speaks Swedish.

## Implemented
- Dashboard.lua moves only an exact old Default to the new order. The existing Advice module is now labelled FORGE Intelligence. The header opens the list and each row opens its subject. Other layouts keep their edits and a footer link on sheets without the card. Saved keys remain compatible.
- Intelligence.lua shares readiness, inventory and profession checks with Notices.lua. Broken slots override aggregate durability. A current Core and Role cost can be compared with the gold goal. Partial data suppresses positive affordability notices. Skipping an exact panel row also silences its matching notice token until Restore skipped or reload.
- Notices.lua handles relevant events in 0.75 s batches. Entry and settings changes seed a quiet 1.5 s baseline. Combat defers sampling. Recheck on exit and on click. Only one highest-ranked change may interrupt per batch. No backlog. Cooldowns are session-local, 90 s for optional advice, 10 s between important alerts, 600 s per token. Inside recognized dungeons, restrict notices to readiness and relevant quest hand-ins.
- Window.lua owns one lazy eight-second clickable frame, preview and settings. The default is All tips. Per-character options.notices21 also accepts Important and Off. The existing scanner bell remains independent. Desk.lua only sends completed scan prices for explicit watched thresholds. No new network, scan, mailbox, purchase or sale actions. This is local rules-based logic. The training catalogue, location data and client APIs still limit coverage.

## Verification and next steps
85 simulated Lua 5.1 groups passed, including six new groups in tests/notices21.lua. No in-client test yet. See TESTS.md for bag transitions, client timing, readability and latency checks. Verify these first. If notifications are too frequent, tune signal selection or cooldowns before adding further controls. No data pack or Bridge changes.

# 0.20.0 • 21 December 2026

Start with FORGE-0.20.0-Personal-Alpha.zip. This combined build implements the three planned passes from 0.17.0. No Bridge rebuild, schema migration, account sync or external service. Same SavedVariablesPerCharacter. UI in English, conversation in Swedish. Keep the small character panel, subtle advice and editable layout. The user wants FORGE across the whole character. Avoid new tab directories and manual busywork.

## 0.18 • Gear Intelligence

EquipmentData.lua carries curated facts from the same pinned WoWSims Forever source as GearFacts.lua. Equipment.lua evaluates weapon swaps, known set changes and effect notes. Compare both equipped hands when a two-hander replaces them. Protection profiles omit two-hand suggestions. A replacement for a two-hander gets no imaginary partner. Generic one-handers use the better absolute gain in a permitted hand. CanDualWield and existing weapon or training evidence are guarded. Off-hand damage uses a provisional 50% weight. Upgrades and Why this item? show profile contributions, speed, effects and threshold changes. Rate evidence is limited to measured and game-file values from this snapshot.

Scores are leveling estimates, not DPS percentages. No talent-by-talent simulation. Effects and set changes are displayed separately. Unknown thresholds and rates remain incomplete. A lost bonus can outweigh a positive score. Some effect-only items and random suffixes lack fixed stats. Tooltip and panel data may differ if a live item has enchants or rolled stats. Prefer actual game tooltips.

## 0.19 • Dungeon Intelligence

MoreDrops.lua adds 162 source links for fixed gear. Totals are 29 dungeons, 276 encounter groups, 1,366 encounter links and 1,174 distinct items. Ring of Law and The Vault use grouped sources, with individual names shown where available. Guard Fengus has eight. Highland Horror, Mana Wraith and Ribbly Screwspigot still lack reliable gear lists. No new drop chances. Boss highlighting uses per-character eligible upgrades. Hidden and already owned gear is excluded from that signal.

Before you go in the run planner shows focused, local and remaining stops with maps. Quest chain traversal prefers actionable known branches. A candidate pickup still needs in-game confirmation. Turn-in rewards stay in quest details and no longer justify rerunning a dungeon. A matching algorithm prevents multiple choices on one quest from counting as different obtainable slots. Best fit in Compare runs considers recommended level range, focus, pin, tracked gear, active objectives, local entrance and slot counts. These are selection rules, not drop or travel probabilities.

## 0.20 • FORGE Intelligence

Use /fg next or /fg advice. Up to three rows cover actionable quests, runs, gear already in bags, trainer estimates, savings conflicts, profession goals, ready crates and reservations. Hover on Overview gives a reason. Skip is memory-only and bound to the displayed facts. Restore skipped clears all skips. As before, tapping the card title opens Priorities. Inside a recognized party dungeon, active objectives and tracked drops take precedence over outdoor tasks. /fg run and Quick Search follow the current instance without changing the saved pin. Map 229 is ambiguous unless an exact wing or pin is available.

Intelligence.lua memoizes lists across unrelated redraws for up to three seconds. Navigation and relevant game events invalidate the cache. Recheck client frame time and event delivery. Regular bag, quest, equipment, spell, level and zone changes remain important. The gear index is cached separately.

## Verification and next work

Local Lua 5.1 simulation only. See TESTS.md for client checks. Check spell IDs, real instance identifiers, ambiguous quest chains, UI clipping and tooltip behavior with the user's addons. Preserve unresolved AH and crate limitations in the older handoff. No new loot should be added from guesses or a different game version. Older entries below give prior context.

# 0.17.0 • Character, dungeons and professions • 20 December 2026

Use the 0.17.0 archive. Built from 0.16.2. The current priority is the whole character experience with fewer clicks and no extra tabs. Keep the approved panel design, English UI, Swedish chat and restrained assistant voice. See CORE-0.16.0.md for the wider backlog. No changes to the AH engine, community data pack or Bridge.

## Implemented and simulated

- Dashboard.lua, Intelligence.lua and Window.lua keep planner and quest actions separate on standard and expanded Pinned cards. A focused quest takes precedence, followed by hand-ins, active quests, failures, eligible pickups and chains to check. The compact title still opens the planner. Advice skips repeated training and pinned rows on the same sheet. Mining reminders open the indicated guide stage. Empty Quick Search offers shortcuts based on the focused or pinned quest, class, run and reserve. Typed searches keep the existing filters.
- Quest details show the first recorded turn-in and a map button if it has a point. Route & prereqs retains alternative destinations. The first pending prerequisite is clickable. These are database candidates. Confirm availability in-game.
- Trainer.lua and Focus.lua retain unlearned Core and Role spells for four prior levels. Review reminders only apply at the current level. A known higher numeric rank of the same class spell at an eligible level covers lower ranks. Unknown data never creates a past-due bill. Priorities offer Core, Later and Auto inline. Specialization selection in Upgrades affects upgrades, dungeons and training.
- Dashboard.lua, Core.lua and Focus.lua add first-crossing goal milestones, completed gear tracking on equip and profession gains in Recap. New fields under progress12 are goalState, achieved and equipped. Session rows may include skills. Old Smithing-only history displays separately or contributes a partial day flag. No backfill on first observation. Gold remains reserved while its target exists. No extra chat output. A tracked base item ID is cleared when newly worn. A bag purchase alone cannot complete it.
- Planner.lua stores the recipe sequence, current rank and covered endpoint on new reserved routes. Skill gains recompute the remaining hold and include previously produced parts now needed from inventory. No silent recipe substitutions. Release at the priced endpoint, even if the original target is farther away. Legacy routes lack steps and only release at goal. An outdated pack revision leaves the plan alone. Manual batches and queue entries are separate.

## Needs a client check

Use docs/TESTS.md. In particular check actual rank detection, the avatar's selected spec, map pins on alternative hand-ins, the skill update event order and both screen sizes. /fg check adds trainer, pinned run and route diagnostics. Logs are bounded to 100 milestone rows and 100 sessions.

## Remaining work

Verify unconfirmed spell IDs and trainer requirements. Validate dungeon pickup chains and missing loot with new data. Skill routes still project orange crafts using rank changes, regardless of which recipe caused each point. Rebuild if the player changes plans. No automatic purchases, no yellow chance model, no new proc or set scoring. Live AH receipt matching and real Waylaid crate tooltips remain unverified. Next prioritize actual playtest reports. Earlier entries follow.

# 0.16.2 • Waylaid crates • 20 December 2026
Start with this build. Crates.lua matches 30 labelled items by ID, with title, hyperlink and bag tooltip fallbacks. Counts use carried bags and C_Item.GetItemCount without the bank. Counts are reconciled, never added twice. The planner still assumes empty crates, one complete bundle per crate, 96 options and a single estimated AH unit price. It protects the profession plan and queue. Older Auctionator quotes are marked. A missing price cannot produce a free purchase. Empty generic item 248549 needs an identifiable tooltip. Sealed crates do not count.
The list defaults to owned types and shows the least additional spend. When no crates are identified it displays previews. In detail the one-crate columns are alternatives, while the suggested purchase list and top total cover the selected quantity. Update events include bag changes, relevant item loading and market refresh. /fg check reports slot and crate counts. No schema or Bridge changes.
Next verify in Forever with the character's actual crate tooltip and /fg check. Unknown variants, partial fills and changing AH stock remain client checks. Earlier handoff follows.

# 0.16.1 • Markets and checkout • 20 December 2026

Built from 0.16.0 Personal Alpha. This note supersedes older market instructions. The rest of the core handoff remains in CORE-0.16.0.md. Bridge unchanged.

- Markets opens AH resale. Its three destinations are Find flips, Worth selling and Portfolio. The auctioneer shortcut uses a separate button above the AH. Settings owns layout and market preferences. The crafting queue includes intermediate work. Historical tools remain available through existing commands where applicable.
- Price each, suggested relist and possible gain after the configured AH cut. The lowest supporting estimate wins among available older asks, prior sales and one copper below the next listing. A single prior observation or a gap can surface a tip. It is not evidence that the item sells. Gold is unconfirmed. Green requires the stricter volume, receipts, competition, cash and owner checks. Item detail separates the buffered full lot from the unbuffered estimate. No vendor profit in Find flips. Default minimum per item is 10s. Budget respects savings and queued crafts.
- Auctionator scan completion, existing cache and native browse/search events feed discovery. Auto scan is optional and requested at most once per 30 minutes at the AH. Private Auctionator integration needs verification. Scan state uses available busy flags. Reading auctions and comparing prices report FORGE processing progress. No invented Auctionator percentage. Missing scan payloads trigger a cache pass only. Cache reads do not manufacture historical observations.
- Keep four separate high-value snapshots, at least 30 minutes apart, up to 8,000 item IDs priced at 10s or higher per scan, with a 14-day lookback. Top 120 scan hints are temporary. Native browse reads at most 500 rows per event. Full scan stack buyouts are normalized by quantity. Known mixed names, pets and explicit suffixes are filtered. Item ID alone can still blend variants across scans. Verify exact tooltip and availability. No guarantee of full market coverage, demand or recovery of deposits.
- Purchases.lua observes checkout without issuing trades. A matching bid and completion ID, or a confirmed commodity quote and success, can record an immediate purchase. Unconfirmed attempts are ignored. Buyer mail reconciles by item ID, quantity and amount, also across reloads. Unmatched invoices may cover missed checkout events. Splits, changed quantities, missing fields, delayed or identical mail can still cause discrepancies. No guarantee of perfect matching.
- Mailbox reading defaults on unless previously explicitly disabled. New sale receipts with a single matching name, enough previously purchased quantity and an earlier automatic purchase use the weighted average cost. This is an estimate. Farmed or crafted stock with the same name, used items, transfers, private trades and lost deposits cannot be reliably distinguished. Unknown costs stay unknown. Historical receipts are not replayed. Portfolio shows received and spent amounts from retained records over 30 days, subject to the 500-trade and 5,000-receipt limits. Existing saved settings and history are retained. The mail reader does not collect or delete anything.

Next check the user's Auctionator 360 scan payloads and transaction events in the Forever client. Compare identical lots, named variants, split commodity invoices, instant mail collection and UI positioning before any further feature work. See TESTS.md.

# Current • 0.16.0
Read CORE-0.16.0.md first. Earlier entries below are historical.

# 0.15.3 • AH prioriteras före 0.16
Användaren vill hitta snabbrörliga fynd och material inför raidstarter. Terminal.lua och TerminalUI.lua. F.flipInfo visar beslut på en enskild vara. Flips sorterar på beräknad totalmarginal och avsätter återstående budget i ordning. Enskilda beslut i All använder hela kvarvarande budgeten per vara. Ingen transaktionsautomatik.
Återförsäljning kräver minst tre betalda kvitton med antal på två importdatum senaste 7 dygnen. Datum gäller observation, matchning via namn kan blanda varianter. Median per kvitto efter avgift för 7 och 30 dagar begränsas av eventuell normalprisreferens efter avgift och nästa konkurrerande nivå minus 1c efter avgift. Lägg på 10 procent säkerhetsavdrag. Maxpris tar även hänsyn till rabattkrav och ROI. Vendor kräver inte historik. Fullt orderdjup med känd ägarstatus krävs inom fem minuter. Hela billigaste nivån måste rymmas inom budget och för återförsäljning i lagermålet (veckovolym gånger valda dagar / 7 minus väskor, egna auktioner och kö). Bank, alts, inköp på posten och förlorade depositioner saknas. Inga garantier om faktisk försäljning.
Raid Watch kopplar direkta ingredienser till engelska potion/elixir/flask-recept i Alchemy och First Aid. Kända vendorvaror undantas. Jämför minst tre tidigare timvärden över två datum med minst två timvärden senaste dygnet efter start. Watch kräver minst två produkter med minst två observationer på +10 procent och medianökning avrundad till minst 10 procent. Råvarans median och senaste pris ska ligga inom ungefär -10 till +5 procent. Signalen är hypotes, inte prognos. Skanningar kan återanvända samma cache. Positiv rapporterad Auctionator-ålder utesluts från nya terminalprov. Okänd ålder tillåts. Äldre prisserier ändras inte. Verifiera klienthändelser, belopp, färskhet och långa texter i spelet. Fortsatt granskning av övriga moduler kvarstår.

# 0.15.2 · 20 december 2026

Utgå från FORGE-0.15.2-Personal-Alpha.zip för privat Forever-test. Bridge är oförändrad. 0.16 är fortfarande ledigt. Terminal.lua ansvarar för prisserier, klienthändelser, lager och pass. TerminalUI.lua använder befintliga kontroller. trade15.terminal sparar max 800 prisserier med 168 observationer per vara, aggregerade aviseringsantal per timme och 100 avslutade pass. Orderdjup och egna aktiva auktioner finns bara i minnet. Inga säljarnamn sparas.

Simulerade Lua 5.1-tester passerar. Nästa steg är verkligt klienttest av C_AuctionHouse, särskilt ägarfält, AuctionStatus.Active, händelsen för formaterade aviseringar samt resultat som kommer via Auctionator. Saknade händelser kan ge tomt djup, tomma signaler och blockerad påfyllning. Prisbevakning kan ändå använda Auctionator. Kontrollera även att långa priser och namn ryms. Ingen kontroll av serverbred efterfrågan, omsättning eller faktiska köptider.

# 0.15.1 · 20 december 2026

Utgå från FORGE-0.15.1-Personal-Alpha.zip. Bridge är oförändrad. Receipts.lua läser betalda seller-kvitton, sparar i trade15.receipts per karaktär och sammanställer antal, median och netto. trade15.autoSales är frivilligt. Trading.lua använder historiken i Proven. TradeUI.lua visar Sales och varning för antal i väskor och kö. Se TESTS.md för nödvändigt klienttest. 0.16 är fortfarande ledigt för Milestones.

Ingen verifierad Forever-klient i testmiljön. Kontrollera att GetInboxInvoiceInfo ger rätt belopp, avgift och antal. Saknade antal utesluts från Proven. Importtid används som observationsdatum. Matchning mot recept sker via föremålsnamn, så varianter kan blandas och andra språk kan missa träffar. Dubblettskydd använder belopp, namn, känt antal och beräknad utgångstid inom två minuter. Olika identiska brev som ersätter varandra inom intervallet kan räknas fel. Sparar högst 5 000 kvitton och gallrar efter 60 dagar vid import.

# 0.15.0 · 20 december 2026

Utgå från FORGE-0.15.0-Personal-Alpha.zip för privat Forever-test. Bridge 0.1.2 är oförändrad. Behåll WTF. Läs START.txt och TESTS.md. Äldre status nedan är historik.

Trading.lua hanterar kalkyl, kö och bevakning. TradeFacts.lua kommer från tools/tradefacts.py. TradeUI.lua registrerar vyerna via Window.lua. Economy.lua skyddar reserverade material i Worth selling. Dashboard.lua och Intelligence.lua visar bevakade pristräffar. Per karaktär finns trade15 med queue per spell-ID, targets per item-ID, budget och minROI. Gamla reservationer och historik behålls.

Testat med simulerad Lua 5.1. Kontrollera framför allt receptavläsning, faktisk Auctionator API.v1.MultiSearch, lokalisering, AH-fönstrets placering och leverantörernas paketstorlekar i Forever. Nästa rimliga förbättring är att verifiera försäljningsdata i klienten. Ingen uppmätt försäljningshastighet används i dagens kalkyl.

# 0.14.0 · 20 december 2026

Utgå från FORGE-0.14.0-Personal-Alpha.zip. 0.13 och 0.14 levereras tillsammans. Bridge 0.1.2 och profilformatet från 0.12 är oförändrade. Spara WTF. Enda nya bestående preferensen är focus14 per karaktär.

Intelligence.lua prioriterar högst tre råd, samlar queststatus och kopplar aktuell utrustning till instanser. Upgrades.lua delar jämförelsen med Run planner. Route.lua hanterar kedjor, kartpunkter och alternativa grenar. Locations.lua genereras av tools/locations.py. Window.lua och Dashboard.lua innehåller navigering och gränssnitt. Äldre statusnoteringar nedan gäller föregående versioner.

Simulerade Lua 5.1-tester passerar. Livekontroll behövs av Forever-klientens questflaggor, waypointstöd, måltext, långa namn och uppdateringar under spel. Fokus påverkar bara FORGE. Ingen separat HUD eller generell questguide. Se TESTS.md för första körningen.

# 0.12.0 · 20 december 2026

Utgå från FORGE-0.12.0-Personal-Alpha.zip för privat test i Forever. Bridge 0.1.2 är oförändrad. Dashboard.lua sköter Overview, profilredigering, sidopanel och milstolpar. Window.lua sköter navigation, inställningar och befintliga detaljvyer. Sparas per karaktär i layout12, progress12, pin12 och options.hideJournal. Behåll WTF.

Lua-tester i simulerad klient godkända. Speltest återstår. Börja med docs/TESTS.md. Kontrollera skala, klickytor, dragrörelser och hur långt engelska namn får plats innan fler funktioner läggs till. Behåll diskreta råd och enstaka torra kommentarer. Ingen extra utrustningspanel.

# 0.11.0 · Upgrades
Ny bas efter 0.10.1. /fg gear → Slots, Runs, Tracked. Kontrollera spec, källor, kostnader, kartnål, Back och prestanda i klienten. Enbart simulerat testat i Lua 5.1. Inga nya krav på andra addons. Behåll utrustningshanteringen i WoW.
GearTips.lua delar vikter med Upgrades.lua. GearFacts.lua byggs offline. Läs UPGRADE-NOTES.md och SOURCES.md innan datan ändras. Kontrollera särskilt questkedjor, utrustningskrav, tooltip jämfört med uppgraderingslista, ringar och okända stats. Inga proc- eller setvikter. Inga påståenden om verifierad optimering.
Max vill hålla nere tokenåtgången och komma vidare till Desktop med Bridge, automatisk synk och GPT med karaktärskontext och sparad chatt. Bridge 0.1.2 är oförändrad. Marknadsbevakning med diskret notis, portfolio och återhållsam börshumor är kvar i planen. Ingen ny questlogg eller sethantering.

# 0.10.1 · Gear Index
/fg gear eller Upgrades. Kontrollera källfilter, yrken, cache och fps i klienten. Ingen sethantering. Endast positiva uppskattningar i tooltip. Läs UPGRADE-NOTES.md. Testa Baron’s Scepter, hammare, tvåhandsvapen, högre level och questbelöningar.

# 0.10.0 · Smart Professions
Professions → Plan skill. Öppna yrket i WoW först. Testa tre prioriteringar, mål, Refresh, reservation och återgång. Beräknar ett steg till första gula gräns bland inlärda recept eller valt mål och cap. Utgår från en poäng per craft före gult. Vid gul/grön nivå prova en craft. Inga garantier om faktisk försäljning. Befintliga reservationer ingår i väskvärdet och kan ersättas. Ingen komplett optimering av flera steg, inga gathering-rutter. Nästa steg är simulering av fler steg och test av receptstatus.

# 0.9.10 · Future items
Visa jämförelse mot dagens gear vid högre nivåkrav. Grundfilter för rustning och sköld. Andra begränsningar kan kvarstå. Testa Herod’s Shoulder på level 26.

# 0.9.9 · Gear tips
Specikon och egen rad per spec. Procent = skillnad i viktad poäng delad med buren slots poäng, avrundad till heltal. No baseline om nämnaren saknas eller är noll. Håll Shift innan hover för detaljer. Samma preliminära vikter som 0.9.8. Testa tooltipens bredd, ikoner och färger i spelet.

# 0.9.8 · Gear tips
Bygger från 0.9.6. Max slopade sethanteringen från 0.9.7. Ingen Equipment-flik, /fg gear eller Markets-spärr längre. Tidigare sparade sets lämnas orörda och ignoreras. Testa GameTooltip i bags, loot, AH och chatt samt Settings → Gear tips. Simulerat i tests/tips.lua. Se GEAR.md.

# 0.9.6 · Markets
Klickbara rubriker för namn, antal, styckpris, totalt värde och övervärde mot vendor. Sortering per flik under sessionen. Testa båda riktningar, långa namn och värden vid 90 procent.

# 0.9.5 · Markets
Worth selling ersätter My bags. Forever API enligt forever-api.txt i WowAddons-paketet. Kontrollera IsSellItemValid utanför och vid AH. Kräver positivt svar per stack. Sökning visar även billiga varor, fisk och mat. Grundvy kräver minst 5s över vendor efter avgift, exkluderar reservationer, consumables och kött/fisk. Ingen efterfrågedata. Testa Refresh efter Auctionator-scan. Simulerat i tests/sales.lua.

# 0.9.4 · Training
0.9.3 porträtt, namn och övergång godkända i spel. Behåll utseendet. Compare crafts borttagen från UI och sökning, beräkningar behållna. Training först under Character. Kontrollera fliken, My level, sök Mage 20 och återgå till Warrior. Kontrollera dämpade inline-ikoner även i Overview och Quick Search vid 90 procent. Alla 1271 har ikonreferens, ej visuellt verifierade. Inga nya spell-ID:n.

# 0.9.3 · Overview och Recap
Video 20261220-1031-09.9506851. Testa 90 % och 65 %. Ny toning via mask om klienten stöder det, bronsporträttram (tools/trim.js), UnitName andra returvärdet för efternamn. Kontrollera Bengt Hoven, hover på text, Add, yrkesknappar och gula kanter i spel. Recap grupperar upp till 100 sparade sessioner efter utloggningsdag, äldre poster har bara månad/dag. Pågående session visas separat. Lua-mock täcker inte verklig rendering.

# 0.9.2 • 20 december • privat alpha
Speltest kvarstår. Testa /fg, /fq Mage 20, /fq Shield Wall och Overview före/efter träning. Enbart nuvarande nivå kontrolleras för möjliga tränarköp, annars visas nästa tränarnivå. 1271 faktarader, 841 preliminära ID-matchningar. Mage och Rogue saknar ID. Ingen bedömning av köpnytta, förkrav, ras, fraktion eller rabatter ännu. Inga talangguider önskas. Nästa steg är bättre ID-täckning och tränarpositioner.
Markets filtrerar fem verktyg/hemsten och prioriterar egna yrkesmaterial tills du söker. Loot klick för preview, Alt-klick för detaljer. Compare crafts pausad. Kontrollera hover, kanter och staplar i 90 %/65 %. Esc-länk centrerad direkt under menyn, ännu inte integrerad i dess layout. Bridge oförändrad. Läs FEEDBACK.md för föregående speltest. Lua 5.1 mocktester godkända.

# FORGE 0.9.1 • personal alpha • 20 december 2026
Read DIARY.md, SOURCES.md and TESTS.md before changes. Original direction: HANDOFF-0.2.md (historical only). Speak Swedish to Max, ship English UI. Target _forever_ 1.60.1 interface 16001. Bridge 0.1.2 unchanged. Standalone, no AI, API keys, polling, quest routing, chat scanning or automated gameplay. Only dungeon-related quests belong in FORGE. Do not copy a quest log to Bridge.
Max wants a discreet personal assistant with occasional dry humour and rare money jokes. Real portrait, subtle remarks (warm, gently dry, never incessant), wealth, small timely suggestions, discreet skill bars at bottom. No XP banner, journal, featured smithing, "Your journey", audio or startup spectacle. Ask before auto-opening, per character on fresh login only. Preserve FlareUI launcher. User wants practical testing, not public release. Keep a working fallback, source, tests and diary together. Never hardcode Bengt.
Data.lua + Pack.lua (tools/compile.py) -> Core, Guides, Advisor, Economy -> Sync, Launcher, Startup, Window. Verify exact sources before regenerating. No live client here. Preserve ForgeCharacter. Custom shortcut under Settings replaces broken Bindings.xml. Replace whole folder to avoid stale XML. Never overwrite another shortcut.

Current test scope in TESTS.md. Review in WoW before declaring fixes verified. The right help column was removed for compactness. Static in-game character portrait. No model or sound. Quick Search uses a local override outside combat. Fallback /fq. Review character-specific behavior of C_TradeSkillUI.GetRecipeInfo, native tooltip comparison, override bindings and real rendering first. C_QuestLog queries by ID only. No general quest tracking.

## 0.9.1 · Private playtest

- Dungeons → Loot has a source list on the left and a separately paged equipment list on the right. All 29 instances have this layout. A boss name also works in Quick Search. 276 sources including rares and zone drops, 1,204 equipment associations and 1,126 unique gear items. One additional comparison record is a quest reward. Keep rewards under Quests. 340 distinct dungeon quests. Sources are partial, never promise every drop. The client supplies item icons. There are no boss portraits. Default All levels. The optional filter checks level and shield class, not full usability. Compare tracked stats only.
- 6 sources have no recorded equipment. BRD has Ring of Law, Ribbly Screwspigot and The Vault. DAL has Mana Wraith, DIREM has Guard Fengus and EXC has Highland Horror. These are visible with a message. Recheck variants, encounter names and shared drops before adding more. Do not equate encounter IDs with NPC IDs.
- Compare crafts now uses confirmed learned recipes across owned professions. Open the native trade window first. Default Ready in bags counts materials only. No cooldown, station or tool check. Markets opens the inventory with separate Materials and Watchlist. Prices are listings. History is recorded manually. Sale estimates include configurable fees. 1,976 item-output recipes and five static guide paths. More personalized guides and better gear evaluation remain future work.
- Quick Search chips replace or clear the prefix while retaining text. Outside click releases focus. The configured shortcut toggles search. A separate Esc menu button opens Overview. Check real keyboard routing and menu compatibility with FlareUI.
- IBM Plex Sans Medium with built-in option, pixel scale, revised bars and buttons. Only Orc and Undead get scene art by race. Other races use neutral presentation. Keep the spirit of a slightly dry assistant. No constant finance jokes or audio.
- Next step is actual WoW Forever 1.60.1 testing. See TESTS.md. Use a new ZIP and update the diary each time. Bridge unchanged.
