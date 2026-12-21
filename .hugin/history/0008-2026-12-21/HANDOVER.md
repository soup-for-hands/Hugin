# Pass 0008 – Markets: strategier, lagerbeslut och portfölj
- Datum: 2026-12-21. AI: ChatGPT. Branch main, startcommit d9ea4dbdc1b201248992f9eb34e5af49dfaf7d71. Oförändrad version 0.25.1, ej release.
- Användarens uppdrag: ”Bygg vidare” på Markets och AH Intelligence efter pass 0007. Fortsatt fokus på enkel, handlingsinriktad AH-terminal; inte fler separata huvudflikar eller automatisk handel.

## Implementerat
- `FORGE/Terminal.lua`, `TerminalUI.lua`: Trade ideas kan filtreras före budgetallokering på Snipe (sales-backed, en enhet), Flip (sales-backed, flera) och Trial (aktivitetsbaserad). Research markerar Wall watch vid färsk billig prisvägg med >3 enheter och nästa tier minst 25% högre; inget köp, relist eller vinstförslag för observationen. Depth visar kapital och scenario med 20% lägre exit, med oförändrad avgift och en förlorad deposit. Coverage = kvantitet dividerad med egna betalda enheter per dag senaste sju dagarna eller observerad aktivitetsproxy per dag; inte prognos för säljtid.
- `FORGE/Economy.lua`, `Window.lua`: ägda auction-valid bag stacks visas med Sell/Hold/Keep/Vendor. Reservationer och skyddade förbrukningsvaror/verktyg visas som Keep. Sell kräver komplett färsk commodity-bok, känd deposit, minst 5s över vendor efter fee/deposit, aktivitetsunderlag och en stack inom uppskattad dagsaktivitet. Vendor kräver färsk ask där aktuell ask minus avgift är lägre än vendor på fri kvantitet. Egen supply, okänt/stale underlag eller för stor stack leder till Hold. Ingen automatisk åtgärd. Befintligt saleCandidates-anrop utan decisions-flagga bevarat.
- `FORGE/Desk.lua`, `DeskUI.lua`: positioner och transaktioner på samma Portfolio-sida. Positioner sorteras på inköpskostnad, visar kvantitet, basis, kapitalandel och indikativ ask-baserad P/L med färsk/cache/okänd. Mottagna och betalda belopp samt matchad P/L i historiken. Scanner-text uppdaterad till faktisk alertlogik.
- `FORGE/tests/market28.lua`, `tests/desk.lua`: regression för klassificering, filtrering, kapital/stress, inaktuellt djup, reservationer, egna annonser, bundna/ogiltiga stacks och portföljfält/växling. Se TEST-RESULTS.
- Levande issue-register, status och beslut uppdaterade; tidigare pass oförändrade.

## Beslut och avgränsningar
AI-valda gränser: 20% exitscenario, prisvägg >3 och +25%, Sell högst en dags observerad aktivitet. Inte livekalibrerade. Snipe är en konservativ enhetsklassificering, inte påstående om tidskritisk möjlighet. Wall watch är research, aldrig ett resetförslag; aktiv resetstrategi ej implementerad. Portfolio avser importerad/registrerad kostnadsbasis, inte rekonstruktion av bank/bags eller allt guld. Markeringar är asks, inte realiserad vinst; förlorade deposits och farmade varor saknar full kostnadsbokföring. Inga nya bilder (inget verkligt speltest).
 
## Kvarstående / nästa
1. Spelvalidera MKT-001–007 på riktiga Forever-marknaden, både normal AH-interaktion och scanner. Bedöm hur mycket utrymme svenska/engelska namn tar i de nya kolumnerna.
2. Förbättra MKT-004: även noncommodity och vendor-only/bundna varor behöver säker, serveranpassad värdering separat; nu endast verifierat auctionable innehåll. Utveckla uppdelade sell batches och egna bekräftade receipts som separat evidens för Inventory. Kontrollera reservationers samspel mellan profession/queue i verklig klient.
3. MKT-005: djupare portfölj- och avgiftsbokföring, explicit riskbudget, fortsatt konservativa reset-observationer. Verifiera scanner-staleness (MKT-006) och riktiga inköps-/säljbrev.
