# Beslutslogg
## 2026-12-21
**Användarkrav:** Hugin som namn; korp diskret, WoWs naturliga flow bevaras; Hustomten senare. Giga overhaul, AI ska själv leta problem, inte vänta på varje screenshot. Training ska veta trainerpriser per reputation. Professions ska följa verklig skill och automatiskt visa mats. Live layout, bättre settings, teman. Privat spelbar release före nya stora funktioner. Dokumentation och överlämning svenska, kod/UI engelska. Gemensam historik för flera AI, läs tidigare versioner och lämna tillbaka efter varje pass.
**AI-förslag (ej låsta):** sex huvudflikar, Gear kontra Upgrades, exakt Settings-kategorisering, palett, market-sektioner, guide-strategier, prioritering P0/P1/P2. Använd som utgångspunkt och validera.
**Bortval/uppskjutet:** Compare Crafts och separat questloggläsning enligt tidigare projektstatus; Hustomten/GPT/overlay, publik release och gold/hour före core. Reserved Items som separat navigationsflik ifrågasatt; integrera snarare än duplicera.
**Osäkerhet:** inga nya kodändringar eller verifierade tester. Befintlig AGENTS.md ej läst. Bildreferenser är inte automatiskt godkända assets. Tidigare rapporter kan innehålla inaktuella uppgifter.

## Pass 0006 – förtydligande
**Användarkrav:** Undercity ska endast tillhöra Undead-presentationen; inte erbjudas som allmänt tema. Rasspecifika bakgrunder ska vara olika; begränsa arbetet till Orc och Undead nu. **AI-beslut:** slopa det föreslagna generella Undercity-temat före commit, behåll två neutrala UI-teman och befintliga rasscener. Övriga raser får neutral header tills vidare.

## Pass 0007 – marknadsbeslut
AI valde konservativ separering av discovery från trade ideas. Inget köp- eller relistförslag baserat enbart på nästa distinkta ask eller försvunna listings. Trial måste kunna rensa hela lägsta prisnivån inom kapital- och activity-gränsen; inga obekräftade grouped/item-transaktioner eller aggressiva resets. Endast sales-backed estimates och användarens explicita prisgränser ringer. Gränsvärden/heuristik är AI-valda, inte kalibrerade på live Forever.

## Pass 0008 – strategier och ägda varor
AI valde Snipe/Flip efter en respektive flera enheter med sales-backed grund, Trial separat och Wall watch endast research. AI-valda, ej livekalibrerade gränser: 20% lägre exit, vägg >3 enheter och nästa ask +25%, inventory-Sell högst en dags observerad activity. Portfolio ask-mark är ej realiserad vinst eller garanterad likvidation; matchad basis separerad. Ingen automatisk handel.
