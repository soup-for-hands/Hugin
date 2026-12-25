# 0032 · Följ ett fynd direkt och se vad ett byte kostar i rustning

Codex · 25 december 2026 · main · [bas 72d00bb](https://github.com/soup-for-hands/Hugin/commit/72d00bbf89017e2f3da825ac7391e7ad415a58d6) · 0.28.0 → [0.28.1](https://github.com/soup-for-hands/Hugin/releases/tag/v0.28.1). Sök efter commitmeddelandet 0032 på main för slutändringen. Rapporten skrivs före automatisk publicering.

## Underlag och beslut

Max bad om ytterligare arbete efter [0031](../0031-2026-12-25/HANDOVER.md). Ingen ny spelbild eller bedömning av den versionen. Jag valde kortare vägar i addonet med stöd i [del 1](../0027-2026-12-25/DEL-1.md) vid 01:39–02:45 och [del 2](../0027-2026-12-25/DEL-2.md) vid 00:13–01:24 och 02:30–04:16. Se [armbanden](../0027-2026-12-25/bilder/gear.png), [bossreferensen](../0027-2026-12-25/bilder/bossar.png) och [FlareUI](../0028-2026-12-25/bilder/flareui.webp). Max gillar rullning och minimering. Han accepterar All sources men ogillar att listan försvinner vid enkla val. Han vill kunna se vilka fiskar som passar Cooking. Han vill bedöma rustningsförlusten när ett föremål får högre poäng.

## Vad som ändrats i FORGE

- UI-003, GEAR-001. Window.lua visar val av källa och spec i högra delen av Upgrades. Listan över platser står kvar. Om den valda platsen finns i resultatet följer markeringen med. Advisor.lua hanterar fler namn på armor. GearTips.lua, Upgrades.lua och Leveling.lua visar rustningsförlust som en avvägning för tank och björn. En lättare rustning är fortfarande tillåten. Listan visar upp till fyra skillnader. Poängvikterna är kvar.
- DNG-001, GEAR-001. Högerklick på uppdrag, loot och utrustningsförslag växlar spårning. Vänsterklick fungerar som tidigare. Vald källa sparas i gearHints och tas bort vid avfästning eller utrustning i Dashboard.lua. Föremål utan jämförelsestatistik får namn från lootlistan. 73 rader saknade statistik i genomgången, inklusive Worgenbane Talisman. En direktlänk till entrén använder samma kartfunktion som Run planner.
- PROF-002–004. Guides.lua rättar kopplingen till Mithril Head Trout. Fishing länkar till rätt Cooking-steg när rå fisk behövs. Ingen gissning om fiskeplats eller att receptet är lärt. Paths.lua lägger in åtgång för åtta förtrollningar över nio steg med [WoW-professions](https://www.wow-professions.com/forever/enchanting-leveling-guide) som referens. Kontrollera mot spelklienten före större inköp. Andra guider än smide antar en skillpoäng per tillverkning. Summan är en uppskattning.
- PROF-005. Planner.lua tillåter ägda oprissatta material och mellansteg i läget Spend less now. Okända nödvändiga inköp stoppar det receptet. En annan känd väg kan fortsätta. Okänt lagervärde visas separat. Guidens behov och en manuell reservation är fortfarande separata.
- FORGE.toc, Desktop/companion.py, packaging/VERSION och packaging/RELEASE.md följer paketversionen. Inga ändringar i marknadsflödet, Desktop-gränssnittet eller AI.

## Tester och fortsättning

- I FORGE gav python tests/run.py med Lua 5.1 via lupa 115 PASS-rader, tidigare 111. Ändringar i tests/core16.lua, tests/mock.lua och tests/run.py samt ny tests/leveling32.lua. Provade bland annat 12 yrken på skill 1–299, olika tak, omvandling av råvara, två SFK-bossar, återanvända klickytor, uppdrag, ändrat filter och exemplet med Barbaric Bracers. Materialradernas existens verifierades för samtliga åtta tillverkningsyrken. Det säger inget om sannolikheten för skillpoäng i spelet.
- I Desktop godkändes 40 tester via python -m unittest test_desktop test_companion test_updater test_hub och separat python test_http.py. Fönstertest och Windowsbygge kontrolleras i Actions. Ingen körning i Forever eller Windows lokalt.
- Uppdaterat INDEX, LATEST, FEATURE-STATUS, KNOWN-ISSUES, ACCEPTANCE-TESTS, ROADMAP och DECISION-LOG. Börja med [speltestet](../../docs/ACCEPTANCE-TESTS.md). Testa långa texter och högerklick med spelarens andra addons. Bekräfta sedan 0031 i samma klient, särskilt banner, porträtt och tränarpris. Fortsätt med verkligt rapporterade problem innan nästa större område. Markets är parkerat och Desktop sist.
