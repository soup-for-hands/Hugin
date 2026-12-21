# Utveckling av Hugin

- Skriv dokumentation, ändringsloggar, commitmeddelanden, ärenden och nya kodkommentarer på svenska. Använd engelska i spelgränssnittet, skrivbordsappen och kodens identifierare. Bevara licenstexter och källhänvisningar.
- FORGE innehåller Lua-koden för WoW Forever. Desktop innehåller både Python-appen och karaktärssynken. Bridge är den gamla Go-versionen. Windows-paketet byggs från packaging. Ändra bara packaging/VERSION vid avsiktlig publicering.
- Hugin är projektnamnet. Planera namnbytet i klienten separat. Bevara ForgeCharacter, gamla kommandon och kompatibiliteten med uppdateraren vid migrering.
- Hustomten är den planerade assistenten. Avataren kommer senare.
- Låt spelaren styra alla transaktioner. Håll isär utropspriser, uppskattningar och bekräftade försäljningar.
- Kör relevanta tester i FORGE/tests, Desktop eller Bridge. Ange vad som återstår att kontrollera i spelet.
- Håll lokala databaser, autentiseringsuppgifter, personliga sparfiler och byggda program utanför Git.
