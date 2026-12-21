# Börja här • FORGE 0.2.0 • 20 december 2026

Till nästa GPT-session: Läs denna fil, PROGRESS.md och TESTS.md innan du ändrar något. Hela projektet ligger i ZIP-filen, inte i ett externt repo. Packa upp i en ny arbetsmapp. Behåll FORGE, Bridge, START.txt och dokumentationen ihop. Användaren Max vill kunna byta session utan att förklara om allt. Prata svenska, avslappnat och konkret. UI i spelet på engelska. Max vill spara sin användningsbudget. Ta fokuserade etapper, inga extra agenter i denna etapp. Fråga inte om rutinbeslut. Högst två parallella agenter om uttryckligen önskat senare. Ge en testbar ZIP och uppdatera handoff varje gång.

## Senaste feedbacken • prioritera Overview och hela gränssnittet

Max tycker att addonet fortfarande känns ”Temu”, långt från premium. Overview känns som en lista över funktioner. Det är svårt att förstå vad siffrorna betyder, varför de spelar roll och vart man ska klicka härnäst. ”This is your hero’s journey” beskriver känslan han söker. Exakt layout och rubrik är öppna.

Förslag för nästa session • skissa först hur Bengts resa kan synas direkt. Vad har hänt sedan sist? Vilken milstolpe närmar han sig? Vad kan han göra nu och varför? Utgå från verklig karaktärsdata. Visa bara förändringar som faktiskt registrerats. Ge ett relevant nästa steg mer plats än tomma reservationer, räknare och teknisk status.

Behåll klassiska WoW-färger och FlareUI-känslan med varma mörka ytor, återhållsamt guld, tydliga ikoner och fliknamn. Prioritera läsbarhet, luft, en tydlig väg tillbaka och inställningar bakom kugghjulet. Testa om man förstår en vy på några sekunder utan förklaring. Låt samma principer styra resten av addonet.

Detta är enbart en dokumentationsuppdatering. Ingen ny design är genomförd. Källkod och Bridge är oförändrade. Senaste inspelningen ”Screen Recording 2026-12-20 093057.mp4” är separat och har inte granskats i den här överlämningen.

## Vad vi försöker göra

En polare som spelat WoW i 20 år och sitter bredvid. En bra lokal Forever-databas gör vardagsjobbet. AI först när resonemang behövs. Samma information ska nås genom vanliga flikar, PowerToys-liknande snabbsök och så småningom en fullständig GPT-chatt. Inget krav på att memorera kommandon, söka eller fråga AI för att använda en guide. Informationen ska svara på vad jag bör göra, varför, vad jag vinner, vad jag offrar och om jag borde vänta. Aldrig uppmana till köp bara för att ett spell eller recept finns. Inget automatiserat spelande.

## Vad som faktiskt finns

- Lua-addonet är fristående för WoW Forever 1.60.1, interface 16001. Windows Bridge 0.1.2 är ett separat portabelt program. Ändra inte dess fungerande protokoll i onödan. Den nya addonversionen är avsiktligt nyare än Bridge.
- Max bekräftade 0.1.2 på sin Windows-dator. Skärmbilden visade Bengt, level 26 Warrior, Undercity, 5g 97s 60c, 12760/36400 XP, Blacksmithing 94/150, Mining 110/150, Cooking 23/75, First Aid 128/150, Fishing 48/75, väskor och Commander’s Crest. Status visade 2 sekunder sedan uppdatering. Det bekräftar flödet till webbläsaren. Det bevisar inte kontinuerlig latens, CPU-användning eller FPS över en hel kväll. Han kallar karaktären Bengt Hoven, Orc Horde Protection Warrior. UnitName gav bara Bengt. Hårdkoda aldrig spelardata.
- Äldre test i WoW visade riktiga marknadspriser. Exempel Coarse Grinding Stone, material 6s40c, pris 9s98c, avgift 5 procent, marginal 3s08c. Annonspris är inte bekräftad försäljning. Separera inköpsbehov från alternativkostnad.
- Koden är sanningen om vad som finns. Tidigare konceptbilder med full terminal, GPT eller simulator är inte implementerade. Klienten här har inte WoW. Tester på låtsashändelser måste redovisas som sådana.

