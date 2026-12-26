"""Läser endast FORGE2-poster från klientens General.log."""
import hashlib
import io
import math
import zipfile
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
        self.flight = None
        self.overlay_commands = []

    def line(self, line):
        if b"HUGIN_OVERLAY " in line:
            event=re.search(rb"(?:^|\s|\])HUGIN_OVERLAY (\d{10}) (open|hide|(?:land-|top-)?(?:on|off)|compact|standard|large)\s*$",line)
            if event:
                self.overlay_commands.append((int(event[1]),event[2].decode("ascii")))
                self.overlay_commands=self.overlay_commands[-8:]
            return
        if b"HUGIN_FLIGHT " in line:
            event = re.search(rb"(?:^|\s|\])HUGIN_FLIGHT (\d{10}) ([01])\s*$", line)
            if event:
                self.flight = (int(event[1]), event[2] == b"1")
            return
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
            for field in ("skills", "bags", "gear", "bank", "talents", "trades", "receipts", "stats"):
                if x.get(field) is not None and (not isinstance(x[field], list) or
                        not all(isinstance(row, dict) for row in x[field])):
                    return
            if x.get("stats") is not None:
                rows=x["stats"]
                keys={"strength","agility","stamina","intellect","spirit","health","power","armor",
                      "attackPower","crit","dodge","parry","block"}
                if len(rows)>len(keys) or any(not isinstance(row.get("key"),str) or row["key"] not in keys or
                        type(row.get("value")) not in (int,float) or
                        not -1e10<row["value"]<1e10 for row in rows):
                    x["stats"]=None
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
            dbpath=cache.with_name("market.sqlite3")
            if dbpath.is_file():
                try:archive_packet(dbpath,x)
                except (sqlite3.Error,ValueError,TypeError,KeyError):pass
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
    primed=False
    while True:
        try:
            fresh=reader.poll(path)
            commands,reader.overlay_commands=reader.overlay_commands,[]
            if primed and hasattr(state,"overlay"):
                for stamp,action in commands:
                    if state.overlay.started<=stamp and -2<=time.time()-stamp<=8:
                        state.overlay.request(action)
            if reader.flight and hasattr(state,"overlay"):
                state.overlay.flight(*reader.flight)
                reader.flight = None
            if fresh and fresh is not last and (not last or fresh["stamp"]>=last["stamp"]):
                last=fresh
                if cache:
                    tmp=cache.with_suffix(".tmp")
                    tmp.write_text(json.dumps(last),encoding="utf-8")
                    tmp.replace(cache)
                if cache and reader.characters:remember(cache,reader.characters.values());reader.characters.clear()
        except OSError:
            pass
        primed=True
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
        db.execute("DELETE FROM guides WHERE id NOT LIKE 'profession:%' AND id NOT LIKE 'dungeon:%'")
        db.executemany("INSERT INTO guides VALUES(?,?,?)",[(r["id"],r["name"],json.dumps(r,ensure_ascii=False)) for r in rows])
        db.executemany("INSERT OR REPLACE INTO meta VALUES(?,?)",[("guide_version",version),("guide_invalid",str(invalid))])
    return version

# Hjälpardata hämtas ur det fria addonpaketet; inga skript installeras eller körs.
HELPER_FILES = ("Professions.lua", "ProfGuides.lua", "Dungeons.lua")

def embedded_table(source, name):
    m=re.search(re.escape(name)+r"\s*=\s*\[=\[return (.*?)\]=\]",source,re.S)
    if not m:raise ValueError("Missing embedded table: "+name)
    return parse_table(m.group(1))

def named_tables(source, name):
    m=re.search(re.escape(name)+r"\s*=\s*\{(.*?)\n\}",source,re.S)
    if not m:raise ValueError("Missing table collection: "+name)
    return {k:parse_table(v) for k,v in re.findall(r'\["([^"\n]+)"\]=\[=\[return (.*?)\]=\]',m.group(1),re.S)}

