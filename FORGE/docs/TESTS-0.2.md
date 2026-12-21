# Kontrollista • 0.2.0

Kört i utvecklingsmiljön, ej i riktiga WoW för 0.2.0
- I FORGE kör python tests/run.py med lupa.lua51. Tester för guidegränser, marginaler, saknade priser, faction, sidbyten, anteckningar, cache av UI-kontroller, historik, Ctrl/Shift-anrop, launcher, fem yrken, sökprefix och auto vid simulerad login. UI-mocken mäter inte layout, API-signaturer eller riktiga tangentbindningar.
- I Bridge kör go test -buildvcs=false . och följ BRIDGE.md. Samma Go-källkod och Windows-binär som 0.1.2. Integrationstest kördes om med nya Lua-filer i simulerad klient, lokal läsare och Chromium. Verifierade 14 till 16 kopparmalm och avslutat tidsbegränsat test. Senare autosynk och prestanda behöver riktiga mätningar.

Fälttest i prioriteringsordning
1. Kontrollera versionsnumret med /forge check. Spara första Lua-felet vid problem. Kontrollera ikoner, kanter och hjälpkolumn med FlareUI. /forge reset centrerar.
2. /forge prof. Bengts tidigare siffror bör ge Rough Bronze Leggings, Tin and Silver, Heavy Wool Bandage, Brilliant Smallfish och startzonsfiske. Ändrade nivåer ska ge nya steg. Verifiera särskilt First Aid i Forever.
3. Öppna /fq även med huvudfönstret stängt. Testa pilar, Enter, Esc, klick och valfri keybind. Prova sökningar från START.txt. Gå tillbaka till föregående recept med antal intakt.
4. Sätt på Auto sync to Bridge. Byt utrustning utanför strid och invänta uppdatering. Testa /reload och ny ändring. Kontrollera loggstorlek och FPS under en längre session innan snabbare läge övervägs. Stäng av via /forge sync off. Skicka inte hela General.log.
