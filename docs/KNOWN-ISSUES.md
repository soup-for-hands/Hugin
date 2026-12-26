# Issue-register – öppna från speltest och diskussion
Status: pass 0003 har triagerat registret mot 0.25.1; se detaljrapporten för vad som är reproducerat respektive återstår. Tidigare speltestrader bevaras. P0 = blockerar tillit/spelbarhet, P1 = hög, P2 = polish. Prioritering föreslagen av AI.

| ID | Prioritet | Observation / önskat resultat |
|---|---|---|
| UI-001 | P1 | Banner klämd, beskuren och AI-aktig; riktiga miljöreferenser, korrekt proportion/fade. |
| UI-002 | P1 | Banner och porträtt tar plats på andra flikar; främst Overview. |
| UI-003 | P1 | Identiska bruna knappar, överflödiga tabs, Next, kapade namn; scroll och klickbara rader. |
| UI-004 | P1 | Dungeon/readiness/reserved-sidebar även där irrelevant; kontextuell arbetsyta. |
| UI-005 | P1 | Settings ologisk: scale 85%, opacity 80%, fee 5%, login, remarks, sync, shortcuts, market, tips, commands, font, journal, layout blandat; gruppera. |
| UI-006 | P1 | Edit layout ska visa ändringar live; teman och density. |
| UI-007 | P2 | FORGE visas fortfarande; Hugin-branding och säker migrering. |
| MKT-001 | P0 | Bloodspiller: köp 3g99s99c, relist 8g05s, 11 billigare listings; Lead missvisande. |
| MKT-002 | P0 | Brightcloth Cloak: köp 1g24s, relist 4g89s99c, 323 tillgängliga, många på inköpsnivån; Lead missvisande. |
| MKT-003 | P0 | Prisgap är inte likviditet; orderdjup, historik, prisväggar, avgifter, deposit, kapital och osäkerhet måste vägas in. |
| MKT-004 | P1 | Worth selling visar material som inte ägs; endast ägda items, sell/hold/keep/vendor och professionreservation. |
| MKT-005 | P1 | Separera snipes/flips/resets; realistiskt relist, watchlist, portfolio, alerts och realiserad vinst. |
| MKT-006 | P1 | Scanning får inte störa normal AH; stale data och ofullständigt orderdjup synligt. |
| PROF-001 | P0 | Planner blank tills spellbook öppnas i speltest; korrekt init och eventuppdatering. |
| PROF-002 | P0 | Statisk guide med skillpilar och manuell Reserve materials; välj guide en gång, följ verklig skill. |
| PROF-003 | P1 | Reserved Items-flik skickar tillbaka till Professions; slå ihop Planner/Craft Queue/Supplies, automatisk reservation och shoppinglista. |
| PROF-004 | P1 | Forever-specifika recipes, trainer ranks, skillup-sannolikhet, billigaste alternativ behöver verifieras. |
| TRN-001 | P1 | Core/Role/Review manuellt per spell; automatisk rekommendation utifrån klass/spec/roll/level. |
| TRN-002 | P0 | Generisk prisdisclaimer räcker inte; verkligt trainerutbud, reputationrabatt, budget och närmaste/billigaste. |
| DNG-001 | P1 | Dungeons > BFD > Quests > All/Log/Pickup/Chains/Hide completed för många steg; klickbar lista, status per quest, loot och upgrades. Visa varje boss med en egen ikon vid namnet direkt när en dungeon väljs. [Bildreferens](../.hugin/history/0030-2026-12-25/HANDOVER.md) |
| GEAR-001 | P1 | Granska Pawn-liknande procent, weapon damage, set bonuses, procs, källor och rollvikter; visa osäkerhet. |
| DATA-001 | P1 | Katalogens täckning och uppdatering, Forever-specifika regler, proveniens och stale data måste verifieras. |
| DESK-001 | P1 | Auto-sync, desktopuppdatering, versionskompatibilitet, offline, rollback och databevarande behöver verifieras. |
| PERF-001 | P1 | Mät CPU/RAM, timers, event handlers, cache och scanning. |

