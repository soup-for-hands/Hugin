# 0031 · Speltest av levling och bossar

Codex · 25 december 2026 · main · [bas e957519](https://github.com/soup-for-hands/Hugin/commit/e957519c9a6a408d6d81738c952b6cb1484de999) · 0.27.0 → [0.28.0](https://github.com/soup-for-hands/Hugin/releases/tag/v0.28.0). Versionsändringen startar publiceringsflödet. Den här texten skrevs innan det kördes.

Max bad om konkreta framsteg på 1–5. Prioriteringen följer [0029](../0029-2026-12-25/HANDOVER.md) och [0030](../0030-2026-12-25/HANDOVER.md). Han vill begripa vad som är relevant utan att bläddra mellan filter och underflikar. Han uppskattade Settings, porträttet och yrkenas nästa steg. Han bekräftade själv uträkningen 30 × 3. Bevara dessa detaljer. Underlaget finns i [del 1](../0027-2026-12-25/DEL-1.md), [del 2](../0027-2026-12-25/DEL-2.md), [bilden av bosslistan](../0027-2026-12-25/bilder/bossar.png) och [FlareUI-listan](../0028-2026-12-25/bilder/flareui.webp). Bilderna är referenser från föregående version och andra addons. Ingen ny spelbild har inkommit.

## Genomfört

1. UI-001/003/006. I Dashboard.lua och Window.lua fyller kvällsmotivet 842 enheter med centrerat utsnitt. Spelarporträttet ligger över bilden. GetUnitName och reservväg via UnitName läser hela namnet. Sammanställningen i oförändrad Default fungerar i alla tre tätheter, med justerat radavstånd och en sessionsrad. Egna moduler behåller sina val. Den extra linjen på 1035 enheter försvann. Upgrades reserverar rubrikplats för den enda bakåtknappen.
2. PROF-002–004. Yrkeslistan rullar radvis. Guiden följer skill. Smedjan visar beräkning, behov, innehav och brist. Redigering och manuella reservationer är kvar för egna batcher. Den aktiva guiden och en sparad reservation är oberoende. En guide förbrukar inget och skyddar inte ditt lager från försäljning.
3. Leveling.lua och FORGE.toc. Egen flyttbar lista i spelet med upp till nio synliga rader och fast rubrik. Klick minimerar, hjul rullar och högerklick på mål tar bort det. Uppdateras vid händelser även när huvudfönstret döljs. Sparar val per karaktär. Questmål och utrustning försvinner vid inlämning respektive utrustning.
4. TRN-001–003. Trainer.lua och Focus.lua tar med äldre bekräftat olärda förmågor. Training läser klass, spec och egen prioritering. Visar baspris och lokala observationer per besökt tränare vid träff på namn och rang. Budgeten använder baspris. Senaste läsbara talentfördelning sparas lokalt utan att placera poäng.
5. DNG-001 och GEAR-001. Dungeon öppnar bossar och loot direkt. Bossraden har en gemensam klickyta för bild och namn. Hjul för bossar och loot, genväg till quests via antalet. Gear visar attribut och källa i listan. Procent i detaljvyn avser beräknad poäng. Instabilt index och överflödiga knappar är borttagna.

Desktop/companion.py får enbart paketversionen som krävs av packaging/build.py. packaging/VERSION och RELEASE.md hör till speltestet. Markets, Desktop-vyer, AI och extern overlay är lämnade som de var.

## Kontroller och nästa pass

- Baslinje 107 PASS-rader. Efter ändringarna gav python tests/run.py i FORGE 111 PASS-rader under Lua 5.1 med lupa. Anpassade navigerings-, bild- och rulltester samt ny separat tests/leveling31.lua. Tester genom alla 29 instanser, 276 källor och 1 366 lootkopplingar. Provat spelarlik inställning med 80 % skala och 65 % bakgrund, 0/90 → 21/90 → 18/87, stegbyte, flera samtidiga mål, dolda fönster, ranker, prisobservationer, porträttreserv och −29 Armor.
- I Desktop gick python -m unittest test_desktop test_companion test_updater test_hub igenom med 40 tester. python test_http.py godkänt. python test_window.py kunde inte köras här eftersom Chromium-startfilen saknar körbar binär. Kontrollera fönstertest och Windowsbygge i Actions.
- Inget riktigt speltest. Följ docs/ACCEPTANCE-TESTS.md i Forever med samma profil som i filmerna. Läs sedan docs/KNOWN-ISSUES.md för osäkra antaganden. Uppdaterade även FEATURE-STATUS, DECISION-LOG, ROADMAP, INDEX och LATEST. Nästa pass ska dokumentera faktisk reaktion och markera eventuella kvarvarande fel.

Tekniskt underlag finns i [rapporten om namnfälten](https://github.com/ATTWoWAddon/AllTheThings/issues/2630), [journalens API](https://warcraft.wiki.gg/wiki/API_EJ_GetCreatureInfo), [exempel på modelluppgift för Lorgus Jett](https://warcrafthub.com/forever/npc/12902-lorgus-jett) och [tränarens API](https://warcraft.wiki.gg/wiki/API_GetTrainerServiceInfo).
