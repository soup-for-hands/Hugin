# 0.22.0
Run python -u tests/run.py inside FORGE with lupa.lua51. Ask tests cover lookup, map pins, zone, supply reservations, missing APIs, gear-independent realm identity and price fallback. In Bridge run go test -buildvcs=false . with Go 1.25.5 and optionally point FORGE_SAMPLE_DIR at private houses22, items22 and history22 JSON captures. Build natively and run python integration.py /path/to/bridge with CHROME pointing to a Chromium executable. That test intercepts the price panel request with a synthetic browser fixture. Go tests separately exercise the feed parser. Verify the Windows application and WoW manually before trusting advice.

# 0.21.0 • Intelligence

Run python -u tests/run.py inside FORGE with lupa.lua51. 85 simulated PASS groups. Six groups in tests/notices21.lua use the manifest and mocked frames, costs, quest log, containers, events and timers. No live WoW, rendering, frame overlap or addon compatibility validation.

## In-game checks

1. Confirm /fg check shows 0.21.0. Check the right column in an untouched Default and the footer on Merchant. Verify customized layouts and hidden Journal persist.
2. Run /fg intel and press Test. Check legibility and position on 1080p and 1440p with FlareUI. Verify hover, × and eight-second expiry. Choose Important, reload and verify persistence.
3. Start with at least three general bag slots free. Close FORGE and drop to one. Verify one clickable notice and no repeats for bag sorting. Reopen Supplies. Verify damaged gear points to the correct slot.
4. Choose All tips. Test a tracked drop, a class trainer unlock, a confirmed budget crossing, one crate with unreserved materials, and a pinned hand-in. Space tests by at least 90 seconds. Avoid retesting the same token for ten minutes. Check the actual UI latency of SPELLS_CHANGED and PLAYER_LEVEL_UP.
5. Verify temporary combat changes produce no stale notices, and a still-current change after combat shows at most one. Test a watched target after a completed scan with the existing bell disabled. Off should leave Intelligence visible with no automatic notices.

# 0.20.0 • Three-pass regression suite
Run python -u tests/run.py inside FORGE with lupa.lua51. 79 PASS groups including nine in tests/intelligence20.lua. Simulated only. The existing encounter test visits all 276 boss groups and 1,366 links. New tests include weapon profile and dual-wield gates, lost and gained set bonuses, rate confidence, profile explanation, source metadata, mutually exclusive rewards, quest stops, navigation, updated advice, savings and crate holds, active instance identification and event invalidation.

## Client checklist

1. Load a copy of the previous profile and a fresh character. /fg check should print 0.20.0. Confirm chosen spec and inspect the same weapon with Arms and Protection. Compare shield value, speed and proc evidence with the client. Check an actual set swap.
2. Pin Shadowfang Keep in Undercity if eligible. Open /fg runs and /fg run sfk. Check Before you go, pickup coordinates, quest status, reward options and how the first pending step changes after a turn-in. Confirm a ready reward does not increase repeat-run slots.
3. Enter a known party instance. Check /fg check, /fg next, /fg run, /fq and leaving the instance. Confirm the original pin survives. Check an objective after progress and an equipped tracked drop. Confirm the two Blackrock Spire wings manually.
4. Skip a suggestion and restore it. Move a reserved material, confirm no false crate readiness, then check a price against spare gold and trainer estimates. Confirm no automatic trade.
5. Check mouse hit areas, long names, color and clipping at 1080p and 1440p with the usual 65% UI scale. Verify combat hiding, frame time during bag and quest events, Auctionator integration and mailbox receipts. None of these live checks is claimed by the simulation.

# 0.17.0 • Lua 5.1 simulation
Run python -u tests/run.py inside FORGE with lupa installed. Full suite has 70 PASS groups. tests/overview17.lua exercises reminders, unknown and superseded ranks, all 540 class and level combinations, personal shortcuts, a named SFK hand-in, map fallback, chain jumps, legacy and mixed session data, target crossings, equipment events, route materials and intermediate outputs. The sweep checks logic on packaged data. It cannot verify the actual spell IDs, prices or eligibility.

Live checks still needed in Forever

