# 0019 – Desktopplan och första fungerande etapper

Bas 2062119 (0.26.1). Max godkände Desktop som egen produkt: Home, Characters, Markets, Guides, Database, senare Hustomten, kugghjul. Hela tidigare konversationen gäller. Ingen server, inga obligatoriska avgifter, SmartScreen/kodsignering parkerad. Ingame och Desktop har besläktade färger, men olika syften. Ren text i ChatGPT, inga trasiga UI-taggar.

[Genomförandeplan](../../../docs/DESKTOP-PLAN.md) innehåller utförda och öppna delar från diskussionen. Märk inte om övriga funktioner som färdiga. Användaren vill kunna följa arbetet kontinuerligt, även vid kontobyte.

Första pass: guideimport i befintliga bridge.py för att den gamla updatern endast packar ut de kända Pythonmodulerna. SQLite-index, atomiskt utbyte, källvalidering, säkra Lua-tabeller utan exekvering; 401 giltiga av 410, 27 specs. Gemensam lokal sökning, favoritlagring, kontoregister, guld/väskinnehav, status/notiser med veckojämförelse, backup. Topptabbar med kompakt responsiv layout. Ingen fullständig guideartikelimport, nuvarande data är målbyggen och rotationskort. Ingen bank eller korrekt 3D-modell ännu.

Kända avvikelser: Edge-appskal kvar, bank och andra karaktärsfält inte exporterade, inga prisgränser eller riktig vinstanalys i Desktop än, ingen återställningsknapp. Användaren har uttryckligen önskat samtliga punkter i planen. Fortsätt med bank/talents/spells och receipt-sync, därefter bättre market watch och in-game guide/trackers. Ingen AI före fungerande kärna.