def parse_helper(files):
    source=files["Professions.lua"]
    meta=parse_table(assignment(source,"ns.profs"))
    routes=named_tables(source,"ns.profSrc")
    zones=parse_table(assignment(source,"ns.profZones"))
    items=embedded_table(source,"ns.profItemSrc")
    npcs=embedded_table(source,"ns.profNpcSrc")
    tips=named_tables(files["ProfGuides.lua"],"ns.profGuideSrc").get("gather",{})
    if len(meta)!=12 or set(meta)!=set(routes):raise ValueError("Incomplete profession data")
    result=[]
    def npc(id):
        n=npcs.get(id)
        if not n:return dict(id=id,name="NPC #"+str(id))
        return dict(id=id,name=n[0],title=n[1],side=n[2],zone=zones.get(n[3],""),x=n[4],y=n[5],seen=bool(n[6]))
    def learn(l):
        out={"how":l.get("how",""),"cost":l.get("cost"),"book":l.get("book"),"quest":l.get("q"),"drops":l.get("d"),"seen":l.get("fv",[]),"trainers":[npc(i) for i in l.get("tr",[])]}
        out["vendors"]=[dict(npc(v[0]),limited=bool(v[1]),cost=v[2]) for v in l.get("v",[])]
        return out
    for slug,m in meta.items():
        r=routes[slug];out=dict(id="profession:"+slug,name=m["n"],kind="profession",mode=m["kind"],skillLine=m["line"],ranks=[])
        for rank in r["ranks"]:
            out["ranks"].append(dict(rank,trainers={f:[npc(i) for i in (rank.get("tr") or {}).get(f,[])] for f in ("a","h")}))
        if m["kind"]=="craft":
            out["routes"]={}
            for faction in ("a","h"):
                steps=[]
                for step in r[faction]["steps"]:
                    if not (1<=step["a"]<step["b"]<=300 and step["y"]<step["g"] and step["b"]<=step["g"] and step["o"]<=step["a"]):raise ValueError("Invalid recipe range")
                    materials=[]
                    for i,n in step["r"]:
                        if not (type(i) is int and i>0 and type(n) is int and 0<n<=1000):raise ValueError("Invalid reagent")
                        materials.append(dict(id=i,count=n,name=items.get(i,["Item #"+str(i)])[0]))
                    steps.append(dict(step,materials=materials,learn=learn(step.get("L",{}))))
                if not steps or steps[0]["a"]!=1 or any(a["b"]!=b["a"] for a,b in zip(steps,steps[1:])):raise ValueError("Incomplete recipe route")
                out["routes"][faction]=steps
        else:
            out["zones"]=[dict(start=a,end=b,zones=[zones.get(i,"Map #"+str(i)) for i,_ in maps]) for a,b,maps in r["best"]]
            out["tips"]=tips.get(slug,{}).get("tips",[])
        result.append(out)
    instances=parse_table(assignment(files["Dungeons.lua"],"ns.dungeons"))
    if len(instances)<30:raise ValueError("Incomplete dungeon data")
    for id,r in instances.items():
        if not isinstance(r.get("n"),str):raise ValueError("Invalid instance")
        # Bevara källmarkering för loot; inga antaganden om dropchans, utrustning eller strategier.
        result.append(dict(id="dungeon:"+str(id),name=r["n"],kind="dungeon",mode=r.get("kind"),levels=r.get("lv"),levelSource=r.get("lvSrc"),size=r.get("size"),zone=r.get("zone"),entrances=r.get("ent",[]),bosses=r.get("bosses",[]),loot=r.get("loot",[])))
    return result

def refresh_helper(path,get=fetch):
    m=json.loads(get(MANIFEST,1<<20))["addon"]
    version=m["version"];digest=m["sha256"]
    if not re.fullmatch(r"[0-9a-f]{64}",digest) or not re.fullmatch(r"downloads/ForeverDB\.zip\?v=[0-9a-f]+",m["url"]):raise ValueError("Unexpected helper manifest")
    with sqlite3.connect(path) as db:
        prev=db.execute("SELECT v FROM meta WHERE k='guide_helper_digest'").fetchone()
        if prev and prev[0]==digest:return version
    raw=get(SOURCE+m["url"],20<<20)
    if len(raw)!=m["bytes"] or hashlib.sha256(raw).hexdigest()!=digest:raise ValueError("Helper checksum")
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        def read(name):
            i=z.getinfo("ForeverDB_Helper/"+name)
            if i.file_size>3<<20:raise ValueError("Helper file limit")
            return z.read(i).decode("utf-8")
        files={name:read("Data/"+name) for name in HELPER_FILES}
        notice=read("NOTICE.txt")
        license=read("LICENSE.txt")
    rows=parse_helper(files)
    with sqlite3.connect(path,timeout=15) as db:
        db.execute("DELETE FROM guides WHERE id LIKE 'profession:%' OR id LIKE 'dungeon:%'")
        db.executemany("INSERT INTO guides VALUES(?,?,?)",[(r["id"],r["name"],json.dumps(r,ensure_ascii=False)) for r in rows])
        db.executemany("INSERT OR REPLACE INTO meta VALUES(?,?)",[("guide_helper_version",version),("guide_helper_digest",digest),("helper_notice",notice),("helper_license",license)])
    return version

