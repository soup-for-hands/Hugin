"""From FORGE run python tools/locations.py dq.json data.db using the reviewed snapshots."""
import json,sqlite3,sys
from pathlib import Path
src,db=sys.argv[1:]
d=json.loads(Path(src).read_text())
c=sqlite3.connect(Path(db).absolute().as_uri()+'?mode=ro',uri=True)
def lua(x):
 if isinstance(x,list):return '{'+','.join(map(lua,x))+'}'
 if isinstance(x,dict):return '{'+','.join('['+lua(k)+']='+lua(v) for k,v in x.items())+'}'
 if x is None:return 'nil'
 if isinstance(x,str):x=' '.join(x.replace('|','').split())
 return json.dumps(x,ensure_ascii=False)
def name(t,i):
 return (d[t].get(str(i)) or ['#'+str(i)])[0]
zones=dict(c.execute("select id,name_en from zones where name_en is not null"))
def point(z,x,y):
 if z and x and y and 0<x<1 and 0<y<1 and z in zones:return [z,round(x,4),round(y,4),zones[z]]
goals={};ends={};entrances={}
for q,i,z,x,y in c.execute("select quest,objective,zone,x,y from quest_positions order by quest,objective,zone,x,y"):
 p=point(z,x,y)
 if p and str(q) in d['quests']:
  goals.setdefault(q,{}).setdefault((i,z),[]).append(p)
for q,n,m,z,x,y in c.execute("""select a.quest,n.id,n.name_en,p.zone,p.x,p.y from quest_npcs a join npcs n on n.id=a.id
 left join positions p on p.id=a.id and p.type='npc' where a.role='end' and a.type='npc' order by a.quest,n.id,p.zone"""):
 if str(q) not in d['quests']:continue
 title=d['npcs'].get(str(n),[m])[0]
 if title:ends.setdefault(q,{}).setdefault(n,[title,point(z,x,y)])
for title,z,x,y in c.execute("select name_en,zone,x,y from dungeon_entrances order by instance,zone"):
 p=point(z,x,y)
 if p:entrances.setdefault(title,[]).append(p)
# ClassCompass Forever dungeon page for Stormwind Stockade, Elwynn overview.
entrances['Stormwind Stockade']=[[1429,.198,.355,'Elwynn Forest']]
def fact(v):
 z=v.get('z') or v.get('inside')
 area=name('areas',z) if z else ''
 if area.startswith('#'):
  area=next((x['name'][0] for x in d['info'].values() if z in x.get('areas',[])), 'Location unknown')
 mid=d['zones'].get(str(z),{}).get('map')
 p=point(mid,v['x']/100,v['y']/100) if mid and v.get('x') and v.get('y') else None
 label=next((name(t,v[a]) for a,t in [('npc','npcs'),('obj','objects'),('item','items')] if a in v),'')
 for k,t in [('from','npcs'),('fromObj','objects')]:
  if k in v:label+=' from '+name(t,v[k])
 if not p:label+='  '+('Inside ' if v.get('inside') else '')+area
 return [label.strip(),p]
routes={}
for key,q in d['quests'].items():
 i=int(key);g=q.get('g',{});z=g.get('z');x=g.get('x');y=g.get('y')
 who=next((name(t,g[a]) for a,t in [('npc','npcs'),('obj','objects'),('item','items')] if a in g),'Unknown')
 if 'from' in g:who+=' from '+name('npcs',g['from'])
 if 'fromObj' in g:who+=' from '+name('objects',g['fromObj'])
 area=name('areas',z) if z else 'Location unknown'
 if area.startswith('#'):
  area=next((v['name'][0] for v in d['info'].values() if z in v.get('areas',[])), 'Location unknown')
 mid=d['zones'].get(str(z),{}).get('map')
 pos=None
 if x and y:
  area+=f'  {x:.1f}, {y:.1f}'
  if mid and not g.get('inside'):pos=point(mid,x/100,y/100)
 if g.get('inside'):area+=' (inside)'
 pts=[]
 for (j,zone),points in goals.get(i,{}).items():
  pts.append([j,points[len(points)//2]])
 turn=[]
 for n,(title,pt) in ends.get(i,{}).items():
  turn.append([title,pos if n==g.get('npc') and pos else pt])
 facts=d['route'].get(key,{})
 if 'f' in facts:turn=[fact(facts['f'])]
 target=fact(facts['o']) if 'o' in facts else None
 routes[i]=[q['n'][0],q.get('l'),who,area,pos,q.get('pre',q.get('all',[])),bool(q.get('all')),pts,turn,q.get('s'),q.get('c'),q.get('r'),q.get('w'),target]
for i,n in d['qnames'].items():
 routes.setdefault(int(i),[n[0],None,'Unknown','Location unknown',None,[],False,[],[]])
lines=['-- Derived locations and prerequisite IDs. See docs/SOURCES.md.','local _,F=...','F.routes={']
for i,r in routes.items():lines.append(' ['+str(i)+']='+lua(r)+',')
lines+=['}','F.doors='+lua(entrances)]
Path('Locations.lua').write_text('\n'.join(lines)+'\n')
for ids in [set(sum(d['dungeons'].values(),[])),set(map(int,d['quests']))]:
 print('target area or point',sum(bool(routes[i][13]) for i in ids),'point',sum(bool(routes[i][13] and routes[i][13][1]) for i in ids));print(len(ids),*[sum(bool(routes[i][j]) for i in ids) for j in [4,5,7,8]])
print('missing',set(j for r in routes.values() for j in r[5])-routes.keys())
