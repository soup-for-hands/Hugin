# Pass 0006 – 2026-12-21 – Giga Overhaul: visuell grund och density

## Uppdrag och beslut
Användaren: ”Kör nästa pass”. Utgångspunkt: main, `39f21342d93b9b94d59d79307208c38d77c6f4d4`, 0.25.1. Läste 0004/0005 och levande dokument.
Under arbetet förtydligade användaren: ”Undercity som tema?? varför, nej undercity ska vara undead specifikt” och ”Bakgrunden till varje ras ska va olika. (bara orc och undead atm) skiter i de andra så länge”. Det föreslagna generella Undercity-temat togs bort före commit. Rasspecifik art och UI-tema är separata: Orc och Undead har varsin befintlig header, övriga raser använder neutral bakgrund utan rasscen. Ingen ny rasasset beställd.

## Genomfört
- UI-001: Dashboard.lua läser befintlig Orc/Undead-art som tidigare men reserverar separat textyta, behåller 512:155-proportion på den synliga delen, ger 7 px vertikal luft och använder tillgångens inbyggda alfa/fade. Separata rader för namn, level/klass/spec och zon/guild, mindre porträtt och ordwrap. Ingen ny art; faktisk flaggplacering är fortfarande bakad i texturen.
- UI-003/005/006: gemensamma färgroller för huvudfönstret, sidebar, dashboard, knappar och scroll. Två neutrala teman: Classic (mörkt varmt/guld), Slate (mörkt blågrått/guld), väljs i Settings → Appearance. Svagare bakgrund för inaktiva handlingar; tydligare aktiv yta. Huvudrubrik och logotyp använder fontinställningen. Vissa äldre specialwidgets, popup/Quick Search och notiser har fortfarande egna färger. Ingen full theme-migrering.
- UI-006: Overview density Compact/Standard/Expanded väljs i Settings eller direkt i Customize Overview och påverkar effektiv modulstorlek och sidindelning, med samma F.arrange i layoutpreview och faktiskt Overview. Ursprungliga modulstorlekar, ordning, synlighet och profiler ändras inte. Density omfattar enbart Overview, inte tabellgeometri i övriga vyer. Preview är fortsatt schematisk.
- UI-007: textmarkering H U G I N i huvudfönstret och Hugin i About. FORGE-mapp, SavedVariables, addonmanifest, kommandon, updater, andra strängar och klientidentitet bevaras för kompatibilitet; full migration och korpikon kvar.
- Två additiva val i db.options (theme, density). Okända eller äldre värden får Classic/Standard utan att skriva om andra inställningar.

## Bildreferenser
Öppnade historiska [Overview](../0001-2026-12-21/references/screenshots/overview.webp) och [Orc-header](../0001-2026-12-21/references/screenshots/orc-banner.webp). Läste och öppnade faktiska `FORGE/Art/Orc.tga` och `Undead.tga` från bascommit: båda RGBA 512×256, alfabounds x=10–507 och y=0–144. De visar olika rasscener med inbyggd transparent toning; historisk Orc-screenshot visar annat motiv än nuvarande repoasset. Behöll nuvarande art, koncept ej godkända som nya produktionsassets. Inga nya screenshots från WoW.
 
## Tester och begränsningar
Se TEST-RESULTS.md. UI-001/003/005/006/007 delvis åtgärdade. Speltest av textwrap, färgvariation, header/fade, verklig fontskärpa och density på 1080p/1440p kvar. Ingen ändring av marknadsalgoritmer, professionsdata, desktop, transaktioner eller version.

## Nästa steg
Prioritera de blockerande marknadsproblemen MKT-001–003/007 samt PROF-001/005 efter tre UI-pass. Speltesta UI när möjligt; kvarstår fullständiga theme-roller, riktiga Settings-sliders/checkboxes, visuell Gear/Professions-polish, korpikon och återstående Hugin-migrering när kompatibilitet verifierats. Användarens krav på rasspecifik bakgrund enbart Orc och Undead måste bevaras.