1. Open /fg check and /fg home on an existing save. Pin SFK or an appropriate dungeon. Try the title and quest line separately. Open /fq without typing. Verify a ready quest's NPC and Map turn-in against the quest log.
2. Compare your spellbook with /fg study and the trainer. Defer a Core spell and restore Auto. Switch spec and restore Auto spec. Watch the advice row at level-up.
3. Set a reachable profession target. Reserve a short orange route and gain one skill point. Compare the remaining requirements, earned milestone, /fg recap and final release. Confirm manual batches survive and queue quantities do not change. Check history after reload.
4. Track a future upgrade, obtain it and then equip it. Only equipping should complete tracking. Verify a single entry in /fg milestones.
5. Check wrap and hit areas at 1080p and 1440p with the usual UI scale. Continue the 0.16.2 and 0.16.1 client checks below.

# 0.16.2 • tests/crates162.lua
Run python -u tests/run.py. Simulate all 30 IDs without English names, repeated stacks, reagent bag, sealed and unidentified items, legacy slot ID, direct count fallback, quantities after reserves, alternate bundle costs, missing and older prices, tooltip, scanner and bag refresh. Check on a live character with one empty crate and an incomplete bundle, then move or fill it. Verify the list updates, that Check prices resolves missing quotes at the AH, and compare the suggested purchase against the exact tooltip. Test the actual 1080p UI. No in-client test performed.

# 0.16.1 • Lua 5.1 simulation
Run python -u tests/run.py inside FORGE. The suite includes tests/markets161.lua and tests/purchases161.lua. Earlier navigation checks now follow the simplified UI. Legacy ledger math still has direct tests.
- A single pair of shoulders priced at 7g on an earlier scan and 6g now yields a 65s conditional gain at 5%. An isolated first price and vendor-only discounts stay out. Check savings, controls, duplicate items, own listings, fee math, 50,002-row chunking and cancelled scans.
- Test item and commodity success, failures, duplicate notifications, mismatched bids, average cost, unknown cost, mail deduplication and explicit opt-out.
- Live checks still needed. On Forever open the AH with Auctionator 360, inspect scan state during both scan modes and verify a single-item search. Check shortcut overlap and long item names at normal UI scale. Test one ordinary purchase and one multi-price commodity purchase, then open the mailbox, reload and reopen. Check that the debit is exact and appears only once. Compare net proceeds with the actual seller invoice. Check disabled Auto mail, no Auctionator and an existing save. The simulations cannot verify WoW event order, hook availability or rendering.

# 0.16.0
Use python tests/run.py with lupa.lua51. See tests/core16.lua and CORE-0.16.0.md for acceptance and client checks. No live verification claimed.

# 0.15.4
Simulated Lua tests in tests/desk.lua. Live checks pending. Compare an actual buyer invoice to AH price, read twice, collect one, recheck, inspect an expired listing, verify undo. Test both Auctionator scan modes, combat, sound and closing the AH.

# 0.15.3 • Test i Forever
1. Kontrollera /fg raids, Sample raids, Mark start now och Rolling 24h. Förvänta Sampling före tillräcklig historik. Kontrollera att lista och detalj länkar samma ingrediens och produkter.
2. Vid brevlådan importera betalda kvitton. Läs dem igen för dubblettkontroll. Öppna My Auctions, testa Leads, Search leads och därefter exakt AH-sökning. Se All → vara för orsaken till utebliven Flip.
3. Jämför faktisk lägsta nivå inklusive hela stackar, konkurrent, maxpris och budget. Efter fem minuter utan ny sökning ska köpsignalen försvinna vid Refresh. Testa med 90 procent skala och 65 procent opacitet.
4. Offline kör python tests/run.py med lupa.lua51. Se tests/terminal.lua för testfallen.

# 0.15.2 · Klienttest

1. /fg check, Full Scan i Auctionator, /fg terminal → Scan mats. Upprepa samma timme. Kontrollera att observationer inte multipliceras. Jämför igen efter tre tidigare timmar över två datum.
2. Sök på Bronze Bar i AH. Välj varan i FORGE och prova Depth → Refresh. Jämför volym, pris per enhet, antal och lägsta köpbara stack. Kontrollera egna auktioner och partiella resultat.
3. Timing → Sale signals. Kontrollera om en onlineförsäljning ger exakt en avisering. Kvittoimport ska inte ändra räknaren.
4. Prova /fg restock efter import av kvitton. Kontrollera att en aktiv auktion minskar behovet, att utgången lagerbild spärrar köande och att ett tillagt jobb minskar behovet.
5. Logga två pass med /fg gph på samma plats. Kontrollera plånbokens förändring, uppskattning av väskor och tidsviktat snitt efter Finish.

python tests/run.py inkluderar tests/terminal.lua med simulerade API-anrop. Klientrendering och serverstöd är inte verifierade.

