# 0035 · Egen skylt och ram för Nattvarvet

Codex, 26 december 2026. main från 19ba88e4ce23436258a889165e2388972cab56be. Oförändrad paketversion 0.28.1. Inget nytt releasebygge.

## Önskemål och beslut
Användaren visade [Peggle-rutan](https://cdn-wow.mmoui.com/preview/pvw25704.jpg) för att förklara placeringen och känslan i den centrerade logotypen. Önskemålet är en egen design som passar Hugin. Jag valde en nyskapad korpmedaljong med månskära, guldbokstäver, mörk emalj och turkosa hörn. Inga bilddelar från referensen används. AI-val att låta spelaren dölja ramen och komma ihåg valet lokalt.

## Implementation och test
Desktop/FlightFrame innehåller crest.webp, frame.html och game.css. packaging/nattvarvet.py paketerar tilläggen. Desktop/companion.py startar ramen runt samma lokala play.html med fristående spelvy. Alla sex originalfiler är oförändrade. Desktop/test_companion.py kontrollerar paketeringen. Uppdaterade designriktlinjer, godkännandetest, INDEX och LATEST. 
43 tester i Desktop via python -m unittest test_desktop test_companion test_updater test_hub samt python test_http.py godkända. Separat körning i Playwright/Chromium med SwiftShader och blockerade externa anrop, paketerad lokal Three.js, start på Byskolan, dölj/visa ram, muslås, Escape och mindre fönster. Kontrollerade 1040×740, 680×480 och 380×520. [Meny](bilder/meny.jpg) och [spel](bilder/spel.jpg) från Chromium i utvecklingsversionen, OVL-001. Ingen användarbedömning av slutresultatet ännu.

Windows-listen är kvar utanför ramen. Verifiera Edge, sparade rekord, fokus, minimering och ljud vid landning i Forever före godkännande. Se docs/ACCEPTANCE-TESTS.md. Inga ändringar av flyglogik, Lua eller marknader.

Återställde också den äldre delen av docs/FEATURE-STATUS.md från fc5e92d som hade fallit bort i pass 0034. Behöll hela tillägget från 0034.