def profession_plan(path,d,character,market,now):
    x=character or {};skill=next((r for r in x.get("skills") or [] if r.get("name","").casefold()==d["name"].casefold()),None)
    side=(x.get("market") or {}).get("side")
    faction={"Horde":"h","Alliance":"a"}.get(side)
    out=dict(character=x.get("name"),stamp=x.get("stamp"),skill=skill,faction=faction)
    if not skill or type(skill.get("rank")) is not int or skill["rank"]<1:return out
    rank=skill["rank"];cap=skill.get("cap") or 0
    if cap and rank>=cap:
        out["training"]=next((r for r in d["ranks"] if r["max"]>cap),None)
        out["atCap"]=True;return out
    if d["mode"]!="craft":
        out["gather"]=next((r for r in d["zones"] if r["start"]<=rank<r["end"]),None);return out
    if not faction:return out
    step=next((r for r in d["routes"][faction] if r["a"]<=rank<r["b"]),None)
    if not step:return out
    target=min(step["b"],cap) if cap else step["b"]
    # Samma sannolikhetsantagande som upstream; inte garanterat antal hantverk.
    crafts=math.ceil(sum(1 if n<step["y"] else (step["g"]-step["y"])/(step["g"]-n) for n in range(rank,target)))
    out.update(step=step,target=target,crafts=crafts,materials=[])
    def count(field,id):
        rows=x.get(field)
        if not isinstance(rows,list):return None
        return sum(r["count"] for r in rows if r.get("id")==id and type(r.get("count")) is int and r["count"]>=0)
    scope=x.get("market") or {}
    matched=(scope.get("status"),scope.get("region"),scope.get("rules"),scope.get("side"),market)==("Match","EU","PvP","Horde","umbral:eu:113")
    with sqlite3.connect(path) as db:
        for m in step["materials"]:
            needed=m["count"]*crafts;bags=count("bags",m["id"]);bank=count("bank",m["id"])
            missing=max(0,needed-bags) if bags is not None else None
            remaining=max(0,missing-bank) if missing is not None and bank is not None else None
            quote=db.execute("SELECT low,qty,stamp,name FROM quote WHERE market=? AND id=?",(market,m["id"])).fetchone() if matched else None
            price=quote[0] if quote and quote[1]>0 and 0<=now-quote[2]<=7200 else None
            name=m["name"]
            if name.startswith("Item #"):
                known=db.execute("SELECT name FROM knowledge WHERE kind='item' AND id=?",(m["id"],)).fetchone()
                name=known[0] if known else next((a["name"] for a in (x.get("bags") or [])+(x.get("bank") or []) if a.get("id")==m["id"] and isinstance(a.get("name"),str)),quote[3] if quote else name)
            out["materials"].append(dict(m,name=name,needed=needed,bags=bags,bank=bank,missing=missing,afterBank=remaining,price=price,available=quote[1] if price else None,quoteStamp=quote[2] if price else None))
    out["bankStamp"]=x.get("bankStamp");return out

