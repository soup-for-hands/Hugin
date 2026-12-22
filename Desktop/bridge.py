"""Läser endast FORGE2-poster från klientens General.log."""
import hashlib
import json
import re
import sqlite3
import time
import urllib.request

RECORD = re.compile(rb"(?:^|\s|\])FORGE2 (\d{10}) (\d{1,9}) (\d{1,3})/(\d{1,3}) ([a-f0-9]{2,720})\s*$")
LIMIT = 8 << 20


class Reader:
    def __init__(self):
        self.offset = 0
        self.anchor = self.tail = b""
        self.key = None
        self.packet = None
        self.characters = {}

    def line(self, line):
        if b"FORGE2 " not in line:
            return
        match = RECORD.search(line)
        if not match:
            return
        stamp, seq, part, total = map(int, match.groups()[:4])
        if not 1 <= part <= total <= 256 or stamp > time.time() + 60:
            return
        key = (stamp, seq, total)
        if part == 1:
            self.key, self.next, self.data = key, 1, bytearray()
        if self.key != key or part != self.next:
            return
        try:
            self.data.extend(bytes.fromhex(match[5].decode()))
            self.next += 1
            if part != total:
                return
            x = json.loads(self.data.decode("utf-8"))
            if not isinstance(x, dict) or not isinstance(x.get("name"), str) or not x["name"]:
                return
            if any(type(x.get(k)) is not int or x[k] < 0 for k in ("money", "level")) or not x["level"]:
                return
            for field in ("skills", "bags", "gear", "bank", "talents", "trades", "receipts"):
                if x.get(field) is not None and (not isinstance(x[field], list) or
                        not all(isinstance(row, dict) for row in x[field])):
                    return
            x.update(stamp=stamp, seq=seq)
            json.dumps(x, allow_nan=False)
            self.packet = x
            identity_key=identity(x)
            self.characters[identity_key]=merge_snapshot(self.characters.get(identity_key,{}),x)
        except (ValueError, RecursionError):
            self.key = None

    def poll(self, path):
        with path.open("rb") as f:
            size = f.seek(0, 2)
            f.seek(self.offset - len(self.anchor))
            if size < self.offset or f.read(len(self.anchor)) != self.anchor:
                self.__init__()
            if not self.offset:
                self.offset = max(0, size - LIMIT)
            f.seek(self.offset)
            data = f.read(LIMIT).rstrip(b"\0")
        self.offset += len(data)
        self.anchor = (self.anchor + data)[-128:]
        lines = (self.tail + data).split(b"\n")
        self.tail = lines.pop()
        if len(self.tail) > 8192:
            self.tail = b""
        for line in lines:
            self.line(line)
        return self.packet


def identity(x):
    return x.get("guid") or "|".join(str(x.get(k,"")) for k in ("realm","name","class"))

def merge_snapshot(old,x):
    if x["stamp"]<old.get("stamp",0):return old
    x=dict(x)
    if isinstance(x.get("bank"),list):x["bankStamp"]=x.get("bankStamp",x["stamp"])
    elif isinstance(old.get("bank"),list):x["bank"]=old["bank"];x["bankStamp"]=old.get("bankStamp",old["stamp"])
    for field in ("talents","trades","receipts"):
        if x.get(field) is None and old.get(field) is not None:x[field]=old[field]
    return x

def remember(cache, packets):
    path=cache.with_name("characters.json")
    try:
        previous=json.loads(path.read_text("utf-8"))
        if not isinstance(previous,dict):previous={}
    except (OSError,ValueError):previous={}
    for x in packets:
        key=identity(x)
        old=previous.get(key,{})
        if x["stamp"]>=old.get("stamp",0):
            if x.get("guid"):
                legacy=dict(x);legacy.pop("guid",None);legacy.pop("realm",None)
                previous.pop(identity(legacy),None)
            previous[key]=merge_snapshot(old,x)
    tmp=path.with_suffix(".tmp")
    tmp.write_text(json.dumps(previous),encoding="utf-8")
    tmp.replace(path)

