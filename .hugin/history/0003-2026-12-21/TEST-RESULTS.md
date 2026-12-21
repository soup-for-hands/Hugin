# Testjournal – 0.25.1 – pass 0003
Bascommit 46b63e8895a8c9b3460eaebb47a10eeb038c5552. Körning i Linux, inte användarens Wow-installation.

| Kontroll | Resultat |
|---|---|
| Git blob SHA-1 (176 textfiler) | 176 matchade, 0 avvikande. 39 binärer ej hämtade. |
| `cd FORGE && python tests/run.py` | Exit 0 efter installation av lupa 2.9 (Lua 5.1). 96 rader innehållande PASS:, flera assertions per rad. Mockad klient, ej WoW. Mockad 8000-row browse CPU 258 ms i denna körning. |
| `find FORGE -name '*.lua' -print0 \| xargs -0 -n1 texluac -p` | 69 filer, inga syntaxfel rapporterade (TeX Lua, kompletterande kontroll). |
| `cd Desktop && python -m unittest test_desktop test_companion test_updater` | Ran 12 tests, OK. |
| `cd Desktop && python test_http.py` | PASS: loopback HTTP dashboard serves stored data without WoW; header and host restrictions. |
| `cd Desktop && python -m unittest discover -v` | 12 passerade, 1 error vid import av test_ui (Playwright Chromium saknas). |
| `cd Desktop && CHROME=/usr/bin/chromium python test_ui.py` | Blockerad: wrapper finns men /usr/lib/chromium/chromium saknas. Inga UI-assertions körda. Ej verifierat appfel. |
| `cd Bridge && go test ./...` | Blockerad: /usr/bin/go svarar Unknown option: test (inte Go-kompilatorn). |
| Windows-paket/release, live API, speltest | Ej kört. |

## Riktade reproduktioner
Lua 5.1 via lupa, ladda tests/mock.lua och alla TOC Lua-filer, gör isolerade stubs. Dessa är observationsfixtures, inte regressionstester i produktkoden.

1. MKT-007: extrahera lokala trial via debug.getupvalue(F.flipInfo,"trial"). Mocka count=0, fresh owned={}, own timestamp=nu, fee=5, minROI=10, deposit=5/st, demand 20 med adequate=true och saleCap=5000, reference 5000 (3 samples över 9000 sekunder). Cash=100000. Book commodity, levels={n=323,p=1000,cost=323000},{p=5000}. Faktiskt trial.n=3 och trial.price=4500, 320 billigare units kvar.
2. MKT-001–003: prospect via debug.getupvalue(F.flipInfo,"prospect"), fresh book n=11,p=1000,cost=11000, next level p=5000; reference=5000, flag=Check, cash=100000. Rank satt, relist=4999, outlay=nil. Detta är syntetiskt, inte identiskt med Bloodspiller/Brightcloth-speltest.
3. PROF-005: F.byProf[164] ett bekräftat recept med en input x1, orange till 10; F.count=10, F.quote=nil. F.skillRoute(164,1,2,"cash") ger stop=1 och skip=1, trots input ägd.
4. TRN-003: lvl20 Warrior, F.training.WARRIOR endast Charge rank 1 tillgänglig lvl10; F.trained=false. F.trainingPlan(4).rows tom och trainingTip() nil.
5. DESK-002: bygg temporärt korrekt zip med MODULES och matchande FORGE.toc, anropa companion.stage två gånger med samma tag och digest. Andra gången OSError errno 39, befintlig icke-tom dir.
6. DESK-003: Reader.line två kompletta JSON-paket med stamp nu och nu−60, name=Audit och money=100 respektive 1. Efter andra är reader.packet.money=1.
7. DESK-004: '²'.isdigit() är True; int('²') kastar ValueError. Endpointens felväg statiskt bekräftad men inte skickat HTTP-request.

Inga regressionsfixar har gjorts; nästa pass ska omsätta fallen till automatiska testkontrakt med produktändringar. Inga screenshots eftersom Chromium/game ej fungerade.
