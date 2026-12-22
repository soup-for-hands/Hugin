# 0025 – Karaktärsblad och attribut

Bas fe6bcc4 (0.26.7), GitHub Actions 51175484351 success. Förbereder 0.26.8.

- Sync.lua exporterar valfri race/powerType/stats och gear quality/itemLevel. Enskilda API-fel ska inte påverka övriga fält; inga påhittade värden. Max health/power, effective primary attributes och armor, attack power och relevanta procentvärden. Spelklienten avgör tillgänglighet. Snapshot utanför strid, kan inkludera temporära buffs vid mättillfället. UNIT_STATS/MAXHEALTH/MAXPOWER endast player, befintlig throttle. Ingen live polling eller spelinjektion.
- Desktop Character sheet visar samtliga slotar, tillgänglig kvalitetsfärg och item level, gruppindelade stats, namn som klienten levererade, senaste synktid samt alt-väljare. Saknade stats utelämnas. Äldre snapshot utan stats stöds. Kontoregister/inventory bevarat. Responsivt 2-kolumns equipment även vid 480 px.
- Ingen fiktiv 3D-rendering. Modell med korrekt utrustning, rotation och rättigheter kräver separat undersökning. Fullständigt Forever-namn kan endast bekräftas i faktisk klient; UnitName-värdet visas redan oförkortat.
- Nästa steg: faktiskt Windows/WoW-speltest av nya paket, fulla namn/gear/stats och bank. Desktop: sessionshistoria, marknadsintelligens djupare, patchnotiser, guideexport/import och verifierad tvåvägssynk. In-game: den diskuterade visuella omdesignen, inga dubbla filter/underflikar, tracker, settings; läs 0019 och designreferenser plus föregående pass. Overlay/Hustomten och AI sist. Ingen server, inget obligatoriskt abonnemang, ingen kodsignering.
