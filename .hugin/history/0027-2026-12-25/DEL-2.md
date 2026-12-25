# Del 2 · Gear, tracker och material

[Överlämning](HANDOVER.md) · [Del 1](DEL-1.md) · 25 december 2026 · kodbas 0.27.0

Klockan börjar om vid andra klippets början. Förslagen nedan är underlag för nästa diskussion. En suck eller en tvekan ger anledning att granska ett moment, inte mandat att ta bort en funktion.

## 00:00–00:28 · Vad blir faktiskt bättre? · GEAR-001

- **00:00–00:12.** Han förstår att Runs summerar möjliga förbättringar per dungeon men ser litet värde i en egen vy. Pröva att visa dem vid aktuell dungeon.
- **00:13–00:28.** En Protection Warrior som kan bära mail förväntar sig att armor väger tungt. Barbaric Bracers i läder får **+116 %** mot utrustade Defender Bracers of the Tiger i mail. I spelets jämförelse syns **−29 armor, +1 strength, +1 agility, +6 stamina**.

![00:14 · Läs båda föremålens beskrivningar och Hugins gröna procentsiffra](bilder/gear.png)

[Tankvikterna](../../../FORGE/GearTips.lua#L16-L28) förklarar procenten. Nuvarande poäng är 3 × 0,5 + 3 × 0,5 + 76 × 0,03 = 5,28. Alternativet får 4 × 0,5 + 4 × 0,5 + 6 + 47 × 0,03 = 11,41. Ökningen är 116 % i den modellen. Den säger inget direkt om hur mycket längre spelaren överlever. [Upgrades.lua](../../../FORGE/Upgrades.lua#L17) begränsar bland annat vilka rustningstyper som kan bäras. Det räcker inte för att förklara ett val mellan mail och läder.

**Förslag att testa.** Visa utrustat föremål, alternativ, källa och de viktigaste skillnaderna direkt. Prioritera relevant rustning och markera avvägningar. Ett generellt förbud mot läder har inte beslutats.

## 00:29–01:24 · Översikt, rubriker och filter · UI-001, UI-003, UI-006

- **00:29–00:38.** Porträttet är kvar, men bilden fyller bara högra delen och övergången stör fortfarande. Hugin visar Bengt där spelet kan visa Bengt Hoven. I en senare bild syns dessutom den tunna linjen fortsätta utanför panelen.
- **00:39–00:47.** Yrkesöversikten fungerar bättre. Tränarstatusen kapas fortfarande.
- **00:48–01:09.** Han accepterar uttryckligen **All sources**. Problemet uppstår när ett enkelt val öppnar en egen sida med ännu en Back-knapp. Titta särskilt på Source omkring 00:52 och Specialization omkring 01:06. Övre Back täcker nästan hela rubriken Upgrades så bara ett s syns.
- **01:10–01:24.** För många kontrollrader även högst upp. Kugghjul nämns som exempel på att samla sällan använda val. Undvik att skapa ytterligare en obligatorisk meny. Prova att ändra filter direkt i listan med bibehållen position.

![03:03 · Senare utsnitt av samma Overview med porträtt, kort namn och utstickande linje](bilder/overview.png)

## 01:25–03:29 · GearQuest som jämförelse · GEAR-001

- **01:25–01:56.** Aktivering och omladdning för att visa jämförelsen. Väntan här gäller inte Hugins svarstid.
- **01:57–02:09.** Han uppskattar att en liten rullbar lista gör utrustningsplatserna lätta att hitta. Även referensen har för många filter.
- **02:10–02:29.** Orders är oklart, simulatorn väcker begränsat intresse. Fler möjligheter i en diskret meny fungerar bättre än att allt syns samtidigt.
- **02:30–02:55.** Han visar hur Veteran’s Chain Helm kan följas medan huvudfönstret är stängt. Den extra guiden är ointressant. Behåll idén om en enkel fästpunkt.
- **02:56–03:10.** Han jämför GearQuests uppgivna 50 med Hugins 63. [Hugins index](../../../FORGE/Upgrades.lua#L199-L249) baseras på poäng i jämförbara platser mot tillgängliga alternativ. Ett högt värde är inget bevis för BiS. Jämför täckning och viktning innan modellerna jämförs. Undvik att visa ett definitivt resultat när underlaget ändras.
- **03:11–03:29.** Övergång till nästa exempel. Ingen separat beställning.

## 03:30–04:16 · Följ något utan att ha Hugin öppet · PROF-002–004, DNG-001

- **03:30–03:54.** Han pekar ut FlareUI:s utfällbara questlista till höger. Ett fäst materialbehov, föremål eller dungeonuppdrag ska kunna ligga kvar på skärmen när Hugin stängs. Det här kan göras i addonet.
- **03:55–04:16.** Blacksmithing 101, nästa mål 115. Guiden vill tillverka 30 Heavy Grinding Stone och spara dem till 185. Samtidigt visas uppskattad förlust om hela satsen säljs. Han letar efter hur man följer material och hamnar bland Supplies, Queue och Craft profit. Säljresultatet är irrelevant när målet är att spara och levla.

![03:57 · Guide med korrekt materialbehov, motstridigt säljbudskap och flera sidoval](bilder/smed.png)

**Förslag att testa.** Klicka på yrkesraden och fäst behovet där. En rad som ”Heavy Stone 0/90” räcker ute i världen. Uppdatera från verkligt väskinnehåll, låt spelaren avfästa direkt och prova även efter tillverkning så att förbrukad råvara inte räknas som ett nytt behov.

## 04:17–04:57 · Behåll det som blivit bättre · UI-005–007

- **04:17–04:29.** Spelaren berömmer menyn och Settings. Den synliga konfigurationen är Classic, IBM Plex Sans, 80 % skala, 65 % bakgrund och **Compact**. Testa den kombinationen innan nästa version bedöms.
- **04:30–04:46.** Alt+Space öppnar Quick Search. Det syns också ”forge” i en radialmeny omkring 04:42. Kontrollera om etiketten kommer från en sparad extern genväg innan något döps om.
- **04:47–04:57.** Att kunna hitta Blacksmithing eller spårning genom sökningen är ett möjligt komplement. Direktval vid materialet är viktigare.

![04:24 · Settings uppskattas och Compact är valt](bilder/settings.png)

## 04:58–05:31 · Heavy Stone vid AH · PROF-002, MKT-003

- **04:58–05:11.** Han vill se aktuellt antal och behov samtidigt som han handlar. Han undrar först varför det står 90.
- **05:12–05:31.** Han öppnar receptet och ser tre Heavy Stone per tillverkning. Han anger 90 i AH. Filmen visar inte ett slutfört köp.

**Spelarens rättelse efteråt gäller.** Antalet stämmer. 30 × 3 = 90. Ingen ändring av antalet eller extra förklaringsruta har efterfrågats. [Receptet](../../../FORGE/Pack.lua#L471), [guideposten](../../../FORGE/Data.lua#L19) och [beräkningen](../../../FORGE/Core.lua#L40-L47) ger stöd för mängden. Ändra inte satsen till 14 enbart utifrån avståndet till skill 115.

**Separat observation från genomgången.** Vid 05:18 visar Hugin cirka 3g 12s 30c. Det finns 20 à 3s 47c och därefter 304 à 3s 48c. För 90 blir det 20 × 347 + 70 × 348 = 31 300 koppar, vilket motsvarar 3g 13s 00c i AH vid 05:28. Skillnaden är 70 koppar. Pröva mot samma ögonblicksbild och kontrollera om beräkningen använder billigaste styckpris för hela mängden. Det här är ett föreslaget test, inte ett klagomål från spelaren eller en bekräftad förlust.
