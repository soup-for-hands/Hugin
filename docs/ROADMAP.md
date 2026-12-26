# Giga Overhaul – arbetsordning

**Ny riktning 0038** [Native Windows och speloverlay](NATIVE.md) ersätter äldre webbplaner för nästa klient. 0.28.3 är fortfarande webbaserad.

**Aktuell prioritering enligt [pass 0029](../.hugin/history/0029-2026-12-25/HANDOVER.md)**

Förenkla spelgränssnittet och gör det lätt att levla med Hugin stängt mellan besluten. Börja med [speltestet](../.hugin/history/0027-2026-12-25/HANDOVER.md) och [referensen för spårning](../.hugin/history/0028-2026-12-25/HANDOVER.md). Markets får ett separat pass senare. Desktop tas sist.

1. Inventera kod, data, UI och befintliga tester. Skapa baslinje och branch; bevara fungerande release. Granska varje vy, knapp, tooltip, marginal, text och flöde, även sådant användaren inte rapporterat.
2. Gemensam UI-grund: layout, scroll, typografi, navigation, kontextpaneler, skalning. Overview/Settings, live preview, diskret branding. Migrera namn utan dataförlust.
3. Professions: välj guide, läs skill och recipes, automatiskt nästa steg, ägda/saknade/framtida mats, shoppinglista, kostnad, farm/buy, trainer ranks, uppdatering efter craft och inventory. Orange/gul/grön osäkerhet. Alternativa recipes och billigaste väg där data räcker. Standard/cheapest/self-sufficient är förslag, inte krav. Reservation bakom kulisserna.
4. Training: klass/spec/roll/level, redan inlärda spells, prerequisites, faction, trainerutbud, reputation och faktiska priser, total kostnad och kvarvarande kapital. Verifiera regler; skilj estimat från exakta värden.
5. Gear/Dungeons: rollvikter, weapon damage/speed, procs, setbonus, talents, quest/drop/AH-källor; rekommendera dungeons, pickup quests, kedjor, loot och upgrades utan onödiga undermenyer.
6. Markets (parkerat): full orderbook och realistisk prisnivå; räkna netto efter avgift, depositrisk och kapitalbindning. Prisväggar, historiska asks, volatilitet, osäker likviditet. Försvunna annonser är inte bevis på försäljning. Rangordna riskjusterat; otillräckliga data ska inte ge starka leads. Separera snipe/flip/reset. Sell endast ägda items, reservation från professionguide, watch/research och portfolio. Ingen automatisk affär. Gold/hour låg prioritet. Undersök etablerade AH-addons och Forever API.
7. Intelligence som gemensam motor: character, reputation, inventory/bank, gold, professions, position, progression, historik, marknad. En källa till sanning. Quick Search och desktop/sync/updater audit. Data provenance, cache, prestanda, offline, säker uppdatering, rollback. Kontrollera licenser.
8. Regressionstester, speltest av användaren, privat release till vänner. Dokumentera svenska release notes, blockerare och faktiska resultat. AI/Hustomten först senare.
Ordningen är rekommendation; beroenden i kod kan motivera ändring, dokumentera varför.

## Pass 0013
Nästa: speltest 0.25.2, validera externa källor och Profit Intelligence utifrån personliga receipts och separat marknadsunderlag. [Överlämning](../.hugin/history/0013-2026-12-22/HANDOVER.md).

## Pass 0014 · 0.25.3
Verifiera 0.25.3 med /fg check efter /reload före nästa marknadspass.

## 0.25.4 – [pass 0015](../.hugin/history/0015-2026-12-22/HANDOVER.md)

Prioritera kontroll mot bilderna i 0015 och fortsätt med yrkesguidens materialbehov, PROF-005 och TRN-002/003.

## [0016](../.hugin/history/0016-2026-12-22/HANDOVER.md) – UI-007

Jämför korpskisser i menystorlek med Max. Bevara prioriteringarna från 0015.

## [0017](../.hugin/history/0017-2026-12-22/HANDOVER.md) – Desktop 0.26.0

Windows-test, startprogramsuppdatering, yrkesplanering, marknadssignaler och overlay före AI.

## [0018](../.hugin/history/0018-2026-12-22/HANDOVER.md) – DESK-018

Verifiera första start på Windows och ordna betrodd kodsignering inför publik release.

## [0031](../.hugin/history/0031-2026-12-25/HANDOVER.md) · 0.28.0 för speltest

Speltesta först 0.28.0 enligt ACCEPTANCE-TESTS. Prioritera fel i UI, materialspårning, Training och bossar. Återkom därefter till datakvalitet, yrkesplanering och gear. Markets väntar och Desktop ligger sist.

## [0032](../.hugin/history/0032-2026-12-25/HANDOVER.md) · 0.28.1 för speltest

Speltesta 0032 och 0031 tillsammans. Prioritera återkoppling om utrustningsval, tracker, läsbarhet i Compact och yrkesguider. Därefter återstår verkliga skillgränser, materialbehov över flera steg och återkoppling på den tidigare UI-ändringen. Markets och Desktop behåller sin senare plats.
