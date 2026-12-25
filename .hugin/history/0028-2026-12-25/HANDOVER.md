# 0028 · FlareUI som stilreferens för spårning i spelet

Codex · 25 december 2026 · main · [bas b3d11f6](https://github.com/soup-for-hands/Hugin/commit/b3d11f65cb744f8aac2be1806a38164632b44a6a) · 0.27.0 före och efter · UI-003, PROF-002–003, DNG-001

Max gillar utseendet på FlareUI:s questlista och vill ha liknande stil om Hugin får en tracker på skärmen. Han pekade särskilt ut att listan går att rulla och att panelen går att minimera. Detta förtydligar [speltestet, del 2 vid 03:30–03:54](../0027-2026-12-25/DEL-2.md). Referensen är spelarens närbild av FlareUI i Forever.

![FlareUI med rubriken Quests 15/40, områden, indragna mål och minus uppe till höger](bilder/flareui.webp)

## Tolkning att prova vid design

- En smal, mörk, halvgenomskinlig panel med tunn ram. Diskreta guldfärgade rubriker och mindre, ljusare mål under varje rad. Håll bakgrunden tillräckligt mörk för att läsa även framför namnskyltar.
- Vid många rader rullas bara innehållet med mushjulet. Rubriken ligger kvar. Undvik sidknappar och låt kamerans zoom fungera som vanligt utanför panelen.
- Minus i rubriken minimerar till en enda rad. Återställ utan att tappa fästa mål eller läsposition. Separat hopfällning av grupper är ett förslag baserat på bilden.
- Exempel på innehåll är Blacksmithing med Heavy Stone 0/90 och Blackfathom Deeps med aktuella questmål. Visa enbart det spelaren följer. Undvik nya underflikar, en permanent verktygsrad eller en extra stor logotyp.

## Kontroll och fortsättning

Kontrollerade närbilden mot spelarens film vid 03:38. Rullning och minimering är spelarens uppgifter. Nästa speltest bör omfatta en lång lista, minimering, återställning och materialuppdatering medan huvudfönstret är stängt. Inget sådant test är genomfört i Hugin i detta pass.

Endast denna mapp, INDEX, LATEST, DESIGN-GUIDELINES och DECISION-LOG ändrades. Ingen kod, ny version eller release. Inga tekniska blockerare för dokumentationen. Fortsätt med prioriteringen i [0027](../0027-2026-12-25/HANDOVER.md) och bekräfta utformningen före implementation. Max förbereder en separat video om funktioner som saknas i Markets. Invänta den innan slutsatser dras om helheten där.
