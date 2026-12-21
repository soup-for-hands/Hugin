# FORGE 0.16.0 • Överlämning till nästa AI

20 december 2026 · WoW Forever 1.60.1 · Personal Alpha · Interface 16001

**Börja i FORGE-0.16.0-Personal-Alpha.zip.** Packa upp den i en tom arbetskatalog. Äldre chattar, arbetskataloger och dokument beskriver delvis andra versioner. Använd denna rapport och kontrollera alltid koden. Föregående bas var 0.15.4. Max vill nu prioritera ett pålitligt, snyggt och lättanvänt addon i spelet. AI, Desktop och personlighet ligger sist. Svara på svenska. Gränssnittet ska vara på engelska.

## Nästa arbetspass • gör i den här ordningen

1. **Stabilisera 0.16.0 före fler stora moduler.** Utgå från eventuella nya skärmbilder, video eller Lua-fel. Läs FORGE.toc och tests/core16.lua. Kör hela tests/run.py. Kontrollera befintligt sparläge och nytt sparläge. Första patchförslag är 0.16.1, inget låst versionskrav.
2. **Verifiera i Forever.** Kontrollera framför allt mailboxens belopp, Auctionators skanningshändelser, faktiska priser, receptstatus och spell-ID. Ett godkänt mocktest är inte ett speltest. Utan WoW-klient, förbättra diagnostik och enhetstester och ange exakt vad som kräver verifiering. Rådata från brevlådan ska inte sparas.
3. **Gör AH-siffrorna pålitliga innan du gör snabbare köp.** Prioritera försäljningsmatchning, förlorade depositioner, osålda auktioner, prisålder och verklig avkastning. Nästa område är yrkesrutterna, därefter gear/training och övrigt enligt listan nedan.
4. **Gör research före varje större designpass.** Jämför verkliga arbetsflöden, tillgänglig källkod, datakvalitet, prestanda och licenser. Implementera självständigt. Dokumentera datakälla, version, gränser och testfall. Fråga inte om sådant som går att utläsa från koden.
5. Leverera en installationsbar zip med uppdaterade versionssträngar, START.txt och körda tester från en nyuppackad kopia. Bevara användarens WTF och äldre sparningar. Ersätt aldrig den tidigare fungerande zippen.

## Vad som faktiskt finns

| Område | Befintlig funktion | Återstående begränsning |
|---|---|---|
| Overview | Porträtt, rasgrafik för Orc och Undead, reservbild, hälsningar, Wealth, tips, Readiness, pinnad run, sex profiler och redigering | QA för höjd, opacitet och långa namn. Fler rasteman senare |
| Quick Search | /fq, tangentbord, prefix > @ # +, items, pris, recept, spells, bossar, quests, anteckningar. Nu högst 40 synliga träffar och @ med ID | Indexet är lokalt. Sökningen bearbetar fortfarande hela listan. Mät latens innan större databas |
| Professions | Detekterar egna yrken. 1 976 katalogrecept. Nu etapper i 12 yrken. BS har egen guide till 300. Planering, reserver, tillverkningskö, inköpslista, leverantörer, marginaler | Statiska etapper har olika detaljnivå. Enchanting saknar koppling för flera formler. Inte alla steg är verifierade på servern |
| Gear | 8 424 statposter i snapshot, 28 profiler, positiva procent, vapendata, slotindex, källfilter, tracked/dismiss, kartstöd, AH-budget | Provisoriska vikter. Index gäller kända jämförbara slots, inte simulerad DPS eller en global percentil |
| Dungeons | 29 instanser, 276 källor, 1 126 unika gear-items, 1 204 kopplingar, 340 quests, kedjor, kartpunkter, Run Planner och nya Compare runs | Sex källor saknar bekräftade gearlistor. Ingen beräkning av faktiska drop rates |
| Training | Nio klasser, 1 271 poster inklusive ranks. 841 poster med spell-ID i befintliga tester. Ny prioritering och kostnadstabell | Saknade ID, förändrade ranks, trainerkrav, prisrabatter och faktisk talangdetektion måste kontrolleras |
| Markets | Auctionator, säljkandidater, sortering, prisgränser, bevakning, ordrar, Profit, Queue, Shopping, Restock, Flips, Radar, Timing, Raid Watch, statistik, Portfolio och Scanner | Aktuell prislista är ingen försäljning. Flera delar bygger på begränsad historik och privata integrationspunkter |
| Journal | Anteckningar, checklistor, sessionshistorik, milestones, nu live-mål för guld, level och egna yrken | Målen följer aktuellt värde och kan gå tillbaka. Ingen automatisk gear- eller veckorapport ännu |
| Bridge | Separat Windows-prototyp 0.1.2 och lokal webbsida. Manuell och valfri automatisk sync av senaste karaktärsläget | Oförändrad. Ingen GPT-koppling, overlay, fullständig Desktop eller export av questlogg |