## Viktiga val från diskussionen

- Ingen Database-flik. Databasen är underlaget. Visa egna yrken automatiskt, inkl. sekundära. Ingen toggle för att upptäcka faction, level eller class. Talangbaserad spec med manuell override kan komma senare.
- Inget questlog-projekt, inga questprefix, inga egna questingroutes. Behåll Questie och RestedXP. Tillåt uppdragskällor och kontroll av redan avklarade enskilda rewards. Ingen datainsamling av questloggen i Bridge. Drop rates kräver underlag och får aldrig hittas på.
- Låt FlareUI, Bagnonium/BagBrother, Details!, DBM, Threat Plates, Leatrix, MoveAny, Node Sight m.fl. göra sitt jobb. Använd Auctionator som prisleverantör. Överväg på sikt att ersätta GearQuest, Pawn, What's Training?, Loot Triage, DungeonJournal, ForeverSecrets, Forever Loot Sparkles. Ingen är helt ersatt. Ingen fristående what-if-simulator, ingen Armory-suite och ingen omotiverad feature creep.
- Gear ska vara åtkomligt utan frågor. Filtrera källor mot faction, krav, tid, sannolikhet, kostnad, stats, leveling och kommande ersättare. Vikter, egna prioriteringar och dismiss. Samla dungeon loot så att samma poster även driver Gear. SFK är ett testurval, inte en permanent huvudflik. Förväxla aldrig fem kandidater med färdig upgrades-motor.
- Professions inspireras av wow-professions.com/forever. På sikt adaptiva vägar som tar hänsyn till vilka recept man faktiskt kan, skill-up-chans, lager, gold budget, farming, flera mål, reserverade material, försäljning, marknadsdjup, omannonsering och efterfrågan. Ibland lönar det sig att producera några av varje. Idag finns grundguider och separata prisberäkningar.
- Journal är ett enkelt anteckningsblock, mål och historik. Utöka med smarta reservationer som varnar, aldrig låser items. Session recap och ekonomisk historik är önskade. Corporate Mode ska vara sällsynt och torr. Se DESIGN.md för de exakta skämten, särskilt Blacksmithing department at a loss for three consecutive days. Hitta inte på resultat för ett skämt.
- Desktop ska senare innehålla Bridge, hitta WoW automatiskt och ha Windows-installer utan Docker, terminal eller upprepade kommandon. Overlay för GPT när användaren spelar, desktop på andra skärmen. Undvik injection, minnesläsning, automatiserade klick och dold skärmläsning. C_Log är envägs. Inget Blizzard-godkännande har bekräftats. Följ aktuella regler. Last known med ålder per källa. Inga API-nycklar i Lua. Endast relevant kontext till GPT vid frågor. Full chatt, sparad historik, fortsätt från quick search, nuvarande status skild från historik. ChatGPT Plus är inte en API-budget. Ingen GPT-koppling i denna release.
- Forever förändras. Separat, versionsmärkt och källgranskad data. Byggnummer avslöjar inte alla hotfixar. Manuell uppdatering duger nu. Avsikten senare är verifierade datapaket med rollback. Blanda inte ihop Vanilla med Forever. Kontrollera licenser, inga kopierade guider.
- Sparsam FPS/RAM. Undvik polling per bildruta. Mät innan påståenden. Stora sökindex kräver benchmark, begränsad cache och eventuell fördelning mellan addon och desktop. Framtida teman valfria, default Classic WoW och FlareUI. Se DESIGN.md.

## Nästa etapp

Först fälttesta 0.2.0 enligt TESTS.md och prioritera konkreta fel. Återanvänd fungerande Bridge, mät sedan sync under ett riktigt spelpass och kontrollera loggtillväxt. Spara alltid en fungerande baslinje. Därefter välj med Max mellan mer professionsdata och sammanhängande Desktop/Advisor. Äldre ROADMAP och FORGE_SPEC är bakgrund om detta dokument säger något annat. Ändra inte användarens andra addons.