def watch(path, state, cache=None):
    reader = Reader()
    last = None
    if cache:
        try:
            saved=json.loads(cache.read_text("utf-8"))
            if isinstance(saved,dict) and type(saved.get("stamp")) is int and saved["stamp"]<=time.time()+60 and saved.get("name"):
                last=saved
                remember(cache,[saved])
        except (ValueError,OSError):
            pass
    while True:
        try:
            fresh=reader.poll(path)
            if fresh and fresh is not last and (not last or fresh["stamp"]>=last["stamp"]):
                last=fresh
                if cache:
                    tmp=cache.with_suffix(".tmp")
                    tmp.write_text(json.dumps(last),encoding="utf-8")
                    tmp.replace(cache)
                if cache and reader.characters:remember(cache,reader.characters.values());reader.characters.clear()
        except OSError:
            pass
        state.update(character=last,log="Waiting for /fg sync auto" if not last else "Snapshot received")
        time.sleep(1)

# Lokal guidekatalog. Ingen fjärrkörning av Lua.

SOURCE = "https://foreverdb.net/"
MANIFEST = SOURCE + "downloads/addon-manifest.json"
FILES = ("Talents.lua", "Spells.lua", "Rotations.lua")
TOKEN = re.compile(r'\s+|--[^\n]*|"(?:\\.|[^"\\])*"|[A-Za-z_]\w*|-?\d+(?:\.\d+)?|[{}\[\],=;]')
def parse_table(source, refs=None):
    """Läs en strikt delmängd av Lua-tabeller, utan Lua-tolk."""
    refs = refs or {}
    pos = 0
    tokens = []
    while pos < len(source):
        m = TOKEN.match(source, pos)
        if not m:
            raise ValueError("Unsupported guide syntax")
        t = m.group()
        pos = m.end()
        if not t.isspace() and not t.startswith("--"):
            tokens.append(t)
    i = 0
    def pop(expected=None):
        nonlocal i
        if i >= len(tokens): raise ValueError("Truncated table")
        v = tokens[i]; i += 1
        if expected is not None and v != expected: raise ValueError("Invalid table")
        return v
    def val(depth=0):
        if depth > 30: raise ValueError("Table nesting")
        t = pop()
        if t == "{":
            seq, keys = [], {}
            while i < len(tokens) and tokens[i] != "}":
                if tokens[i] == "[":
                    pop(); k = val(depth+1); pop("]"); pop("="); keys[k] = val(depth+1)
                elif i+1 < len(tokens) and tokens[i+1] == "=":
                    k = pop(); pop("="); keys[k] = val(depth+1)
                else: seq.append(val(depth+1))
                if tokens[i] in (",",";"): pop()
                elif tokens[i] != "}": raise ValueError("Invalid separator")
            pop("}")
            if keys and seq: raise ValueError("Mixed table")
            return keys or seq
        if t.startswith('"'): return json.loads(t)
        if t in ("true","false","nil"): return {"true":True,"false":False,"nil":None}[t]
        if t[0].isdigit() or t[0]=="-": return float(t) if "." in t else int(t)
        if t in refs:
            pop("["); k=val(depth+1);pop("]")
            return refs[t][k-1]
        raise ValueError("Unsupported Lua expression")
    out = val()
    if i != len(tokens): raise ValueError("Trailing input")
    return out

def assignment(source, name):
    # De distribuerade filerna använder en tabell per tilldelning.
    m = re.search(r"(?m)^(?:local )?"+re.escape(name)+r"\s*=\s*(\{)", source)
    if not m: raise ValueError("Missing "+name)
    start=m.start(1);depth=0
    for t in re.finditer(r'"(?:\\.|[^"\\])*"|--[^\n]*|[{}]',source[start:]):
        if t.group()=="{":depth+=1
        elif t.group()=="}":
            depth-=1
            if depth==0:return source[start:start+t.end()]
    raise ValueError("Unclosed table")

