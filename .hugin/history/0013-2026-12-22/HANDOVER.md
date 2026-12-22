# Pass 0013 – 2026-12-22 – Market Data och speltest 0.25.2

AI: ChatGPT. Bas main ba889010d559526281ee2a7d1b3b625d45d62872 (0012, 0.25.1). Användaren godkände större Market Data-pass före Profit Intelligence och bad om release för speltest. Version höjd till 0.25.2.

## Beslut och implementation
- Befintliga Umbral Market och frivillig Blizzard OAuth förblir prisflöden. Tre kompletterande källor från samma Blizzard-underlag, avgränsade till EU PvP Horde (MKT-003/005/006). Ingen ny flik, manuell import eller automatiserad affär.
- AuctionHouse TK: dokumenterad bulkendpoint /api/m/eu-2-113. Verifierar hus-id 113, region eu, grp 1 (PvP), faction horde, stamp och schemat. Sparar endast commodities för att undvika variantblandning. Lowest/median, listed, ungefärlig volym, sure (starkare partial-fill-evidens, ej personlig receipt), flowHours, added/cancelled/expired, depth5, next ask, open7d.
- Forever Gold: /api/v1/prices/forever.pvp.horde.eu. Verifierar market, 5% cut, stamp, item-id; exkluderar mixed. Separat perDay-estimat. Källans estimat summeras inte med TK.
- Forever AH: /v1/houses ger numeriskt house_key (21 vid provet), mappas mot region, ruleset_id 2, house_id 113, real. Roterande max tre aktiva commodity-ID per timme, minst 1,1 s mellan historik-anrop, endast avslutade UTC-dagar inom retention. Inga karaktärsdata skickas. Vid fel bevaras cache. Ett felaktigt item roteras bort till nästa dygn så att övriga kan hämtas; 429 avbryter batchen.
- SQLite externa tabeller med källa, marknad och timestamps, separerade från primary quote, reference och personlig ledger. 29 dygn retention. Data äldre än 2h visas stale. Befintliga Desktop-vyn får detaljtext när vara väljs, inga nya vyer. Inga externa uppskattningar ändrar befintliga trade-rankningar än.
- Ändrat Desktop/forge_desktop.py, index.html, test_desktop.py, README. Releaseversion och vägledning på companion, TOC, Window, updater, root README/START och packaging. Gamla FORGE identifierare/sparformat intakta. Workflow existerar och triggas av push på packaging/VERSION.

## Källor och liveprov
- https://auctionhouse.tk.gg/data/ – bulkformat, tidsstämpel i ms; dokumenterad scope och poll max en gång/timme.
- https://forever-gold.de/en/developers – timestamp i sekunder; perDay uppskattat; kredit/länk.
- https://forever-ah.com/api/ – numeriska house_key i faktiska JSON, rate ca 1/s; tredje part, uppskattningar.
- 22 dec 09:02 UTC-snapshot: API-prover för TK och Gold, 1407 respektive 5768 accepterade rader efter schema/variantfilter; Copper Ore ask 368 och listed 9569 båda, TK 15581 uppskattade enheter /24h (8585 starkare signal, 24 observations­timmar), Gold ca 22706/dag. Detta är inte oberoende bevis eller verkliga personliga sales. Forever AH huslista och ett Copper Ore daily-response lyckades, market/stats gav HTTP 503; hela supplementprovet fick HTTPError för history och lämnade den tom, övriga källor lyckades. Behöver vidare livevalidering och kalibrering.

## Nästa
Speltest 0.25.2 med riktiga priser och AH-genvägar på båda skärmarna. Kontrollera Windows updater och att Desktop visar nya detaljer efter val av vara. Externa data ligger nu i Desktop; in-game Lua kan inte anropa HTTP och har ingen ny importkanal i detta pass. Profit Intelligence nästa: personliga receipts och externa observationsdata som separat evidens, lagertid/realiserad vinst och restock, med försiktig ranking. Undvik att automatisera speltransaktioner eller skapa nya underflikar. Inga screenshots eftersom verklig WoW-klient saknas.
