# Hugin Desktop – genomförandeplan

**Ny riktning 0038** [Native Windows och speloverlay](NATIVE.md) ersätter äldre webbplaner för nästa klient. 0.28.3 är fortfarande webbaserad.

Beslut 2026-12-22. Desktop är ett lokalt program för kontoöversikt, offline-AH, guider och databas. Addonet ger spelarnära rekommendationer och trackers. Overlayen är för Hustomten när AI tillkommer. Ingen egen server, inga obligatoriska abonnemang. Kodsignering och SmartScreen skjuts upp. Alla datafiler hämtas från tillåtna källor med källhänvisning.

## Etapp 1 – databas och kontosynk
- [x] Primär lokal SQLite, befintliga prisdata och communityimport.
- [x] Automatisk communityimport vid start och var tolfte timme.
- [x] ForeverDB:s fria manifest, SHA-256, strikt tabelläsning utan Lua-körning, validera och byt guideindex i en transaktion. Behåll fungerande data vid fel.
- [x] Talangträd, målbyggen och rotationskort för 27 specs, källhänvisning.
- [x] Separata karaktärssnapshots med GUID och realm när addon levererar dem.
- [x] Bank och aktiva talent-ranks exporteras när klient-API tillåter; bevaras lokalt. Mocktest godkänt, live ej verifierat.
- [x] Opt-in stats och utrustningsmetadata: ras, power type, primärattribut, max health/power, armor, attack power, crit/dodge/parry/block där API tillåter. Värden härrör från aktuell snapshot, inte guideberäkning. Visar hela UnitName-värdet utan att förkorta. Mocktest godkänt.
- [ ] Verifiera fullständigt namn och stats i Forever-klienten, talangnamn, kända spells, Legacy, inventoryvarianter och flera WoW-installationer. Bankdata märks redan med senaste faktiska bankbesök.
- [x] Professions och dungeon-/raidreferenser från fria Helper-zip, 12 professions och 49 instanser. Automatisk aktuellt-skill-materialplan, väskor och senast avläst bank; färsk lokal prisindikation.
- [ ] Fler guider (quest routes, farming, macros, BiS). Dungeonmekanik och queststatus saknas i den importerade referensen. In-game tracker kvar.
- [ ] Bevisad tvåvägssynk. Först export/import av guidekod, sedan validerat addon-datautbyte med /reload om nödvändigt. Ingen automatisk spelinput.

## Etapp 2 – skrivbordsgränssnitt
- [x] 0.27.0 ger en responsiv kontoöversikt med karaktärer, bevakade utropspriser, favoriter och material från sparade yrkesguider. Ordning och synlighet sparas lokalt. Se [bilder och testjournal](../.hugin/history/0026-2026-12-24/TEST-RESULTS.md).
- [x] Horisontell meny med Overview, Characters, Markets, Guides, Database och kugghjul för Settings. Obsidian/charcoal/antique gold/ivory, diskret korp och mindre fönster.
- [x] Ctrl+K söker guider, kunskapsindex, marknadsnoteringar, karaktärer och väskinnehåll. Sökning i lämplig lokal källa.
- [x] Klass- och specbläddring, målbyggen per level, rotationsprioritet, sparade favoriter.
- [x] Kontoregister med guld, väskor och bank, delvis prissatt värde med täckning i enheter. Sökresultat summerar samma item-ID över karaktärer; visar plats och avläsningstid.
- [x] Enkel statuspanel, marknadsförändringar för sparade föremål, daglig lokal backup och manuell backup.
- [x] Samlad Settings med kategorier, kugghjul och kompakt responsiv topprad. Headless UI-test vid 480/640/800/1366 px, visuellt inspekterade fixtures.
- [ ] Native desktop-skal eller förbättrat Edge-appskal, verkligt Windows-fönsterprov, sessionshistorik, flera DPI och profilspecifika layoutval. Användarens referens: Blitz topprad, kompakt Hugin-skiss, verklig WoW character sheet, inte duplicera in-game-flikar.
- [x] Karaktärsblad med alt-väljare, utrustningsplatser, kvalitetsfärg, item level och grupperade faktiska attribut. Fälten valfria och förra snapshot används inte som aktuell stat.
- [ ] Äkta karaktärsmodell med utrustning och rotation, kontrollera licens och datakälla först. Ingen påhittad utrustning.
- [x] Lokal återställningsfunktion vid nästa omstart, bekräftelse och säkerhetskopia före återställning. Windows-speltest kvar.
- [x] Valfri Windows-autostart via Settings (Windows-test kvar).

