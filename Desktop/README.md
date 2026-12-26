# Hugin Desktop 0.28.3

Nya Windows-skalet använder Edge i appläge och en ikon vid klockan. Den första installationen behöver hela Windows-paketet. Valfria föremålsikoner skickar föremåls-ID och ikonnamn till Wowhead och Zamimg. Senaste karaktär sparas lokalt mellan starter.

Windows-paketet startas med Hugin.exe. Se [startguiden](../packaging/START.txt). Den integrerade loggläsaren läser FORGE2-poster från General.log en gång i sekunden. Klick på en vara söker efter dess ID i det lokala arkivet. Kopplingen till plånboken kräver EU PvP Horde och en högst fem minuter gammal ögonblicksbild. Den äldre Go-appens separata beräkningar ingår inte i den gemensamma marknadsvyn.

Hugin använder GitHub CLI med reservväg via publika GitHub API för att läsa den senaste publicerade releasen i soup-for-hands/Hugin vid start och varje timme. Endast nyare versionsnummer godtas. Uppdateringsfilen kontrolleras mot GitHubs SHA-256 innan den packas upp. Appkoden används vid omstart. Med WoW öppet väljer du Update och därefter /reload i spelet. Vid låsta filer kan du välja Retry. Endast konton med åtkomst till repot får privata uppdateringar. Första installationen fungerar utan GitHub. Startprogrammet och medföljande verktyg kräver ett nytt komplett paket när de ändras.

## Fristående verktyg för utveckling

Den här valfria Windows-appen visar marknadsdata lokalt i webbläsaren. Installera Python 3.10 eller senare med startkommandot `py -3`. Inga extra paket behövs. Kör en insamlare per auktionshus och håll konsolfönstret öppet. Adressen innehåller en personlig åtkomstnyckel. Dela den aldrig och vidarebefordra ingen port.

## Starta appen