| MKT-007 | P0 | Reproducerat: Small trial kan föreslå relist ovanför hundratals kvarvarande billiga enheter. |
| PROF-005 | P1 | Reproducerat: Cash-route utesluter fullt ägda men oprissatta material. |
| TRN-003 | P1 | Reproducerat: äldre olärda trainer spells (>4 levels) ignoreras i training tip och budget. |
| DESK-002 | P1 | Reproducerat: staging av existerande version kan misslyckas igen (Linux); testa Windows och återhämtning. |
| DESK-003 | P1 | Reproducerat: äldre tidsstämplad snapshot kan ersätta nyare; hantera session/karaktärsbyte. |
| DESK-004 | P2 | Kodverifierat: Unicode-digit kan ge int-konverteringsfel i view-endpoint; HTTP-regression saknas. |
| QA-001 | P1 | Enda workflow är versionstyrd release; separat CI för vanliga commits/PR behövs. |

Kodtriage, konkreta filer/rader och testresultat: [Pass 0003](../.hugin/history/0003-2026-12-21/HANDOVER.md). MKT-001–003 har reproducerad mekanism i syntetiska data; MKT-004/PROF-001 kräver fortfarande exakt spelrepro. Ingen issue är stängd.

Bildkopplingar finns i ../.hugin/history/0001-2026-12-21/references/INDEX.md. Exakta marknadsvärden ovan är från tidigare speltestdiskussion, inte ny OCR eller kodinspektion. 22 Pound Lobster nämndes i tidigare AI-utkast men saknar här verifierat användarunderlag; behandla endast som kandidat för kontroll.

## Pass 0004 – UI-åtgärder (speltest kvar)
- UI-002/004: implementerat Overview-only banner/porträtt och kontextstyrd rail; mockverifierat. Kräver live-speltest.
- UI-003: delvis åtgärdat med diskret itemradstil, textwrap, gemensam mushjulspaginering och avgränsad professionslista; inte en riktig scrollcontainer och inte alla vyer använder pager.
- UI-005: Settings omgrupperat och använder hela centralytan; mockverifierat. Sliders/checkboxes och dynamisk avgift kvar.
- UI-006: schematisk live layout-preview implementerad; full module-preview, teman/density kvar.
- PROF-003: Supplies bort från huvudnav, relevant Professions-rail; funktionerna/automatiska reservationer ej sammanslagna ännu.
- UI-001/007 och övriga P0 från pass 0003 är oförändrade. Se [pass 0004](../.hugin/history/0004-2026-12-21/HANDOVER.md).

## Pass 0005 – listor och filter (speltest kvar)
- UI-003/DNG-001: virtualiserad radscroll med scrollbar i Dungeons, Quests, Tracker, Inventory, Markets och Radar; mer plats för namn, färre synliga questfilter. Mockverifierat; övriga listor och faktiskt spelbeteende kvar.
- MKT-001–003/007: tydligare distinktion mellan prisgap, trial och försäljningsbaserad modell. Ingen ändring av rekommendationsalgoritmen; P0 kvar.
- MKT-004 och UI-001/006/007 oförändrade. Se [pass 0005](../.hugin/history/0005-2026-12-21/HANDOVER.md).

## Pass 0006 – visuell grund (speltest kvar)
- UI-001: separat text-/bildyta, bevarad proportion och befintlig transparent toning. Orc och Undead har skilda rasscener oberoende av neutralt UI-tema. Nya godkända assets, flaggjustering och speltest kvar.
- UI-003/005/006: två neutrala teman, nedtonade inaktiva knappar och Overview-density med livepreview. Resterande specialwidgets, density utanför Overview och Settings-sliders/checkboxes kvar.
- UI-007: Hugin-text i header/About; klientidentifierare, kompatibilitet och korpikon kvar. [Pass 0006](../.hugin/history/0006-2026-12-21/HANDOVER.md).

## Pass 0007 – Markets P0 (speltest kvar)
- MKT-001–003/007: P0-mekanismen reproducerad och ändrad; Trade ideas skiljs från Research. Båda trade-modeller kräver hela billigaste tier, färsk komplett commodity-bok, avgift, buffer, deposit, kapital och evidence. Försvunna annonser ger ej trial-evidence. Nya regressionstester passerar, men live-validering och kalibrering kvar; inte stängda.
- MKT-004: förtydligad ägd säljlista kontra oägd priskatalog, tidigare bag/reservationsfilter bevarat. Sell/hold/vendor och exakt spelrepro kvar.
- MKT-005/006: tydligare orderdjup/kapital/evidence, research utan otillbörlig bell, ogiltigförklarade böcker och bättre exact-check-status, periodisk staleness-redraw. Full portfolio-/reset-UX, item auction semantics och live-interaktion kvar.
- [Pass 0007](../.hugin/history/0007-2026-12-21/HANDOVER.md).

