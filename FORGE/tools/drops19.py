"""Merge pinned fixed-stat drops for known encounters. Run in FORGE with db.json."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import sys,json,hashlib
p=Path(sys.argv[1])
assert hashlib.sha256(p.read_bytes()).hexdigest()=='9dcfb10b3e358bc70d001a865b73e1ab9c671dce3757e7e61920952b8ee6e9fc'
a=json.loads(p.read_bytes())
lua=LuaRuntime()
f=lua.table()
for name in ['Data','Pack','GearFacts']:
 lua.execute(Path(name+'.lua').read_text(),'FORGE',f)
zones={209:"SFK",491:"RFK",717:"STOCKS",718:"WC",719:"BFD",721:"GNOMER",722:"RFD",796:"SM",1176:"ZF",1337:"ULDA",1417:"ST",1477:"ST",1581:"DM",1584:"BRD",2017:"STRAT",2057:"SCHOLO",2100:"MARA",2437:"RFC",2557:"DIREM",16544:"DAL",16550:"DROWNED",16554:"BLACKMAW",16611:"ROL",16620:"ALCAZ",16667:"SHAPER",16732:"EXC",16842:"KROLDOK",16919:"HOT"}
boss={(r[1],r[2].lower()):r[2] for r in f.encounters.values()}
seen={(r[10],r[5],r[1]) for r in list(f.gear.values())+list(f.drops.values())}
visuals={v[1] for v in f.gearVisuals.values()}
npcs={n['id']:n for n in a['npcs']}
slots=['','Head','Neck','Shoulder','','Chest','Waist','Legs','Feet','Wrist','Hands','Ring','','Trinket','','Back','Main hand','Off hand','Ranged']
weapons=['','Axe','Dagger','Fist','Mace','Off hand','Polearm','Shield','Staff','Sword']
armor=['','Cloth','Leather','Mail','Plate']
out=['-- Additional WoWSims Forever source links. See docs/SOURCES.md','local _,F=...']
def emit(t,r):
 out.append('F.'+t+'[#F.'+t+'+1]={'+','.join('nil' if x is None else json.dumps(x,ensure_ascii=False) for x in r)+'}')
for v in sorted(a['items'],key=lambda x:x['id']):
 i=v['id'];g=f.gearFacts[i]
 if not g or g[4]<1 or v.get('bindType')!=1 or v.get('randomSuffixOptions'):continue
 k=g[3];slot=slots[k]
 if k==16 and g[8]==4:slot='Two-hand'
 if k==16 and g[8]==2:slot='One-hand'
 kind=weapons[g[6]] or armor[g[5]] or slot
 for src in v.get('sources',[]):
  drop=src.get('drop',{});nid=drop.get('npcId');npc=npcs.get(nid)
  if not npc or drop.get('zoneId')!=npc.get('zoneId'):continue
  zone=drop['zoneId'];code=zones.get(zone);name=npc['name'].strip()
  if zone==1583:
   possible=[c for c in ('LBRS','UBRS') if (c,name.lower()) in boss]
   if len(possible)!=1:continue
   code=possible[0]
  encounter=boss.get((code,name.lower()))
  if code=='BRD' and nid in (9027,9028,9029,9030,9031,9032):encounter='Ring of Law'
  if code=='BRD' and nid in (9476,9438):encounter='The Vault'
  if not encounter or (code,encounter,i) in seen:continue
  seen.add((code,encounter,i))
  side={1:'Alliance',2:'Horde'}.get(g[10])
  emit('drops',[i,g[2],slot,k,encounter,kind,side,None,g[4],code,'WoWSims Forever',name,nid])
  if i not in visuals:
   emit('gearVisuals',[i,g[11],None,kind]);visuals.add(i)
Path('MoreDrops.lua').write_text('\n'.join(out)+'\n')
print(sum(x.startswith('F.drops') for x in out),len(visuals))