# 0.15.1 · Första speltest

1. Öppna brevlådan med minst ett betalt AH-brev. /fg sales → Read receipts innan du hämtar guldet. Jämför antal, bruttobelopp och avgift mot brevet. Läs två gånger och kontrollera att summorna inte dubbleras.
2. Aktivera Auto mail och öppna brevlådan igen. Kontrollera att väntande betalningar och vanliga brev inte räknas. Testa /reload.
3. Öppna yrken, uppdatera Auctionator och prova Proven när du har minst tre prissatta kvitton med antal för samma vara inom 30 dagar, varav minst ett under senaste veckan. Kontrollera varningen vid större batcher.

tests/receipts.lua simulerar kvitton, dubbletter, tidsfönster, saknade antal och priskalkyl.

# 0.15.0 · Första speltest

1. Kontrollera /fg check. Öppna Mining och Blacksmithing, skanna med Auctionator och välj /fg gold → Refresh. Jämför All learned med din receptbok. Obekräftade recept ska saknas.
2. Välj ett känt recept. Jämför mängder och avgift i Buy or craft med egna priser. Kontrollera att stresstestet bara påverkar tavlan.
3. Lägg två jobb med gemensamt material i kön. Kontrollera att befintlig reservation går först och att lediga material inte räknas två gånger. Jämför Shopping, Steps och Markets. Prova /reload och öppna yrkena igen.
4. Prova Stack totals och Search AH med stängt och öppet AH. Sökningen ska bara innehålla AH-material. Kontrollera namn och mängd manuellt. Markera jobb Done när de är tillverkade.
5. Bevaka ett material, ange prisgräns, prova Snapshot och Search hits. Kontrollera Overview, ta bort bevakningen och kontrollera att målet rensas.

python tests/run.py kör samtliga tester inklusive tests/trading.lua. Lua-mockarna verifierar inte den riktiga klientens API eller rendering.

# 0.14.0 · Speltest

1. Kontrollera /fg check. Öppna /fg advice och prova länkarna. Jämför Compact och Expanded i Advice. Profilerna ska finnas kvar.
2. Öppna /fg run sfk. Testa Map entry, Track och Untrack. Jämför antalet platser med den utrustning du bär. Run planner gäller aktuell nivå även när Upgrades visar framtida alternativ.
3. Quests → Arugal Must Die → Route & prereqs. Kontrollera Dalar Dawnweaver och Silverpine 44.2, 39.8. Bläddra till ingången och inlämningen. Kartmarkörer kräver stöd av klienten.
4. Som Horde, prova /fg run rfc → Quests → All → Hidden Enemies. Kontrollera ID 5728, 5727 och 5726. Pröva First pending step om tidigare steg återstår.
5. Följ ett aktivt uppdrag via /fg quests. Testa Focus quest, /reload, målprogress och inlämning. Kontrollera att inga dubbla rader visas, att inlämnade försvinner och att ingen belöning från avslutade uppdrag föreslås i Run planner.

python tests/run.py kör simulerade tester inklusive tests/intelligence.lua. Kontrollera även i riktiga klienten.

# 0.12.0 · Första speltest

1. Kontrollera /fg check och /fg home. Granska text och staplar i 100 % samt din normala skala. Ta gärna en skärmbild i originalstorlek.
2. Prova /fg layout. Flytta Training, ändra storlek och byt profil. Växla tillbaka efter /reload. Kontrollera en annan karaktär separat.
3. Visa alla moduler i Expanded och bläddra genom tre sidor med Journal aktiverad. Återställ endast testprofilen.
4. Skriv en anteckning. Stäng av Journal i Settings. Kontrollera meny, Overview, Back och sök. Slå på och läs anteckningen.
5. Öppna /fg sfk och välj Pin here. Öppna den fästa instansen från Overview. Kontrollera loot och Unpin.
6. Jämför lediga vanliga väskplatser, Hearthstone och hållbarhet med spelet. Kontrollera Milestones efter nästa nivå.

Automatiskt test med Python och lupa från FORGE-mappen körs med python tests/run.py. Simulerad Lua 5.1 verifierar logik och klickflöden. Visuell rendering och riktiga klienthändelser återstår.