def init(path):
    with sqlite3.connect(path) as db:
        db.executescript("""CREATE TABLE IF NOT EXISTS guides(id TEXT PRIMARY KEY,name TEXT,detail TEXT);
        CREATE TABLE IF NOT EXISTS pins(kind TEXT,id TEXT,name TEXT,PRIMARY KEY(kind,id));
        CREATE TABLE IF NOT EXISTS watch_hour(market TEXT,id INTEGER,stamp INTEGER,low INTEGER,median INTEGER,qty INTEGER,PRIMARY KEY(market,id,stamp));
        CREATE TABLE IF NOT EXISTS watch_check(market TEXT,id INTEGER,checked INTEGER,PRIMARY KEY(market,id));
        CREATE TABLE IF NOT EXISTS price_rules(market TEXT,id INTEGER,below INTEGER,above INTEGER,created INTEGER,PRIMARY KEY(market,id));
        CREATE TABLE IF NOT EXISTS price_alerts(market TEXT,id INTEGER,stamp INTEGER,direction TEXT,target INTEGER,price INTEGER,PRIMARY KEY(market,id,stamp,direction,target));
        CREATE TABLE IF NOT EXISTS notifications(key TEXT PRIMARY KEY,kind TEXT,title TEXT,body TEXT,stamp INTEGER,market TEXT,item INTEGER,read INTEGER NOT NULL DEFAULT 0,queued INTEGER NOT NULL DEFAULT 0);
        CREATE TABLE IF NOT EXISTS archive_state(owner TEXT,epoch TEXT,character TEXT,stamp INTEGER,serial INTEGER,conflict INTEGER DEFAULT 0,PRIMARY KEY(owner,epoch));
        CREATE TABLE IF NOT EXISTS trade_archive(owner TEXT,epoch TEXT,uid INTEGER,kind TEXT,data TEXT,at INTEGER,void INTEGER DEFAULT 0,PRIMARY KEY(owner,epoch,uid));
        CREATE INDEX IF NOT EXISTS archive_date ON trade_archive(at);
        """)

def archive_packet(path,x):
    """Arkivera endast uttryckligen identifierade poster. Frånvaro betyder aldrig radering."""
    ledger=x.get("ledger")
    if not isinstance(ledger,dict):return False
    epoch=ledger.get("epoch","");serial=ledger.get("serial");stamp=x.get("stamp");owner=identity(x)
    if not isinstance(epoch,str) or not re.fullmatch(r"[0-9]{1,14}-[0-9]{6}",epoch) or type(serial) is not int or not 0<=serial<=10**9:return False
    if not isinstance(owner,str) or not 0<len(owner)<=200 or type(stamp) is not int:return False
    undone=ledger.get("undone",[])
    if not isinstance(undone,list) or len(undone)>500 or any(type(i) is not int or not 1<=i<=serial for i in undone):return False
    rows=[];ids=set()
    for key,kind in (("trades","trade"),("receipts","receipt")):
        data=x.get(key)
        if data is None:continue
        if not isinstance(data,list) or len(data)>100:return False
        for r in data:
            if not isinstance(r,dict):return False
            uid=r.get("uid");name=r.get("name");at=r.get("at")
            if type(uid) is not int or not 1<=uid<=serial or uid in ids or not isinstance(name,str) or not 0<len(name)<=200 or type(at) is not int or not 0<=at<=stamp+60:return False
            ids.add(uid)
            if kind=="trade":
                if r.get("kind") not in ("Buy","Sell") or r.get("evidence") not in ("manual","checkout","invoice","receipt"):return False
                if any(type(r.get(k)) is not int or not 0<r[k]<=10**12 for k in ("id","count","total")):return False
            else:
                if any(type(r.get(k)) is not int or not 0<=r[k]<=10**12 for k in ("gross","net")) or not r["gross"] or r["net"]>r["gross"]:return False
                if r.get("count") is not None and (type(r["count"]) is not int or r["count"]<1):return False
            if r.get("gain") is not None and (type(r["gain"]) is not int or abs(r["gain"])>10**12):return False
            rows.append((uid,kind,r,at))
    with sqlite3.connect(path,timeout=3) as db:
        db.execute("BEGIN IMMEDIATE")
        prev=db.execute("SELECT stamp,serial FROM archive_state WHERE owner=? AND epoch=?",(owner,epoch)).fetchone()
        if prev and stamp<prev[0]:return False
        if prev and serial<prev[1]:
            db.execute("UPDATE archive_state SET conflict=1 WHERE owner=? AND epoch=?",(owner,epoch));return False
        # Samma stabila ID får inte peka på en annan affär efter exempelvis återställning av WTF.
        for uid,kind,r,at in rows:
            old=db.execute("SELECT kind,data FROM trade_archive WHERE owner=? AND epoch=? AND uid=?",(owner,epoch,uid)).fetchone()
            if not old or old[0]=="undo":continue
            fields=("id","name","kind","count","total","at") if kind=="trade" else ("name","gross","net","at")
            if old[0]!=kind or any(json.loads(old[1]).get(k)!=r.get(k) for k in fields):
                db.execute("UPDATE archive_state SET conflict=1 WHERE owner=? AND epoch=?",(owner,epoch));return False
        db.execute("INSERT INTO archive_state(owner,epoch,character,stamp,serial) VALUES(?,?,?,?,?) ON CONFLICT(owner,epoch) DO UPDATE SET character=excluded.character,stamp=excluded.stamp,serial=excluded.serial",(owner,epoch,x["name"],stamp,serial))
        for uid,kind,r,at in rows:
            db.execute("INSERT INTO trade_archive(owner,epoch,uid,kind,data,at) VALUES(?,?,?,?,?,?) ON CONFLICT(owner,epoch,uid) DO UPDATE SET kind=excluded.kind,data=excluded.data,at=excluded.at",(owner,epoch,uid,kind,json.dumps(r,ensure_ascii=False),at))
        for uid in undone:
            db.execute("INSERT INTO trade_archive VALUES(?,?,?,'undo','{}',?,1) ON CONFLICT(owner,epoch,uid) DO UPDATE SET void=1",(owner,epoch,uid,stamp))
    return True

