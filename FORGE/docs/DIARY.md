# 21 December 2026 • FORGE Intelligence 0.21.0

- Built from the verified 0.20.0 archive. Preserved the Advice key and user-edited layouts. Moved the default card, added a category, and connected the heading, footer, search and settings.
- Shared the readiness, crate, tracked item, reserved batch and skill checks across the panel and event-driven notices. Added a broken-slot check, training budget, dungeon hand-in zone, personal goals and explicit price targets.
- Tested live-state changes with simulated events and delayed timers. Checked one winner per burst, stale clicks, zoning, combat, dismiss, preview, cooldowns, scanner suppression, custom layouts and Off. Restricted background work in Important mode. 85 groups passed. Still needs an in-game check.

# 21 December 2026 • Combined build 0.20.0
- 0.18. Verified pinned JSON hashes, indexed equipment facts and documented the limits of profile weighting. Tested a warrior with a shield and a dual-wield setup, set losses, proc evidence, comparison controls and profile selection.
- 0.19. Cross-checked fixed dungeon sources, excluded bind-on-equip world loot from the extension, expanded three empty encounters, added a map-aware preparation list and separated turn-in rewards from repeat-run totals.
- 0.20. Connected the dashboard, gear bags, skill targets, training cost, crate supplies and live dungeon context. Added state-based skipping. Found stale quest state when navigating during a cache experiment. Corrected explicit navigation invalidation and added regression checks. Updated the two dataset cardinality tests. No live client or Bridge changes.

# 0.17.0 • 20 December 2026
Broadened the work beyond AH at the player's request. Traced a missed Charge rank, a known turn-in hidden behind the quest log, duplicated dashboard advice and Smithing-only Recap. Implemented direct actions, manual or automatic spec choice, goal and equipment milestones, multi-profession history and skill-based route updates. Added tests/overview17.lua with a 540-case class and level sweep. No live WoW client used. See HANDOFF.md for limitations.

# 0.16.2 • 20 December 2026
Bag detection and crate cost hotfix from 0.16.1. Replaced the single Apprentice Ore ID fallback with all labelled Forever IDs. Separated the professions heading and button, exposed missing-material costs for every alternative, added hover advice and retained the mixed batch planner. Fresh Lua simulation only.

# 0.16.1 • 20 December 2026
Reviewed user recording 18.47, including spoken feedback about duplicated controls, ambiguous price signals, invisible scan state and the 1g underpriced shoulders. Removed vendor results and the extra Markets tool directory after that review. Switched to sale estimates per item and a three-choice sidebar, removed manual portfolio entry from the UI, added mailbox reconciliation and checkout observation. Integrated intermediate steps into the crafting queue. No live client available. See HANDOFF.md.

# 0.16.0
Core pass. See CORE-0.16.0.md. No Bridge changes.

# 0.15.4
Added Desk, Portfolio, Trades, Accumulation, scan hooks, bell and buyer invoice import. Bridge unchanged. See README for scope.

# 0.15.3 • AH
Skiljer cachetips från bedömda köp. ROI, kö, lagerutrymme baserat på egen veckovolym, nästa konkurrerande prisnivå, full nivå till verkligt totalpris och gemensam budget. Raid Watch med manuellt startdatum och receptkopplingar. Quick Search hittar fler ekonomivyer. Bridge och sparformat behållna. 0.16 pausad.

# 0.15.2 · 20 december 2026

Studerade liknande Forever-addons. Byggde Radar, Depth, Timing, Restock och Gold / h. Prisavvikelser och tunna prisnivåer markeras utan att tillskriva säljaren en avsikt. Såld- och utgångenaviseringar räknas separat från postens kvitton. Värderingen av väskor redovisas separat från pengaflödet. Tester med 524 simulerade materialpriser, partiella sökresultat, lager, budget och aktivitetsjämförelser.

# 0.15.1 · 20 december 2026

Efterfrågan uppskattas via egna betalda AH-kvitton. Ingen slutsats om osålda eller avbrutna auktioner. Proven använder lägsta av medianen efter avgift och aktuellt beräknat netto per enhet. Varnar om ny batch med befintligt lager och kö passerar sjudagarsvolymen. Enbart simulerat speltest.

# 0.15.0 · 20 december 2026

Jämförde arbetsflöden i TradeSkillMaster, CraftSim och Auctionator. Ny vinsttavla med inlärda recept, budget, avkastning, råvarujämförelse och lägre försäljningspris som scenario. Delad inköpslista, maxpris för ett ändrat material i taget, tillverkningsordning, köskydd, bevakning och AH-sökning. Testade flerstegssmide, vendorpack, överblivet material, saknade priser, blockerad sökning och 1 591 simulerade recept. Rensade även bort överflödig kod i Supplies-modulen.

# 0.14.0 · 20 december 2026

