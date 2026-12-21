# Pass 0004 – 2026-12-21 – Giga Overhaul: UI-grund

## Uppdrag
Användaren: ”japp japp, okej börja fixa saker o ting. börja lite med ui och de som diskuterades där då”. Läs pass 0003 och 0002, samt speltestdiskussionen och bilderna i pass 0001. AI: ChatGPT. Bas: main, `def71e9a4b90ecb5b6148e29d3908c73d51ee9de`. Version 0.25.1 behålls, ingen release beställd.

## Genomfört
- UI-002/004 – Dashboard.lua: gemensam workspaceContext-policy. Endast Overview visar karaktärsporträtt, rasscen och hälsning. Markets får marknadssidebar; Professions får reserverade material, kö och craft profit; Dungeons får dungeon och readiness. Settings, Training, Upgrades, Journal, Commands, m.fl. saknar irrelevant rail. Settings använder hela 842×558 arbetsytan; andra kontextfria detaljvyer använder den befintliga 611×416 layouten centrerad och skalad 1.30. Kontextvyer behåller 611×416 och 215×416 rail (centrerat vertikalt). Detta är en stegvis grund, inte en responsiv omskrivning.
- UI-003/PROF-003 – Window.lua: Supplies tas bort från den permanenta huvudnavigationen och nås från relevant Professions-rail, Overview-modul, sökning och befintliga reserveringsflöden. Det gemensamma pager-systemet stödjer mushjul med avgränsad paginering, behåller Prev/Next för tillgänglighet och återställer handler vid redraw. Professions pagineras sex rader åt gången (förhindrar overflow om många skills rapporteras). Item-tooltip-länkar får diskret radstil och ordwrap; gemensam textbredd begränsas till faktisk kontrollbredd.
- UI-005 – Settings delas in i Appearance, General, Quick Search, Intelligence, Markets, Desktop, Help, med bibehållna funktioner och keybinds. Auction fee ligger med Markets och är fortfarande manuell. Font och layout ligger med Appearance. Inga nya inställningar eller SavedVariables.
- UI-006 – Dashboard.lua: live schematisk förhandsvisning i Customize Overview använder F.arrange, reagerar direkt på storlek, ordning, synlighet och profil; flera preview-sidor stöds och är separata från Overview-paginering. Det är en layoutkarta, inte full interaktiv rendering av modulinnehåll. Teman och density väntar.
- UI-001/007: ändrade inte bannerassets, deras crop, logotyp, interna namn eller version. Användarens referenser har inte automatiskt godkänts som nya assets. 
- Ingen ändring av AH-rekommendationer, traineralgoritmer, data eller desktop. P0 kvar från pass 0003.

## Bildreferenser
Tre befintliga historiska screenshots öppnades visuellt i detta pass i originalstorlek: [Settings](../0001-2026-12-21/references/screenshots/settings.webp), [dungeon-header](../0001-2026-12-21/references/screenshots/dungeon-header.webp), [edit-layout](../0001-2026-12-21/references/screenshots/edit-layout.webp). De visar konkret att gamla Settings tar upp stor yta med banner/irrelevant rail, dungeon har duplicerad banner och layoutredigeraren saknar preview. Ingen ny spelbild skapad; nästa speltest ska dokumentera dessa tre vyer samt AH/gear på 75–125% och flera upplösningar. Ingen ny användarfeedback på ändringarna än.

## Tester
- FORGE/tests/alpha.lua ändrad för nytt krav: Orc-scenen ska inte vara synlig på Markets, men finns på Overview och Undead/Tauren-val bevaras.
- FORGE/tests/mock.lua förstärkt för att registrera geometri/skalning och mushjul, tests/ui25.lua ny isolerad fixture i run.py: kontextfria och kontextuella storlekar, avsaknad av karaktärsart, kategorier och växling, profession navigation, scroll fram/bak, handler reset, och live preview när modul göms/visas.
- Faktiska testresultat finns i TEST-RESULTS.md.
- Ingen live-WoW här. Textwrap, skala, hover och riktiga musklick behöver spelverifieras.

## Beslut och nästa steg
AI valde det inkrementella upplägget för att undvika att bryta hundratals befintliga koordinatbaserade vyer. Vid nästa pass: speltest och justera ny UI-grund; gör riktig scrollcontainer och längre rader, minska dungeon/market-filter och redundant navigering, förbättra banners (originalproportioner/fade), teman/density och diskret Hugin-branding. Efter första UI-pass prioriteras P0-marknadsfixarna MKT-001–003/007 samt PROF-001/005. Ingen prioritering är en stängning av fel utan verifiering. 
