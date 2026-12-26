# 0036 · Hugin Desktop och speltest 0.28.2

Codex, 27 december 2026, main från 21613596c1d0a4c57538337fa58f61211a57615a. 0.28.1 → 0.28.2. Rapporten är skriven före automatisk publicering. [Kontrollera release](https://github.com/soup-for-hands/Hugin/releases/tag/v0.28.2).

Användaren ville se Ingame, Desktop och Overlay, ha Nattvarvet automatiskt vid flygstart och först styra inställningarna från Desktop samt få uppdateringen redo. Galleriet visade spelbilder från 0.27.0, ny Desktop-rendering med exempeldata och ramen från 0035. Desktop-grundlayouten kom i 0.27.0. [Overlay-inställningar](overlay.jpg) visar testdata före versionshöjningen. Ingen bedömning i Forever ännu.

OVL-001. Desktop/companion.py, index.html, README.md, test_companion.py och test_http.py. Settings → Overlay styr automatisk öppning, minimering vid landning, alltid överst och tre storlekar. AI-val är alla tre på från start, 1040 × 740, lokal overlay.json, kortare tidsgräns för försenade flygsignaler och direkt väckning av arbetstråden. Kräver /hg sync auto, UnitOnTaxi och läsbar General.log. Inga nya ingrepp i WoW. Paketversion i FORGE/FORGE.toc och packaging/VERSION, användarinstruktioner i packaging/START.txt och RELEASE.md.

Lua 5.1 via python tests/run.py, 44 Python-tester i Desktop och python test_http.py godkända. Ny sida renderad i Chromium med testdata. Windows, fokus, loggfördröjning, ljud och verkliga taxiresor återstår. Prova att stänga och starta om Desktop från systemfältet efter Update. Kontrollera /reload, /hg check, /hg sync auto och att manuellt minimerat spel förblir minimerat tills nästa resa. Kontrollera också storlek och sparade val efter omstart. Äldre historik oförändrad. Uppdaterade INDEX, LATEST, status och godkännandetest.
