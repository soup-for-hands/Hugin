# 0022 – Professions och dungeonreferenser

Bas fc13ea3 (0.26.4). main och GitHub Actions 51058544261 verifierade: success. 0.26.5 förberedd med Guide Library.

- Separat Helper-import: kontrollera manifestets zipstorlek och SHA-256, läs enbart tre begränsade Lua-datafiler med strikt tabellparser. Versionskontroll var sjätte timme, transaktion för ersättning, klassguider påverkas inte. NOTICE och LICENSE sparas lokalt. Ingen upstreamkod körs och ingen guidefil checkas in.
- 12 professions, 49 instanser. Grupperade i befintliga Guides, sökbara via Ctrl+K och sparbara i Favorites. Aktuell skill, faction, nivåtak, nästa recept eller gatheringzon. Endast material för nästa steg, inte hela 1–300 (undvik dubbelräkning av intermediates). Estimerat craftantal enligt upstream. Väskor, bank med tidsstämpel, saknat antal samt lokalt färskt utropspris för verifierad EU PvP Horde. Inget pris om omfattning, mängd eller data saknas. Ingen rekommendation om köp när data saknas. Tränarens listade baspris är referens; rep-rabatt och recipe knowledge behöver exporteras senare.
- Dungeonreferens: level, entré, bossar, loot med källmarkering. Inte bossstrategier eller questtracker. Inga extra huvudflikar.
- Källa: ForeverDB Helper 0.92.6, Data from ForeverDB.net (https://foreverdb.net), GPL-3.0 attribution, CMaNGOS classic-db GPL-3.0. Läs docs/DESKTOP-PLAN.md för övriga avtalade ändringar.
- Nästa: notifieringscenter läst/oläst och Windows-notis; långsiktig kontobred transaktionshistorik; bättre inventory/character selection; tvåvägssynk och materialtracker i addon. Desktop ska inte kopiera in-game-flikar. AI och overlay sist, ingen server eller kodsignering nu. Behåll gamla slashkommandon och sparfiler.
