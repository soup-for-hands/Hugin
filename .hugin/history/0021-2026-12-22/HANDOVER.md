# 0021 – Marknadsbevakning och risk

Bas efbcd71 (0.26.3). GitHub Actions 51057658758 lyckades. Fortsatt Desktopplan. 0.26.4 inför:

- Umbral-dagsreferenser sparas upp till 90 dagar, lokala candles fortfarande 29. En bevakad vara per insamlingscykel hämtas via dokumenterad 7-dagars timhistorik, max en gång per sex timmar per vara. Backfill sker efter nästa start, gradvis om många bevakas. Identitet, upplösning, suffix, tidsstämplar och datatyper kontrolleras. Liveendpointen behöver verifieras i speltest; tidigare direktanrop timeout.
- Prisgränser i guld per styck, över/under lägsta listade priset. Lokal deduplicerad händelsehistorik visas via Notifications; inga OS-notiser än. Ingen server.
- Discount leads visar uppskattat scenario efter AH-cut, utan deposit. Sortering efter riskindikatorer och beräknat scenario. Historisk prisvariation, täckning i uppskattade försäljningsdagar och avvikande pris är indikatorer, inga säkra manipulationer.
- Säljidéer kräver ägd vara i aktuell färsk väskdata, verifierad marknad, minst fyra historiska dagsvärden och färskt utropspris. Visas endast om utropspris är minst 20% över median. Inga påhittade realiserade vinster.
- Nästa: riktiga Windows-notiser, läst/oläst, händelser just sedan senaste användning, längre kontobred kvittohistorik, crafting/farming, professionsguider, därefter tvåvägssynk och overlay. Läs planen i docs/DESKTOP-PLAN.md. Användaren vill undvika dubbletter och överflödiga flikar. 
