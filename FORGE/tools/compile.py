"""Offline compilation. Pass paths to the reviewed community ZIP and dungeon JSON."""
import sys,json,hashlib,sqlite3,zipfile
from pathlib import Path
src,dq=map(Path,sys.argv[1:])
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
if (digest(src),digest(dq))!=('cf8c22caf6a382f3a7cc3846a06fb0a9f533719dba1a66dbd3b7692f58e0c497','484986c1eeb9cd08e4721401d7f914c4ebae9e94ad2b27e631b25f0802e0c374'):
 raise SystemExit('Different snapshots. Review before changing hashes.')
db=sqlite3.connect(':memory:')
db.deserialize(zipfile.ZipFile(src).read('wowforever.sqlite'))
d=json.loads(dq.read_bytes())
def lua(x):
 if isinstance(x,list):return '{'+','.join(map(lua,x))+'}'
 if isinstance(x,dict):return '{'+','.join('['+lua(k)+']='+lua(v) for k,v in x.items())+'}'
 if x==None:return 'nil'
 if isinstance(x,str):x=' '.join(x.replace('|','').split())
 return json.dumps(x,ensure_ascii=False)
def name(t,i):return (d[t].get(str(i)) or [None])[0] or ('#'+str(i))
def write(var,rows):
 lines.append('F.'+var+'={\n'+''.join(' '+lua(row)+',\n' for row in rows)+'}\n')
 print(var,len(rows))
lines=['-- Derived facts. See docs/SOURCES.md and COMMUNITY-LICENSE.txt.\nlocal _,F=...\n']
ds=[];qs=[]
for k,ids in d['dungeons'].items():
 z=d['info'][k];ds.append([k,z['name'][0],*z['levels']])
 for i in ids:
  q=d['quests'][str(i)];g=q.get('g',{});rw=q.get('rw',{})
  who=next((name(t,g[a]) for a,t in [('npc','npcs'),('obj','objects'),('item','items')] if a in g),'')
  where=name('areas',g['z']) if g.get('z') else ''
  if 'x' in g and 'y' in g:where+=f" {g['x']:.1f}, {g['y']:.1f}"
  if g.get('inside'):where+=' (inside)'
  rewards=[[j,name('items',j),n,t] for t in ['it','ch'] for j,n in rw.get(t,[])]
  req=[[v,(d['quests'].get(str(v),{}).get('n') or ['#'+str(v)])[0]] for v in q.get('pre',[])]
  qs.append([k,i,q['n'][0],q.get('l'),q.get('s'),q.get('c'),q.get('r'),who,where,rewards,req,q.get('w')])
write('instances',ds);write('quests',qs)
print('distinct quests',len(set(q[1] for q in qs)))
names=dict(db.execute('select id,name_en from items where name_en is not null'))
mats={}; rec=[]
for spell,prof,y,grey,item,n in db.execute('select * from recipes order by profession,skill_yellow,spell'):
 a=dict(db.execute('select item,count from recipe_reagents where spell=? order by item',(spell,)))
 if not a or not n or not names.get(item) or not all(names.get(i) and v>0 for i,v in a.items()):continue
 mats.update({i:names[i] for i in a})
 rec.append([spell,prof,y,grey,item,n,names[item],a])
lines.append('for k,v in pairs('+lua(mats)+') do F.materials[k]=v end\n')
write('catalog',rec)
# Additional boss drops from observed NPCs. Never join encounter IDs to NPC IDs.
loot=json.loads(Path('tools/observed.json').read_text())
for line in Path('tools/bosses.txt').read_text().splitlines():
 k,npc,boss,items=line.split('|')
 for a in items.split(','):
  id,title=a.split(':')
  assert db.execute("select 1 from loot where id=? and type='npc' and profession=0 and item=? and drops>0",(npc,id)).fetchone()
  loot[id]=[k,title,boss,'',0,'Petit Oeil NPC '+npc]
slots={1:(1,'Head'),2:(2,'Neck'),3:(3,'Shoulder'),5:(5,'Chest'),6:(6,'Waist'),7:(7,'Legs'),8:(8,'Feet'),9:(9,'Wrist'),10:(10,'Hands'),11:(11,'Ring'),12:(13,'Trinket'),13:(16,'One-hand'),14:(17,'Shield'),15:(18,'Ranged'),16:(15,'Back'),17:(16,'Two-hand'),20:(5,'Chest'),21:(16,'Main hand'),22:(17,'Off hand'),23:(17,'Off hand'),25:(18,'Thrown'),26:(18,'Ranged')}
gear=[]
for i,(k,title,boss,kind,lv,source) in loot.items():
 if int(i) in [6414,6321,6320,6340,6314]:continue
 row=db.execute('select inventory_type,required_level from items where id=?',(i,)).fetchone()
 if row and row[0] in slots:slot,label=slots[row[0]];lv=lv or row[1]
 else:
  slot,label={'Hands / Leather':(10,'Hands'),'Feet / Mail':(8,'Feet'),'One-hand sword':(16,'One-hand'),'Staff':(16,'Two-hand'),'cloth chest':(5,'Chest'),'Bow':(18,'Ranged'),'One-hand mace':(16,'One-hand'),'Off Hand / Shield':(17,'Shield'),'Mail wrist':(9,'Wrist'),'Main-hand mace':(16,'Main hand'),'Ring':(11,'Ring')}[kind]
 gear.append([int(i),title,label,slot,boss,kind or label,None,None,lv,k,source])
# Supplement the historic pack with reviewed boss -> item associations.
enc=json.loads(Path('tools/encounters.json').read_text())
assert set(enc['instances'])=={r[0] for r in ds}
equip={'Head':1,'Neck':2,'Shoulder':3,'Chest':5,'Waist':6,'Legs':7,'Feet':8,'Wrist':9,'Hands':10,'Finger':11,'Trinket':13,'Back':15,'Two-Hand':16,'One-Hand':16,'Main Hand':16,'Held In Off-hand':17,'Off Hand':17,'Ranged':18,'Thrown':18,'Relic':18}
seen={(r[9],r[4],r[0]) for r in gear}
seen.update(('SFK',n,i) for i,n in [(6321,'Baron Silverlaine'),(6320,'Commander Springvale'),(6340,'Fenrus the Devourer'),(6314,'Wolf Master Nandos')])
art={}
groups=[]
for k,bosses in enc['instances'].items():
 for boss,items in bosses.items():
  groups.append([k,boss])
  for i,name,desc,level,q in items:
   assert i>0 and name and q in (2,3,4)
   bits=desc.split(' · ')
   slot=equip[bits[0]]
   label={'Finger':'Ring','Held In Off-hand':'Off hand'}.get(bits[0],bits[0])
   if desc=='Off Hand · Shield':label='Shield'
   kind=bits[1] if len(bits)>1 and bits[1]!=label else None
   art[i]=(q,kind)
   key=(k,boss,i)
   if key in seen:continue
   seen.add(key)
   gear.append([i,name,label,slot,boss,desc,None,None,level,k,enc['slugs'][k]])
write('encounters',groups)
write('drops',gear)
visuals=[]
for i in sorted({6414,6321,6320,6340,6314}|{r[0] for r in gear}):
 q,kind=art.get(i,(None,None))
 row=db.execute('select quality,icon from items where id=?',(i,)).fetchone()
 visuals.append([i,q or (row and row[0]),row and row[1],kind])
write('gearVisuals',visuals)
Path('Pack.lua').write_text(''.join(lines))