Kombinerade 0.13 med 0.14. Behöll utseendet. Prioriterade råd och en fäst quest, separat status för inlämning, aktiva mål, misslyckade uppdrag, upphämtning och kedjor. Run planner väger samman kända uppgraderingar, inloggade uppdrag, förberedelser och ingångar. Lade till kedjevyn efter önskemål om start, mål och förkrav. Rättade dubbelräkning i den samlade loggen när samma ID hör till två instanser. Kontrollerade samtliga instanser och testade givarens position separat från ingången i SFK.

# 0.12.0 · 20 december 2026

Byggde om fönstret med porträtt, bred banner, två kolumner och en sidopanel för detaljvyer. Sex redigerbara profiler, elva moduler, tre storlekar, sidbyte, valfri Journal och en fäst instans. Milestones följer nya nivåer och passerade 25-steg i yrken från första observationen, högst 100 poster. Äldre reservationer utan namn hanteras. Nya tester i tests/dashboard.lua. Speltest återstår.

# 0.11.0 · 20 december 2026
Gear Index och utrustningskällor. Ny databyggare, källfilter, specval, slotlista, dungeonprioritering, spårning, återställning och karta där positionen är känd. Tester finns i tests/upgrades.lua. Klienttest återstår.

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

# FORGE 0.9 • privat test • 20 december 2026

Utgångspunkt: originalet 0.2.0 med Bridge 0.1.2. Originaltesterna körda med Python + lupa.lua51, alla gröna. Behåll originalzippen. Avsikten är en personlig speltestversion.

Etapp A. Direktlänken till WowAddons-paketet fungerar trots tidigare 401 på metadata. Kontrollerade licenstext, tabeller, skillgränser och ingredienser. Filtrerat recept med fullständiga namn, valt bossloot och extraherat dungeonquests utan routes. Boss-ID är inte NPC-ID. Hashar i tools/compile.py. 29 instanser, 340 unika uppdrag, 343 kopplingar, 1976 recept, 68 nya gearposter. First Aid: gamla bandagegränser stämmer med cloth-vägen, kompletterat med Expert-boken. Blacksmithing utökad till 300. Gammal sessionshistorik med osäkra utloggningsvärden arkiveras. Ingen förändring i Bridge.

Etapp B. Nya vyer skrivna för porträtt, lågmälda notiser, per-karaktärsval, direktbindning i Settings, prisobservationer, receptblad och dungeonquests. Status hämtas per quest-ID i spelet. Ingen questlogg till Bridge. Nästa: koppla in vyer och testa.

Etapp C. Vyer inkopplade, sökningen prioriterar kortnamn, Lua 5.1 regressionstest går igenom. Milstolpe sparad före fördjupade tester av 0.9. Ingen WoW-klient körd. Om avbrutet här: testa nya flöden, granska UI, uppdatera äldre dokumentation och packa slutversionen.

Etapp D. Testerna fångade att ”bs” fick för låg prioritet efter katalogimport. Införde ordnade träffgrupper och återanvändning av statiska sökposter, dynamiska poster för väskor, yrken, questfilter och journal. Lade till yrkesvis Compare prices, separat yield, senaste fungerande sessionsvärden, max 12 olika prisobservationer per vara för max 80 varor, 10 sessioner. Verifierade spelmock med riktig Lua 5.1, alla 29 instansflikar, enskild queststatus, gear, recept, pris, inloggningsfall, ekonomifall och bakåtnavigering. Originalet ligger kvar i ursprunglig uppladdning. 0.9.0 klar för första riktiga speltest. Ta videofeedback innan mer utbyggnad.

## 0.9.1 · 20 december 2026

Speltestet av 0.9.0 ledde till klickbara sökfilter, fokus vid klick utanför, kortkommando för att stänga och en knapp vid Esc-menyn. Bytte liten text till IBM Plex Sans Medium, justerade skala, knappar och staplar. Karaktärens ras väljer Orgrimmar eller Undercity. Övriga får neutral vy. Glesare ekonomiskämt.

Markets fick väskor, material och bevakning. Compare crafts väljer bekräftat inlärda recept. Ett uttryckligt nej från klienten ersätter äldre besked. Materialkrav och avgift visas. Sågs i test att en tidigare positiv receptkontroll låg kvar. Rättat och omtestat.

Efter exemplet från Hall of Thanes byggdes bossval och utrustning sida vid sida för samtliga 29 instanser. Separata sidor för bossar och loot, genväg via namn, färg och typ på föremål, ägandemarkering och jämförelse. 1 126 unika föremål i 1 204 kopplingar. Questbelöningar hålls isär. Sex källor saknar bekräftad utrustning. Se HANDOFF.md.

Lua 5.1 med simulerad klient testade alla 276 källor, bläddring, återgång, sökning, recept, prislistor, meny och inloggning. Ingen riktig WoW-klient körd för 0.9.1. Nästa steg är speltest. Bridge är oförändrad.
