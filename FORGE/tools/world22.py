"""From FORGE run python tools/world22.py /path/to/wowforever.sqlite"""
import sqlite3,json,hashlib,sys,statistics
from pathlib import Path
from collections import defaultdict
src=Path(sys.argv[1])
assert hashlib.sha256(src.read_bytes()).hexdigest()=="0aaaa326ca0234204f7cca0c4efda6ed221e384a83c97b138081aaff9f0a46b1"
db=sqlite3.connect(src.resolve().as_uri()+'?mode=ro',uri=True)
q=db.execute
def table(name,rows):
 print("F.world"+name+"={")
 for i,row in sorted(rows.items()):
  print(" [%d]={"%i+",".join(json.dumps(x,ensure_ascii=False) for x in row)+"},")
 print("}")
vendors,teachers,loc=defaultdict(list),defaultdict(list),defaultdict(list)
people,items,ids={},{},set()
for npc,item,n,cap in q("select npc,item,count,limited from vendors order by item,npc"):
 vendors[item].extend([npc,n or 1,cap or 0]);ids.add(npc)
for npc,spell,cost,level in q("select npc,spell,cost,level from trainers order by spell,npc"):
 teachers[spell].extend([npc,cost if cost is not None else -1,level or 0]);ids.add(npc)
for i,en,price in q("select id,name_en,buy_price from items"):
 if i in vendors:items[i]=[en or "Item "+str(i),price or 0]+vendors[i]
for i,en,fr,kind,role in q("select id,name_en,name_fr,classification,roles from npcs"):
 rare=kind in ('rare','rareelite','worldboss')
 if rare or i in ids or role=='flight_master':people[i]=[en or fr or "NPC "+str(i),kind if rare else role or ""]
zones={k:[v] for k,v in q('select id,name_en from zones') if v}
for i,z,x,y in q("select id,zone,x,y from positions where type='npc' order by id,zone,x,y"):
 if i in people and z in zones:loc[i,z].append((x,y))
for (i,z),points in loc.items():
 xm,ym=map(statistics.median,zip(*points))
 x,y=min(points,key=lambda p:abs(p[0]-xm)+abs(p[1]-ym))
 people[i].extend([z,round(x*1000),round(y*1000)])
print(len(people),len(items),len(teachers))
with open("WorldData.lua","w",encoding="utf-8") as sys.stdout:
 print("-- WowAddons / Petit Oeil community observations, CC BY 4.0. Blizzard client facts separate. See docs/WORLD-LICENSE.txt.\nlocal _,F=...")
 table("Zones",zones);table("People",people);table("Items",items);table("Teachers",teachers)