## Etapp 3 – Markets
- [x] Befintlig Umbral dagshistorik återhämtas vid start; tidigare dagar lagras som externa referenser. Ingen hittepådata för saknade dagar.
- [x] Enkel bevakning och jämförelse mellan två slutförda dagar i senaste veckan.
- [x] Timhistorik 7d för bevakade föremål, en per insamlingscykel, samt 90d dagreferenser. Graceful fallback och mocktest.
- [ ] Verifiera liveendpoint och exakt sammanfattning sedan sista användning.
- [x] Prisgränser och deduplicerad lokal notifieringshistorik i Notifications.
- [x] Lokalt notifieringscenter med läst/oläst, prisgränser och releaser. Windows-notissammanfattning via uppdaterad tray-launcher (Windows-speltest kvar).
- [ ] Komplett källstatus och relevanta patchnotiser. Umbral publicerar timvis, respektera frekvens.
- [x] Export av de senaste 100 bokförda transaktionerna och 100 säljkvittona; kvitto-matchad vinst och netto hålls isär.
- [x] Persistent deduplicerat kontoarkiv för stabilt ID-synkade transaktioner och kvitton, undo, datumfilter och särskilda totaler för netto/registrerad vägd kostnadsbas.
- [ ] Fullständig historiktäckning vid offline luckor, bekräftad lotsmatchning/FIFO, osålda lager och fullständig verifierad vinst. Inga uppskattningar som verklig vinst.
- [x] Grundscore med mediannivå, variation, supply/demand-estimat, budget och AH-cut. Säljidéer kräver verifierad ägd vara och färsk snapshot.
- [ ] Fördjupad depth- och depositmodell, fullständig kontobred portfölj.
- [ ] Crafting/farming, watchlist och portfölj per konto. Ingen automatiserad handel.

## Etapp 4 – addon, overlay, AI
- [x] /hg och /hugin öppnar alltid Overview; gamla kommandon bevaras.
- [x] 0.27.0 har toppmeny, porträtt och rasstyrd banner i Overview, sessionsrad, små ikoner för Journal, Milestones och Settings, direktval av täthet och förhandsvisning i Edit layout. Testat i Lua med simulerad klient.
- [ ] Speltest av Orc och Undead, textbrytningar och övriga underflikar. Fortsätt med valfri tracker för material, dungeonquests och aktiviteter samt koppling till vald Desktop-guide.
- [ ] Overlay: valfri keybind, endast Hustomten och relevanta svar, ingen spelinjektion, låg resursanvändning. Utvärdera vad native addon redan löser.
- [ ] AI sist. Desktop-konfiguration med GitHub-konto, AI-anslutning och notiser. GPT-koppling och kostnad utreds separat.

## Datakällor
ForeverDB: https://foreverdb.net/about och https://foreverdb.net/downloads/addon-manifest.json. 22 december 2026 hämtades fria addonpaketet 0.92.6, 66 av 66 SHA-256 matchade. Datafilerna Spells/Talents/Rotations innehåller 410 målbyggen, 467 talanger och 253 rotationskort. Nio PvP-builds för Warrior har rank över Iron Wills max; 401 målbyggen klarar kontrollerna. Poängordningen är genererad av Hugin och ska anges så. Sju nivåövergångar ändrar redan inköpta ranks. Inga automatiska talangköp. Data from ForeverDB.net (https://foreverdb.net), GPL-3.0 med attribution enligt paketets NOTICE.txt; bibehåll övriga licenser. Ingen kopia av upstream-data i Git. Community: https://github.com/foreverfraddons/forever-db. Umbral: https://umbralmarket.com/api/forever/v1/ (gratis; attribution, ej återpublicera prisfeed). WoW-Professions och Wowhead används som referenslänkar tills rättigheter för återpublicering har verifierats.

## Releasegrind
Automatiserade Python- och Lua-tester, loopback-HTTP, fönstertest på flera bredder, bygg och kontroll av uppdateringspaket. Bevara sparade inställningar, WTF och gamla uppdaterares kompatibilitet. Speltest för klient-API, live sync, Windows, overlay och prestanda är separat och ska redovisas.