# 0.11.0 · Speltest
1. Prova /fg gear med 90 % storlek och 65 % opacitet. Kontrollera tänkt spec. Granska axlar, båda ringarna och huvudhanden. Ingen procent ska visas mot en tom plats.
2. Jämför Quests med Dungeon loot och Blacksmithing. Kontrollera krav, koordinater, kartnål och tillbaka. Now → +5 → +15 ska inte höja eller sänka själva indexet.
3. Öppna Runs, klicka på ett föremål och öppna Loot. Back två gånger ska visa samma lista. Prova Track, Tracked, Dismiss och återställ via Dismissed items. Testa också efter /reload.
4. Kontrollera Auction House med och utan Auctionator. Mät eventuell paus vid öppning. Byt utrustning och kontrollera om värdena uppdateras.
Offline körs python tests/run.py med lupa från FORGE-katalogen. Tester simulerar API-anrop och kan inte verifiera klientens utseende eller speldata.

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

# 0.9.1 · speltest

1. Kontrollera versionen med /forge check. Testa /forge reset för centrerad 100 % skala och jämför IBM Plex Sans med WoW i Settings. Läs liten text, kontrollera staplar och yrkesknappar. Orc ska visa Orgrimmar även i Undercity. Undead ska visa Undercity.
2. Skriv /fq # Faldrim Anvilmar och välj träffen. Växla mellan fyra bossar. Välj Plunder och Golemheart Stave. Testa Back, Dismiss, Show dismissed och Restore. Öppna Dungeons → Loot på en annan instans. Prova /fq # General Drakkisath och Next. Testa även Quests i SFK.
3. Prova Alt+Space om det är din valda tangent. Skriv text, byt mellan #, @, > och + och klicka igen för att avmarkera. Klicka utanför och testa B. Prova att stänga med samma kortkommando när du skriver. Öppna via Esc utanför strid.
4. Öppna WoW:s yrkesfönster. Compare crafts → Refresh. Jämför Ready in bags och All learned med vad karaktären kan. Imperial Plate Leggings ska vara borta om receptet inte är inlärt. Testa Markets → Materials → Bronze Bar → Watch item → Back → Watchlist. Jämför med Auctionator.

Kör python tests/run.py med lupa.lua51 från FORGE. Testerna simulerar API-anrop och navigering. Kontrollera verkliga typsnitt, textklippning, ikoner, avgifter, tangentbord och eventuella Lua-fel i klienten.

# 0.9.0 · testdagbok
Kör python tests/run.py från FORGE med lupa.lua51. Godkända mocktester på källkoden och ompackad version. UI-mocken renderar inte och saknar bl.a. verkliga Blizzard-skydd, fontmått, item cache och klientens sparformat. Inget FPS-löfte.
- Kontinuitet för 1–299, 22 guideposter mot recept och alla ingredienser, 1 976 katalogposter, mängd, pris och saknade värden. Fyra smältningar med två bars per gång och ett materialunderskott. Reservation, prishistorik, navigering, länkvyn, jämförelse och widgetåterbruk.
- 29 dungeonvyer, 340 unika uppdrag, filter för Horde Orc Warrior i SFK, completion och quest reward, slotdelta, dismissal, Ctrl/Shift-hanterare. Inte fullständig källverifiering av varje datapost.
- Nya karaktärer, ja/nej, återinloggning, reload, combat, arkivering, avslut, negativ XP, tomma värden, humor, direktbindningens konfliktlogik, /fq, loggutskick till mock. Bridge bytejämförd med 0.2.0-paketet. Ingen Windows-körning.
## Max: testa i den här ordningen
1. Första inloggningen: välj Enable. Syns spelarporträttet, Wealth, hälsningen och yrkena? /reload ska inte öppna något, ut- och inloggning ska öppna igen. Prova att stänga av i Settings.
2. Testa en ledig tangent i Settings → Shortcut, även efter /reload. Jämför med /fq. Kolla att FlareUI fortfarande fångar ikonen. Fönstret döljs när strid börjar.
3. /fq # sfk ska öppna Quests. Titta på starter, belöning och status. Öppna Loot, jämför ringar, testa Shift/Ctrl. Uppdrag utan registrerade belöningar ska inte tolkas som bevis för att belöning saknas.
4. Öppna ditt riktiga yrkesfönster. /forge prof → Recipes → Learned. Jämför med det du kan. /fq > smelt bronze ska visa två bars per craft. Auctionator → kontrollera listpris, material, net per craft och historik. Record price sparar manuellt. Sök också en vara utan pris.
5. Jämför Recap efter ett guldbyte och normal utloggning. Kontrollera vid behov loggtillväxt och FPS med sync av/på. Skicka inte hela loggar eller privata länkar.
