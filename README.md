# Hugin

Hugin hjälper dig att välja utrustning, planera yrken och följa priser på auktionshuset i World of Warcraft Forever.

**Version 0.24.0 · Friends Alpha**  
Den här versionen heter fortfarande FORGE i spelet. Behåll mappnamnet, filnamnen och dina sparade inställningar.

## Kom igång

1. Stäng WoW. Om du redan har FORGE, ta en säkerhetskopia utanför AddOns och behåll WTF-mappen.
2. Kopiera mappen [FORGE](FORGE) till `_forever_/Interface/AddOns/`. Kontrollera att filen ligger direkt i `AddOns/FORGE/FORGE.toc`.
3. Starta spelet och skriv `/fg check`. Versionsnumret ska vara 0.24.0.

| Kommando | Funktion |
| --- | --- |
| `/fg` | Öppna huvudfönstret |
| `/fg markets` | Följ priser och leta efter fynd |
| `/fg scanner` | Kontrollera skanningen vid auktionshuset |
| `/fg data copper ore` | Sök i den valfria communitydatabasen |

Skannern är experimentell. Kontrollera pris och antal i auktionshuset innan du handlar. Du sköter själv alla köp och försäljningar.

## Valfria delar

- [Desktop](Desktop/README.md) visar marknadsdata i webbläsaren. Kräver Python 3.10 eller senare.
- [Bridge](FORGE/docs/BRIDGE.md) synkar karaktärsdata. För att bygga Windows-programmet med Go 1.25.5, kör `go build -trimpath -o FORGE-Bridge.exe .` i mappen Bridge. Den färdigbyggda filen finns i den ursprungliga alfazippen.
- [Datakällor](FORGE/docs/DATA-0.24.0.md) beskriver hur du lägger till fler uppgifter om bland annat recept, fiender och uppdrag.

## Testa och rapportera

Följ [testplanen för auktionshuset](FORGE/docs/MARKET-0.23.0.md). Gränssnitt, skanning och externa datakällor behöver fortfarande testas i spelklienten. Skriv gärna vilken version du körde, vad du gjorde och vad som hände.

[Utvecklingsriktlinjer](AGENTS.md) · [Tidigare versioner](FORGE/docs/HISTORIK.md)
