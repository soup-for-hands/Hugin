# Tester – pass 0007

- Basreproduktion: isolerat nytt `tests/market28.lua` på oförändrad modell misslyckades på ”MKT-007: 320 cheaper units would remain”.
- `cd FORGE && python tests/run.py`: 100 PASS-rader, Lua 5.1 via lupa. Ny fixture för P0 orderdjup, prisnivåer, egna listings, Research utan vinst/relist, exakt tier clearance, blockerad grouped/partial, deposit, kapital, expiry, läsfel, UI-detaljer. market23 testar nu att delvis kvarvarande billigaste nivå och cancellation-only data inte får ge trial.
- Uppdaterade terminal/markets161/UI26/alpha-tester för Trade ideas vs Research, materialprisfliken, explicit deposit och bruttoprisgap. Befintliga tester för querythrottle, 8k/50k browse, mail, portfölj, reservations- och andra system passerar.
- `texluac -p` på ändrade Lua-filer: OK.
- Ingen live-WoW, riktiga transaktioner, extern API-kalibrering eller desktop-/Bridge-test; inga ändringar i Desktop/Bridge. Historiska screenshots öppnade; ingen ny spelbild.
