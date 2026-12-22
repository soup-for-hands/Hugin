# Pass 0014 · 22 december 2026

ChatGPT, main 6002e796, 0.25.2 → 0.25.3. Max rapporterade utebliven automatisk uppdatering och vill kunna välja Update i läsaren med spelet öppet. Föregående försök saknades på main. Desktop/companion.py samordnar sökning och installation. Desktop/index.html använder lokal POST i forge_desktop.py. update_addons.py kontrollerar TOC efter bytet. Övriga installerare behåller tidigare spelkontroll. DESK-001/002. Se Git-diff för versionsfiler och guider. Inga nya bilder.

Nästa pass kontrollerar Windows-bygge, lås, inloggning och /reload följt av /fg check i Forever. Samma version med avvikande cache stoppas. Grundorsaken till tidigare utebliven uppdatering hos Max är okänd. Ingen ändring av marknadslogik. Se [tester](TEST-RESULTS.md).
