# Status – preliminär 0.25.1
Grön = bekräftat användbart, gul = finns/rapporterat men ej fullt verifierat, röd = saknas eller otillräckligt. Ingen ny kodinspektion i detta pass.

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