| Fil | Vad den gör |
| --- | --- |
| Start-Market.bat | Hämtar priser från Umbral Market för EU PvP Horde varje timme och upp till 29 dagars referenspriser dagligen. WoW och Bridge kan vara stängda. EU PvP Horde får även automatiskt extern marknadsaktivitet. |
| Start-Market-With-Data.bat | Kontrollerar även communitydatabasen var tolfte timme. Första hämtningen är cirka 25,6 MB. Appen verifierar kontrollsumman, sparar ett urval i SQLite och hoppar över oförändrade versioner. |
| Import-Community.bat | Uppdaterar databasen direkt och öppnar arkivet. Stäng konsolen efter importen om du vill starta marknadsinsamlaren. |
| Open-Archive.bat | Visar sparade uppgifter utan nätverksanrop. |
| Start-Blizzard.bat | Använder egna API-uppgifter från [Battle.net](https://develop.battle.net/). Uppgifterna sparas inte. Kopplingen till auktionshus 113 är preliminär. Appen hämtar index och stapelvaror, utesluter utrustning och stannar om svaret avviker. Se `py -3 forge_desktop.py --help` för fler val. |

## Uppdateringar

**Update-Community-Addon.bat** frågar efter `_forever_/Interface/AddOns`, kontrollerar foreverfraddons/forever-db varje timme och väntar tills WoW är stängt. Stäng konsolen för att stoppa den. För manuell installation, hämta [forever.zip](https://github.com/foreverfraddons/forever-db/releases/tag/latest), lägg ForeverDB bredvid FORGE, aktivera den i spelet och kör `/fg data copper ore`. Skriv aldrig över ForeverDB.net Companion. Använd den inbyggda katalogen om du är osäker.

**Watch-Friends-Updates.bat** behöver en separat betrodd mapp med versionszippen och `forge-latest.json`. Begränsa skrivrättigheterna till betrodda personer. Varje timme kontrollerar programmet version och kontrollsumma. När WoW är stängt kan det installera en nyare version och säkerhetskopiera FORGE utanför AddOns. Du ordnar själv delning av mappen.

## Så tolkar du priserna

Diagrammet visar dagens första, högsta, lägsta och sista observerade lägsta utropspris. En ensam observation visas som ett tunt streck. Dagar utan data lämnas tomma. Separata referenspriser från tredje part används aldrig för att fylla luckor.

Förslag på fynd bygger på minst fyra tidigare dagsreferenser och en regional uppskattning av försäljningen. Utbudet visar antal annonserade enheter. Kontrollera själv hela partiets kostnad, mängden till lägsta pris och depositionen. Försäljningstid och vinst är osäkra.

Appen håller marknader och källor åtskilda och utesluter tvetydiga varianter och dubbletter. Efter två timmar markeras gamla priser och förslagen slutar rangordnas. Appen rensar data äldre än 29 dagar under drift och vid start. Dela aldrig den privata databasen `Desktop/local/market.sqlite3` som ett marknads-API.

Den integrerade loggläsaren sköter karaktärssynken. Desktop importerar ännu inte addonets marknadsbilder, skriver inga webbdata direkt till spelet och utför inga affärer eller simulerade knapptryck. Communitydata kan innehålla Classic-värden, luckor och avvikande receptkrav. Yrkesplaneraren räknar separat.

## Källor och villkor

- Data by Umbral Market — [marknad](https://umbralmarket.com/forever) och [dokumentation](https://umbralmarket.com/forever/developers.txt).
- [Blizzards API-villkor](https://www.blizzard.com/en-us/legal/a2989b50-5f16-43b1-abec-2ae17cc09dd6/blizzard-developer-api-terms-of-use) och [inofficiell API-referens](https://blizzard.pinta.land/forever/auctions/). Autentiserad liveanslutning återstår att testa.
- [forever-db och licenser](https://github.com/foreverfraddons/forever-db#forever-db). Den externa databasen installeras separat och omfattas av respektive källas licens.

## Extern marknadsaktivitet (0.26.4)

När Umbral Market körs för EU PvP Horde hämtas [AuctionHouse TK](https://auctionhouse.tk.gg/data/) och [Forever Gold](https://forever-gold.de/en/developers) separat varje timme. [Forever AH](https://forever-ah.com/api/) kompletterar dagshistorik för upp till tre aktiva commodity-varor per insamlingscykel, med minst 1,1 sekunder mellan anrop. Välj en vara i den befintliga listan för att se källor, uppskattad försäljning, datatäckning, pris och lagernivå. Data äldre än två timmar markeras som stale; 29 dagars lokala candles, dagreferenser upp till 90 dagar. API-fel lämnar tidigare data intakt. Källornas estimat summeras aldrig, eftersom alla utgår från Blizzard-snapshots. Ingen extern data används som verifierad försäljning eller inköpssignal. Inga personliga data skickas till tjänsterna. Övriga auktionshus använder oförändrat prisflöde tills de har verifierats.

## Guidebibliotek (0.26.5)

Guides innehåller klassbyggen och rotationsreferenser, 12 professionsguider samt 49 dungeon-/raidreferenser. Hugin hämtar och läser den fria addonversionens data utan att köra Lua eller installera ForeverDB Helper. Paketets SHA-256 kontrolleras; gamla rader lämnas kvar om uppdateringen misslyckas. Uppdateringskontroll vid start och var sjätte timme. Data from ForeverDB.net (https://foreverdb.net), GPL-3.0 med attribution, samt Classic-data från [CMaNGOS classic-db](https://github.com/cmangos/classic-db) (GPL-3.0). Upstream LICENSE och NOTICE sparas i den lokala databasen och ingen datafil kopieras till Git.

Professionens aktuella skill och faction styr nästa steg. Craftantalet är ett statistiskt estimat enligt källans modell, inte en garanti. Bankdata är från senast avlästa bankbesök. Endast matchande färska EU PvP Horde-annonser får ingå i prisestimatet; tillgänglig mängd till exakt lägsta pris är inte känd. Tränarpriser är källans baspris, inte ditt rabatterade pris. Klass-, quest- och dungeonreference kan ha luckor. Ingen automatisk handel eller materialreservation. Materialtracker inne i spelet återstår.

## Notiser och inställningar (0.26.6)

Klockan visar olästa prisgränshändelser och tillgängliga Hugin-releaser. Historiken och läststatus sparas lokalt i SQLite. Markera en eller alla som lästa. Prisnotiser kan backfyllas när källans timhistorik finns. Det finns ingen server som bevakar medan Hugin och datorn är avstängda. Settings är uppdelat i General, Game & updates, Notifications, Data & privacy, Market data och Connections.

Windows-notiser är av som standard och aktiveras i Settings → Notifications. Det kompletta Windows-paketet 0.26.6 behövs en gång för den uppdaterade Hugin.exe-launchern; uppdatering enbart via addonet/Python-komponenterna ger fortfarande det lokala notiscentret. Launcher visar en lokal sammanfattning av nya olästa händelser upp till sju dagar gamla, inte ett meddelande per vara. Windows kan filtrera bort notiser. Kön är testad lokalt men notisvisningen i riktig Windows-session återstår. Inga AI- eller overlayanslutningar har skapats.

## Kontoarkiv (0.26.7)

När addonet har uppdaterats och synkats (`/reload`, `/hg sync push`) får bokförda transaktioner och kvitton stabila lokala ID:n. Desktop arkiverar dem i SQLite per karaktär och saved-data-epoch, bevarar äldre poster och hanterar uttryckliga undo-händelser. Identiska, separata auktioner räknas separat. Äldre legacy-rader som fortfarande finns i addonets logg kan migreras vid första synk; rader som redan försvunnit kan inte återställas. Exporten omfattar de senaste 100 per typ och högst 500 undo-ID:n per snapshot. Arkivet är inte en garanti om komplett handelshistorik medan Hugin varit avstängt. Konflikt eller ändrad epoch exkluderar osäkra poster från summering för att undvika dubbelräkning.

Säljkvittots netto, matchad bokförd vinst (vägd anskaffningskostnad, kan innehålla manuella poster) och observerade fakturaköp/checkout visas separat. Dagliga resultat avser avläsnings-/bokföringsdag, inte nödvändigtvis när auktionen såldes. Inga simulerade vinster. Sök i kontots väskor och senast lästa bank med totalsumma per item-ID. Delvis prissatt inventarievärde anges med antalet prissatta enheter från matchande färska utropspriser, inte realiserbart värde. Ny `/hg`/`/hugin` öppnar Overview; gamla `/fg`/`/forge` fungerar som förut. Versionsfält läser TOC-metadata.

## Karaktärsblad (0.26.8)

Characters visar den aktiva eller valda tidigare synkade karaktären med namn exakt som klienten returnerade, ras, klass, level, realm och avläsningstid. Utrustningen visas per utrustningsplats, med kvalitetsfärg och faktiskt item level när API:n ger detta. Attributes visar avlästa värden (inklusive eventuella tillfälliga buffs vid snapshot). Saknade eller begränsade värden utelämnas; inga fabricerade stats eller 3D-modeller. Förhandsvisningen är testad vid smal och bred fönsterstorlek. Uppdatera addonet, /reload och /hg sync push för nya fält. Forever-klientens faktiska API-stöd och fullständiga namn behöver verifieras i speltest.

## Anpassa Overview i 0.27.0

Pennan visar ett utkast med kryssrutor och pilar. Save layout sparar ordningen lokalt för installationen. Cancel ångrar, Reset återställer standarden i utkastet. Minst ett avsnitt måste visas. I smala fönster hamnar avsnitten under varandra.

Characters visar upp till fyra karaktärer och summerar hela kontolistan. View all öppnar karaktärsbladet. Market watch visar upp till sex sparade bevakningar. Jämförelserna bygger på lägsta listade styckpris inom samma marknad. Den senaste noteringen måste vara högst två timmar gammal och jämförelsepunkten ligga inom en timme från målet. Streck betyder att underlag saknas. Trendlinjen avser upp till 24 timmar. Tracked materials använder en sparad yrkesguide och senast synkade väskor. Detaljer finns under Guides.

## Nattvarvet i Hugin Overlay (OVL-001)

Öppna Settings → Overlay → Nattvarvet och välj **Play Nattvarvet**. På Windows använder Hugin ett eget flyttbart Edge-fönster över andra fönster, med separat profil i `local/flight-profile`. Prova med WoW i fönsterläge eller kantlöst. Klicka i spelet för att styra det. Fokusbyte pausar en pågående runda. Minimera för att återvända till WoW. Fönstret ligger över även andra program medan det är öppet.

Automatisk start är förvald. Kontrollera **Open Nattvarvet on takeoff** och skriv `/hg sync auto` i WoW. Addonet använder UnitOnTaxi för taxiresor. Det skickar start, landning och en livssignal var 40:e sekund under färd till General.log när autosynk är aktiv, även om Desktop-knappen är av. Varje sådan signal använder cirka 100 kB utfyllnad för att tömma loggbufferten. Kör `/hg sync off` för att stoppa synk. Desktop minimerar som standard spelet vid landning eller efter 60 sekunder utan ny flygsignal. Stänger du det mitt under resan öppnas det inte igen på samma flygning. Kontrollera Windows-fokus och loggfördröjning i Forever.

Originalets sex filer i Desktop/Nattvarvet ingår i uppdateringspaketet. Bygget hämtar three@0.128.0 från npm och kontrollerar SHA-512. En lokal startsida använder medföljande Three.js (MIT, THREE-LICENSE.txt) och pausar ljud när fönstret döljs. WebGL krävs. Originalets valfria typsnitt hämtas från Google Fonts, vilket innebär nätanrop vid öppning. Inga spelkommandon skickas till WoW.

I Settings → Overlay sparas öppning vid start, minimering vid landning, alltid överst och storlek lokalt i local/overlay.json. Alla tre val är på från början. Standard är 1040 × 740. Välj Compact eller Large för att ändra storlek. Tryck Play Nattvarvet för att prova utan flygning. När loggen rapporterar taxiresa visar Desktop On a flight path. Stäng av automatisk öppning om du enbart vill starta manuellt.

Desktop och addon jämförs separat. Check for updates fungerar även före Connect. Restart Desktop laddar ny appkod från Windows-paketet när den är redo. Spara pågående spel först.

Alt+H eller `/hg overlay` i WoW öppnar panelen utanför strid. Kör `/hg sync auto` med ansluten Desktop. Panelen visar skickade kommandon. Settings → Overlay i Desktop visar sparade val.
