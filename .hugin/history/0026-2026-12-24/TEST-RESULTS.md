# Testjournal för 0.27.0

- I FORGE gav `python tests/run.py` med lupa och Lua 5.1 totalt 107 PASS-markeringar. Simulerad spelklient. Kontrollerna omfattar bland annat meny, spelarporträtt, bildmått, täthet, återgång till Overview och anpassade profiler.
- I Desktop gav `python -m unittest test_desktop test_companion test_updater test_hub` 40 godkända tester. `python test_http.py` godkänt, inklusive sparad layout, ogiltig layout och felaktigt ursprung.
- Lokal Chromium 141 i headless-läge körde test_window.py:s testdata och kontroller via Playwright vid 360, 480, 640, 800, 890 och 1366 px. Samtliga klarade första prislistan, ändra, ångra, spara, återställ, navigation och befintliga kontroller. Den lokala binären fick timeout med kommandoradsflaggan --dump-dom. Ordinarie test_window.py körs separat av GitHub Actions i packaging/build.py.
- Separat breddkontroll vid 360, 480, 660, 890, 1140 och 1366 px för Overview, Characters, Markets, Guides, Database och Settings utan upptäckta överflöden i de uppmätta kontrollerna.

## Bildindex för UI-003, UI-005 och UI-006

[Desktop 1140 px](desktop-wide.png) och [Desktop 480 px](desktop-compact.png) visar den faktiska HTML-vyn med simulerade karaktärer och priser. De är inte bilder av användarens konto eller bevis på marknadsdata. Max gillade den kompakta skissens riktning och ville kunna krympa fönstret mer än i Blitz. Återkoppling på den implementerade versionen saknas.

## Kvar för Windows och Forever

Kontrollera Update, Exit Hugin i systemfältet och omstart. Efter bekräftad installation kör /reload, /hg check och /hg. Prova Orc och Undead, eget porträtt, efternamn enligt klientens API, dragning och redigering, skala, hover och skarpa bildkanter. Prova öppet/stängt AH, rätt marknad och karaktärsbyte. Verifiera native DPI, Windows-synk, kö och sparade profiler. Ingen faktisk Windows- eller WoW-klient kördes lokalt.
