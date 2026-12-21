# Testjournal – pass 0004
- `cd FORGE && python tests/run.py`: exit 0, 97 rader med PASS: (föregående 96 + UI-002/003/004/005/006). Lua 5.1 via lupa. Hela befintliga sviten passerar inklusive marknads-, gear-, profession-, tränings-, dungeon- och layoutregressioner.
- `find FORGE -name '*.lua' -print0 | xargs -0 -n1 texluac -p`: exit 0, kompletterande syntaxkontroll.
- `cd Desktop && python -m unittest test_desktop test_companion test_updater`: 12 tester OK; `python test_http.py`: PASS.
- Tests/ui25.lua kördes även fristående och passerade. En tidigare körning av nya testet misslyckades på mockens numeriska texture ID; testet korrigerades att enbart jämföra sökvägssträngar. Alpha-testet uppdaterat från gamla UI-kravet om banner på Markets, till det nya uttryckliga kravet om banner enbart på Overview.
- Ingen live-WoW, rendering, Windows-release eller visuell slutkontroll av nya layouten. Historiska screenshots öppnade i passet, se rapport. Testerna bevisar struktur, state och funktionella callbacks, inte pixelperfekt rendering.
