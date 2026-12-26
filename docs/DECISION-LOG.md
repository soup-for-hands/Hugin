# Beslutslogg
## 2026-12-21
**Användarkrav:** Hugin som namn; korp diskret, WoWs naturliga flow bevaras; Hustomten senare. Giga overhaul, AI ska själv leta problem, inte vänta på varje screenshot. Training ska veta trainerpriser per reputation. Professions ska följa verklig skill och automatiskt visa mats. Live layout, bättre settings, teman. Privat spelbar release före nya stora funktioner. Dokumentation och överlämning svenska, kod/UI engelska. Gemensam historik för flera AI, läs tidigare versioner och lämna tillbaka efter varje pass.
**AI-förslag (ej låsta):** sex huvudflikar, Gear kontra Upgrades, exakt Settings-kategorisering, palett, market-sektioner, guide-strategier, prioritering P0/P1/P2. Använd som utgångspunkt och validera.
**Bortval/uppskjutet:** Compare Crafts och separat questloggläsning enligt tidigare projektstatus; Hustomten/GPT/overlay, publik release och gold/hour före core. Reserved Items som separat navigationsflik ifrågasatt; integrera snarare än duplicera.
**Osäkerhet:** inga nya kodändringar eller verifierade tester. Befintlig AGENTS.md ej läst. Bildreferenser är inte automatiskt godkända assets. Tidigare rapporter kan innehålla inaktuella uppgifter.

## Pass 0006 – förtydligande
**Användarkrav:** Undercity ska endast tillhöra Undead-presentationen; inte erbjudas som allmänt tema. Rasspecifika bakgrunder ska vara olika; begränsa arbetet till Orc och Undead nu. **AI-beslut:** slopa det föreslagna generella Undercity-temat före commit, behåll två neutrala UI-teman och befintliga rasscener. Övriga raser får neutral header tills vidare.

## Pass 0007 – marknadsbeslut
AI valde konservativ separering av discovery från trade ideas. Inget köp- eller relistförslag baserat enbart på nästa distinkta ask eller försvunna listings. Trial måste kunna rensa hela lägsta prisnivån inom kapital- och activity-gränsen; inga obekräftade grouped/item-transaktioner eller aggressiva resets. Endast sales-backed estimates och användarens explicita prisgränser ringer. Gränsvärden/heuristik är AI-valda, inte kalibrerade på live Forever.

## Pass 0008 – strategier och ägda varor
AI valde Snipe/Flip efter en respektive flera enheter med sales-backed grund, Trial separat och Wall watch endast research. AI-valda, ej livekalibrerade gränser: 20% lägre exit, vägg >3 enheter och nästa ask +25%, inventory-Sell högst en dags observerad activity. Portfolio ask-mark är ej realiserad vinst eller garanterad likvidation; matchad basis separerad. Ingen automatisk handel.

## Pass 0009 – demand och wall-watch
AI valde read-only flow med 2 dygns halveringstid, kvalificerad upprepad refill-signal nära tidigare golv (+5%), ≥2.7 viktade intervall/2 timmar och ≥1.8 refill-intervall med minst 3 viktade near-floor units och ≥1.5x partiella minskningar. Den blockerar Trial och inventory-Sell; sales-backed rangordnas försiktigare. Daglig trend jämför tre mot tre samplade färdiga UTC-dagar. Wall watch summerar max fem billigare tiers, minst fyra enheter, nästa gap ≥25%, färsk komplett commodity-bok. Exponering visas utan relist/vinstförslag; gränser inte livekalibrerade.

## Pass 0010 – användbarhet före fler flikar
**Användarkrav:** Minimera underflikar och manuella moment; Hugin ska göra så mycket analys och prioritering själv som möjligt. **AI-beslut:** Ingen ny vy; befintlig Inventory och Markets får konkret nästa säljbatch och direkt rekommendationsrad. Native scanner lär sig owned bag-kandidater inom befintliga querygränser. Konservativt skydd mot avg-cost-förlust; nästa batch inom kvalificerad dagsaktivitet, lägre rate om både egna receipts och market activity finns. AI-valda gränser inte livekalibrerade. Ingen automatiserad handel.

## Pass 0011 – färre navigationssteg
Användaren godkände konsolideringspasset. AI valde tre primära Markets-destinationer, två Inventory-vyer, Sell/Vendor först och köpidéer direkt under. Strategifilter tas bort från standardvyn, expertdata finns fortsatt på befintliga Research/Price browser/Scan & alerts-sidor; inget borttagande av modellfunktioner eller legacy-kommandon. Direkt navigering återställer rekommendationerna, Back återställer tidigare expert-/sökkontext. Fyra synliga buy-rader för att ge säljråd synlig plats.

## Pass 0012 – mindre handpåläggning
Användaren bad om Overview-råd, direkta AH-genvägar, specifik Smart Watchlist och UI-städning. AI valde att prioritera en verifierad säljbatch före riskrankad köpidé snarare än att jämföra försäljningsproceeds med potentiell vinst. Befintliga kort och sökningar används; auto watch är icke-persistent discovery (30s cache, 40 kandidater och max 10 nya per 50-key batch, manuella watches före). Visuell branding men ingen teknisk migration. Vikter är AI-valda, ej livekalibrerade.

