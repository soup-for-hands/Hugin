# Del 1 · Från Desktop till Upgrades

[Överlämning](HANDOVER.md) · [Del 2](DEL-2.md) · 25 december 2026 · kodbas 0.27.0

Tiden räknas från första klippets början. Bilderna är utsnitt ur spelarens film. Auctionator och Dungeon Journal är externa jämförelser. Under varje rubrik skiljer vi på vad spelaren visar och förslag att testa.

## 00:00–00:59 · Desktop · DESK-001

- **00:00–00:17.** Spelaren upplever fortfarande att han sitter i Edge. Zoom 80 % syns. Kontrollera fönsterstorlek, Windows-skala och webbläsarzoom var för sig.
- **00:17–00:34.** Överblicken och att spara guider uppskattas. Protection Warrior har text, rotation och en kod att kopiera. Han vill se talentträdet med ikoner så att det går att känna igen valen från spelet.
- **00:35–00:59.** Först måste han zooma ut för att se Markets. Sedan hamnar innehållet på en smal yta med stora tomrum på sidorna. Han försöker förstå varför Lodestone både är ett fynd och något han ska överväga att sälja. Han ger upp och går vidare till spelet. Separera vad spelaren äger från möjliga köp och ange prisets ålder. Desktop tas sist.
- Vid 00:25 syns **Desktop 0.27.0**. Den tidigare bilden med Desktop 0.26.1 och addon 0.27.0 är en separat uppdateringsfråga. Filmen visar inte hur programmet kom till 0.27.0.

![00:46 · Desktop Markets med konkurrerande köp- och säljbudskap](bilder/desktop.png)

## 01:00–01:45 · Training och Professions · TRN-001–002, UI-003, PROF-002–004

- **01:00–01:19.** På Training bryts statusen vid ”Check train…”. Priorities, Core och Role gör att han förväntas klassificera förmågor själv. Han vill veta vad just hans warrior bör lära sig nu. Föreslå utifrån känd klass, nivå och inriktning. Visa observerat tränarpris med plats när det finns, annars tydligt grundpris. Gissa inte rykterabatt.
- **01:20–01:39.** Behåll yrkeslistan med nästa steg. Mining 119/150 och ”Mine Tin and Silver” är direkt begripligt. Efter klick hamnar han i en kedja av planering, verktyg och vägar tillbaka. Den klickade yrkesraden bör öppna det relevanta steget med material och möjlighet att följa det.
- **01:39–01:45.** Fishing och Cooking kan tränas ihop. Ett konkret exempel med fångst som går att laga vid aktuell skill vore användbart om datan stöder det.

![01:08 · Avklippt tränarstatus och linjen utanför högerkanten](bilder/training.png)
![01:26 · Spelaren uppskattar kolumnen Next step](bilder/yrken.png)

## 01:46–02:45 · Dungeons · DNG-001, UI-004

- **01:46–02:04.** Excavation Site öppnar questlistan direkt. Spelaren väntar sig bossar med porträtt.
- **02:05–02:16.** I Dungeon Journal visar han Ruins of Lordaeron. Välj boss till vänster och läs loot till höger. Karta och quests går att nå vid behov.
- **02:17–02:29.** Blackfathom Deeps i Hugin upprepar omvägen via Quests till Loot.
- **02:30–02:45.** Han väljer Lorgus Jett i Dungeon Journal. Även trash och recept nämns. Förslag att prova är en rullbar lista med vald boss och dess drops på samma yta. Visa queststatus där den behövs. Behåll direktvägen till quests när spelaren faktiskt kommer från en quest.

![01:48 · Hugin öppnar quests när spelaren vill se bossar](bilder/quests.png)
![02:40 · Extern referens, bosslista och loot för vald boss](bilder/bossar.png)

## 02:46–04:08 · Vid auktionshuset · MKT-003–006

- **02:46–03:09.** Tillbaka via yrken till AH. Hugin, Markets, Opportunities och skanning syns, men det är oklart vilken väg som hjälper honom sälja.
- **03:10–03:23.** Han väljer Razor Arrow i My items. I stället för en tydlig försäljningsväg får han en platt prishistorik på 2c och bland annat Set target, Record price, Manual notes, Wowhead, Watch item, Search AH, Worth it? och Check resale. Frustrationen kommer när han behöver tolka vad varje val gör.
- **03:24–03:55.** I **Auctionator** visar han Wool Cloth och Red Leather Bag. Klick på en vara i väskan ger pris, antal, löptid och läsbar historik per datum, styckpris och mängd. Han kan vänta med en komplett egen säljfunktion.
- **03:56–04:08.** Åter i Hugin är skillnaden mellan Opportunities, My items och Portfolio fortfarande oklar. Börja med den vara spelaren har valt. Låt alla transaktioner kräva spelarens eget beslut. Visa AH-åtgärder bara vid öppet AH.

![03:17 · Hugins prisvy med många parallella åtgärder](bilder/historia.png)
![03:45 · Auctionator som referens för kort väg till pris och antal](bilder/ah.png)

## 04:09–05:10 · Pengar och förtroende · MKT-004–005

- **04:09–04:39.** Lång tvekan vid Ask mark, P/L, Cost och Share. Iron Ore ×20 har bokförd kostnad 71s 40c. Spelarens försök att tolka styckpriset är ingen verifierad affär. Han försöker få svar på om han tjänat pengar.
- **04:40–04:48.** Positions ser ut som innehav av bland annat Green Iron Leggings som han inte känner igen som nuvarande lager. Se [DeskUI.lua](../../../FORGE/DeskUI.lua#L38-L61). Bokförda köp räcker inte för att avgöra vad som finns kvar i väskorna. Skilj faktisk inventering, uppskattat försäljningsvärde och bekräftat resultat.
- **04:49–04:56.** Behåll Transactions. Köp och försäljningar förstår han direkt.
- **04:57–05:04.** Önskemål på sikt om ljusstakediagram över egna AH-pengar. Red ut vilken mätserie som avses först. Rita bara perioder där det finns underlag.
- **05:05–05:10.** ”Hold” och ”Need…” förvirrar. [Economy.lua](../../../FORGE/Economy.lua#L175) initierar Hold vid saknad exakt offert. Visa osäkerhet som sådan. Undvik att signalera ett investeringsråd när ett pris saknas.

![04:09 · Positions och uppskattat resultat som kräver tolkning](bilder/portfolio.png)

## 05:10–05:41 · Upgrades · GEAR-001

Vid 05:20 syns Gear Index 100 med nio utrustningsplatser och inga bättre val för huvudhanden. Spelaren undrar om han redan har bästa möjliga gear. Vid 05:25 står det 63/100 och 15 platser. Samma synliga Protection, All sources och Now. Orsaken till ändringen är okänd. Reproducera med delvis inläst föremålsdata innan en förklaring ges.

Vid 05:30–05:41 uppskattar han att se vad som är utrustat, men tycker att allt tar för stor plats. Resonemanget om Runs fortsätter i [del 2](DEL-2.md).

![05:20 · Nio platser och index 100](bilder/index.png)
![05:25 · Fem sekunder senare, 15 platser och index 63](bilder/index2.png)
