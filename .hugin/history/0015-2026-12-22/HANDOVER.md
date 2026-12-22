# 0015 – 22 december 2026 – Hugin 0.25.4

Utgångspunkt d8d6b4a, [föregående pass](../0014-2026-12-22/HANDOVER.md). Max såg kvarvarande problem i 0.25.3 och ville ha färre val, mindre klickande och en renare Settings med WoW-känsla. Pass 0004–0006 arbetade på delar av gränssnittet. 0007 bytte fokus till Markets. Korpen stod kvar i 0006 och 0012. Pass 0014 gällde uppdateraren. Läs även [testjournalen](TEST-RESULTS.md).

## Före i spelet och ändringar i koden

- UI-003/004 [ett filtrerat uppdrag](screenshots/quests-chain.webp) och [tre uppdrag](screenshots/quests.webp). Tog bort den extra filterraden och sidopanelen i Quests. Behöll Run planner för fördjupning.
- PROF-002/003 [yrken](screenshots/professions.webp). Hela raden öppnar guiden på aktuell nivå. Extraval ligger bakom Tools. Dold tom kö och reservation i sidopanelen. Vanliga guider följer aktuell nivå vid omritning tills man bläddrar manuellt. My skill återupptar följning. Blacksmithing har separat logik och Edit batch.
- UI-001/002/006 [Overview](screenshots/overview.webp). Bättre bildproportioner, mer plats för klass, balanserade kort och samma beräkning i layoutredigering. Befintligt bildmotiv kvar. Kontrollera kant och toning i klienten.
- UI-003 [Back](screenshots/back.webp) och [Blacksmith Hammer](screenshots/item.webp). Tog bort felplacerat streck och ändrade hover och radbrytning. Kontrollera verkliga typsnitt.
- UI-005 Settings visar en kategori åt gången. Valde sex avsnitt och reglage för numeriska värden. Historikfunktionerna nås via små ikoner. Overview är startvy.
- UI-007 Originalkorpen från pass 0001 används i titel, minikarta, About, Desktop och Windows-resurs. FORGE behålls internt för profiler och installation.

## Nästa pass

Jämför bilderna med nya skärmbilder i Forever. Behåll fungerande genvägar men granska återstående dubbla vägval i Markets, Training, Run och yrkesverktyg. Automatisk inköpslista med reservation, verifierade trainerpriser och ryktesrabatter är kvar. Inga nya prisantaganden. Ändra inte status till spelverifierad utifrån mockar. Läs LATEST och föregående rapport, skriv egen mapp och uppdatera index.
