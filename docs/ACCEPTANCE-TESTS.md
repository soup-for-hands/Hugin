# Godkännandekriterier (ej körda)
- MKT-001/002: mata in observerade priser och konkurrens; inget starkt köp enbart på prisgap. Visa orderdjup, netto, osäkerhet och kapitalrisk. Testa stale/partial data, avgifter, deposit, stack/unit, olika budgetar och att försvunnen annons inte blir verifierad försäljning.
- MKT-004: oägt material syns inte i Sell; reserverat material markeras/undantas; inventoryändring uppdaterar listan.
- PROF-001–004: öppna utan spellbook; välj guide, ändra skill/craft/inventory, se nästa steg och korrekt materialbehov; testa saknad data och trainer rank.
- TRN-001/002: olika klass/spec/level/reputation, redan inlärda spells, olika trainers och budget; jämför med faktiska in-game-priser.
- DNG-001: hitta relevant dungeon, pickup quest och loot utan filterlabyrint; faction/quest chain verifieras.
- DNG-001 · Öppna Blackfathom Deeps. Kontrollera att varje boss har rätt porträtt intill sitt namn innan någon boss väljs. Välj Lorgus Jett via ikonen och sedan via namnet. Båda ska visa samma loot utan en ny underflik.
- GEAR-001: jämför vapen, set, proc och roll; okänd effekt får inte ge falsk precision.
- UI-001–007: Orc/Undead, olika skalor, långa itemnamn, scroll, live layout, inga irrelevanta paneler; Overview vid start. Ingen branding som stör spel.
- DESK/DATA/PERF: AH öppet/stängt, desktop offline, karaktärsbyte, stale cache, uppdatering från 0.25.1, SavedVariables, rollback, CPU/RAM, synk och versionskompatibilitet.
- Release: automatiska tester plus faktiskt speltest. Redovisa testkommando, resultat och vad som inte testats. Inga gröna markeringar enbart för att en vy existerar.

## [0031](../.hugin/history/0031-2026-12-25/HANDOVER.md) · 0.28.0 för speltest

1. Kör /hg check. Bekräfta 0.28.0 i spelet. Kör /hg med Classic, IBM Plex Sans, 80 % och 65 %. Kontrollera Bengt Hoven, eget porträtt, banner från kant till kant och en sessionsrad. Byt täthet och prova sparad layout. Öppna Upgrades → källa och spec. En bakåtknapp, fri rubrik.
2. Vid Blacksmithing 101 och tomma väskor, välj Track materials. Följ Heavy Stone från 0/90. Samla 21, tillverka en Heavy Grinding Stone och kontrollera 18/87 om skill är kvar i steget. Vid 115 ska nästa recept ta över. Testa även First Aid och Mining.
3. Lägg till flera questmål och utrustning. Stäng /hg. Rulla listan över nio rader, dra, minimera, byt zon och kör /reload. Kontrollera återställning, högerklick, inlämning och utrustning samt Settings → General. Kontrollera att listan fungerar med AH och FlareUI öppna.
4. Verifiera Training med två tränare för samma rang, med och utan pris-API. Kontrollera observationer, baspris, gamla missade ranker, inlärning och automatiskt sparade talents.
5. Klicka på Blackfathom Deeps och direkt på Lorgus Jett. Kontrollera porträtt och loot. Prova långa listor och ett saknat porträtt. Kontrollera att rullning följer rätt kolumn. Följ ett quest. Jämför armbanden från filmen och se om förlorad Armor samt ökade attribut stämmer mot tooltip.

## [0032](../.hugin/history/0032-2026-12-25/HANDOVER.md) · 0.28.1 för speltest

1. Bekräfta 0.28.1 med /hg check. Upprepa även 0031 på denna version. Kontrollera Compact, 80 % skala och 65 % bakgrund.
2. Välj en plats en bit ned i Upgrades. Växla All sources, Leatherworking och Protection. Kontrollera att listan finns kvar och att samma plats förblir vald när den finns i resultatet. Leta efter Barbaric Bracers. Jämför mot filmens 76 armor, 3 Str och 3 Agi. Förväntat −29 Armor, +6 Sta, +1 Str, +1 Agi och en varning i Protection-raden.
3. I SFK, högerklicka på Silverlaine's Family Seal och Worgenbane Talisman hos respektive boss. Prova också Arugal Must Die. Stäng huvudfönstret. Verifiera källorna, avfästning, vanligt vänsterklick, Alt-klick och Map entrance. Byt sida och kontrollera att återanvända knappar fungerar normalt.
4. Vid Cooking 175 med tak 225 och Fishing inlärt, prova 17 Raw Mithril Head Trout. Följ länken från Fishing till Cooking. Kontrollera 17 av 50 och 33 i brist. Vid Enchanting 271 med tak 300 ska fyra försök med Enchant Shield - Greater Stamina ge ett uppskattat behov av 24 Dream Dust.
5. Ta bort priser för ett ägt material och en mellanprodukt i ett testunderlag. Spend less now ska kunna använda lagret och det egna mellansteget en gång. Stoppa före ett oprissatt köp. Kontrollera att okänt lagervärde inte visas som noll.

## OVL-001 · Nattvarvet

Testa i Windows med Edge, WebGL och Forever i kantlöst läge. Settings → General → Play Nattvarvet ska starta ett enda flyttbart fönster, med egen profil. Testa ljud, fokus, WASD, Escape, minimera, återuppta, stäng och öppna igen. Kontrollera rekord efter omstart. Aktivera Open on flight paths och /hg sync auto. Vanligt mountande ska inte starta spelet. Kontrollera kort och lång taxiresa, landning, tappad synk, manuell stängning under färd, gammal logg, /reload och Exit Hugin. Kontrollera att WoW inte förlorar fokus vid automatisk öppning och att fönstret inte fastnar över andra program efter landning.

## 0035 · OVL-001
Prova att visa och dölja Hugin-ramen i Edge. Bekräfta att menyn går att rulla, Spela är åtkomlig, inga HUD-element täcks, muslåset släpper vid paus och landning, samt att ramval och tidigare rekord finns kvar vid omstart. Kontrollera Windows-skala och kantlöst WoW.

## 0036 · OVL-001
Efter Update från 0.28.1, välj Exit Hugin i systemfältet och starta om. Verifiera /reload och /hg check 0.28.2. Settings → Overlay ersätter General för Nattvarvet. Kontrollera /hg sync auto, start och landning, inaktiverad automatik, storlekarna och sparade val efter omstart.

## 0.28.3 · OVL-001 och DESK-001
Prova ledig och upptagen Alt+H, /hg overlay, strid, synk av/på, Play, Minimize och varje val. Kontrollera sparade värden efter omstart. Testa Check utan Connect, med aktuellt addon och äldre Desktop, avbryt och bekräfta sedan Restart Desktop. Verifiera en enda korp och rätt version.
