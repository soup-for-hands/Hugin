# 0026 – Hugin 0.27.0, speltest av Desktop och addon

Codex, 22–24 december 2026. Fortsättning på avbrutet pass. Bas [c1ed17c](https://github.com/soup-for-hands/Hugin/commit/c1ed17c2f961076222b8275b20665c886ad1aec7) på main, 0.26.8. [Release v0.27.0](https://github.com/soup-for-hands/Hugin/releases/tag/v0.27.0). [Testjournal och bilder](TEST-RESULTS.md).

## Bakgrund och återställning

Max saknade den visuella förändringen trots tidigare leveranser. Han ville ha färre underflikar och knappar som går i cirklar, behålla sitt porträtt och hela namnet i spelet och få en kompakt, separat kontoöversikt på datorn. Han bad att återuppta befintligt arbete och publicera på GitHub. Jämförelse med kopian före passet visade tolv ändrade käll- och testfiler samt Dusk.tga. Main var oförändrad. Den tidigare lösa Git-blobben 0675626 var felvänd. Den rättade filen har Git-id 7e257ab6bd8b0e31f3a690c6e1de1504418ddcf2.

## Leverans

- UI-001–004, UI-007. FORGE/Window.lua och Dashboard.lua har horisontell meny, mindre standardfönster, spelarporträtt, namn från UnitName, rasscen, två kolumner med direktlänkar och sessionsrad. Journal, Milestones och Settings ligger i toppmenyn. Recap nås från Overview. Supplies tappar dubblerad köknapp och tom genväg. Dusk.tga är ett bearbetat kvällsmotiv från skissen för Orc. Undead behåller sitt motiv. Ingen zon- eller klockrotation.
- UI-005–006. Appearance ger direktval av Compact, Standard och Expanded. Standardprofilen utan egna ändringar har den nya kompakta sammanställningen. Vid egna ändringar används modulplaceringen och förhandsvisningen följer den. Ingen nollställning av sparade profiler.
- Desktop/index.html, bridge.py och forge_desktop.py har kontoöversikt, responsiv toppmeny med sökning, notiser och kugghjul, layoutredigering, validerad lokal lagring, favoriter och material. Market watch läser sparade bevakningar och historiska utropspriser lokalt. Första anropet till Markets låg före initieringen av snapshot. Flyttat till sidans slut och täckt av regressionstest. Uppdateringsstatus visar Hugin i companion.py. Tekniska identifierare och ForgeCharacter bevaras.
- README, Desktop/README, docs/DESKTOP-PLAN, FEATURE-STATUS, KNOWN-ISSUES och DECISION-LOG uppdaterade. Windows-programmet använder befintligt Edge-skal. Ingen ny AI, modellvisning, overlay, automatisk handel eller tvåvägssynk.

## Nästa pass

1. Kontrollera releasen och användarens faktiska spelbilder mot [testjournalen](TEST-RESULTS.md). Testa tidigare profiler utan att nollställa dem. Verifiera särskilt långa namn, typsnitt, kanter och liten skärm.
2. Följ upp kvarvarande underflikar, verktyg och specialvyer med faktisk återkoppling. Undersök valfri tracker för material och dungeonquests. Kontrollera guideöverföring innan tvåvägssynk utlovas.
3. Fortsätt enligt docs/DESKTOP-PLAN.md. AI och Hustomten sist. Nästa pass får egen mapp och uppdaterade INDEX och LATEST.
