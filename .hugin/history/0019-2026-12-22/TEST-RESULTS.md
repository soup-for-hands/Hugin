# Testjournal

- Python unittest test_desktop test_companion test_updater test_hub: 29 godkända.
- test_http.py: godkänd.
- Verkligt ForeverDB-paket: manifest och ZIP SHA-256 matchade. Guideimport med verifierade bytes: 27 specs, 401 validerade builds, 9 filtrerade. Oförändrad version hämtar inte filerna igen.
- Node --check: godkänd.
- Fönstertest: kunde inte köras här, /usr/lib/chromium/chromium saknas. GitHub Actions testar 640/800/1366 px, ny navigering.
- Lua/spel/Windows: ej verifierat lokalt (lupa saknas); kör i Actions respektive verklig klient. Ingen test av 3D eller overlay.