def parse_guides(files):
    trees=parse_table(assignment(files["Talents.lua"],"ns.talentTrees"))
    layouts=parse_table(assignment(files["Talents.lua"],"ns.talentLayout"))
    builds=parse_table(assignment(files["Spells.lua"],"ns.builds"))
    rot=files["Rotations.lua"]
    refs={k:parse_table(assignment(rot,k)) for k in ("T","I")}
    rotations=parse_table(assignment(rot,"ForeverDB_Rotations"),refs)
    if len(trees)!=9 or set(trees)!=set(builds) or set(trees)!=set(rotations):raise ValueError("Incomplete class coverage")
    result=[];invalid=0
    for cls, specs in builds.items():
        for spec, entries in specs.items():
            cards=next((x["cards"] for x in rotations[cls]["specs"] if x["name"]==spec),[])
            good=[]
            for b in entries:
                key, raw=b["code"].split(".")
                parts=raw.split("-")
                if key!=layouts[cls] or len(parts)>3 or sum(int(c) for c in raw if c.isdigit())!=b["lv"]-9:
                    invalid+=1;continue
                picks=[];ok=True
                for tree,digits in zip(trees[cls],parts):
                    targets=[int(c) for c in digits]
                    talents=tree["talents"]
                    if len(targets)>len(talents) or any(v>talents[i][3] for i,v in enumerate(targets)):
                        ok=False;break
                    cur=[0]*len(talents)
                    for _ in range(sum(targets)):
                        for i,v in enumerate(targets):
                            t=talents[i]
                            if cur[i]>=v or sum(c for j,c in enumerate(cur) if talents[j][1]<=t[7])<t[6]:continue
                            if t[8] and not any(cur[j-1]==talents[j-1][3] for j in t[8]):continue
                            if not all(cur[j-1]==talents[j-1][3] for j in t[9]):continue
                            cur[i]+=1;picks.append({"tree":tree["name"],"talent":t[0],"rank":cur[i],"node":t[4]});break
                        else:ok=False;break
                    if not ok:break
                if ok:good.append(dict(b,picks=picks))
                else:invalid+=1
            result.append(dict(id=cls.lower()+":"+spec.lower(),name=cls.title()+" · "+spec,
                               cls=cls,spec=spec,builds=good,cards=cards))
    if len(result)!=27 or any(not x["builds"] or not x["cards"] for x in result):raise ValueError("Missing guides "+str([(x["id"],len(x["builds"]),len(x["cards"])) for x in result if not x["builds"] or not x["cards"]]))
    return result,invalid

def fetch(url, limit):
    with urllib.request.urlopen(urllib.request.Request(url,headers={"User-Agent":"Hugin Desktop (guide data)"}),timeout=30) as f:
        if not f.geturl().startswith(SOURCE):raise ValueError("Unexpected data host")
        b=f.read(limit+1)
        if len(b)>limit:raise ValueError("Data limit")
        return b

def refresh(path, get=fetch):
    m=json.loads(get(MANIFEST,1<<20))
    version=m["data"]["version"]
    with sqlite3.connect(path) as db:
        prev=db.execute("SELECT v FROM meta WHERE k='guide_version'").fetchone()
        if prev and prev[0]==version:return version
    entries={e["path"]:e for e in m["data"]["files"]}
    files={}
    for name in FILES:
        e=entries["Data/"+name];url=e["url"]
        if not re.fullmatch(r"downloads/addon-data/"+re.escape(name)+r"\?v=[0-9a-f]+",url):raise ValueError("Unexpected URL")
        b=get(SOURCE+url,3<<20)
        if len(b)!=e["bytes"] or hashlib.sha256(b).hexdigest()!=e["sha256"]:raise ValueError("Guide checksum")
        files[name]=b.decode("utf-8")
    rows,invalid=parse_guides(files)
    with sqlite3.connect(path,timeout=15) as db:
        db.execute("DELETE FROM guides")
        db.executemany("INSERT INTO guides VALUES(?,?,?)",[(r["id"],r["name"],json.dumps(r,ensure_ascii=False)) for r in rows])
        db.executemany("INSERT OR REPLACE INTO meta VALUES(?,?)",[("guide_version",version),("guide_invalid",str(invalid))])
    return version

