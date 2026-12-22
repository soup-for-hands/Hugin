# Testjournal – 2026-12-21 – pass 0012
- `cd FORGE && python -u tests/run.py`: slutlig exit 0, 106 PASS-rader (utskriftsrader, inte antal individuella assertions), Lua 5.1 via lupa 2.9. Befintliga 104 PASS-rader bevarade; två nya.
- market23: Smart Watchlist innehåller bekräftat lärda recept och bokförda affärer, inte olärda recept; bags och explicit watch kvar i keybatch ≤50. Ingen ändring av sparad watchlist. Kvalificerad köpidé kan visas i Overview, försvinner efter 91s. Befintliga throttle-/combat-/timeout-/transaktionsregressioner kvar.
- market30: verifierad säljbatch på Overview (inklusive navigation), AH stängt ger inget råd, Sell-rad och Markets-genväg skickar exakt rätt itemID och AH-källa via befintlig sökfunktion. Befintliga reserv-, basis-, deposit- och Back-state-regressioner kvar.
- ask22/notices21/run: uppdaterade synliga Hugin-namn; befintlig knapplogik och kommandon bevarade.
- Ingen liveklient eller visuella screenshots: verifiera UI-textlängd, korrekt fysisk AH-sökruta och eventordning i WoW Forever. Desktop/Bridge/packaging oförändrade och ej omtestade.
