# FORGE · Överlämning 20 december 2026

Senaste spelbara version är FORGE-0.9.1-Personal-Alpha.zip för WoW Forever 1.60.1. Ingen kod ändrad efter den versionen. Pausat på användarens begäran vid 16 % kvar. Fortsätt från ZIP-filen. Läs FORGE/docs/HANDOFF.md, DIARY.md, TESTS.md och SOURCES.md. Bridge 0.1.2 är oförändrad och valfri. Behåll WTF. Svensk dialog och engelskt gränssnitt. Privat speltest.

## Börja här

1. Speltestet Screen Recording 2026-12-20 110402.mp4 är granskat. Hela ljudet genomlyssnat och relevanta bildrutor kontrollerade. Läs tidsanteckningarna nedan. Inga ändringar i koden efter speltestet.
2. Nästa uttryckliga önskemål är en subtil rad i Overview med kommande klassförmågor utan beroende av What's Training. Omfattar alla spelbara klasser i WoW Forever från första versionen. Warrior är ett testfall. Exempel för Bengt om han är level 26 och har tränat klart för nivån är ”At 28 · Shield Wall, Overpower II, Thunder Clap III”. Prioritera sådant som går att lära nu. Läs verklig klass, level och kända spell-ID:n. Skilj högre ranks från nya spells, quests och talents. Undvik att kalla en spell saknad när klientstatus är okänd.
3. Förstudie gjord, ingen implementation. Den befintliga källdatabasen wowforever.sqlite i WowAddons-paketet innehåller trainers(npc,spell,cost,level) och spells(id,name_en,...). NPC 913 har 98 poster. Level 26 har ID 1161, 6178 och 7400. Level 28 har 871, 7887 och 8204. Kontrollera rank, förkunskaper och eventuella rabatter i spelet. Rådatabasen ingår inte i addon-zippen. Källor finns i docs/SOURCES.md och https://outof.games/realms/forever/guides/869-warlock-spells-by-level-in-wow-forever-every-rank-and-training-cost/ (sidans rubrik gäller Warrior). Arbeta offline i spelet. Relevanta kodställen är Advisor.lua, Window.lua och tools/compile.py.

## Förtydligande från användaren · alla klasser

FORGE ska ha en inbyggd, lokalt sökbar klassdatabas. Inkludera alla klasser oavsett vilken karaktär som är inloggad. Samla in och verifiera fakta inför bygget och distribuera dem i addonet. Inga nätuppslag i spelet, ingen väntetext som ”Searching for information” och inget beroende av ett separat träningsaddon.

Första delen är träning för samtliga klasser. För varje förmåga behövs spell-ID, rank, nivå, förkunskaper, hur den lärs in och pris när det är tillämpligt. Skilj på tränare, talanger, klassuppdrag och andra källor. Visa relevant information om den egna karaktären diskret i Overview. Låt spelaren slå upp andra klasser och framtida nivåer i Quick Search. Verifiera täckningen per klass mot Forever-versionen och testa även att redan inlärda ranks filtreras bort. En enskild tränares lista räcker inte för att styrka täckning.

Den bredare målbilden är en klassreferens med bland annat talanger, klassmekanik, utrustningskrav och klasspecifika upplåsningar. Bestäm detaljerna senare. Behåll avgränsningen mot generell questguidning. Inget av detta är implementerat i 0.9.1.

## Speltest 0.9.1 · Bengt, Orc Warrior level 26 · 6 min 30 s

**Senaste besked om Compare crafts** – användaren tycker att den separata vyn verkar rätt onödig. Låg prioritet. Lägg ombyggnaden på is. Inget beslut om borttagning. Ett möjligt alternativ är att visa materialkostnad och nettovinst direkt vid receptet.

**Föreslagen prioritering efter videon** – åtgärda Markets, reproducera kant- och hoverproblemen i hela UI:t, förenkla lootklick och rätta Esc-knappen. Önskemålet om träningsdata för alla klasser kom separat i chatten och kvarstår. Detta är anteckningar, inga genomförda fixar.