## Pass 0013
Användaren godkände Market Data före Profit Intelligence och begärde speltestrelease. AI-val: EU PvP Horde scope, separata källor, max tre historik-ID/cykel, 29 dygn och ingen extern påverkan på rekommendationsrankning innan validering. [Överlämning](../.hugin/history/0013-2026-12-22/HANDOVER.md).

## Pass 0014 · 0.25.3
Max vill kunna uppdatera medan spelet körs. Manuell installation då, automatisk när spelet är stängt.

## 0.25.4 – [pass 0015](../.hugin/history/0015-2026-12-22/HANDOVER.md)

Behåll sex huvudmål och låt sällan använda verktyg ligga bakom Tools eller historikikoner. En inställningskategori åt gången. Återanvänd originalkorpen i liten storlek.

## [0016](../.hugin/history/0016-2026-12-22/HANDOVER.md) – UI-007

Använd ett mindre enfärgat menytecken, bevara originalet för minikarta och About.

## [0017](../.hugin/history/0017-2026-12-22/HANDOVER.md) – Desktop 0.26.0

Karaktären först, ursprunglig färgpalett och AI sist. Använd Edge i appläge med separat lokal profil.

## [0018](../.hugin/history/0018-2026-12-22/HANDOVER.md) – DESK-018

Föreslå WoW-mapp i Overview och invänta bekräftelse första gången.

## 0026 – 2026-12-24
Spelaren vill ha två olika gränssnitt med gemensamma färger och liten korp. I spelet prioriteras nästa handling för aktuell karaktär. Desktop samlar kontot, sparade guider och bevakningar. För speltestet används kvällsmotiv från skisserna och befintligt Undead-motiv. Vi behåller anpassade profiler, Edge i appläge och interna FORGE-namn. Arrangemanget i Desktop är gemensamt för installationen.

## [0027](../.hugin/history/0027-2026-12-25/HANDOVER.md) – 2026-12-25

Max prioriterar addonet före Desktop. Om det är oklart vad en kontroll visar eller hjälper till med ska vi först pröva om den behövs i vyn. Behåll fungerande direktval, exempelvis All sources, Next step och transaktionshistoriken. Önskemålet om material gäller spårning ute i spelet. Antalet 90 Heavy Stone stämmer. Lösningsförslagen i genomgången väntar på diskussion.

## [0028](../.hugin/history/0028-2026-12-25/HANDOVER.md) – 2026-12-25

Max förtydligar att FlareUI är en visuell förebild för en möjlig tracker i addonet. Listan ska kunna rullas och hela trackern minimeras. Se närbilden i passet. Ingen implementation ännu.

## [0029](../.hugin/history/0029-2026-12-25/HANDOVER.md) – 2026-12-25

Max parkerar vidare arbete på Markets. Nästa fokus är ett enklare gränssnitt i spelet och praktisk hjälp vid levling. Marknadsreferenserna finns kvar i överlämningen för senare bruk.

## [0031](../.hugin/history/0031-2026-12-25/HANDOVER.md) · 0.28.0 för speltest

Max vill nu se implementation. Första versionen av trackern är en del av addonet. Den följer frivilligt valda mål utan en extra overlay. Egna reservationer lämnas orörda. Föredra observerade priser framför antagna rabatter och visa poängskillnad separat från attribut. Bekräfta med Max efter speltest.

## [0032](../.hugin/history/0032-2026-12-25/HANDOVER.md) · 0.28.1 för speltest

Jag valde högerklick för att fästa eller ta bort mål direkt från listor. Håll kvar vänsterklick för detaljer eller förhandsvisning. Visa förlorad rustning för tankar även i tooltip. Ge inget generellt förbud mot lättare rustning. Låt kontantplanen använda befintligt lager utan pris men avstå från att värdera det som gratis.

## 0034 · Nattvarvet

Användaren vill behålla det uppladdade 3D-spelet intakt, valde Desktop-overlay och bekräftade tillstånd att publicera spelkoden i det offentliga repot. Eget Edge-fönster, valfri automatisk öppning, spelaren styr fokus och ingen interaktion med WoW-processen. Första versionen har kvar fönsterlisten. Ingen ny huvudflik. Övriga prioriteringar enligt 0029 kvarstår.

## 2026-12-27 · 0037
Desktop äger overlayvalen. WoW skickar explicita kommandon via befintlig autosynk och visar ingen antagen status. Alt+H använder en tillfällig bindning när ledig. Appuppdateringar fungerar oberoende av addonversionen.

## 0038 · DESK-001 och OVL-001
Spelaren avvisar webbaserad Desktop, overlay och spel. [Windows-planen](NATIVE.md) anger krav och föreslagen arkitektur. Teknikval behöver prototyp. Ingen ny release.
