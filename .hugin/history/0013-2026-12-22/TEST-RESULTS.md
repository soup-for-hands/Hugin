# Testjournal – 2026-12-22
- Desktop: `python -m unittest test_desktop test_companion test_updater`: 15 tester, OK. Inklusive tre nya fall för scope/TTL/isolering, history/current-day, partial failure. `python test_http.py`: PASS.
- FORGE: `python -u tests/run.py` via lupa 2.9 Lua 5.1: exit 0, 106 PASS-rader. Inga nya Lua-modeller; versionsetiketter.
- Live: TK och Gold bulk JSON och SQLite-import verifierade (1 407 / 5 768 rader), Forever AH huslista och enskild Copper Ore dagshistorik JSON mottagna. Automatiserad multitjänstinsamling gav TK/Gold active, Forever AH cached (HTTPError); inget påstående om framgångsrik Forever AH helcykel.
- Full paketering/publicering via befintlig GitHub Actions workflow efter push av 0.25.2. Lokalt saknas binärassets i källsnapshot; de ska bevaras oförändrade i remote tree. Ingen verifierad Windows/WoW-klient eller visuell browser-rendering.
