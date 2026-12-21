# Tester – pass 0006
- `cd FORGE && python tests/run.py` – 99 PASS-rader, Lua 5.1 via lupa.
- Ny `tests/ui27.lua`: val och fallback för två teman, live färgroller i huvudfönster, bevarad modulkonfiguration, effektiv storlek/överlapp/sidindelning i tre density-lägen, livepreviewgeometri, separat headerbild/text, neutral tema/rasscen samt Hugin-text.
- `tests/mock.lua` registrerar text-/bakgrunds-/texturefärg och font; `tests/alpha.lua` uppdaterar regressionen för det nya inset-måttet (141 px) med bevarad proportion och UV.
- Kompletterande syntaxkontroll via texluac på ändrade Lua-filer.
- Ingen live-WoW, rendering från spelklient eller verifierad pixel-/fontskärpa. Inga Desktop/Bridge-tester omkörda; inga ändringar där. Inga nya screenshots eller release.
