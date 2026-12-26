# Hugin för Windows · omdesign 0038

**Krav från spelaren** Hela klienten ska vara ett eget Windows-program. Steam är referensen för hur ett sammanhängande lager över spelet ska kännas. Ingen webbaserad del i Desktop, overlay eller Nattvarvet. Alt+H är en genväg till arbetsytan.

**Nuläge 0.28.3** packaging/hugin.c startar via packaging/start.py. Desktop/companion.py öppnar Edge för Desktop och spelet. FORGE/Startup.lua visar en Lua-panel. Dessa gränssnitt ska ersättas. Behåll 0.28.3 som separat återställningsmöjlighet under utvecklingen. Ingen automatisk webbreserv i nya klienten.

## Så ska det kännas

- Från Windows öppnar Hugin.exe ett vanligt skalbart fönster med aktivitetsfält, korp i systemfältet och en enda instans. Overview visar aktiv karaktär, nästa steg och bästa marknadsbeslut. Sökning når föremål och guider. Samla uppdateringar och overlayval i Settings.
- I WoW syns normalt bara spelet och valfria fästa kort. Alt+H tonar ned spelbilden och visar en diskret nederkant med korpen, sökning, Nattvarvet och inställningar. Öppna flera flyttbara paneler samtidigt. Behåll deras läge och storlek per skärm. Hugin har mörka material, läsbar text och sparsamma metalldetaljer. Undercity hör till Undead.
- Exempel: sök efter ett material, fäst priset och stäng med Alt+H. Bara priset återstår. Klick går igenom till WoW. Öppna igen för att flytta eller lossa kortet. Escape stänger först aktiv dialog, sedan arbetsytan. WoW fortsätter i realtid.
- Vid ny taxiresa visas Nattvarvet i sin egen ram i lagret. Starta utan att stjäla tangentbordet. Klick ger spelfokus. Manuell stängning gäller resten av resan. Vid landning pausas ljud och spel, ramen minimeras och WoW får tillbaka kontrollen om Hugin hade fokus. Vanliga mounts triggar ingenting.
- Vid Alt+Tab döljs hela lagret. Visa aldrig kort ovanpå andra appar. Om WoW minimeras, flyttas, byter upplösning eller stängs ska lagret följa med eller försvinna.

## Föreslagen teknik, ännu inte vald genom test

C# och .NET med WPF för Desktop, Win32 för fönsterhantering och Direct3D 11 med DirectComposition för ett transparent lager över WoW i kantlöst läge eller fönsterläge. Prova komposition, text och inmatning före slutligt ramverksval. Ingen modifiering av WoW-processen. Exklusiv helskärm är inte utlovad. Om externt lager inte klarar kraven, dokumentera felet före fortsatt bygge.

En gemensam modell äger inställningar, karaktär och marknadsdata. Inventera Python-logiken och återanvänd den tillfälligt via lokala namngivna rör med användarbehörighet om det minskar migreringsrisk. Avveckla HTTP-servern för gränssnittet. GitHub och datakällor får fortsatt använda nätet. Ingen Edge, WebView2, Electron, CEF, HTML, JavaScript eller WebGL i leveransen.

Flytta Alt+H från Lua till klienten med kontroll av förgrundsfönster, möjlighet till ombindning och tydlig konfliktindikering. Undvik dubbel aktivering vid blandade versioner. Behåll endast dokumenterade signaler från addonet, inklusive UnitOnTaxi via loggen. Genvägen ska fungera även utan loggsynk. Automatisk flygstart kräver färska signaler. Skicka inga tangenttryck till WoW.

## Byggordning och stoppvillkor

1. **OVL-001** Bygg minsta körbara Windows-prototyp med korp, flyttbart kort, fästning och fokusväxling. Testa på 27 tum 1440p och 24 tum 1080p, olika Windows-skalning och WoW-skala 65 %. Prova chatt, musrotation, Alt+Tab, Escape, bildskärmsbyte och avslut mitt i interaktion. Mät bildtider och resursbruk dolt, fäst och öppet. Stoppa om input läcker, WoW tappar kontrollen eller lagret ligger kvar på skrivbordet.
2. **DESK-001** Bygg det riktiga huvudfönstret. Anslut sparad karaktär, sökning, Markets och inställningar. Verifiera samma data i fästa kort. Jämför varje gammal funktion före byte. Testa offline med browserstart och lokal webbserver avstängda.
3. **OVL-001** Inventera det tillhandahållna spelets regler, banor, grafik, styrning, ljud och sparformat. Porta till en egen renderingsyta i lagret. Börja med en spelbar sekvens. Jämför sida vid sida med originalet innan resten flyttas. Kräv funktionell paritet och testa korta resor, sena signaler, paus och återupptagning. Leverera ingen inbäddad webbsida som mellanlösning.
4. **DESK-001** Bygg separat Windows-testpaket. Migrera en kopia av local, bevara original, WTF och ForgeCharacter. Testa versionskontroll mot GitHub, integritetskontroll, byte av stängda binärer och återställning efter avbruten uppdatering. 0.28.3 uppdaterar inte själva startprogrammet. Planera engångsinstallation eller särskild migrering. Ingen automatisk ersättning av befintlig installation under prototypfasen.
