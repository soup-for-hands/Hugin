# 0018 – DESK-018 – första start 0.26.1

Bas d22d637 efter [0017](../0017-2026-12-22/HANDOVER.md). Max visade den gamla Browse For Folder-dialogen med Desktop, bibliotek och Make New Folder och skrev ”blä”. Bilden innehöll privata sökvägar. SmartScreen-varningen ogillades också.

Valde att öppna Overview direkt och föreslå hittade spelmappar där. Desktop/companion.py söker i registret och vanliga mappar på fasta diskar, utan rekursiv skanning. Bekräftelse före första installation, automatisk återanvändning av local/game.txt. Vid behov kan användaren klistra in sökväg eller öppna IFileOpenDialog. Desktop/forge_desktop.py hanterar anslutning och Desktop/index.html visar valet. Synk och uppdatering väntar på giltig spelmapp. Behåll 0017:s öppna punkter och AI sist. Kodsignering inför publik release återstår.
