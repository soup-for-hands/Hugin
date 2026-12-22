# Testjournal

- 39 Python-enhetstester godkända, inklusive avvisning av ogiltiga statfält utan att stoppa övriga paketet. Loopback HTTP godkänt.
- Full Lua 5.1-suite via lupa, 107 PASS-markeringar. Mockad stat/gear-expansion, nollvärden, faktisk kvalitetsfärg/item level, restricted/unavailable API, tidigare bank/talent/ledger.
- Chrome headless vid 480/640/800/1366 px: equipment, aktuella stats, alt-väljare, utelämnade fält, fullständigt mocknamn och tidigare UI-checkar. Visuellt granskat 640 och 1366 med fixtures, tätheten förbättrad efteråt och samtliga fyra bredder omtestade.
- Riktig WoW-klient, Windows-skala/launchern och modellvisning ej testade. Ingen 3D-modell ingår.

- GitHub Actions 51176938799: success, inklusive Windows-bygg och publicering av v0.26.8. START.txt i det publicerade paketet har dock gammal 0.26.1-rubrik; källans rubrik har gjorts versionsneutral för kommande byggen. Faktisk version via /hg check.
