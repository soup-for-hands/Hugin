"""python tools/tradefacts.py /path/to/wowforever.sqlite"""
from pathlib import Path
import sqlite3,sys
c=sqlite3.connect(Path(sys.argv[1]).absolute().as_uri()+'?mode=ro',uri=True)
lines=['-- WowAddons / Petit Oeil community snapshot. See docs/SOURCES.md','local _,F=...','F.vendor15={']
for i,p,n in c.execute("""select i.id,i.buy_price,min(count) from vendors v join items i on v.item=i.id
 where v.limited is null and v.item in(select item from recipe_reagents)
 group by v.item having count(distinct npc)>=6 and i.buy_price>0 and min(count)=max(count) order by i.id"""):
 lines.append(f' [{i}]={{{p},{n}}},')
lines+=['}','F.bound15={']
for i, in c.execute('select id from items where bind in (1,4) and id in (select item from recipes) order by id'):
 lines.append(f' [{i}]=true,')
lines+=['}']
Path('TradeFacts.lua').write_text('\n'.join(lines)+'\n')
