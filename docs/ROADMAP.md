# Giga Overhaul – arbetsordning
1. Inventera kod, data, UI och befintliga tester. Skapa baslinje och branch; bevara fungerande release. Granska varje vy, knapp, tooltip, marginal, text och flöde, även sådant användaren inte rapporterat.
2. Gemensam UI-grund: layout, scroll, typografi, navigation, kontextpaneler, skalning. Overview/Settings, live preview, diskret branding. Migrera namn utan dataförlust.
3. Markets: full orderbook och realistisk prisnivå; räkna netto efter avgift, depositrisk och kapitalbindning. Prisväggar, historiska asks, volatilitet, osäker likviditet. Försvunna annonser är inte bevis på försäljning. Rangordna riskjusterat; otillräckliga data ska inte ge starka leads. Separera snipe/flip/reset. Sell endast ägda items, reservation från professionguide, watch/research och portfolio. Ingen automatisk affär. Gold/hour låg prioritet. Undersök etablerade AH-addons och Forever API.
4. Professions: välj guide, läs skill och recipes, automatiskt nästa steg, ägda/saknade/framtida mats, shoppinglista, kostnad, farm/buy, trainer ranks, uppdatering efter craft och inventory. Orange/gul/grön osäkerhet. Alternativa recipes och billigaste väg där data räcker. Standard/cheapest/self-sufficient är förslag, inte krav. Reservation bakom kulisserna.
5. Training: klass/spec/roll/level, redan inlärda spells, prerequisites, faction, trainerutbud, reputation och faktiska priser, total kostnad och kvarvarande kapital. Verifiera regler; skilj estimat från exakta värden.
6. Gear/Dungeons: rollvikter, weapon damage/speed, procs, setbonus, talents, quest/drop/AH-källor; rekommendera dungeons, pickup quests, kedjor, loot och upgrades utan onödiga undermenyer.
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