def init(path):
    with sqlite3.connect(path) as db:
        db.executescript("""CREATE TABLE IF NOT EXISTS guides(id TEXT PRIMARY KEY,name TEXT,detail TEXT);
        CREATE TABLE IF NOT EXISTS pins(kind TEXT,id TEXT,name TEXT,PRIMARY KEY(kind,id));
        CREATE TABLE IF NOT EXISTS watch_hour(market TEXT,id INTEGER,stamp INTEGER,low INTEGER,median INTEGER,qty INTEGER,PRIMARY KEY(market,id,stamp));
        CREATE TABLE IF NOT EXISTS watch_check(market TEXT,id INTEGER,checked INTEGER,PRIMARY KEY(market,id));
        CREATE TABLE IF NOT EXISTS price_rules(market TEXT,id INTEGER,below INTEGER,above INTEGER,created INTEGER,PRIMARY KEY(market,id));
        CREATE TABLE IF NOT EXISTS price_alerts(market TEXT,id INTEGER,stamp INTEGER,direction TEXT,target INTEGER,price INTEGER,PRIMARY KEY(market,id,stamp,direction,target));
        """)

def catalog(path,q):
    with sqlite3.connect(path,timeout=15) as db:
        db.row_factory=sqlite3.Row
        rows=[dict(r) for r in db.execute("SELECT id,name FROM guides WHERE instr(lower(name),lower(?))>0 ORDER BY name",(q,))]
        meta={k:v for k,v in db.execute("SELECT k,v FROM meta WHERE k LIKE 'guide_%'")}
        return dict(rows=rows,meta=meta)

def guide(path,id):
    with sqlite3.connect(path) as db:
        row=db.execute("SELECT detail FROM guides WHERE id=?",(id,)).fetchone()
        return json.loads(row[0]) if row else None

def search(path,q,market):
    with sqlite3.connect(path) as db:
        db.row_factory=sqlite3.Row
        return [dict(r) for r in db.execute("""SELECT kind,cast(id AS TEXT) id,name FROM knowledge WHERE instr(lower(name),lower(?))>0 OR cast(id AS TEXT)=?
        UNION ALL SELECT 'guide',id,name FROM guides WHERE instr(lower(name),lower(?))>0
        UNION ALL SELECT 'market',cast(id AS TEXT),name FROM quote WHERE market=? AND (instr(lower(name),lower(?))>0 OR cast(id AS TEXT)=?) LIMIT 100""",(q,q,q,market or "",q,q))]

def pins(path):
    with sqlite3.connect(path) as db:
        return [{"kind":k,"id":i,"name":n} for k,i,n in db.execute("SELECT kind,id,name FROM pins ORDER BY name")]

def pin(path,d):
    k,i,n=d["kind"],d["id"],d["name"]
    if k not in ("guide","item","market","npc","quest","recipe") or not all(isinstance(v,str) and 0<len(v)<=200 for v in (i,n)):raise ValueError("Invalid pin")
    with sqlite3.connect(path) as db:
        if d.get("remove"):db.execute("DELETE FROM pins WHERE kind=? AND id=?",(k,i))
        else:db.execute("INSERT OR REPLACE INTO pins VALUES(?,?,?)",(k,i,n))

