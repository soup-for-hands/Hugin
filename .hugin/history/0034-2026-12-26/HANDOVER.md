# 0034 · Första Hugin-overlayn med Nattvarvet

Codex · 26 december 2026 · main från fc5e92d227ee83f670e292768c032cf96bbc3567 · 0.28.1 oförändrad. Källkod utan ny publicerad testversion i denna commit.

## Diskussion och beslut
Användaren vill spela polarens Nattvarvet under flygresor i WoW, med originalets 3D-känsla och funktioner. En förenklad Lua-port valdes bort. Användaren godkände overlay och intygade tillstånd att publicera spelet i offentliga Hugin-repot. Övrig prioritering enligt 0029 gäller fortsatt. Första versionen använder ett fristående Edge-appfönster med vanlig fönsterlist, alltid överst. Det påverkar även andra program. Automatiken aktiveras separat under Settings → General. Ingen styrning av spelklienten.

## OVL-001
- Desktop/Nattvarvet innehåller sex filer byteidentiska med uppladdad Nattvarvet.zip (SHA-256 591fba7ca53e6a4c83d3e8b0653cc3890c2f5d65bf754022353c165b4dceb9ce). packaging/build.py och nattvarvet.py lägger dem och integritetskontrollerad Three.js r128 med licens i addon.zip. Den befintliga uppdateraren kan fortsätta med fem Desktop-moduler. Desktop/companion.py förbereder separat lokal play.html med lokal motor och ljudpaus när fönstret döljs. Originalets Google Fonts-länk finns kvar.
- FORGE/Sync.lua skickar taxihändelser vid autosynk och förnyar var 40:e sekund under färd. Desktop/bridge.py läser signaler separat från karaktärsarkivet. Desktop/companion.py hanterar kö, tidsgräns, Edge-fönster och sparat val. Desktop/forge_desktop.py och index.html ger lokala kontroller via skyddad POST. Inga nya underflikar.
- [Settings i Chromium](bilder/settings.png) visar OVL-001 i utvecklingsversionen med simulerat Windows-fönster. Ingen användarreaktion på UI ännu. Desktop/README.md och docs/ACCEPTANCE-TESTS, KNOWN-ISSUES, FEATURE-STATUS och DECISION-LOG samt INDEX och LATEST uppdaterade.

## Tester
FORGE python tests/run.py med Lua 5.1 gick igenom, inklusive tests/sync_snapshot.lua för flygstart, livssignal, landning och avstängning. Desktop python -m unittest test_desktop test_companion test_updater test_hub gav 43 godkända. python test_http.py godkänd inklusive origin och tillåtna overlayåtgärder. Node syntax OK. Samtliga sex filer jämförda med uppladdningen. Paketerat spelet med verifierat npm-arkiv och kört WebGL-start samt simulerad fokusförlust med paus i Chromium/SwiftShader utan nätåtkomst. Desktop-klick med verklig HTTP-server och simulerat Edge-fönster OK. Lokala test_window.py med Chromium-kommandorad fick timeout. Samma testskript i Playwright gick igenom vid 360, 480, 640, 800, 890 och 1366 px.

## Nästa steg
Inget verkligt Windows- eller Forever-test, ingen ny Windowsrelease. Testa OVL-001 enligt docs/ACCEPTANCE-TESTS.md efter avsiktlig versionshöjning och bygge. Kontrollera Edge-process, topmost, sparade rekord, ljud, fokus, loggfördröjning och belastning. Utfyllnad i loggen cirka 100 kB per signal med autosynk även när Desktop-valet är av. Följ upp möjligheten till ramlös variant först efter Windows-test. Tidigare testbehov i 0031–0032 kvar.
