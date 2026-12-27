# Status – preliminär 0.25.1
Grön = bekräftat användbart, gul = finns/rapporterat men ej fullt verifierat, röd = saknas eller otillräckligt. Pass 0003 har verifierat källsnapshot och kört Lua/mock samt desktop unit/HTTP; ingen ny spelverifiering.

| System | Status | Underlag |
|---|---|---|
| GitHub releases, Hugin.exe/bridge, addon updater | Grön | Tidigare rapport och användarens uppdatering till 0.25.1 med ny Orc-banner |
| Porträtt, hälsning, wealth, Overview | Gul | Synligt i speltest; layout behöver arbete |
| Quick Search, boss search, price lookup | Gul | Tidigare rapporterat fungerande; audit |
| Rasspecifika banners | Gul | Synliga, proportioner behöver fixas |
| Markets scanner, historik, watchlist, portfolio, alerts | Gul | Rapporterade funktioner, verifiera faktisk täckning |
| Flipintelligens, risk, efterfrågan | Röd | MKT-001–003 |
| Worth selling | Gul | MKT-004 |
| Professions guide, supplies, planner | Gul/röd | PROF-001–004 |
| Training, trainerpriser | Gul/röd | TRN-001–002 |
| Gear advisor | Gul | GEAR-001 |
| Dungeons, quests, loot | Gul | DNG-001 |
| Journal, Milestones, Recap | Gul | Integrera och granska |
| Settings, Edit Layout | Gul/röd | UI-005–006 |
| Teman/density | Röd/ej verifierat | UI-006 |
| Auto-sync, communitydatabas, desktop updater | Gul | DESK-001/DATA-001 |
| Hustomten, GPT, overlay | Uppskjutet | Ej denna fas |

Äldre 0.24.0-rapport beskrev 96 PASS-rader, Python desktop-prototyp, Umbral Market, 29 dagars observerade ask-candles, community forever-db, valfri Blizzard OAuth och lokal folder-updater. Detta är historik, inte bevis på 0.25.1:s implementation. Kontrollera aktuellt repo. Tidigare scannerplan: fullscan 1/15 min, browse oftare, SearchForItemKeys upp till 100, SendSearchQuery för orderbook; verifiera server/API-begränsningar innan användning.

## Kodbaslinje – pass 0003
96 PASS-rader i befintliga Lua 5.1-tester och 12 Python-unit-tester plus HTTP-smoke godkända. Ny reproduktion visar att Markets fortfarande är röd trots godkända tester (MKT-007 och MKT-001–003). Planner och Training förblir gul/röd (PROF-005, TRN-003). Desktop gul (DESK-002–004); UI/Windows/Go och externa data behöver separat verifikation. Se [granskningsrapport](../.hugin/history/0003-2026-12-21/HANDOVER.md).

## Pass 0004 – UI-grund, ej släppt
Overview-only karaktärsbanner, relevanta sidopaneler, grupperade Settings, mushjulspaginering och schematisk live layoutpreview implementerat. Status fortsatt gul tills speltest; temasystem och density saknas. Övriga system oförändrade. [Pass 0004](../.hugin/history/0004-2026-12-21/HANDOVER.md).

## Pass 0005 – listor och navigering, ej släppt
Radscroll i sex vyer, kompaktare questfilter, marketgenvägar och tydligare prisgap/estimat. 98 PASS-rader i Lua/mock, men speltest kvar; Dungeons och UI fortsatt gula, marknadsintelligens fortsatt röd. [Pass 0005](../.hugin/history/0005-2026-12-21/HANDOVER.md).

## Pass 0006 – visuell grund och density, ej släppt
Classic/Slate i huvudfönster, Overview density med livepreview, separata Orc/Undead-bakgrunder, Hugin i header/About. Tema, density och branding delvis implementerade, gula tills speltest. [Pass 0006](../.hugin/history/0006-2026-12-21/HANDOVER.md).

## Pass 0007 – Markets och AH Intelligence, ej släppt
P0-fixes i Lua/mock: separata Research och Trade ideas, hela billigaste tier, konservativ aktivitetsproxy, evidence/kapital/deposit/ROI, bättre staleness och orderdjupsdetalj. 100 PASS-rader; marknadsintelligens nu delvis åtgärdad men fortfarande gul/röd tills verklig klientvalidering. [Pass 0007](../.hugin/history/0007-2026-12-21/HANDOVER.md).

## Pass 0008 – strategier, lagerbeslut och portfölj, ej släppt
Trade ideas-filter, Wall watch som research, prisstress, ägda Sell/Hold/Keep/Vendor-beslut och portföljpositioner. Gul/röd marknadsstatus kvar tills live-validering; ej verkliga resetförslag eller full kostnadsbokföring. [Pass 0008](../.hugin/history/0008-2026-12-21/HANDOVER.md).

## Pass 0009 – Demand Intelligence och Wall watch, ej släppt
Nya viktade supply-flow-observationer, försiktigare trials/lagerbeslut vid refill, ask-trend per samplad dag, Demand-detalj och multi-tier Wall watch-filter med removal cost. Tidigare p0-regler bevarade. Gul/röd status tills Forever-speltest och kalibrering; ingen säker marknadsvolym eller aktiv reset. [Pass 0009](../.hugin/history/0009-2026-12-21/HANDOVER.md).

