# Pass 0005 – 2026-12-21 – Giga Overhaul: listor och navigering

## Uppdrag och baslinje
Användaren: ”Kör nästa ui pass”. Fortsatt på pass 0004:s prioriterade listor och filter; inte ett nytt speltest eller en release. Läs pass 0004 och 0003 samt pass 0001:s historiska feedback. Bas: main, `d29127b68d415e913a853bcad1bcc8c477687df9`, version 0.25.1.

## Implementerat
- UI-003/DNG-001: Window.lua har en gemensam vertikal native Slider för virtualiserade listor. Mushjul, drag via value change, radvis position, avgränsning, synlig range/total och återanvändning av rader. Scrollbar återanvänds mellan vyer; handlers rensas när den inte används. Dungeons, Quests, Tracker, Inventory, Markets och Radar migrerade. Andra vyer har tidigare pager kvar. Ingen kontinuerlig pixel-scroll eller fullständig layoutomskrivning.
- Dungeonlista: bredare diskreta namn, större rader, questantal som information snarare än redundant knapp, direkt Loot. Questlistor: namn och status separerade, All/Log/Pickup synliga, Chains och Hide completed under Filters. Aktiv extrafilterstatus framgår i stängt läge. Back bevarar filter och offset, även Inventorys tab och sökning.
- Markets: TerminalUI.lua gör itemrader högre och vänsterställda med ordwrap. Resalevärden heter Exit / ea och Gain / gap; Sales-backed, Trial est. och Lead gap skiljer datamodellerna. Radar visar Ask gap, inte försäljningsvinst; detaljsidan markerar icke försäljningsbelagda modeller som Unverified exit model. Samma befintliga rekommendationsalgoritm; detta är en tydliggörande UI-ändring, inte fix av MKT-001–003/007.
- Dashboard.lua: Market-rail ger direkta genvägar till Price browser, Scan & alerts och Market settings. Färre omvägar till befintlig funktionalitet.
- Ingen ändring av SavedVariables, namn, assets, version, desktop eller transaktioner.

## Bildreferenser
Visuellt öppnade fyra historiska bilder (0.25.1 före dessa ändringar): [Dungeonlista](../0001-2026-12-21/references/screenshots/dungeon-list.webp), [Questfilter](../0001-2026-12-21/references/screenshots/dungeon-quest-filters.webp), [Markets](../0001-2026-12-21/references/screenshots/market-list.webp), [Sell & watch](../0001-2026-12-21/references/screenshots/market-sell.webp). De visar Next, repetitiva fyllda rader, kapade marknadsnamn, många filter i questvyn och den gamla market-railens få genvägar. Användarens tidigare feedback finns i pass 0001. Inga nya screenshots eller live-spelreaktioner finns.

## Test och kvarstående arbete
Se TEST-RESULTS.md. UI-003/DNG-001 är delvis åtgärdade, inte stängda. UI-001 bannerproportioner/fade, UI-006 temasystem/density, UI-007 branding, resterande listor och native beteende i Forever kvar. Nästa AI bör speltesta denna UI-grund på 1080p/1440p och olika skalor; kontrollera drag, hjul över länkade itemrader, namnwrap och scrollens fokus. Därefter prioritera MKT-001–003/007 och PROF-001/005 från audit. Ingen funktionell marknadsriskfix eller professionfix genomförd här.
