# 0027 · Speltest av Hugin 0.27.0

Codex · 25 december 2026 · main · [granskad kod c1cd338](https://github.com/soup-for-hands/Hugin/commit/c1cd3385a640c60c6f6c76b50395a23f32de1e9a) · oförändrad version 0.27.0 · endast dokumentation

[Del 1 med tidskoder och bilder](DEL-1.md) · [Del 2 med tidskoder och bilder](DEL-2.md) · [Föregående pass](../0026-2026-12-24/HANDOVER.md)

## Vad Max vill ändra

Om spelaren stannar upp och undrar vad en kontroll gör eller varför informationen visas, pröva först att ta bort den från den aktuella vyn. Att lägga till instruktioner eller samla alla knappar i en ny flik löser sällan problemet. Utgå från vad han försökte göra precis innan han började klicka runt.

Han vill reda ut förändringarna innan implementation. Addonet först, Desktop sist. Läs båda delarna. Ljudreaktioner och pauser är ledtrådar. Tolka dem inte som beslut att radera underliggande funktioner eller användardata.

**Behåll** spelarporträttet, kvällsmotivet, den diskreta korpen, Settings, Alt+Space, yrkenas Next step, utrustat föremål, All sources och transaktionshistoriken. Det ska gå att välja när valet faktiskt hjälper. Ett lyckat exempel är Mining 119/150 med nästa malm direkt på raden.

**Rättelse från Max.** 30 Heavy Grinding Stone kräver 90 Heavy Stone. Han upptäckte själv varför i receptet. Antalet är korrekt. Önskemålet är att kunna följa material när fönstret är stängt och vid AH. Att se försäljningsförlust för material som ska sparas förvirrar däremot.

## Varför den nya översikten knappt syntes

| Speltest | Kontroll i 0.27.0 | Nästa verifiering |
|---|---|---|
| UI-006 · Compact är valt. Session och Session recap syns samtidigt, med mycket tomrum. | [Dashboard.lua 284–293](../../../FORGE/Dashboard.lua#L284-L293) kräver Standard, Default och oförändrad moduluppsättning för den nya sammanställningen. [Rad 730](../../../FORGE/Dashboard.lua#L730-L733) väljer annars en annan rendering. | Samma grundvy i alla tätheter och anpassade profiler. Bevara sparade val. En enda sessionssummering. |
| UI-001 · Bilden stannar på högersidan. Bengt visas utan Hoven. | [Dashboard.lua 362–370](../../../FORGE/Dashboard.lua#L362-L370) med [höjd 155](../../../FORGE/Dashboard.lua#L722) ger Orc cirka 567 av 842 i bredd och Undead 512. Namnet kommer från UnitName. | Fullbreddsmotiv bakom läsbar text och eget porträtt. Behåll kväll i Orgrimmar respektive Brill/Undercity. Kontrollera hur Forever levererar efternamn. Hårdkoda inget. |
| UI-003 · Linjen går förbi högerkanten. | [Window.lua 2474](../../../FORGE/Window.lua#L2474) börjar vid 16 och är 1035 bred. [Roten är 866](../../../FORGE/Window.lua#L2322). Det ger 185 UI-enheter utanför. En annan linje finns redan på [rad 2430](../../../FORGE/Window.lua#L2430). | Kontrollera alla sidor och skalor med en linje förankrad i fönstrets kanter. |
| UI-003 · Två Back och nästan helt dold rubrik. | [Window.lua 2349–2353](../../../FORGE/Window.lua#L2349-L2353) placerar rubriken vid x=21 när sidan är huvudval. [Upgrades](../../../FORGE/Window.lua#L1913) kan sedan visa Back ovanpå texten vid x=13–95. | Prova Source och Specialization. Behåll platsen i listan. Ingen dubblerad väg tillbaka. |

## Föreslagen arbetsordning för nästa pass

1. **UI-001, UI-003, UI-006.** Reproducera med Classic, IBM Plex Sans, 80 % skala, 65 % bakgrund, Compact och en sparad profil. Testa också Standard och Expanded. Börja med rubriker, linjer, banner och text som kapas. Bevara Settings som fick beröm.
2. **PROF-002–004, TRN-001–002.** Prova yrkesrad → nästa steg → fäst material. Stäng Hugin och verifiera att räknaren följer väskorna. Visa nästa relevanta träning automatiskt där underlaget räcker.
3. **DNG-001, UI-004, GEAR-001.** Prova dungeon → bossar och loot direkt. Visa queststatus och relevanta förbättringar i sammanhanget. Testa en rullbar utrustningslista, även med delvis inläst data. Kontrollera fallet med armbanden i del 2.
4. **MKT-003–006.** Skilj på innehav, prisuppskattning och riktiga avslut. Testa Razor Arrow, Iron Ore och flerprisfallet för Heavy Stone. Låt spelaren styra alla transaktioner. Full säljpanel och diagram kan vänta.
5. **DESK-001.** Gå tillbaka till uppdatering efter omstart, fönsterstorlek, läsbarhet i Markets och talentträd i guider. AI och separat overlay ingår inte i speltestet.

## Underlag och avgränsning

Båda delarna, sammanlagt cirka 11 minuter och 12 sekunder, granskades i ordning med tal och skärmbild. Tidskoder börjar om i varje del. 14 utsnitt ligger i bilder/. Originalvideo och ljud ligger utanför Git. Jämförelser med Auctionator, Dungeon Journal, FlareUI och GearQuest visar enskilda arbetssätt.

Granskningen omfattar källkod, manuell kontroll av beräkningar samt fil- och länkkontroll av denna rapport. Ingen egen körning av Forever eller Windows, inga nya Lua- eller Desktop-tester och ingen ny release. Orsaken till ändrat Gear Index, tillgången till efternamn och Desktop-uppdatering efter omstart återstår att verifiera.

Ändrat i passet är denna mapp, historikens INDEX och LATEST samt beslutsloggen och registret över öppna problem under docs. Inga ändringar i tidigare pass, Lua, Desktop, paketering eller sparade profiler. Nästa pass läser även 0026 och skapar en egen mapp.
