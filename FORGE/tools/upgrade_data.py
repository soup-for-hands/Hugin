"""Run from FORGE with WoWSims db.json, leftover_db.json and wowforever.sqlite."""
import collections,hashlib,json,re,sqlite3,sys
from pathlib import Path
paths=list(map(Path,sys.argv[1:]))
assert [hashlib.sha256(p.read_bytes()).hexdigest() for p in paths]==['9dcfb10b3e358bc70d001a865b73e1ab9c671dce3757e7e61920952b8ee6e9fc','6b284cf9fa44afbc02c5e884f0b4bb7cd467465d403d43a03b9188f0a6c87e30','03486c1ae0cad84dca8cfa73cd601e6411c1808e7c26a9c0df24c54c9ed22812']
a,b=[json.loads(p.read_bytes()) for p in paths[:2]]
db=sqlite3.connect(paths[2].resolve().as_uri()+'?mode=ro',uri=True)
q=db.execute
zones=dict(q('select id,name_en from zones'))
areas={z['id']:z['name'] for z in a['zones']}
positions={}
for id,z,x,y in q("select id,zone,x,y from positions where type='npc' order by id,zone"):
 if z in zones and zones[z] and 0<x<1 and 0<y<1: positions.setdefault(id,[z,round(x,4),round(y,4),zones[z]])
quests={id:(level,minlvl,side) for id,level,minlvl,side in q('select id,level,min_level,side from quests where min_level>0')}
starts={k:(n,name) for k,n,name in q("select quest,n.id,n.name_en from quest_npcs t join npcs n on t.id=n.id where role='start' and type='npc' and n.name_en is not null")}
questside={'horde':2,'alliance':1}
vendor=set(q('select npc,item from vendors'))
world=collections.defaultdict(list)
for item,n,name in q("select l.item,n.id,n.name_en from loot l join npcs n on n.id=l.id where l.type='npc' and n.name_en is not null and l.drops>0 and l.profession=0 order by l.drops desc"):
 if n in positions: world[item].append([8,name,positions[n][3],0,0,positions[n]])
def lua(v):
 if isinstance(v,list):return '{'+','.join(map(lua,v))+'}'
 if isinstance(v,dict):return '{'+','.join('['+str(k)+']='+lua(x) for k,x in v.items() if x)+'}'
 return 'nil' if v is None else json.dumps(v,ensure_ascii=False)
out=['-- Facts only. See docs/SOURCES.md','local _,F=...','F.gearFacts={']
count=collections.Counter()
for r in sorted(a['items']+b['items'],key=lambda x:x['id']):
 id=r['id'];t=r.get('type',0);s=r['scalingOptions'].get('0')
 if not t or not s or r.get('randomSuffixOptions') or r['quality']<2:continue
 slot=[0,1,2,3,15,5,9,10,6,7,8,11,13,16,18][t]
 if t==13 and r.get('handType')==3:slot=17
 st=s.get('stats',{})
 vals={j:st.get(str(k),0) for j,k in enumerate([0,1,2,3,13,14,999,27,22,18,17,25,26,23,4,5,15],1)}
 vals[8]+=st.get('28',0)
 if vals[17]==vals[6]:vals[17]=0
 dps=round((s.get('weaponDamageMin',0)+s.get('weaponDamageMax',0))/(2*(r.get('weaponSpeed') or 1)),3)
 if not any(vals.values()) and not dps:continue
 extra=[]
 for src in r.get('sources',[]):
  if 'quest' in src:
   u=src['quest'];qid=u.get('id');side=u.get('faction',0)
   if qid==1488 and id==6747:
    extra.append([3,'The Corrupter','Desolace',2,25,[1443,.526,.542,'Desolace'],1488,40,'Takata Steelblade',1484]);continue
   if qid not in quests or not u.get('name'):continue
   lv,mn,side2=quests[qid];side2=questside.get(side2,0)
   if side and side2 and side!=side2:continue
   npc,n=starts.get(qid,(None,None))
   extra.append([3,u['name'],areas.get(u.get('zoneId')),side or side2,mn,positions.get(npc),qid,lv,n])
  if 'soldBy' in src:
   u=src['soldBy'];n=u.get('npcId')
   if (n,id) in vendor and u.get('npcName') and len(extra)<5:
    extra.append([7,u['npcName'],areas.get(u.get('zoneId')),u.get('faction',0),0,positions.get(n)])
 if not r.get('sources') and id in world:extra+=world[id][:3]
 for e in extra:count[e[0]]+=1
 count['items']+=1
 out.append('['+str(id)+']='+lua([id,r['name'],slot,r.get('reqLvl',0),r.get('armorType',0),r.get('weaponType',0),r.get('rangedWeaponType',0),r.get('handType',0),r.get('classAllowlist'),r.get('factionRestriction',0),r['quality'],vals,dps,r.get('bindType')==2,extra or None,bool(r.get('itemEffects') or r.get('setId'))])+',')
out+=['}','F.entrances={']
pins={}
for _,name,z,x,y in q('select instance,name_en,zone,x,y from dungeon_entrances order by instance,zone,x,y'):
 if name and zones.get(z) and z not in (1414,1415) and x and y:
  pins.setdefault(name,set()).add((z,x,y,zones[z]))
for name,points in pins.items():
 if len(points)==1:out.append('['+lua(name)+']='+lua(list(next(iter(points))))+',')
out.append('}')
Path('GearFacts.lua').write_text('\n'.join(out)+'\n')
print(count)
