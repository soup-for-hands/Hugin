"""Run in FORGE with an unpacked WoWSims Forever source tree for the pinned commit in SOURCES.md."""
import json,re,hashlib,sys
from pathlib import Path
from collections import defaultdict
root=Path(sys.argv[1])
files=[root/'assets/database'/p for p in ['db.json','leftover_db.json']]
assert [hashlib.sha256(p.read_bytes()).hexdigest() for p in files]==['9dcfb10b3e358bc70d001a865b73e1ab9c671dce3757e7e61920952b8ee6e9fc','6b284cf9fa44afbc02c5e884f0b4bb7cd467465d403d43a03b9188f0a6c87e30']
a,b=[json.loads(p.read_bytes()) for p in files]
def lua(x):
 if isinstance(x,list):return '{'+','.join(map(lua,x))+'}'
 return 'nil' if x is None else json.dumps(x,ensure_ascii=False)
# Extract set ID, milestone and available spell ID only. No simulator logic.
threshold=defaultdict(dict)
for path in sorted((root/'sim').rglob('*sets*.go')):
 if path.name.endswith('_test.go'):continue
 src=path.read_text()
 for key,body in re.findall(r'NewParsedItemSet\((\d+),[^\n]*map\[int32\]\[\]int32\{(.*?)\n\s*\}\)',src,re.S):
  for n,spell in re.findall(r'^\s*(?://\s*)?(\d+):\s*\{(\d+)',body,re.M):
   threshold[int(key)][int(n)]=int(spell)
 for key,body in re.findall(r'NewItemSet\([^{}]*\{\s*ID:\s*(\d+),.*?Bonuses:\s*map\[int32\][^{]*\{(.*?)\n\t\},',src,re.S):
  for n,line in re.findall(r'^\t\t([1-9]):\s*(.*)$',body,re.M):
   m=re.search(r'MustFind\((\d+)\)',line)
   threshold[int(key)][int(n)]=int(m[1]) if m else 0
for x in a['setBonusProcRates']:
 threshold[x['setId']].setdefault(x['pieces'],0)
for n in (4,6):threshold[189][n]=0
sets={};weapons={};effects={};members={}
for r in b['items']+a['items']:
 i=r['id'];s=r.get('scalingOptions',{}).get('0',{})
 if r.get('setId'):
  k=r['setId'];members[i]=k
  sets[k]=[r['setName'],[[n,spell] for n,spell in sorted(threshold[k].items())]]
 if r.get('weaponSpeed') and s.get('weaponDamageMin') and s.get('weaponDamageMax'):
  weapons[i]=[r['weaponSpeed'],s['weaponDamageMin'],s['weaponDamageMax']]
 p=r.get('procRate',{})
 e=r.get('itemEffects') or [{}]
 if p or r.get('itemEffects'):
  name=re.sub(r'\s*\(\d+\)$','',e[0].get('buffName',''))
  effects[i]=[name,p.get('kind'),p.get('rate'),p.get('status'),p.get('icdMs'),bool(p.get('factor')),len(e)]
out=['-- Pinned WoWSims facts, see docs/SOURCES.md','local _,F=...']
for label,data in [('weaponInfo',weapons),('setFor',members),('setInfo',sets),('effectInfo',effects)]:
 out+=['F.'+label+'={']+['['+str(i)+']='+lua(v)+',' for i,v in sorted(data.items())]+['}']
 print(label,len(data))
print('sets with thresholds',sum(bool(v[1]) for v in sets.values()),sum(len(v[1]) for v in sets.values()))
Path('EquipmentData.lua').write_text('\n'.join(out)+'\n')