def trade_history(path,days=0,now=None):
    cutoff=(int(time.time()) if now is None else now)-days*86400 if days in (30,90) else 0
    with sqlite3.connect(path,timeout=15) as db:
        db.row_factory=sqlite3.Row
        states=[dict(r) for r in db.execute("SELECT * FROM archive_state ORDER BY stamp DESC,epoch DESC")]
        active={}
        for r in states:active.setdefault(r["owner"],r)
        totals=dict(receiptNet=0,receiptCount=0,matchedGain=0,matchedCount=0,manualCount=0,buyCost=0,records=0)
        recent=[];older=0;daily={}
        for r in db.execute("SELECT * FROM trade_archive WHERE void=0 AND at>=? ORDER BY at DESC",(cutoff,)):
            state=active.get(r["owner"])
            if not state or state["epoch"]!=r["epoch"] or state["conflict"]:
                older+=1;continue
            value=json.loads(r["data"]);totals["records"]+=1
            day=r["at"]//86400*86400
            d=daily.setdefault(day,dict(day=day,receiptNet=0,matchedGain=0,receiptCount=0,matchedCount=0))
            if r["kind"]=="receipt":
                totals["receiptNet"]+=value["net"];totals["receiptCount"]+=1
                d["receiptNet"]+=value["net"];d["receiptCount"]+=1
            elif value["kind"]=="Sell" and value["evidence"]=="receipt" and type(value.get("gain")) is int:
                totals["matchedGain"]+=value["gain"];totals["matchedCount"]+=1
                d["matchedGain"]+=value["gain"];d["matchedCount"]+=1
            elif value["kind"]=="Buy" and value["evidence"] in ("checkout","invoice"):totals["buyCost"]+=value["total"]
            elif value["evidence"]=="manual":totals["manualCount"]+=1
            if len(recent)<100:recent.append(dict(value,recordKind=r["kind"],character=state["character"]))
        totals.update(rows=recent,characters=len(active),excluded=older,conflicts=sum(bool(r["conflict"]) for r in active.values()),days=[daily[i] for i in sorted(daily,reverse=True)[:30]])
        return totals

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
        chunks=(db.execute("""SELECT 'guide' kind,id,name FROM guides WHERE instr(lower(name),lower(?))>0 ORDER BY lower(name)=lower(?) DESC,length(name),name LIMIT 25""",(q,q)),
                db.execute("""SELECT kind,cast(id AS TEXT) id,name FROM knowledge WHERE instr(lower(name),lower(?))>0 OR cast(id AS TEXT)=? ORDER BY lower(name)=lower(?) DESC,length(name),name LIMIT 45""",(q,q,q)),
                db.execute("""SELECT 'market' kind,cast(id AS TEXT) id,name FROM quote WHERE market=? AND (instr(lower(name),lower(?))>0 OR cast(id AS TEXT)=?) ORDER BY lower(name)=lower(?) DESC,length(name),name LIMIT 30""",(market or "",q,q,q)))
        return [dict(r) for chunk in chunks for r in chunk]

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
    entries=sorted((x for x in rows.values() if isinstance(x,dict) and type(x.get("stamp")) is int and type(x.get("money")) is int and isinstance(x.get("name"),str)),key=lambda x:-x["stamp"])
    for x in entries:
        m=x.get("market") or {}
        match=(m.get("status"),m.get("region"),m.get("rules"),m.get("side"),market)==("Match","EU","PvP","Horde","umbral:eu:113")
        fresh={i:p for i,(p,t) in quotes.items() if 0<=time.time()-t<=7200} if match else {}
        for field,prefix in (("bags","bag"),("bank","bank")):
            data=x.get(field)
            valid=[a for a in data if isinstance(a,dict) and type(a.get("count")) is int and a["count"]>=0] if isinstance(data,list) else []
            priced=[a for a in valid if a.get("id") in fresh]
            x[prefix+"AskValue"]=sum(fresh[a["id"]]*a["count"] for a in priced) if priced or isinstance(data,list) and not data and match else None
            x[prefix+"PricedUnits"]=sum(a["count"] for a in priced)
            x[prefix+"Units"]=sum(a["count"] for a in valid) if isinstance(data,list) else None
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

