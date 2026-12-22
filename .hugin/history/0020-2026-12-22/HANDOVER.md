# 0020 – Kontodata, kvitton och återställning

Fortsättning på 0019, bas ef0ff4d (0.26.2). GitHub Actions run 51056493983 slutade success inklusive releasebygge och fönstertester. 0.26.3 förbereds som nästa speltestversion.

- Bank: läs endast under bankbesök, behåll senaste bankdata och tid efter stängning. Klientens bag-ID:n och event behöver verkligt speltest.
- Karaktärer: GUID, realm, alla tidigare synkade alts, väskor och senast läst bank. Växla mellan sparat gear/bags och aktiv karaktär. Totalt guld är summan av sparade snapshots, inte livekontoöverföring.
- Talent-ranks exporteras via tillgängliga C_Traits. Saknas API eller är värde restricted blir fältet null. Guide visar nästa målrank, markerar redan köpta ranks; ingen automatisk köpåtgärd. Legacy och faktisk tillgänglighet behöver speltest.
- Exportera de senaste 100 bokförda transaktionerna och 100 säljkvittona. Desktop visar bekräftat netto och matchad bokförd vinst separat. Manuella rader märks. Historiken är begränsad och inte komplett livstidsbokföring. Inga köparnamn eller posttexter exporteras.
- Återställning i Settings väljer lokal backup och tillämpas nästa omstart, efter att nuvarande data kopierats till before-restore-mapp. SQLite quick_check och schema valideras. Windows HKCU Run-autostart är valfri, syns endast där registry går att läsa.
- Fortsätt enligt docs/DESKTOP-PLAN.md. Nästa är timvis marknadshistorik för bevakade objekt, prisgränser och riktiga notiser, avancerad risk och craft/farming. Därefter resten av guidekatalogen, tvåvägssynk och layoutetapper. Native shell, 3D och overlay kvar; AI sist, ingen kodsignering eller server nu.