def account(folder,path,market):
    try:
        rows=json.loads((folder/"characters.json").read_text("utf-8"))
        if not isinstance(rows,dict):rows={}
    except (OSError,ValueError):rows={}
    with sqlite3.connect(path) as db:
        quotes={i:(low,stamp) for i,low,stamp in db.execute("SELECT id,low,stamp FROM quote WHERE market=?",(market,))}
    entries=sorted(rows.values(),key=lambda x:-x["stamp"])
    for x in entries:
        x["bagAskValue"]=None
        m=x.get("market") or {}
        if m.get("status")=="Match" and m.get("region")=="EU" and m.get("rules")=="PvP" and m.get("side")=="Horde" and market=="umbral:eu:113" and isinstance(x.get("bags"),list):
            fresh={i:p for i,(p,t) in quotes.items() if time.time()-t<=7200}
            if fresh:x["bagAskValue"]=sum(fresh.get(a.get("id"),0)*a.get("count",0) for a in x["bags"])
    return entries

def backup(path,folder):
    import shutil
    stamp=time.strftime("%Y%m%d-%H%M%S")
    target=folder/"backups"/stamp
    target.mkdir(parents=True,exist_ok=True)
    with sqlite3.connect(path) as source, sqlite3.connect(target/"market.sqlite3") as dest:
        source.backup(dest)
    for name in ("characters.json","character.json","game.txt","icons.enabled"):
        f=folder/name
        if f.is_file():shutil.copy2(f,target/name)
    # Behåll sju lokala kopior.
    for stale in sorted(target.parent.iterdir(),reverse=True)[7:]:
        if stale.is_dir() and re.fullmatch(r"\d{8}-\d{6}",stale.name):shutil.rmtree(stale)
    return target

def market_news(path,market):
    """Jämför senaste slutförda dagarna. Inga påhittade timpriser eller försäljningar."""
    report=[]
    with sqlite3.connect(path) as db:
        if not market:
            row=db.execute("SELECT market FROM snapshots ORDER BY stamp DESC LIMIT 1").fetchone()
            market=row[0] if row else ""
        for id,name in db.execute("SELECT id,name FROM pins WHERE kind='market' AND length(id)<12"):
            if not id.isdigit():continue
            history=db.execute("SELECT day,average FROM reference WHERE market=? AND id=? AND day>=? ORDER BY day",(market,int(id),int(time.time())-7*86400)).fetchall()
            if len(history)<2 or not history[0][1]:continue
            change=round((history[-1][1]/history[0][1]-1)*100,1)
            if abs(change)>=10:report.append(dict(id=int(id),name=name,change=change,first=history[0][0],last=history[-1][0]))
    return sorted(report,key=lambda r:-abs(r["change"]))

def backup_names(folder):
    root=folder/"backups"
    return sorted([p.name for p in root.glob("*") if p.is_dir() and not p.is_symlink() and re.fullmatch(r"\d{8}-\d{6}",p.name) and (p/"market.sqlite3").is_file()],reverse=True)

def request_restore(folder,name):
    if name not in backup_names(folder):raise ValueError("Invalid backup")
    pending=folder/"restore.pending"
    tmp=pending.with_suffix(".tmp")
    tmp.write_text(name,encoding="utf-8");tmp.replace(pending)

def restore_pending(folder):
    """Återställ endast vid nästa start, innan någon tråd öppnar databasen."""
    import shutil
    pending=folder/"restore.pending"
    if not pending.exists():return None
    name=pending.read_text("utf-8")
    if name not in backup_names(folder):raise ValueError("Invalid restore request")
    source=folder/"backups"/name
    path=folder/"market.sqlite3"
    files=("market.sqlite3","character.json","characters.json","icons.enabled")
    with sqlite3.connect(source/"market.sqlite3") as db:
        if db.execute("PRAGMA quick_check").fetchone()[0]!="ok":raise ValueError("Invalid SQLite backup")
        if not db.execute("SELECT 1 FROM sqlite_master WHERE name='meta'").fetchone():raise ValueError("Unknown schema")
    for f in ("character.json","characters.json"):
        if (source/f).exists() and not isinstance(json.loads((source/f).read_text("utf-8")),dict):raise ValueError("Invalid character backup")
    # Säkerhetskopiera nuvarande tillstånd separat, utan att rotera bort vald backup.
    safe=folder/("before-restore-"+time.strftime("%Y%m%d-%H%M%S"))
    safe.mkdir(exist_ok=True)
    if path.exists():
        with sqlite3.connect(path) as old,sqlite3.connect(safe/path.name) as dst:old.backup(dst)
    for f in files[1:]:
        if (folder/f).exists():shutil.copy2(folder/f,safe/f)
    def replace(src,f):
        if (src/f).is_file():
            tmp=folder/(f+".restore-tmp")
            shutil.copy2(src/f,tmp);tmp.replace(folder/f)
        else:(folder/f).unlink(missing_ok=True)
    try:
        # Frånkopplad SQLite, kopian skapades med backup-API.
        for suffix in ("-wal","-shm","-journal"):(folder/(path.name+suffix)).unlink(missing_ok=True)
        for f in files:replace(source,f)
    except OSError:
        for f in files:replace(safe,f)
        raise
    pending.unlink()
    return name