## Nytt i 0.16.0 och vad som behöver göras härnäst

### A. Lådor och Worth it? • Crates.lua, Focus.lua, Window.lua

- /fg crates eller Professions → Waylaid crates. 30 märkta lådtyper, 96 alternativa buntar. Välj antal tomma lådor och jämför minsta nya utlägg med lägsta totala materialvärde. Modellen får kombinera olika hela buntar mellan lådor. Väskor räknas en gång, reserver och kön skyddas. Search missing skickar söktermer, köper inget.
- Bagsökning använder engelska namn och ID 248683 som fallback för Apprentice Ore. Preview betyder att valt antal inte bekräftats i väskorna. Inköpspris för lådan, delvis fyllda lådor, bank, alts, post, verkligt orderdjup och Merchant’s Favor ingår inte. Kalla därför inte resultatet för en slutlig avkastning.
- Nästa steg är att verifiera alla 30 item-ID:n, läsa verklig tooltip vid patchar, hantera partiell fyllning och kontrollera belöning per typ och kvalitet. Jämför med CrateFillerCalculator. Lägg till kostnad per Favor först när värdet är verifierat. Ta med konkreta receptupplåsningar och skillnad mot att sälja råvarorna.
- /fq @ Copper Ore → Worth it? jämför en craft med försäljning av ingredienser efter avgift. Beaktar kända recept, fri mängd, kö, skyddat guld och egna försäljningsobservationer. Det är en bedömning av direkta recept, inte en generell AI-motor. Utöka till optimal batch och faktisk försäljningsrisk.
- Kontrollfall med simulerade priser. Tre Apprentice Ore kräver vardera 20 Copper Ore eller 20 Tin Ore. Med 25 koppar varav fem reserverade, en tenn, koppar 1s/st och tenn 50c/st ger lägsta utlägg en kopparbunt och två tennbuntar. Köp 39 tenn för 19s 50c. Alla insatser värda 40s. Vid 5 % avgift ger den använda egna malmen 19s 47c netto om såld. Lägsta totala värde väljer tre tennbuntar för 30s varav 29s 50c i nya köp. Detta är ett testfall, inga aktuella serverpriser.

### B. AH • Desk.lua, DeskUI.lua, Terminal.lua, TerminalUI.lua, Receipts.lua, Trading.lua, TradeUI.lua, Economy.lua

- /fg sales → Read receipts före uthämtning. Auto mail är valfritt. Buyer med en matchande bilaga bokar köpet. Seller ger efterfrågedata. Välj en vara och tryck på nettobeloppet, sedan Confirm sale för att bokföra mot en öppen position. Bara entydigt namn och tillräckligt antal erbjuds. Kontrollera alltid om spelaren farmat en del eller redan bokat manuellt. /fg trades kan ångra senaste post och släppa kvittot. /fg portfolio använder viktad anskaffningskostnad.
- En retur är ingen ny position. Senast lästa brevlåda visar engelska ämnesindikatorer för expired/cancelled samt returned-flagga. Onlinehändelser räknas separat. Vi saknar varaktig koppling mellan utläggning, retur, omannonsering och försäljning. Förväxla inte antalet synliga brev med historisk returfrekvens.
- Kontrollera GetInboxInvoiceInfo med bud under buyout, verkligt köppris, stackantal, avgift, deposition och fördröjda brev. Dubblettskydd bygger på beräknad utgångstid ±120 sekunder och kan missa två identiska ersättningsbrev. Matcha nästa version med stabila ID:n där de finns. Redovisa osäkerhet vid namnvarianter och gammalt kvitto före inköp. Dubbla inte manuellt registrerade affärer.
- /fg terminal → Depth → Sell plan visar nollresultat, ROI-mål, egen försäljning och P/L vid begärt pris. Prisgraf med högst 24 observationer och separat manuell historik. Lokala observationsdatum är inte serverns tidpunkt för avslut.
- /fg acc granskar högst 28 dagar, minst fem tidigare datum. Historiken är begränsad till 168 timposter per item, så intensiv sampling kan täcka färre dagar. Dagens värde ingår inte i referensen. Prioriterar tidigare fall på minst 20 % följda av återhämtning till 95 % av toppen. Döljer tre fallande observationer med minst 10 % total nedgång. Dessa tumregler är inte prognoser.
- /fg scanner har opt-in för Auctionator, max en begäran per 30 minuter medan AH är öppet. Larm för egna prisgränser, kontrollerade flips och högst ett återhämtningsuppslag per skanning med försäljningsunderlag. Det senare är en ledtråd, ingen köporder. Kontrollera båda skanningslägena mot installerad Auctionator. Mät belastning på stora marknader, särskilt F.accumulation och cacheanrop.
- /fg terminal → Flips kräver nyligen kontrollerat orderdjup, budget och för återförsäljning tre kvitton med antal på två importdatum under sju dagar. Granska egna annonser i My Auctions. Tom lista kan vara korrekt. /fg gph finns och behöver inte byggas om nu.
- **Nästa utveckling**. Riktad, strypt watchlist-skanning. Klickbar notis med verkligt djup, maxpris och maxantal. Avbryt om priset ändrats. Endast manuellt bekräftade köp inom klientens regler. Beakta bedrägliga utstickare, osålt lager, antal återannonseringar, kapitalbindning och förlorade depositioner. Logga signaler och verifiera efteråt om de följdes, vad som såldes, nettovinst och tid till försäljning. Visa bortfall och osålda varor. Backtesta utan framtida data. Testa mot ForeverFlip, Forever Auction Sniper, AH Trader och Auctionator. Automatisering av händelser och supply shocks är bortprioriterad.

