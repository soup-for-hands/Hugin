# HuginLab · OVL-001

Fristående Win32-test för Windows 10 1703 eller senare, x64. Bygg i Native med Zig 0.13.0.

    zig cc -target x86_64-windows-gnu -Os -Wall -Werror -Wl,--subsystem,windows overlay.c -lgdi32 -luser32 -o HuginLab.exe

Starta HuginLab.exe. Alt+H visar ett kort med testdata. Dra kortet, klicka Pin och tryck Alt+H igen. Klicka genom kortet och kontrollera att testfönstrets titel ändras. Prova Alt+Tab till ett annat program. Stäng testfönstret för att avsluta.

Försöker även följa Wow.exe, WowClassic.exe och WowForever.exe i fönsterläge. Windows-genvägen registreras när testfönstret eller spelet är aktivt och kan ta företräde framför spelets egen bindning. Undvik samtidiga Alt+H-test med 0.28.3. Fokus kontrolleras var 50 ms. Ingen lagring, synk eller webbmotor.