| Tid | Feedback och vad som syns |
| --- | --- |
| 00:10–00:29 | Nya fonten är klart bättre. Storleken känns nära perfekt. Settings visar senare 90 % Scale och 65 % Opacity. Använd dessa som testvärden. |
| 00:29–00:49 | Positiv till Overview och att kunna gå direkt från en yrkesrad till exempelvis Mining. Bara sådant som faktiskt leder vidare ska se klickbart ut. Wealth nämns som exempel när han resonerar om gränsen. |
| 00:50–01:00 | Kanten runt fönstret ser konstig ut med låg opacitet. |
| 01:01–01:20 | Supplies blir begripligt efter Reserve. Han antar att guiden visar vad han bör börja crafta. Kontrollera hur tydligt det framgår vad som är en rekommendation och vad som är sparat. |
| 01:24–01:32 | I Dungeons läcker något ut på sidorna. Kontrollera knappar och hover på Prev och rader. Hjälptexten i toppen är också avklippt i bilden. |
| 01:33–02:12 | Gillar bossvyn i Excavation Site. Att klicka på ett drop och hamna i en ny vy med Rough Bronze Leggings förvirrar. Det är hans utrustade byxor. Stat changes vs equipped dubblerar jämförelsen han redan får i tooltipen. Han gillar snabb förhandsvisning i Dressing Room. Behåll tooltip och Ctrl-klick. Förslag att slopa extra jämförelsesidan vid vanligt klick och behålla Dismiss på annat sätt. |
| 02:13–02:39 | Markets → My bags innehåller irrelevanta saker som Hearthstone och Mining Pick. Materials visar för mycket på en gång. Watchlist är okej. Förslag att prioritera säljbara varor och egna yrkesmaterial som standard och behålla hela katalogen i sök. |
| 02:40–03:03 | Behöver komma ihåg vad han skulle skriva. Sökning på Faldrim Anvilmar leder rätt och uppskattas. |
| 03:10–03:45 | Bläddrar i Stratholmes questlista. Intervall som ”1–5” i botten känns överflödiga. Han avvisar inte möjligheten att bläddra. |
| 03:48–04:17 | Positiv till att spara en materialreservation i Supplies. Lägger till och bockar av en Journal-anteckning. |
| 04:18–05:01 | Klickbara Quick Search-filter är en stor förbättring. Särskilt värdefullt att se pris på Iron Bar trots noll i väskan. Gillar att kunna gå med sökningen öppen. |
| 05:02–05:10 | Pekar på Quick Search-fönstrets X och beskriver ett återkommande visuellt problem på flera kontroller. Kontrollera hoverramar vid 90 % skala. Exakt teknisk orsak framgår inte. |
| 05:11–05:25 | Vill lägga till /fg för att öppna FORGE. Behåll /forge och /fq för Quick Search. |
| 05:26–05:36 | Esc-knappen sitter lös till höger utanför menyn. Den behöver sitta i knappkolumnen som FlareUI. |
| 05:40–06:11 | Compare crafts är obegripligt. Även All learned är tomt och ”Open your own trade window in WoW” förklarar inte vad han ska göra. Förslag att visa exakt yrke och nästa handling, exempelvis ”Open Blacksmithing in your spellbook, then click Refresh”. Skilj olästa recept från saknade material och kontrollera att inläsningen fungerar i Forever. Videon visar inte säkert om den misslyckas efter ett korrekt försök. |
| 06:12–06:30 | Upprepar problemen med Markets, bars och hover. Settings-ikonen är lite för skarp. Helhetsintrycket är ändå positivt. Den sista kommentaren om bakgrunden klipps av. Dra ingen slutsats om den. |

## Status

Samtliga 29 instanser har bossval och loot sida vid sida. 1 126 unika utrustningsföremål, 340 dungeonquests. Sex källor utan bekräftad utrustning, inga bossporträtt. Mer träffsäker gear-jämförelse och yrkesvägledning kvarstår. 0.9.1 ändrade Markets, Compare crafts, Quick Search, Esc-knapp, typsnitt, knappar och staplar. Orgrimmar för Orc, Undercity för Undead. Övriga neutrala. Behåll en lågmäld, lätt torr assistentton med få ekonomiskämt. Ingen allmän questguide.

Alla simulerade tester godkända från uppackad ZIP med python tests/run.py och lupa.lua51. Första speltestet är granskat ovan. Följ upp framför allt Markets och hover i klienten när nästa version är klar. Uppdatera dagbok och handoff i nästa version och spara ny ZIP utan att skriva över 0.9.1.