### C. Yrken • Paths.lua, Guides.lua, Data.lua, Planner.lua, Pack.lua, TradeFacts.lua

- /fg prof → yrket för guide. Plan skill → Full route för prognos. Första kostnadsplanen jämför två giriga strategier och använder den bättre för valt mål. Den förbrukar material en gång, räknar återanvändbara delprodukter och slutar vid brist på prissatta inlärda orange recept. Full route använder AH-priser och räknar med en poäng per orange craft. Försäljningsläget väljer efter lokal listmarginal. Det är inte en global optimering.
- Reserve route ersätter tidigare reservation. Supplies visar material och länkar tillbaka. Räkna om efter crafting och släpp gamla reservationer. Kontrollera att inte samma mängd används av både leveling och crafting queue. Lägg till automatisk omplanering, säkert byte mellan planer och prisstämplar.
- Prioritera tillförlitliga grön/gul-sannolikheter, alternativa vägar, träningskostnader, källor till saknade recept, vendorpriser och rätt paketstorlek i prognosen. Planera över flera ranker först när krav och kostnader finns. Gathering behöver kartor och säkrare routes. Kontrollera alla etapper mot klienten, särskilt sena recept och Enchanting utan vanligt output-item. Sammanställ fakta med egen text och bevara källor.

### D. Karaktär, gear och dungeons

- /fg study eller Training → Priorities. Visar de senaste fyra nivåerna till vald horisont 2, 4 eller 10 nivåer framåt. Klass- och rollregler prioriterar vissa spells. Klick ändrar alla ranks för namnet. Later filtreras bort från påminnelser. Okänd inlärning markeras och utesluts från förfallen summa. Användaren vill inte lära sig allt bara för att det går.
- Nästa steg i Trainer.lua, Training.lua och Focus.lua är verifierade spell-ID:n, korrekta gamla ranks, tränarpositioner, fraktionskrav, skäl för rekommendationer och manuell profil som tydligt skiljs från automatisk detektion. Verifiera med What's Training.
- /fg gear → Auction House ger sortering per slot på poängökning per guld, eller score per guld för tom plats. Budgetfilter använder guld över sparmålet. Uppgraderingar ska ha positiv avrundad procent. Behåll synliga framtida levelkrav och exkludera profession tools. Kontrollera budgetläge när pris ändras medan fönstret är öppet.
- Upgrades.lua, Weapons.lua, GearTips.lua, GearFacts.lua. Jämför Pawn, GearQuest och WoWSims. Samla referensfall för alla 28 profiler. Viktigast är procs, setbonusar, specialeffekter, vapenhastighet, båda händerna åt båda håll, dual wield, racials, feral, random suffix och blandade stats. Använd explicit osäkerhet när underlag saknas. Ingen fejkad procvikt eller DPS-procent.
- /fg runs rangordnar möjliga uppgraderingsslots, spårade föremål, aktiva quests och möjliga pickups. I listan finns nivårelevanta, pinnade eller andra relevanta instanser. Intelligence.lua och Route.lua behöver kontrollerade questkedjor, alternativa belöningar, klass/faktion, kartnålar och kostnad i tid. Sök källor för de sex saknade lootlistorna, bossporträtt och drop rates. Räkna inte okänd dropchans som 100 %.
- /fg goals ger guld-, level- och yrkesmål per karaktär. Guldmålet är en reserv i FORGE:s beräkningar, ingen spärr i spelet. Lägg senare till automatisk avprickning av gearmål, veckohistorik och personliga sammanfattningar.

