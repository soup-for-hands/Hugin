# Pass 0012 – 2026-12-21 – Hugin: enklare dagliga marknadsbeslut

AI: ChatGPT. Branch main; bascommit 63e1e56e18b7c9a0caf9f654ecaca0bbe394118a (pass 0011). Intern version 0.25.1 oförändrad, ingen distribution.

## Uppdrag och beslut
Användaren ville hinna med fyra saker på den kvarvarande användningsbudgeten: bästa aktuella köp-/säljråd på Overview, direkta AH-sökningar från säljförslag, automatisk Smart Watchlist från lager/professions/tidigare affärer och UI-städning av dubbleringar och gamla FORGE-namn. Föregående uttryckliga krav: så få flikar och manuella moment som möjligt.
- Ingen ny flik, ny scanloop eller automatiserad transaktion.
- Overview återanvänder Markets-kortet, eller Wealth om Markets inte är aktiverat. Prioritera verifierad säljbatch (högst gain i befintlig sammanfattning); om ingen, välj första kvalificerade köpidén ur befintlig riskrankning. Försäljningsnetto och potentiell köp-/återsäljningsvinst jämförs inte direkt. Visa Small trial separat; inga researchförslag. Endast när AH är öppet; färsk orderbok inom 90s. Respektera användarens layoutval.
- AH-genvägen är befintlig read-only exact-check i native scanner/Auctionator-sökning, inte ett automatiskt inlägg eller köp. Raden kollar att säljförslag fortfarande är giltigt innan sökning. Native vägen köar sökning inom throttle; exakt visuell öppning av Blizzards sökruta behöver bekräftas i Forever.
- Smart Watchlist är rörlig discovery-prioritet, inte en bestående lista eller köpbevis. Återanvänd befintlig Hot-vy och bag-kandidater. Kända lärda recept (reagents/outputs), faktiska crafting-reserver/kö, öppna positioner och bokförda affärer senaste 30 dagar påverkar. 30s cache, högst 40 personliga kandidater utöver bag-hints, max 10 personliga IDs i 50-key batch efter bags/manuella watches. Vikter AI-valda, inte livekalibrerade. Inga nya SavedVariables.
- Byt synliga namn till Hugin, bevara FORGE-mapp, Lua/globals, slashkommandon, Auctionator-caller, bridge-protokoll och sparformat. Quick Search dubbleringar Find flips/Markets och Sales/Portfolio slås ihop via sökord. Trades/Ledger behålls separat eftersom den har egen funktion.

## Ändringar
- FORGE/Terminal.lua: live-only radaralternativ och marketNextAction med befintliga modeller.
- FORGE/Dashboard.lua, Window.lua, TerminalUI.lua: Overview, säljgenvägar, aktuell feedback, refresh och konsoliderad quick search.
- FORGE/MarketScanner.lua, Trading.lua: personliga prioriteringar inom befintliga köer och neutral sökfeedback.
- FORGE/Ask.lua, Startup.lua, Launcher.lua, Crates.lua, Desk.lua, Focus.lua, GearTips.lua, Sync.lua, FORGE.toc: synligt Hugin; tekniska identifierare oförändrade.
- FORGE/tests/market23.lua, market30.lua, ask22.lua, notices21.lua, run.py: regressionskontroll och ändrade förväntade visningsnamn.

## Status och nästa steg
MKT-004/005/006, UI-003/007: genomfört i Lua/mock, ej stängda. Se TEST-RESULTS.md. Inga nya screenshots; saknar levande klient. Nästa: faktisk Forever-validering av AH-sök, 90s expiry, att Overview inte stör spelarens layout, klick/text på båda skärmarna, Auto scan=Off och manuella watches. Kalibrera Smart Watchlist när riktig handelsdata finns. Namnbytet av paket/folder, korpikon, desktop/bridge och realiserad vinst är separata framtida arbeten. Ingen release eller versionsbump.