def add_notification(path,key,kind,title,body,stamp,market=None,item=None):
    with sqlite3.connect(path,timeout=15) as db:
        db.execute("INSERT OR IGNORE INTO notifications(key,kind,title,body,stamp,market,item) VALUES(?,?,?,?,?,?,?)",(key,kind,title,body,stamp,market,item))

def sync_notifications(path,now=None):
    now=int(time.time()) if now is None else now
    with sqlite3.connect(path,timeout=15) as db:
        for market,id,stamp,direction,target,price,name in db.execute("""SELECT a.market,a.id,a.stamp,a.direction,a.target,a.price,coalesce(p.name,q.name,'Item #'||a.id)
             FROM price_alerts a LEFT JOIN pins p ON p.kind='market' AND p.id=cast(a.id AS TEXT)
             LEFT JOIN quote q ON q.market=a.market AND q.id=a.id WHERE a.stamp>=?""",(now-90*86400,)):
            key=f"price:{market}:{id}:{stamp}:{direction}:{target}"
            def gold(n):return f"{n//10000}g {n//100%100}s {n%100}c"
            db.execute("INSERT OR IGNORE INTO notifications(key,kind,title,body,stamp,market,item) VALUES(?,?,?,?,?,?,?)",(key,"market",name+" · target "+direction,f"Observed lowest ask {gold(price)}; target {gold(target)}. Not a completed trade.",stamp,market,id))
        db.execute("DELETE FROM notifications WHERE stamp<? AND read=1",(now-90*86400,))

def notification_center(path):
    with sqlite3.connect(path,timeout=15) as db:
        db.row_factory=sqlite3.Row
        rows=[dict(r) for r in db.execute("SELECT key,kind,title,body,stamp,market,item,read FROM notifications ORDER BY read ASC,stamp DESC LIMIT 100")]
        count=db.execute("SELECT count(*) FROM notifications WHERE read=0").fetchone()[0]
    return dict(rows=rows,unread=count)

def mark_notifications(path,key):
    with sqlite3.connect(path,timeout=15) as db:
        if key=="all":db.execute("UPDATE notifications SET read=1 WHERE read=0")
        elif isinstance(key,str) and 0<len(key)<=200:db.execute("UPDATE notifications SET read=1 WHERE key=?",(key,))
        else:raise ValueError("Invalid notification key")

def windows_notices_enabled(path):
    with sqlite3.connect(path) as db:
        row=db.execute("SELECT v FROM meta WHERE k='windows_notices'").fetchone()
        return bool(row and row[0]=="1")

