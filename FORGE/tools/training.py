"""python tools/training.py <directory with wowforever.sqlite and 869.html ... 877.html>"""
import sqlite3,html,re,json,sys,pathlib
root=pathlib.Path(sys.argv[1])
db=sqlite3.connect(f"file:{root}/wowforever.sqlite?mode=ro",uri=True)
out=['local _,F=...','F.training={']
for i in range(869,878):
 s=(root/f'{i}.html').read_text()
 cls=re.search('<title>(\\w+) Spells by Level',s)[1]
 rows=[]
 for group in s.split('data-fsp-level-group="')[1:]:
  level=int(group.split('"')[0])
  for block in group.split('data-fsp-spell data-family=')[1:]:
   src=re.search('data-source="(.*?)"',block)[1]
   if src not in ('trainer','quest','book','start'):continue
   name=html.unescape(re.search('fsp-spell-name">([^<]+)',block)[1].strip())
   rank=re.search('fsp-rank">Rank (\\d+)',block)
   cost=re.search('data-cost="(\\d+)"',block.split('>')[0])
   ids=db.execute("select distinct spell from trainers join spells on id=spell where level=? and name_en=?",(level,name)).fetchall()
   icons=db.execute("select distinct icon from spells where name_en=? and icon>0",(name,)).fetchall()
   icon=db.execute("select icon from spells where id=?",(ids[0][0],)).fetchone()[0] if len(ids)==1 else None
   if not icon and len(icons)==1:icon=icons[0][0]
   if not icon:
    match=re.search(r'/icons/([a-zA-Z0-9_-]+)\.',block)
    icon=match[1] if match else None
   rows.append([level,name,int(rank[1]) if rank else 0,src,int(cost[1]) if cost else None,ids[0][0] if len(ids)==1 and src=='trainer' else None,icon])
 assert len(rows)>50
 print(cls,len(rows),sum(bool(r[5]) for r in rows))
 out.append(cls.upper()+'={')
 for row in sorted(rows,key=lambda r:r[:3]):
  out.append('{'+','.join(json.dumps(x,ensure_ascii=False) if x!=None else 'nil' for x in row)+'},')
 out.append('},')
out.append('}')
pathlib.Path('Training.lua').write_text('\n'.join(out)+'\n')