## Pass 0008
- MKT-004: Sell/Hold/Keep/Vendor för verifierat auctionable, ägt lager med reservationer och konservativa quote/deposit/activity-krav implementerat. Noncommodity, vendor-only, mer detaljerad batchplanering och live-repro kvar.
- MKT-005: Snipe/Flip/Trial-filter, Wall watch som research, exitstresstest, coverage, portföljpositioner med kostnadsandel och ask-mark. Full resetmodell, alla avgifter och live-validering kvar.
- MKT-001–003/006/007: bevarade konservativa P0-regler; inga issues stängda utan speltest. [Pass 0008](../.hugin/history/0008-2026-12-21/HANDOVER.md).

## Pass 0009
- MKT-003/005: Demand-vy med egna receipts separat från partial-lot-aktivitet, observerat refill-pressure, daglig ask-trend och multi-tier Wall watch. Refill blockerar Trial och inventory-Sell; övrig ranking riskjusterad. Wall watch är endast research. Livekalibrering, aktiv resetmodell och full likviditets-/avgiftsbokföring kvar.
- MKT-006: lot-dubletter/ofullständighet och tidsluckor bryter flow; scanner prioriterar endast kvalificerad aktivitet och behåller target. Querygränser oförändrade. Forever-kompatibilitet, observations-ID och verklig AH-interaktion kvar.
- MKT-001–007 öppna tills verkligt speltest. [Pass 0009](../.hugin/history/0009-2026-12-21/HANDOVER.md).

## Pass 0010
- MKT-004/005: Smart Selling med automatisk batch, kvalificerade egna receipts/aktivitetsunderlag, kostnadsreferens, tydlig Hold och skydd mot osäkra crafting-reserver. Automatisk prioritering av bag-items i befintlig native scanner. Noncommodity, vendor-only, exakt receipt-ID, faktiska relist-kostnader och livevalidering ännu kvar.
- UI-005/MKT-006: ingen ny flik, direkt säljförslag på befintlig Markets, befintlig Inventory med konkret mängd. Användaren vill minimera underflikar/handpåläggning; konsolidering av befintliga expertvyer kvar. Ingen ändrad AH-throttle.
- MKT-001–007 fortsatt öppna till verkligt speltest. [Pass 0010](../.hugin/history/0010-2026-12-21/HANDOVER.md).

## Pass 0011
- UI-003/005 och MKT-004/005: Markets-rail konsoliderad fem till tre primära destinationsknappar, sälj/vendor + köp på samma standardvy, research/scan-settings sekundärt, Inventory två lokala vyer istället för tre, actionable default och Back-state. Alla tidigare modeller/kommandon bevarade; visuellt speltest och annan duplicerad navigation kvar.
- MKT-001–007 kvar till verklig Forever-validering. [Pass 0011](../.hugin/history/0011-2026-12-21/HANDOVER.md).

## Pass 0012
- MKT-004/005/006: Overview-rekommendation, read-only AH-genvägar och dynamisk Smart Watchlist implementerade/mockverifierade. Native sökrutans visuella beteende, kalibrering och verklig AH-interaktion kvar.
- UI-003/007: Quick Search-dubbleringar borttagna och fler synliga FORGE-namn ersatta med Hugin; tekniska namn, sparformat och kommandon bevarade. Paketmigration, desktop och visuellt speltest kvar. [Pass 0012](../.hugin/history/0012-2026-12-21/HANDOVER.md).

## Pass 0013
MKT-003/005/006: separerad extern market context och retention i Desktop. Forever AH retry, extern data till in-game, faktisk likviditet och kalibrering kvar. [Överlämning](../.hugin/history/0013-2026-12-22/HANDOVER.md).

## Pass 0014 · 0.25.3
DESK-001/002 · Testa ny Update med öppet spel och /reload. Identisk cache kan återanvändas. Avvikande cache stoppas.

## 0.25.4 – [pass 0015](../.hugin/history/0015-2026-12-22/HANDOVER.md)

UI-001/003 kräver kontroll av bannerkanter, typsnitt och hover i Forever. UI-005 kräver dragtest. PROF-002/003 har förenklad navigering men manuell reservation kvar. TRN-002/003 och PROF-005 kvarstår.

## [0016](../.hugin/history/0016-2026-12-22/HANDOVER.md) – UI-007

Slutlig detaljnivå för menykorpen är öppen. Kontrollera läsbarheten vid låg skala.

## [0017](../.hugin/history/0017-2026-12-22/HANDOVER.md) – Desktop 0.26.0