## Pass 0010 – Smart Selling, ej släppt
Automatisk rekommenderad säljbatch i Inventory och direkt sammanfattning på Markets; egna receipts som alternativ evidens; avg-cost-referens, reservskydd, bag-hints till befintlig scanner och inga nya underflikar. Gul/röd status tills Forever-speltest. [Pass 0010](../.hugin/history/0010-2026-12-21/HANDOVER.md).

## Pass 0011 – Markets konsolidering, ej släppt
Opportunities/My items/Portfolio, sälj- och köpbeslut på samma huvudvy, Prices & watch, actionable standardlista med held-fallback/sök, expertdata vid behov och bättre Back-state. 104 PASS-rader i mocksvit; visuell och faktisk marknadsvalidering kvar. [Pass 0011](../.hugin/history/0011-2026-12-21/HANDOVER.md).

## Pass 0012 – enklare marknadsbeslut, ej släppt
Overview visar en aktuell verifierad Sell- eller Buy/Trial-idé i Wealth/Markets. Förslag länkar till Inventory/Markets; Check AH från Markets och säljrad. Smart Watchlist från kända professioner, lager och bokförda affärer inom befintlig querybudget. Visuell Hugin-branding breddad. Gul/röd status tills Forever-speltest. [Pass 0012](../.hugin/history/0012-2026-12-21/HANDOVER.md).

## Pass 0013
Market Data, 0.25.2: TK-/Forever Gold-insamling verifierad live för EU PvP Horde, Forever AH delprov lyckat men helcykel HTTPError. Inga externa estimat i Lua eller trade-ranking ännu. [Överlämning](../.hugin/history/0013-2026-12-22/HANDOVER.md).

## Pass 0014 · 0.25.3
Desktop har Check for updates, Update och Retry. Lokalt testat, Windows och Forever återstår.

## 0.25.4 – [pass 0015](../.hugin/history/0015-2026-12-22/HANDOVER.md)

UI-002/005/007 implementerade för speltest. UI-001/003/004/006 och PROF-002/003 delvis åtgärdade. Full automatisk materialplanering återstår.

## [0016](../.hugin/history/0016-2026-12-22/HANDOVER.md) – UI-007

Classic, Desktop och README har ny färgsättning eller symbol. Ingen separat ikon i meddelandefältet ännu.

## [0017](../.hugin/history/0017-2026-12-22/HANDOVER.md) – Desktop 0.26.0

Nytt Windows-skal, meddelandefält, lokal karaktärscache, fem vyer och valfria ikoner redo för test.

## [0018](../.hugin/history/0018-2026-12-22/HANDOVER.md) – DESK-018

Automatisk sökning, inklistring och val av spelmapp i Overview.

## [0026](../.hugin/history/0026-2026-12-24/HANDOVER.md) – 0.27.0
UI-001–007. Addonets huvudmeny ligger överst. Overview visar porträtt, sessionsrad och genvägar. Egna profiler bevaras och Appearance har direktval för täthet. Desktop har en redigerbar kontoöversikt och smal layout. Visuell kontroll i WoW och Windows återstår.

## [0031](../.hugin/history/0031-2026-12-25/HANDOVER.md) · 0.28.0 för speltest

Gul status på UI-001/003/006, PROF-002–004, TRN-001–003, DNG-001 och GEAR-001. Nya flöden för Overview, yrkesguider, fristående mål, träning, bossloot och utrustningsjämförelser. Se överlämningen för testutfall. Tabellen överst är historisk.

## [0032](../.hugin/history/0032-2026-12-25/HANDOVER.md) · 0.28.1 för speltest

Gul status. UI-003 och GEAR-001 behåller utrustningslistan vid val av källa eller spec och varnar för sänkt rustning hos tankar. DNG-001 har direktspårning och entrélänk. PROF-002–005 kopplar Fishing till Cooking, lägger till material i Enchanting och använder oprissatt lager i kontantplanen. Automatiska tester godkända lokalt. Verifiering i Forever återstår.

## 0034 · OVL-001

Första Nattvarvet-overlayn är implementerad för Windows. Spelet provstartat med WebGL i Chromium, flyglogik simulerad. Gul status tills faktiska fönsterbyten och taxiresor verifierats i Windows/Forever.

## 0036 · OVL-001 · 0.28.2
Settings → Overlay styr fönster, automatisk öppning och landning. Gul tills Windows- och Forever-test. [Pass 0036](../.hugin/history/0036-2026-12-27/HANDOVER.md).

## 0.28.3 · OVL-001 och DESK-001
Alt+H och /hg overlay styr Nattvarvet via General.log. Desktop jämför app och addon separat och kan startas om från läsaren. Windows och Forever återstår att speltesta.

## 0039 · OVL-001
[HuginLab](../Native/README.md) är en separat Win32-prototyp med testdata. Korskompilerad, återstår att köra i Windows.
