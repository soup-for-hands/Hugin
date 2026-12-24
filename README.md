![Hugin](docs/Hugin.svg)

Hugin hjälper dig att välja utrustning, planera yrken och följa priser på auktionshuset i World of Warcraft Forever.

**Version 0.27.0 · Friends Alpha**

Det interna mappnamnet är fortfarande FORGE. Behåll mappnamnet, filnamnen och dina sparade inställningar.

## Nytt i 0.27.0

Öppna spelets Overview med `/hg`. Där finns spelarporträtt, sessionens siffror och direktlänkar till yrken och dungeon. Inställningar, Journal och Milestones ligger som ikoner i toppmenyn. Egna profiler behålls.

I Desktop visar Overview kontots karaktärer, bevakade utropspriser, favoriter och material. Klicka på pennan för att dölja eller flytta avsnitt. [Se bilder och testjournal](.hugin/history/0026-2026-12-24/TEST-RESULTS.md).

## Speltest med Hugin.exe

Hämta Windows-paketet under [Releases](https://github.com/soup-for-hands/Hugin/releases/latest). Följ [startguiden](packaging/START.txt). Kör `/fg sync auto` i spelet utanför strid. Du kan nu söka efter en vara direkt från väskan i marknadsvyn.

## Installera enbart addonet manuellt

1. Stäng WoW. Om du redan har FORGE, ta en säkerhetskopia utanför AddOns och behåll WTF-mappen.
2. Kopiera mappen [FORGE](FORGE) till `_forever_/Interface/AddOns/`. Kontrollera att filen ligger direkt i `AddOns/FORGE/FORGE.toc`.
3. Starta spelet och skriv `/fg check`. Versionsnumret ska vara 0.27.0.

| Kommando | Funktion |
| --- | --- |
| `/hg` eller `/hugin` | Öppna Overview |
| `/fg` eller `/forge` | Öppna eller stäng huvudfönstret |
| `/fg markets` | Följ priser och leta efter fynd |
| `/fg scanner` | Kontrollera skanningen vid auktionshuset |
| `/fg data copper ore` | Sök i den valfria communitydatabasen |

Skannern är experimentell. Kontrollera pris och antal i auktionshuset innan du handlar. Du sköter själv alla köp och försäljningar.

## Valfria delar

- [Hugin Desktop](Desktop/README.md) innehåller både karaktärssynk och marknadsarkiv. Windows-paketet inkluderar Python och GitHub CLI. Den tidigare Go-versionen under Bridge sparas som referens.
- [Byggskriptet](packaging/build.py) körs från projektroten med Python 3.12 och Zig 0.13.0. En ändring i `packaging/VERSION` på main startar publiceringen.
- [Datakällor](FORGE/docs/DATA-0.24.0.md) beskriver hur du lägger till fler uppgifter om bland annat recept, fiender och uppdrag.

## Testa och rapportera

Följ [testplanen för auktionshuset](FORGE/docs/MARKET-0.23.0.md). Gränssnitt, skanning och externa datakällor behöver fortfarande testas i spelklienten. Skriv gärna vilken version du körde, vad du gjorde och vad som hände.

[Utvecklingsriktlinjer](AGENTS.md) · [Tidigare versioner](FORGE/docs/HISTORIK.md)