def set_rule(path,d):
    item=d["id"]; market=d["market"]; low=d.get("below"); high=d.get("above")
    if type(item) is not int or item<=0 or not re.fullmatch(r"umbral:(eu|us):\d+",market):raise ValueError("Invalid market rule")
    for v in (low,high):
        if v is not None and (type(v) is not int or not 1<=v<=10**12):raise ValueError("Invalid target")
    if low and high and low>=high:raise ValueError("Buy target must be below sell target")
    with sqlite3.connect(path) as db:
        if low is None and high is None:db.execute("DELETE FROM price_rules WHERE market=? AND id=?",(market,item))
        else:db.execute("INSERT OR REPLACE INTO price_rules VALUES(?,?,?,?,?)",(market,item,low,high,int(time.time())))

def get_rule(path,market,item):
    with sqlite3.connect(path) as db:
        r=db.execute("SELECT below,above FROM price_rules WHERE market=? AND id=?",(market,item)).fetchone()
        return dict(below=r[0],above=r[1]) if r else None

def eval_price_rules(path,market):
    """Prisgränser avser lägsta listade styckpris, aldrig bekräftade avslut."""
    with sqlite3.connect(path,timeout=15) as db:
        for i,below,above,created in db.execute("SELECT id,below,above,created FROM price_rules WHERE market=?",(market,)):
            points=db.execute("SELECT stamp,low FROM watch_hour WHERE market=? AND id=? AND stamp>=? ORDER BY stamp",(market,i,created-3600)).fetchall()
            last=db.execute("SELECT stamp,low FROM quote WHERE market=? AND id=?",(market,i)).fetchone()
            if last and last[0]>=created and (not points or last[0]>points[-1][0]):
                points.append(last)
                q=db.execute("SELECT reference,qty FROM quote WHERE market=? AND id=?",(market,i)).fetchone()
                db.execute("INSERT OR IGNORE INTO watch_hour VALUES(?,?,?,?,?,?)",(market,i,last[0],last[1],q[0] or last[1],q[1]))
            for direction,target in (("below",below),("above",above)):
                if target is None:continue
                previous=False
                for stamp,price in points:
                    met=price<=target if direction=="below" else price>=target
                    if met and not previous and stamp>=created:
                        db.execute("INSERT OR IGNORE INTO price_alerts VALUES(?,?,?,?,?,?)",(market,i,stamp,direction,target,price))
                    previous=met

def alerts(path,market):
    with sqlite3.connect(path) as db:
        db.row_factory=sqlite3.Row
        return [dict(r) for r in db.execute("""SELECT a.*,coalesce(p.name,q.name,'Item #'||a.id) name FROM price_alerts a
            LEFT JOIN pins p ON p.kind='market' AND p.id=cast(a.id AS TEXT)
            LEFT JOIN quote q ON q.market=a.market AND q.id=a.id
            WHERE a.market=? ORDER BY a.stamp DESC LIMIT 50""",(market,))]