### E. Gränssnitt och stabilitet

- Window.lua, Dashboard.lua, Startup.lua och Launcher.lua. Mörk klassisk WoW/FlareUI, dämpat guld, lugna ikoner, tydlig aktiv flik, tillbakaknapp och inställningar under kugghjul. Behåll IBM Plex Sans och godkända Overview. Undvik en vägg av tabeller och upprepade klick.
- Testa 90 % scale och 65 % opacity samt 100 %. Kontrollera hover, kanter, staplar, långa engelska texter, rubriker, Esc, combat, rörelse vid sökning och tangentkonflikter. Nya sidor är funktionstestade i mock, inte visuellt godkända. Kontrollera Back efter paginering och redigering i delade paneler. Kontrollera att snabba AH- och baghändelser inte orsakar lagg.
- /fq > mining, /fq @ Copper Ore, /fq @ 2770, /fq # sfk och /fq + Save for mount. Sökresultat kapas efter 40. FlareUI kan använda /fg home och /fq som makron. Inget krav på egen radialmeny.
- Använd /fg check och kontrollera datarevision vid patch. Verktyg i tools/ bygger delar av offlinepaketet. Nästa steg är versionsmanifest, verifieringsdatum per källa, diff av nya data och återställning om uppdateringen blir fel. Behåll licenser och attribution.

## Speltest innan status får kallas grön

1. Säkerhetskopiera gamla FORGE utanför AddOns och byt endast FORGE-mappen med spelet stängt. Behåll WTF. /fg check ska visa 0.16.0. Testa både befintlig karaktär och en annan klass. /reload ska behålla mål, bevakning, kö, befintliga anteckningar och layout.
2. Öppna yrkesfönstren, uppdatera Auctionator, prova plan, reservera, gå tillbaka och öppna Worth it? på ett reserverat material. Säkerställ att råvaran inte rekommenderas för dubbel användning. Prova lådor med noll, en och flera möjliga buntar.
3. Testa ett billigt AH-köp, två identiska brev, läs om, hämta ett och läs om. Testa gåva, COD, återlämning, utgången och avbruten auktion. Sälj en del, bekräfta ett kvitto en gång, kontrollera kalkylen och ångra. Kontrollera att köppris och innehav stämmer efter /reload.
4. Testa Auto scan och klockan, stäng AH under väntan, öppna igen, simulera gammal cache och ofullständigt orderdjup. Inga falska köpbesked. Testa att målets guld inte föreslås till en flip.
5. Kontrollera Protection Warrior med sköld, framtida shoulders, två ringar, tom slot och verktyg. Jämför minst en caster och en annan roll. Kontrollera /fg runs, start-NPC, kedja, dungeon entrance och quest completion.
6. Om något fallerar, be om första Lua-felet med fil/rad, kommando, skärmbild och versionsnummer. Undvik att samla privata meddelanden eller kontouppgifter.

## Sist i kön och bortvalt

**Senare** ska Desktop inkludera Bridge, starta enkelt, visa aktuell kontext och spara konversationer. Overlay och GPT ska kunna använda karaktär, inventory, gear, professions, ekonomi och relevant progress. Undersök tillgänglig officiell autentisering och kostnad då. Ingen fungerande ChatGPT-kontointegration har fastställts. Behåll vanliga paneler även när AI är avstängd.

**Personlighet sist.** Spara de här replikerna för sällsynta och faktabaserade händelser.
- Your Blacksmithing department has been operating at a loss for three consecutive days.
- Your Copper Ore position has depreciated by 42%. Diamond hands, presumably.
- Your Mining department continues to subsidize your Blacksmithing addiction.
- Mount acquisition has been postponed due to irresponsible capital allocation.
- The shareholders are pleased.

**Återinför inte** separat Database-flik, Compare Crafts, eget Equipment Manager, två sparade set, talent builder, allmän Questie-ersättare eller fristående What If-simulator. Behåll DBM, Questie, RestedXP, Details, Threat Plates, FlareUI och befintlig väskhantering. Loot Triage, Secrets och Loot Sparkles är ännu inte fullt ersatta. Pensionera inte Pawn eller Auctionator utan kontroll.

## Tekniskt underlag

Kör från FORGE-katalogen med Python och lupa som stöder Lua 5.1. Kör python tests/run.py. Vid leverans 52 PASS-grupper, varav åtta nya i tests/core16.lua. Tester använder avsiktligt simulerade priser, karaktärer och API-svar. Se docs/SOURCES.md och docs/TESTS.md. En kopia av rapporten finns i docs/CORE-0.16.0.md.
