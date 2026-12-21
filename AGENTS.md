[AGENTS-TILLAGG.md](https://github.com/user-attachments/files/36663441/AGENTS-TILLAGG.md)
# Utveckling av Hugin

- Skriv dokumentation, ändringsloggar, commitmeddelanden, ärenden och nya kodkommentarer på svenska. Använd engelska i spelgränssnittet, skrivbordsappen och kodens identifierare. Bevara licenstexter och källhänvisningar.
- FORGE innehåller Lua-koden för WoW Forever. Desktop innehåller både Python-appen och karaktärssynken. Bridge är den gamla Go-versionen. Windows-paketet byggs från packaging. Ändra bara packaging/VERSION vid avsiktlig publicering.
- Hugin är projektnamnet. Planera namnbytet i klienten separat. Bevara ForgeCharacter, gamla kommandon och kompatibiliteten med uppdateraren vid migrering.
- Hustomten är den planerade assistenten. Avataren kommer senare.
- Låt spelaren styra alla transaktioner. Håll isär utropspriser, uppskattningar och bekräftade försäljningar.
- Kör relevanta tester i FORGE/tests, Desktop eller Bridge. Ange vad som återstår att kontrollera i spelet.
- Håll lokala databaser, autentiseringsuppgifter, personliga sparfiler och byggda program utanför Git.
# Hugin – kontinuitetsprotokoll (tillägg till AGENTS.md)
Dokumentation, historik och kommunikation på svenska; kod, tekniska kommentarer, in-game och desktop på engelska. Läs .hugin/history/INDEX.md, minst de två senaste överlämningarna (eller alla om färre), produktvision, design, status, issues, roadmap, beslut, tester och bildindex innan arbete. Kontrollera branch, commit, version, källkod och tester; rapporter är inte bevis på implementation. Bevara tidigare arbete och SavedVariables. Uppdatera levande dokument när beslut ändras; historiska rapporter är append-only. Använd stabila issue-ID i ändringar och tester. Vid varje avslutat pass, även diskussion utan kod, skriv daterad rapport enligt .hugin/history/MALL.md och uppdatera index. Spara relevanta bilder med kontext, version, issue och användarens reaktion; anta aldrig att nästa AI ser chatten. Skilj användarkrav, förslag, observationer och verifierade resultat. Rapportera blockerare, avvikelser och egna beslut. Ingen falsk precision eller påstådda tester. Läs tidigare AI:s arbete och fortsätt där den slutade.

## Arbetspass
Läs [.hugin/history/LATEST.md](.hugin/history/LATEST.md) och minst två senaste numrerade pass (alla om färre) innan arbete. Varje avslutat pass får en ny mapp NNNN-YYYY-MM-DD med överlämning, diskussioner, beslut, ändringar, tester, öppna problem och relevanta bilder med kontext. Uppdatera INDEX.md och LATEST.md. Tidigare pass är oföränderliga; rättelser görs i nytt pass. Referera till commits och källfiler, duplicera inte kodbasen. Levande produktdokument ligger i docs/. Historiska bilder ligger i respektive pass. Tekniska kodkommentarer på engelska enligt kontinuitetsprotokollet.
