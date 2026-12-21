# Testjournal – 2026-12-21 – pass 0008
- `cd FORGE && python -u tests/run.py`: exit 0, 102 PASS-rader i utskriften (inte antal separata testfall). Lua 5.1 via lupa. Hela sviten, inklusive befintliga P0-marknadsregressioner.
- Första körningen av utökad regression misslyckades på Snipe-fixture: en isolerad låg enhet med alltför stort gap blockeras av befintligt Thin low-skydd. Justerade testets nästa tier till en realistisk marginal inom skyddet, ändrade inte skyddet. Slutlig hel körning passerade.
- Nya assertioner: Snipe/Flip/Trial-filter och Wall watch utan trade, kapital/20%-scenario, quote/expiry, inventory Sell/Hold/Keep/Vendor inklusive reservation och own listings, bundna/ogiltiga bag rows, Portfolio kostnad/kapitalandel/cache och vyväxling.
- Ingen live-WoW-klient, screenshot eller verklig AH/mailbox-transaktion. Kontrollera särskilt funktionernas kompatibilitet, läsbarhet i UI, faktiska priser, aktivitet och deposits i Forever.
- Desktop, Bridge, packaging oförändrade, inte omtestade.