WinError 5 hanteras per version. Faktiska filrättigheter och Windows-skalet behöver speltest. Uppdateraren ersätter ännu inte Hugin.exe.

## [0018](../.hugin/history/0018-2026-12-22/HANDOVER.md) – DESK-018

Register och ny Windows-dialog kräver speltest. Osignerat program kan ge SmartScreen-varning.

## [0026](../.hugin/history/0026-2026-12-24/TEST-RESULTS.md) – 0.27.0
UI-001–007. Testa verklig textbredd, porträtt, bildkanter, ikonernas tooltips och skalning med både standardprofil och egna profiler i Forever. Desktop behöver prov vid olika DPI, på äldre profiler och efter omstart från systemfältet. Saknade historikpunkter på Markets visas som streck.

## [0027](../.hugin/history/0027-2026-12-25/HANDOVER.md) – speltest av 0.27.0

- UI-001, UI-003, UI-006. Compact faller tillbaka på äldre modulvy. Banner täcker bara en del av ytan. Linje utanför fönstret, Back ovanpå rubrik och avklippt tränarstatus. Settings uppskattas.
- TRN-001–002, PROF-002–004, DNG-001. För många steg till relevant träning, materialspårning och bossloot. 90 Heavy Stone för 30 tillverkningar är korrekt.
- GEAR-001. Index ändras från 100 till 63 när antalet platser ändras. +116 % för läder med 29 mindre armor är en poängskillnad som lätt misstolkas.
- MKT-003–006. Innehav, bokförda köp, uppskattad och realiserad vinst blandas ihop av spelaren. Kontrollera mängdpris över flera prisnivåer.
- DESK-001. Desktop 0.27.0 syns i filmen. Automatisk uppdatering efter omstart återstår att bekräfta.

## [0031](../.hugin/history/0031-2026-12-25/HANDOVER.md) · 0.28.0 för speltest

- UI-001/003/006. Kontrollera beskärning, efternamn, långa texter och faktisk läsbarhet vid låg skala. Egna profiler använder fortfarande modullayout.
- PROF-002–004. Utanför smide är en tillverkning per poäng en uppskattning. Alla steg har inte ett matchat recept. Trackern varken reserverar varor eller sammanför orderkön med guiden. Kontrollera uppdatering vid nya skilltak.
- TRN-001–003. Priser kan vara gamla och lagras endast när klienten ger tillgänglig tjänst, namn, rank och kostnad som kan kopplas till en förmåga. Resväg och aktuell reputationsrabatt hos obesökta tränare saknas. Kontrollera talent-API i Forever.
- DNG-001. Journalbild eller modell när det går. Annars visas en lootikon eller generisk symbol. Tre källor saknar fortfarande utrustningslista. Verifiera särskilt alla sju porträtt i BFD.
- GEAR-001. Kortlistan visar utvalda skillnader. Rollvikter, vapenskada, set och procs måste fortfarande bedömas i spelet. Testa utrustning som saknar kompletta data.

## [0032](../.hugin/history/0032-2026-12-25/HANDOVER.md) · 0.28.1 för speltest

- PROF-005 är rättat i simulerade tester. Kontrollera delvis lager, mellanprodukter och saknade prisuppgifter i Forever. Varje plan använder sitt eget underlag. Guiden reserverar fortfarande inget automatiskt.
- PROF-002–004. Ett komplett materialunderlag för ett steg garanterar varken skillpoäng eller tillgång till formel, spö eller tränare. Kontrollera särskilt förtrollningarna. Fishing visar ett behov i Cooking, ingen garanti om fångst.
- UI-003, DNG-001, GEAR-001. Kontrollera textrader med långa namn och högerklick med FlareUI. Föremål utan jämförelsestatistik går att spåra. Varningen om rustning förutsätter läsbara attribut. Lättare rustning kan fortfarande vara ett alternativ.

## OVL-001 · Nattvarvet, pass 0034

Windows/Forever är inte verifierat. Kontrollera särskilt Edge-processens fönster-ID, fokus vid start, automatisk minimering, General.log-fördröjning och ljud. Första versionen har vanlig fönsterlist, kräver Edge/WebGL och ligger över alla program. Automatiken kräver autosynk och klientens UnitOnTaxi. 

## 0038 · DESK-001 och OVL-001 · öppna
0.28.3 startar Edge och Alt+H visar en Lua-panel. Detta uppfyller inte kraven på eget program och sammanhängande speloverlay. Se [planen](NATIVE.md).
