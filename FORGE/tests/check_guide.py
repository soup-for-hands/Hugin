"""Maintainer tool. Compare a saved HTML copy of the Blacksmithing guide to the pack.
No network, no automatic edits. Requires lupa. A changed layout also requires review.
"""
import re,sys,html
from pathlib import Path
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
f=lua.table()
lua.execute(Path('Data.lua').read_text(),'FORGE',f)
def audit(source):
    text=html.unescape(re.sub('<[^>]*>','',source))
    text=' '.join(text.split())
    issues=[]
    for i in range(1,15):
        a,b,count,item,label,mats,_=[f.route[i][k] for k in range(1,8)]
        phrase=f'{a}-{b} {count}x {label} - '
        if phrase not in text:
            issues.append(f'{label} [{a}-{b}] stage or layout changed')
            continue
        row=text.split(phrase,1)[1]
        pairs=[str(count*n)+' '+f.materials[id] for id,n in mats.items()]
        import itertools
        if not any(row.startswith(', '.join(p)) and row[len(', '.join(p)):][:1] in ('',' ','.') for p in itertools.permutations(pairs)):
            issues.append(f'{label} [{a}-{b}] review inputs')
    return issues
if __name__=='__main__':
    source=Path(sys.argv[1]).read_text(encoding='utf-8')
    issues=audit(source)
    if issues:
        print(*issues,sep='\n')
        sys.exit(1)
    print(f'14 introductory guide rows match. This does not verify game hotfixes or output IDs.')