def set_windows_notices(path,enabled):
    with sqlite3.connect(path) as db:db.execute("INSERT OR REPLACE INTO meta VALUES('windows_notices',?)",("1" if enabled else "0",))

def queue_windows_notice(path,folder,enabled,now=None):
    # Signalera enbart en sammanfattning till Hugins lokala Windows-launcher.
    # 'queued' innebär skickad till kön, inte garanterat synlig Windows-notis.
    dest=folder/"tray-note";now=int(time.time()) if now is None else now
    if not enabled:
        dest.unlink(missing_ok=True);return 0
    if dest.exists():return 0
    with sqlite3.connect(path,timeout=15) as db:
        db.execute("BEGIN IMMEDIATE")
        rows=db.execute("SELECT key FROM notifications WHERE queued=0 AND read=0 AND stamp>=?",(now-7*86400,)).fetchall()
        if not rows:return 0
        tmp=folder/"tray-note.tmp"
        tmp.write_bytes((f"{len(rows)} new Hugin notification"+("s" if len(rows)!=1 else "")+". Open Hugin to view your alerts.").encode("utf-16-le"))
        tmp.replace(dest)
        db.executemany("UPDATE notifications SET queued=1 WHERE key=?",rows)
        return len(rows)

def alerts(path,market):
    with sqlite3.connect(path) as db:
        db.row_factory=sqlite3.Row
        return [dict(r) for r in db.execute("""SELECT a.*,coalesce(p.name,q.name,'Item #'||a.id) name FROM price_alerts a
            LEFT JOIN pins p ON p.kind='market' AND p.id=cast(a.id AS TEXT)
            LEFT JOIN quote q ON q.market=a.market AND q.id=a.id
            WHERE a.market=? ORDER BY a.stamp DESC LIMIT 50""",(market,))]

# Layouten hör till installationen och följer med vid databasbackup.
HOME_PANELS = ("roster", "prices", "favorites", "materials")
def save_layout(path, panels):
    if (not isinstance(panels, list) or not panels or len(panels)>len(HOME_PANELS)
            or any(p not in HOME_PANELS for p in panels) or len(set(panels))!=len(panels)):
        raise ValueError("Invalid layout")
    with sqlite3.connect(path) as db:
        db.execute("INSERT OR REPLACE INTO meta VALUES('home_layout',?)",(json.dumps(panels),))

def home_view(path, market, now):
    """Visa enbart befintliga bevakningar. Döljer föråldrade och osäkra jämförelser."""
    with sqlite3.connect(path) as db:
        layout=db.execute("SELECT v FROM meta WHERE k='home_layout'").fetchone()
        if not market:
            latest=db.execute("SELECT market FROM snapshots ORDER BY stamp DESC LIMIT 1").fetchone()
            market=latest[0] if latest else ""
        watches=[]
        for item,name,low,stamp,qty in db.execute("""SELECT p.id,p.name,q.low,q.stamp,q.qty FROM pins p
               LEFT JOIN quote q ON q.market=? AND q.id=CAST(p.id AS INTEGER)
               WHERE p.kind='market' ORDER BY p.name COLLATE NOCASE LIMIT 6""",(market,)):
            if not item.isascii() or not item.isdigit() or len(item)>11:continue
            if not stamp or not 0<=now-stamp<=7200 or not qty or not low:
                watches.append(dict(id=int(item),name=name,low=None,history=[]))
                continue
            history=db.execute("""SELECT stamp,low FROM watch_hour WHERE market=? AND id=?
                      AND stamp BETWEEN ? AND ? AND low>0 AND qty>0 ORDER BY stamp""",
                      (market,int(item),stamp-7*86400-3600,stamp)).fetchall()
            def delta(days):
                target=stamp-days*86400
                if not history:return None
                t,price=min(history,key=lambda r:abs(r[0]-target))
                return round((low/price-1)*100,1) if abs(t-target)<=3600 else None
            watches.append(dict(id=int(item),name=name,low=low,stamp=stamp,day=delta(1),
                                week=delta(7),history=[[t,v] for t,v in history if t>=stamp-86400]))
        return dict(panels=json.loads(layout[0]) if layout else list(HOME_PANELS),watches=watches,market=market)
