# 0037 · 2026-12-27 · 0.28.3

Önskemål om Check for updates för Desktop och overlay-inställningar i WoW via Alt+H. Bas 4093f46, se versionscommit 0037.

DESK-001 i Desktop/companion.py och index.html jämför Desktop separat, stöder publik hämtning och Restart Desktop. Från 0.28.2 krävs Exit Hugin och ny start. Startprogram och verktyg kräver helzip vid ändring.

OVL-001 i FORGE/Startup.lua, Window.lua och Desktop/bridge.py använder /hg overlay eller ledig Alt+H. Kräver ansluten Desktop och /hg sync auto för styrning. Enkelriktad logg, sparat läge i Desktop.

Lokalt godkända Lua-mockar, 49 Python-test, HTTP, simulerad omstartsknapp och publik hämtning av 0.28.2. Se GitHub Actions för versionsbygget. Testa omstart, fokus, loggfördröjning och flygning i Windows och Forever enligt docs/ACCEPTANCE-TESTS.md. Inga nya spelbilder.
