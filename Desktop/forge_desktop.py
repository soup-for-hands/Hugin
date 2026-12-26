"""FORGE offline market alpha. Python 3.10+, standard library only.
Runs a private loopback dashboard + background collector. No game input or remote sharing.
"""
import argparse
import bridge as hub
import base64
import gzip
import hashlib
import json
import os
import secrets
import sqlite3
import statistics
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
import webbrowser
from datetime import datetime, timezone
from email.utils import parsedate_to_datetime
from getpass import getpass
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

HERE = Path(__file__).resolve().parent
RELEASE = "https://api.github.com/repos/foreverfraddons/forever-db/releases/tags/latest"
UMBRAL = "https://umbralmarket.com/api/forever/v1/"
TTL = 29 * 86400
REFERENCE_TTL = 90 * 86400
INTERVAL = 3600
MAX_RESPONSE = 80 << 20

class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None

STRICT = urllib.request.build_opener(NoRedirect())
def http_json(url, *, headers=None, data=None, limit=MAX_RESPONSE):
    req = urllib.request.Request(url, data=data, headers={
        "User-Agent": "FORGE-Desktop/0.27.0 (private WoW market research)",
        "Accept": "application/json", **(headers or {})})
    with STRICT.open(req, timeout=60) as res:
        body = res.read(limit + 1)
        if len(body) > limit:
            raise ValueError("Response exceeds size limit")
        if res.headers.get("Content-Encoding") == "gzip":
            import io
            with gzip.GzipFile(fileobj=io.BytesIO(body)) as stream:
                body = stream.read(limit + 1)
            if len(body) > limit:
                raise ValueError("Decompressed response too large")
        return json.loads(body), res.headers

def integer(value, low=1, high=10**12):
    return value if type(value) is int and low <= value <= high else None

def stamp_valid(stamp, now):
    return integer(stamp) is not None and now - 7200 <= stamp <= now + 300

def parse_umbral(houses, data, region, rules, side, now):
    sets = [x for x in houses["sets"] if x.get("ruleset")==rules and not x.get("empty")]
    if houses.get("region") != region or len(sets)!=1:
        raise ValueError("Ambiguous market mapping")
    mapping=sets[0]; house=mapping["houses"].get(side)
    if not integer(house) or not (
        data.get("region")==region and data.get("set")==mapping["set"] and
        data.get("house")==house and data.get("faction")==side and data.get("label")==mapping["label"]):
        raise ValueError("Market identity mismatch")
    stamp=data.get("ts")
    if not stamp_valid(stamp,now):
        raise ValueError("Source snapshot stale or invalid")
    fields=data["fields"]
    required="id name bkey sfx minp mkt qty n".split()
    if any(fields.count(x)!=1 for x in required):
        raise ValueError("Unsupported price schema")
    rows={}; duplicates=set()
    for raw in data["rows"]:
        if len(raw)!=len(fields):
            raise ValueError("Malformed price row")
        r=dict(zip(fields,raw)); i=integer(r["id"])
        if not i or r["bkey"]!="" or r["sfx"]!="":
            # Never mix random suffix/bonus gear with plain rows.
            if i: duplicates.add(i)
            continue
        if i in rows: duplicates.add(i); continue
        price=integer(r["minp"]); qty=integer(r["qty"]); auctions=integer(r["n"])
        if not (price and qty and auctions and isinstance(r["name"],str)):
            continue
        daily=r.get("sold_per_day")
        daily=float(daily) if type(daily) in (int,float) and 0<=daily<=1e9 else None
        rows[i]=(r["name"][:200], price, integer(r["mkt"]), qty, auctions, daily)
    for i in duplicates: rows.pop(i,None)
    if not rows: raise ValueError("No unambiguous listings")
    return f"umbral:{region}:{house}", stamp, rows

def fetch_umbral(region, rules, side):
    houses,_=http_json(UMBRAL+"houses?"+urllib.parse.urlencode({"region":region}))
    sets=[x for x in houses["sets"] if x.get("ruleset")==rules and not x.get("empty")]
    if len(sets)!=1: raise ValueError("Ambiguous market mapping")
    data,_=http_json(UMBRAL+"items?"+urllib.parse.urlencode({"region":region,"set":sets[0]["set"],"faction":side}))
    key, stamp, rows=parse_umbral(houses,data,region,rules,side,int(time.time()))
    return key,stamp,rows

def fetch_umbral_history(region,house,market,now):
    data,_=http_json(UMBRAL+"history?"+urllib.parse.urlencode({"region":region,"house":house}))
    return parse_umbral_history(data,region,house,market,now)

def parse_umbral_history(data,region,house,market,now):
    if data.get("region")!=region or data.get("house")!=house or market!=f"umbral:{region}:{house}":
        raise ValueError("Historical market mismatch")
    fields=data["fields"];days=data["days"]
    if not isinstance(days,list) or len(days)>100 or len(set(days))!=len(days) or any(type(d) is not int or d%86400 for d in days):
        raise ValueError("Unexpected history dates")
    if any(fields.count(k)!=1 for k in ("minp","mkt","qty")):raise ValueError("Unexpected daily history schema")
    selected=[]
    for id,points in data["items"].items():
        if not str(id).isdigit() or len(points)!=len(days):continue
        for day,row in zip(days,points):
            if not now-REFERENCE_TTL<=day<now//86400*86400 or not isinstance(row,list) or len(row)!=len(fields):continue
            rec=dict(zip(fields,row));low=integer(rec["minp"]);mkt=rec["mkt"];qty=rec["qty"]
            if low and type(mkt) in (float,int) and 1<=mkt<=10**12 and type(qty) in (float,int) and 0<=qty<=10**12:
                selected.append((market,int(id),day,low,round(mkt),round(qty)))
    return selected

def parse_watch_history(data,region,house,market,item,now):
    if (data.get("region"),data.get("house"),data.get("item"),data.get("res"))!=(region,house,item,"1h") or data.get("bkey","")!="":
        raise ValueError("Watch history identity mismatch")
    fields=data["fields"]
    if any(fields.count(k)!=1 for k in ("ts","minp","mkt","qty")):raise ValueError("Watch schema")
    points=data["points"]
    if len(points)>170:raise ValueError("Watch history limit")
    rows=[]
    for p in points:
        if not isinstance(p,list) or len(p)!=len(fields):continue
        r=dict(zip(fields,p));t=r["ts"]
        if type(t) is not int or not now-8*86400<=t<=now+120:continue
        low=integer(r["minp"]);med=integer(r["mkt"])
        qty=r["qty"]
        if low and med and type(qty) in (int,float) and 0<=qty<=10**12:
            rows.append((market,item,t,low,med,round(qty)))
    return rows

def refresh_watch_history(path,market):
    # Ett bevakat föremål per insamlingscykel, dagshistorik för hela huset separat.
    now=int(time.time())
    with connect(path) as db:
        db.execute("DELETE FROM watch_hour WHERE stamp<?",(now-8*86400,))
        db.execute("DELETE FROM price_alerts WHERE stamp<?",(now-REFERENCE_TTL,))
        row=db.execute("""SELECT cast(p.id AS INTEGER) id FROM pins p
            LEFT JOIN watch_check c ON c.market=? AND c.id=cast(p.id AS INTEGER)
            WHERE p.kind='market' AND p.id NOT GLOB '*[^0-9]*' AND length(p.id)<12 AND coalesce(c.checked,0)<?
            ORDER BY coalesce(c.checked,0),p.id LIMIT 1""",(market,now-6*3600)).fetchone()
        if not row:return
        item=row["id"]
        db.execute("INSERT OR REPLACE INTO watch_check VALUES(?,?,?)",(market,item,now))
    _,region,h=market.split(":");house=int(h)
    data,_=http_json(UMBRAL+f"history/{item}?"+urllib.parse.urlencode({"region":region,"house":house,"period":"7d"}),limit=2<<20)
    rows=parse_watch_history(data,region,house,market,item,now)
    with connect(path) as db:db.executemany("INSERT OR REPLACE INTO watch_hour VALUES(?,?,?,?,?,?)",rows)

def store_reference(path,market,rows):
    with connect(path) as db:
        prune(db,int(time.time()))
        db.executemany("INSERT OR REPLACE INTO reference VALUES(?,?,?,?,?,?)",(r for r in rows if r[0]==market))

def parse_commodities(data):
    """Only commodity unit_price. Regular/grouped gear intentionally excluded."""
    lots=data.get("auctions")
    if not isinstance(lots,list) or not lots: raise ValueError("No commodities returned")
    seen=set(); buckets={}
    for x in lots:
        aid=integer(x.get("id")); i=integer(x.get("item",{}).get("id"))
        n=integer(x.get("quantity")); p=integer(x.get("unit_price"))
        if not (aid and i and n and p) or aid in seen: raise ValueError("Invalid/duplicate commodity lot")
        seen.add(aid); buckets.setdefault(i,[]).append((p,n))
    rows={}
    for i,ls in buckets.items():
        ls.sort(); qty=sum(n for p,n in ls); target=max(1,(qty+9)//10)
        total=0; market=ls[0][0]
        for p,n in ls:
            total+=n
            if total>=target:
                market=p;break
        rows[i]=(f"Item #{i}",ls[0][0],market,qty,len(ls),None)
    return rows

class Blizzard:
    def __init__(self,region,house,ruleset,client,secret):
        self.region,self.house,self.ruleset=region,house,ruleset
        self.client,self.secret=client,secret
        self.token=None;self.until=0
    def fetch(self):
        if not self.token or time.time()>=self.until:
            basic=base64.b64encode((self.client+":"+self.secret).encode()).decode()
            auth,_=http_json("https://oauth.battle.net/token",headers={
                "Authorization":"Basic "+basic,"Content-Type":"application/x-www-form-urlencoded"},
                data=b"grant_type=client_credentials",limit=1<<20)
            self.token=auth["access_token"]
            self.until=time.time()+max(30,min(int(auth.get("expires_in",300)),86400)-60)
        base=f"https://{self.region}.api.blizzard.com/data/wow/ruleset/{self.ruleset}/auctions/"
        ns="?namespace=dynamic-forever-"+self.region
        headers={"Authorization":"Bearer "+self.token}
        index,_=http_json(base+"index"+ns,headers=headers)
        if not any(x.get("id")==self.house for x in index.get("auctions",[])):
            raise ValueError("Selected auction house not present in index")
        data,resp=http_json(base+str(self.house)+"/commodities"+ns,headers=headers)
        # Prefer actual publication timestamp; do not pretend fetch time is a trade timestamp.
        modified=resp.get("Last-Modified")
        stamp=int(parsedate_to_datetime(modified).timestamp()) if modified else int(time.time())
        if not stamp_valid(stamp,int(time.time())): raise ValueError("Stale commodity snapshot")
        return f"blizzard:{self.region}:{self.house}",stamp,parse_commodities(data)

# Supplementary sources share Blizzard snapshots. Keep their estimates separate
# from primary quotes and personal receipts, scoped to the verified EU PvP Horde mapping.
CONTEXT_MARKET = "umbral:eu:113"
TK = "https://auctionhouse.tk.gg/api/m/eu-2-113"
GOLD = "https://forever-gold.de/api/v1/prices/forever.pvp.horde.eu"
FOREVER = "https://forever-ah.com/v1/"
CONTEXT_FIELDS = ("ask", "median", "qty", "estimated", "sure", "hours", "added",
                  "cancelled", "expired", "depth5", "ask2", "open7d")

def context_number(value, low=0):
    return value if type(value) in (int,float) and low<=value<=10**12 else None

def parse_tk(data, now):
    h=data["house"];raw=data["t"]
    if (h.get("key"),h.get("region"),h.get("ruleset"),h.get("grp"),h.get("house"),h.get("faction")) != ("eu-2-113","eu",2,1,113,"horde"):
        raise ValueError("TK market identity mismatch")
    if type(raw) is not int or h.get("snapshot")!=raw or not stamp_valid(raw//1000,now):
        raise ValueError("TK snapshot invalid or stale")
    fields=data["f"]
    required=("ask","median","listed","vol24","sure24","flowHours","added24","cancelled24","expired24","depth5","ask2","open7d")
    if any(fields.count(k)!=1 for k in required):raise ValueError("TK schema mismatch")
    items=data["items"]
    if not isinstance(items,list) or not 1<=len(items)<=50000:raise ValueError("TK item limit")
    rows={};seen=set()
    for item in items:
        i=integer(item.get("id")); o=item.get("o")
        if not i or i in seen:raise ValueError("TK item ID invalid/duplicate")
        seen.add(i)
        # Non-commodity variants cannot safely share one item ID.
        if item.get("nc"):continue
        if not isinstance(o,list) or len(o)!=len(fields):raise ValueError("TK row mismatch")
        r=dict(zip(fields,o)); values=[integer(r["ask"]),integer(r["median"]),integer(r["listed"])]
        if not all(values):continue
        vol,sure=context_number(r["vol24"]),context_number(r["sure24"])
        hours=integer(r["flowHours"],0,24)
        if hours is None or hours<1:vol=sure=None
        if sure is not None and (vol is None or sure>vol):raise ValueError("TK invalid flow")
        rows[i]=tuple(values+[vol,sure,hours]+[context_number(r[k]) for k in required[6:]])
    if not rows:raise ValueError("No TK commodities")
    return raw//1000,rows

def parse_gold(data, now):
    stamp=data.get("updated")
    if data.get("market")!="forever.pvp.horde.eu" or data.get("cut")!=0.05 or not stamp_valid(stamp,now):
        raise ValueError("Forever Gold identity or timestamp mismatch")
    items=data["items"]
    if not isinstance(items,list) or not 1<=len(items)<=50000:raise ValueError("Gold item limit")
    rows={};seen=set()
    for item in items:
        i=integer(item.get("id"))
        if not i or i in seen:raise ValueError("Gold item ID invalid/duplicate")
        seen.add(i)
        if item.get("mixed"):continue
        p,m,q=integer(item.get("min")),integer(item.get("median")),integer(item.get("qty"))
        if p and m and q:
            rows[i]=(p,m,q,context_number(item.get("perDay")),None,None,None,None,None,None,None,None)
    if not rows:raise ValueError("No Gold listings")
    return stamp,rows

def store_context(path,source,stamp,rows,now=None):
    now=int(time.time()) if now is None else now
    if source not in ("tk","gold") or not stamp_valid(stamp,now) or not rows:raise ValueError("Invalid context")
    with connect(path) as db:
        db.execute("BEGIN IMMEDIATE");prune(db,now)
        last=db.execute("SELECT max(stamp) FROM external_quote WHERE market=? AND source=?",(CONTEXT_MARKET,source)).fetchone()[0]
        if last is not None and stamp<=last:return False
        db.execute("DELETE FROM external_quote WHERE market=? AND source=?",(CONTEXT_MARKET,source))
        db.executemany("INSERT INTO external_quote VALUES("+",".join("?"*16)+")",
            ((CONTEXT_MARKET,source,i,stamp,*r) for i,r in rows.items()))
    return True

def forever_stamp(value):
    if not isinstance(value,str):raise ValueError("Missing timestamp")
    parsed=datetime.fromisoformat(value.replace("Z","+00:00"))
    if parsed.tzinfo is None:raise ValueError("Missing timezone")
    return int(parsed.timestamp())

def forever_house(h):
    return h.get("region")=="eu" and h.get("house_id")==113 and h.get("ruleset_id")==2 and h.get("house_type")=="real" and integer(h.get("house_key"))

def parse_forever_history(data,house_key,item,now):
    h=data["house"]
    if not forever_house(h) or h["house_key"]!=house_key or data["item"].get("item_id")!=item or data.get("resolution")!="day":
        raise ValueError("Forever AH history identity mismatch")
    if not stamp_valid(forever_stamp(h.get("last_snapshot")),now):raise ValueError("Forever AH stale house")
    points=data["points"]
    if not isinstance(points,list) or len(points)>62:raise ValueError("Forever AH history limit")
    rows=[];seen=set()
    for r in points:
        day=forever_stamp(r["ts"])
        if day%86400 or day in seen:raise ValueError("Forever AH date mismatch")
        seen.add(day)
        if not now-TTL<=day<now//86400*86400:continue
        low,median,qty=integer(r.get("min_unit")),integer(r.get("median_unit")),integer(r.get("quantity"),0)
        if low and median and qty is not None:rows.append((CONTEXT_MARKET,item,day,low,median,qty))
    if not rows:raise ValueError("No completed historical days")
    return rows

def supplement(path):
    statuses=[]
    for source,url,parser in (("tk",TK,parse_tk),("gold",GOLD,parse_gold)):
        try:
            data,_=http_json(url,limit=15<<20)
            stamp,rows=parser(data,int(time.time()))
            store_context(path,source,stamp,rows)
            statuses.append(source+": active")
        except Exception as e:statuses.append(source+": cached ("+type(e).__name__+")")
    # Rotate through a bounded shortlist of active commodities. Do not query
    # every item or transmit character information. One request per second max.
    try:
        now=int(time.time())
        with connect(path) as db:
            targets=[r[0] for r in db.execute("""SELECT q.id FROM external_quote q
                LEFT JOIN external_history_check h ON h.market=q.market AND h.id=q.id
                WHERE q.market=? AND q.source='tk' AND q.stamp>=? AND q.hours>=18 AND q.estimated>0
                AND (h.checked IS NULL OR h.checked<?)
                ORDER BY coalesce(h.checked,0),q.estimated DESC,q.id LIMIT 3""",(CONTEXT_MARKET,now-7200,now-86400))]
        if targets:
            houses,_=http_json(FOREVER+"houses",limit=1<<20)
            matches=[h for h in houses if forever_house(h)]
            if len(matches)!=1:raise ValueError("Forever AH house ambiguous")
            key=matches[0]["house_key"]
            failed=0
            for item in targets:
                time.sleep(1.1)
                try:
                    data,_=http_json(FOREVER+f"houses/{key}/items/{item}/history?resolution=day",limit=1<<20)
                    rows=parse_forever_history(data,key,item,int(time.time()))
                    with connect(path) as db:
                        db.executemany("INSERT OR REPLACE INTO external_history VALUES(?,?,?,?,?,?)",rows)
                except urllib.error.HTTPError as e:
                    # Rate-limited: end the batch instead of continuing.
                    if e.code==429:raise
                    failed+=1
                except (OSError,ValueError,KeyError,TypeError):
                    failed+=1
                finally:
                    # Rotate even if a particular item is unavailable. Retry next day.
                    with connect(path) as db:
                        db.execute("INSERT OR REPLACE INTO external_history_check VALUES(?,?,?)",(CONTEXT_MARKET,item,int(time.time())))
            statuses.append(f"Forever AH: {len(targets)-failed}/{len(targets)} histories")
        else:statuses.append("Forever AH: cached history")
    except Exception as e:statuses.append("Forever AH: cached ("+type(e).__name__+")")
    return " · ".join(statuses)

SCHEMA="""
CREATE TABLE IF NOT EXISTS meta(k TEXT PRIMARY KEY, v TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS knowledge(kind TEXT,id INTEGER,name TEXT NOT NULL,detail TEXT NOT NULL,PRIMARY KEY(kind,id));
CREATE TABLE IF NOT EXISTS quote(market TEXT,id INTEGER,name TEXT,stamp INTEGER,low INTEGER,reference INTEGER,qty INTEGER,n INTEGER,daily REAL,PRIMARY KEY(market,id));
CREATE TABLE IF NOT EXISTS candle(market TEXT,id INTEGER,day INTEGER,open INTEGER,high INTEGER,low INTEGER,close INTEGER,qty INTEGER,first INTEGER,last INTEGER,samples INTEGER,PRIMARY KEY(market,id,day));
CREATE INDEX IF NOT EXISTS candle_day ON candle(day);
CREATE TABLE IF NOT EXISTS reference(market TEXT,id INTEGER,day INTEGER,minimum INTEGER,average INTEGER,qty INTEGER,PRIMARY KEY(market,id,day));
CREATE INDEX IF NOT EXISTS reference_day ON reference(day);
CREATE TABLE IF NOT EXISTS external_quote(market TEXT,source TEXT,id INTEGER,stamp INTEGER,ask INTEGER,median INTEGER,qty INTEGER,estimated REAL,sure REAL,hours INTEGER,added REAL,cancelled REAL,expired REAL,depth5 REAL,ask2 REAL,open7d REAL,PRIMARY KEY(market,source,id));
CREATE TABLE IF NOT EXISTS external_history(market TEXT,id INTEGER,day INTEGER,minimum INTEGER,median INTEGER,qty INTEGER,PRIMARY KEY(market,id,day));
CREATE TABLE IF NOT EXISTS external_history_check(market TEXT,id INTEGER,checked INTEGER,PRIMARY KEY(market,id));
CREATE TABLE IF NOT EXISTS snapshots(market TEXT PRIMARY KEY,stamp INTEGER,digest TEXT);
"""
def connect(path):
    db=sqlite3.connect(path,timeout=15)
    db.row_factory=sqlite3.Row
    db.execute("PRAGMA secure_delete=ON")
    return db

def init(path):
    path.parent.mkdir(parents=True,exist_ok=True)
    with connect(path) as db:
        db.executescript(SCHEMA)
        prune(db,int(time.time()))
    hub.init(path)

def prune(db,now):
    cutoff=now-TTL
    # Delete whole daily buckets when even their *first* price may be stale.
    db.execute("DELETE FROM candle WHERE day<?",(cutoff,))
    db.execute("DELETE FROM reference WHERE day<?",(now-REFERENCE_TTL,))
    db.execute("DELETE FROM quote WHERE stamp<?",(cutoff,))
    db.execute("DELETE FROM snapshots WHERE stamp<?",(cutoff,))
    db.execute("DELETE FROM external_quote WHERE stamp<?",(cutoff,))
    db.execute("DELETE FROM external_history WHERE day<?",(cutoff,))
    db.execute("DELETE FROM external_history_check WHERE checked<?",(cutoff,))

def store(path, market, stamp, rows, now=None):
    now=int(time.time()) if now is None else now
    if not stamp_valid(stamp,now) or not rows: raise ValueError("Invalid snapshot")
    day=stamp//86400*86400
    digest=hashlib.sha256(json.dumps(sorted(rows.items()),separators=(",",":"),allow_nan=False).encode()).hexdigest()
    with connect(path) as db:
        db.execute("BEGIN IMMEDIATE");prune(db,now)
        last=db.execute("SELECT stamp,digest FROM snapshots WHERE market=?",(market,)).fetchone()
        if last and (stamp<=last["stamp"]):
            return False
        db.execute("DELETE FROM quote WHERE market=?",(market,))
        db.executemany("INSERT INTO quote VALUES(?,?,?,?,?,?,?,?,?)",(
            (market,i,name,stamp,low,reference,qty,n,daily)
            for i,(name,low,reference,qty,n,daily) in rows.items()))
        # Quote OHLC on cheapest asking price, NOT executed-price candles or sale volume.
        db.executemany("""INSERT INTO candle VALUES(?,?,?,?,?,?,?,?,?,?,1)
        ON CONFLICT(market,id,day) DO UPDATE SET high=max(high,excluded.high),
        low=min(low,excluded.low),close=excluded.close,qty=excluded.qty,last=excluded.last,
        samples=samples+1 WHERE excluded.last>last""",
        ((market,i,day,low,low,low,low,qty,stamp,stamp)
         for i,(_,low,_,qty,_,_) in rows.items()))
        db.execute("INSERT OR REPLACE INTO snapshots VALUES(?,?,?)",(market,stamp,digest))
    return True

def read_gzip(path, limit=350<<20):
    with gzip.open(path,"rb") as f:
        blob=f.read(limit+1)
    if len(blob)>limit: raise ValueError("Community dataset too large")
    return json.loads(blob)

def import_knowledge(path, source):
    data=read_gzip(source)
    if data.get("meta",{}).get("schema")!=1 or any(not isinstance(data.get(k),dict) for k in ("item","npc","quest")):
        raise ValueError("Unsupported community database schema")
    # Keep only useful indexed entries; omit locales, spawn meshes, maps and huge raw tables.
    # Detail fields are reference-only. Do not treat unknown Classic data as confirmed in Forever.
    def records():
        for kind in ("item","npc","quest"):
            for id,row in data[kind].items():
                if not str(id).isdigit() or not isinstance(row,list) or not row or not isinstance(row[0],str): continue
                keys={"item":["name","quality","required_level","item_level","class","subclass","slot","icon"],
                      "npc":["name","subtitle","min_level","max_level","rank"],
                      "quest":["title","level","minimum_level"]}[kind]
                detail=dict(zip(keys,row))
                if kind=="quest":
                    flags=data.get("qflag",{}).get(str(id))
                    if flags:detail["flags"]=flags
                if kind=="item":
                    for field in ("vend","rew","rmade"):
                        related=data.get(field,{}).get(str(id))
                        if isinstance(related,list): detail[field]=related[:40]
                if kind=="quest":
                    for field in ("qg","qe"):
                        related=data.get(field,{}).get(str(id))
                        if isinstance(related,list): detail[field]=related[:40]
                yield kind,int(id),row[0][:200],json.dumps(detail,ensure_ascii=False)
        for id,row in data.get("recipe",{}).items():
            if not str(id).isdigit() or not isinstance(row,dict):continue
            product=data["item"].get(str(row.get("m")),[])
            name=product[0] if product and isinstance(product[0],str) else f"Recipe #{id}"
            fields={"s":"profession_skill_id","l":"learn_at","y":"yellow_at","g":"green_at","r":"grey_at","m":"product_id",
                    "re":"reagents","t":"trainer_ids","i":"recipe_item_ids"}
            detail={label:row[k] for k,label in fields.items() if k in row}
            if isinstance(detail.get("reagents"),dict):
                detail["reagents"]=[{"id":int(k),"name":(data["item"].get(str(k)) or [f"Item #{k}"])[0],"count":n}
                                   for k,n in detail["reagents"].items() if str(k).isdigit()]
            yield "recipe",int(id),name[:200],json.dumps(detail,ensure_ascii=False)
    with connect(path) as db:
        db.execute("BEGIN IMMEDIATE");db.execute("DELETE FROM knowledge");db.execute("DELETE FROM meta WHERE k='community_digest'")
        db.executemany("INSERT INTO knowledge VALUES(?,?,?,?)",records())
        count=db.execute("SELECT count(*) FROM knowledge").fetchone()[0]
        if not count: raise ValueError("Community database is empty")
        db.execute("INSERT OR REPLACE INTO meta VALUES('community_build',?)",(str(data["meta"].get("build","unknown")),))
    return count

def refresh_knowledge(path):
    release,_=http_json(RELEASE,limit=4<<20)
    asset=next((x for x in release["assets"] if x["name"]=="forever.json.gz"),None)
    if not asset: raise ValueError("Community release asset unavailable")
    url="https://github.com/foreverfraddons/forever-db/releases/download/latest/forever.json.gz"
    if asset.get("browser_download_url")!=url: raise ValueError("Unexpected community asset")
    expected=asset.get("digest","")
    size=integer(asset.get("size"),1,80<<20)
    if not size or not isinstance(expected,str) or not expected.startswith("sha256:") or len(expected)!=71:raise ValueError("Missing release size/digest")
    with connect(path) as db:
        previous=db.execute("SELECT v FROM meta WHERE k='community_digest'").fetchone()
        if previous and previous[0]==expected:return db.execute("SELECT count(*) FROM knowledge").fetchone()[0]
    # Public download; no secrets or character data. GitHub redirects to release CDN.
    req=urllib.request.Request(url,headers={"User-Agent":"FORGE-Desktop/0.27.0"})
    tmp=path.parent/("community-"+secrets.token_hex(8)+".gz")
    try:
        with urllib.request.urlopen(req,timeout=90) as r,tmp.open("xb") as f:
            if urllib.parse.urlsplit(r.geturl()).scheme!="https":raise ValueError("Non-HTTPS release")
            h=hashlib.sha256();n=0
            while chunk:=r.read(1<<20):
                n+=len(chunk)
                if n>size:raise ValueError("Release size changed")
                h.update(chunk);f.write(chunk)
            if n!=size or (expected and expected!="sha256:"+h.hexdigest()):raise ValueError("Release integrity check failed")
        count=import_knowledge(path,tmp)
        with connect(path) as db:db.execute("INSERT OR REPLACE INTO meta VALUES('community_digest',?)",(expected,))
        return count
    finally:
        tmp.unlink(missing_ok=True)

def search_pattern(s):
    return "%"+s.replace("\\","\\\\").replace("%","\\%").replace("_","\\_")+"%"

def panel(path,market,q,selected,mode="supply",budget=100000,fee=5):
    now=int(time.time())
    with connect(path) as db:
        # Prune before any display, including after sleep/resume.
        prune(db,now)
        if market:
            actual=market
        else:
            x=db.execute("SELECT market FROM snapshots ORDER BY stamp DESC LIMIT 1").fetchone()
            actual=x[0] if x else ""
        stamp=db.execute("SELECT stamp FROM snapshots WHERE market=?",(actual,)).fetchone()
        count=db.execute("SELECT count(*) FROM quote WHERE market=?",(actual,)).fetchone()[0]
        results=[]
        if q:
            results=[dict(r) for r in db.execute("""SELECT q.*,coalesce(k.name,q.name) label
               FROM quote q LEFT JOIN knowledge k ON k.kind='item' AND k.id=q.id
               WHERE q.market=? AND (coalesce(k.name,q.name) LIKE ? ESCAPE '\\' OR cast(q.id AS TEXT)=?)
               ORDER BY (lower(coalesce(k.name,q.name))=lower(?)) DESC,length(coalesce(k.name,q.name)),q.id LIMIT 40""",
               (actual,search_pattern(q),q,q))]
        elif mode=="deals" and stamp and now-stamp[0]<=7200 and actual.startswith("umbral:"):
            # External regional sales estimate is an indicator, not actual realized demand.
            # Compare daily averages from prior days; no volume/re-sale guarantees.
            start=now//86400*86400-7*86400
            history={}
            for r in db.execute("SELECT id,average FROM reference WHERE market=? AND day>=? AND day<?",(actual,start,now//86400*86400)):
                history.setdefault(r["id"],[]).append(r["average"])
            for r in db.execute("""SELECT q.*,coalesce(k.name,q.name) label FROM quote q LEFT JOIN knowledge k
                  ON k.kind='item' AND k.id=q.id WHERE q.market=? AND q.low<=? AND q.daily>=2""",(actual,budget)):
                obs=history.get(r["id"],[])
                if len(obs)<4:continue
                typical=int(statistics.median(obs))
                anchor=min(typical,r["reference"] or 0)
                if anchor<=0 or anchor*85//100<=r["low"]:continue
                result=dict(r);result["typical"]=typical
                result["gap"]=round((1-r["low"]/anchor)*100,1)
                result["days"]=len(obs)
                net=anchor*(100-fee)//100-r["low"]
                if net<=0:continue
                result["scenario_gain"]=net;result["fee"]=fee
                result["cover_days"]=round(r["qty"]/r["daily"],1)
                result["spread_pct"]=round((max(obs)-min(obs))/typical*100,1)
                flags=[]
                if result["cover_days"]>14:flags.append("High listed supply versus estimated demand")
                if result["spread_pct"]>50:flags.append("Wide daily price range")
                if r["reference"]>typical*1.5:flags.append("Current reference unusually high")
                if r["low"]<typical*.4:flags.append("Unusually low ask · verify listing")
                result["risk_flags"]=flags
                results.append(result)
            results.sort(key=lambda r:(len(r["risk_flags"]),-(r["scenario_gain"]/r["low"]*min(r["daily"],50)**.5),r["id"]))
            results=results[:40]
        else:
            order="daily DESC,q.id" if mode=="traded" else "qty DESC,q.id"
            results=[dict(r) for r in db.execute("""SELECT q.*,coalesce(k.name,q.name) label
                 FROM quote q LEFT JOIN knowledge k ON k.kind='item' AND k.id=q.id
                 WHERE q.market=? ORDER BY q."""+order+" LIMIT 40",(actual,))] if mode!="deals" else []
        candles=[dict(r) for r in db.execute("SELECT * FROM candle WHERE market=? AND id=? ORDER BY day",(actual,selected))] if selected else []
        reference=[dict(r) for r in db.execute("SELECT * FROM reference WHERE market=? AND id=? ORDER BY day",(actual,selected))] if selected else []
        hourly=[dict(r) for r in db.execute("SELECT stamp,low,median,qty FROM watch_hour WHERE market=? AND id=? ORDER BY stamp",(actual,selected))] if selected else []
        context=[]
        extra_history=[]
        if actual==CONTEXT_MARKET and selected:
            context=[dict(r) for r in db.execute("SELECT * FROM external_quote WHERE market=? AND id=? ORDER BY source",(actual,selected))]
            for r in context:r["stale"]=not stamp_valid(r["stamp"],now)
            extra_history=[dict(r) for r in db.execute("SELECT * FROM external_history WHERE market=? AND id=? ORDER BY day",(actual,selected))]
        knowledge=[]
        if len(q)>=3:
            knowledge=[dict(r) for r in db.execute("""SELECT kind,id,name,detail FROM knowledge
            WHERE name LIKE ? ESCAPE '\\' OR cast(id AS TEXT)=? ORDER BY (lower(name)=lower(?)) DESC,length(name),kind,id LIMIT 40""",
            (search_pattern(q),q,q))]
        kb=db.execute("SELECT v FROM meta WHERE k='community_build'").fetchone()
        return {"market":actual,"stamp":stamp[0] if stamp else 0,"count":count,"rows":results,"candles":candles,
                "references":reference,"hourly":hourly,"external_context":context,"external_history":extra_history,"knowledge":knowledge,"community_build":kb[0] if kb else None,"stale":not stamp or now-stamp[0]>7200}

def holding_ideas(path,market,character,now):
    if not character or not isinstance(character.get("bags"),list):return []
    m=character.get("market") or {}
    if (m.get("status"),m.get("region"),m.get("rules"),m.get("side"),market)!=("Match","EU","PvP","Horde",CONTEXT_MARKET):return []
    stamp=character.get("stamp",0)
    if type(stamp) not in (int,float) or not 0<=now-stamp<=300:return []
    fee=m.get("fee")
    if type(fee) is not int or not 0<=fee<=30:return []
    ideas=[]
    with connect(path) as db:
        for a in character["bags"]:
            id=integer(a.get("id"));n=integer(a.get("count"))
            if not id or not n:continue
            q=db.execute("SELECT name,stamp,low,daily FROM quote WHERE market=? AND id=?",(market,id)).fetchone()
            if not q or not stamp_valid(q["stamp"],now):continue
            values=[r[0] for r in db.execute("SELECT average FROM reference WHERE market=? AND id=? AND day>=? AND day<?",(market,id,now//86400*86400-7*86400,now//86400*86400))]
            if len(values)<4:continue
            median=statistics.median(values)
            if median<=0 or q["low"]<median*1.2:continue
            ideas.append(dict(id=id,name=q["name"],count=n,low=q["low"],change=round((q["low"]/median-1)*100,1),net=n*q["low"]*(100-fee)//100,daily=q["daily"]))
    return sorted(ideas,key=lambda a:-a["net"])[:12]

class Collector:
    def __init__(self,path,fetch,context=False):
        self.path,self.fetch=path,fetch
        self.context=context;self.context_status=""
        self.status="Offline · stored data only" if not fetch else "Waiting for first snapshot"
        self.market=None;self.history_day=None
    def run(self):
        while True:
            delay=INTERVAL
            try:
                self.status="Fetching snapshot…"
                key,stamp,rows=self.fetch()
                store(self.path,key,stamp,rows)
                self.market=key
                self.status="Background collection active · checks once per hour"
                day=int(time.time())//86400
                if key.startswith("umbral:") and self.history_day!=day:
                    try:
                        _,region,house=key.split(":")
                        refs=fetch_umbral_history(region,int(house),key,int(time.time()))
                        if refs:store_reference(self.path,key,refs);self.history_day=day
                    except Exception:
                        self.status="Current quotes collected · history unavailable"
                if key.startswith("umbral:"):
                    try:refresh_watch_history(self.path,key)
                    except (OSError,ValueError,TypeError,KeyError):pass
                    hub.eval_price_rules(self.path,key)
                    hub.sync_notifications(self.path)
            except urllib.error.HTTPError as e:
                self.status=f"HTTP {e.code} · retaining cached data; will retry"
                retry=e.headers.get("Retry-After","")
                try:
                    seconds=int(retry) if retry.isdigit() else int(parsedate_to_datetime(retry).timestamp()-time.time())
                    delay=max(INTERVAL,seconds)
                except (TypeError,ValueError,OverflowError):pass
            except Exception as e:self.status=f"{type(e).__name__} · retaining cached data; will retry"
            if self.context:
                try:self.context_status=supplement(self.path)
                except Exception as e:self.context_status="Supplementary data cached ("+type(e).__name__+")"
            time.sleep(delay)

_icon_slots=threading.BoundedSemaphore(3)

def classic_icon(folder, item):
    import re
    if not re.fullmatch(r"[1-9][0-9]{0,7}",item):
        raise ValueError()
    target=folder/(item+".jpg")
    with _icon_slots:
        if target.is_file():
            return target.read_bytes()
        if not (folder.parent/"icons.enabled").exists():
            raise ValueError()
        with urllib.request.urlopen("https://nether.wowhead.com/classic/tooltip/item/"+item,timeout=5) as r:
            name=json.loads(r.read(131072))["icon"]
        if not isinstance(name,str) or not re.fullmatch("[a-zA-Z0-9_-]{1,100}",name):
            raise ValueError()
        with urllib.request.urlopen("https://wow.zamimg.com/images/wow/icons/medium/"+name.lower()+".jpg",timeout=5) as r:
            data=r.read(65537)
        if len(data)>65536 or not data.startswith(bytes.fromhex("ffd8ff")):
            raise ValueError()
        folder.mkdir(exist_ok=True)
        target.write_bytes(data)
        return data


def serve(path,collector,open_browser=True,state=None):
    folder=Path(path).parent
    flag=folder/"icons.enabled"
    if state is not None:state["icons"]=flag.exists()
    native=bool(os.name=="nt" and os.getenv("HUGIN_BALLOONS")=="1")
    if state is not None:state["nativeNotifications"]=native
    def notification_loop():
        while True:
            try:
                hub.sync_notifications(path)
                version=(state or {}).get("availableVersion")
                if version:
                    hub.add_notification(path,"release:"+version,"update","Hugin "+version+" available","Open Settings for installation status and restart instructions.",int(time.time()))
                hub.queue_windows_notice(path,folder,native and hub.windows_notices_enabled(path))
            except (OSError,ValueError,sqlite3.Error):pass
            time.sleep(15)
    threading.Thread(target=notification_loop,daemon=True).start()
    token=secrets.token_urlsafe(24)
    prefix="/"+token+"/"
    html=(HERE/"index.html").read_bytes()
    class Handler(BaseHTTPRequestHandler):
        def log_message(self,*a):pass
        def do_POST(self):
            host=f"127.0.0.1:{self.server.server_port}"
            if (self.path not in (prefix+"flight",prefix+"update",prefix+"icons",prefix+"browse",prefix+"connect",prefix+"layout",prefix+"pin",prefix+"backup",prefix+"restore",prefix+"autostart",prefix+"rule",prefix+"notification-read",prefix+"notification-preference") or self.headers.get("Host")!=host
                    or self.headers.get("Origin")!="http://"+host
                    or self.headers.get("X-Forge-Panel")!="1" or (self.path not in (prefix+"layout",prefix+"pin",prefix+"backup",prefix+"restore",prefix+"rule",prefix+"notification-read",prefix+"notification-preference") and not hasattr(state,"request_update"))):
                self.send_error(403)
                return
            if self.path==prefix+"flight":
                if not hasattr(state,"overlay") or self.headers.get("Content-Length","0")!="0" or self.headers.get("Transfer-Encoding"):
                    self.send_error(403);return
                if not state.overlay.request(self.headers.get("X-Hugin-Action")):
                    self.send_error(400);return
                self.send_response(204);self.end_headers();return
            if self.path==prefix+"layout":
                try:
                    size=int(self.headers.get("Content-Length","0"))
                    if not 0<size<=256:raise ValueError()
                    hub.save_layout(path,json.loads(self.rfile.read(size).decode("utf-8")))
                except (ValueError,TypeError,sqlite3.Error):self.send_error(400);return
                self.send_response(204);self.end_headers();return
            if self.path in (prefix+"notification-read",prefix+"notification-preference"):
                try:
                    if self.path==prefix+"notification-read":
                        size=int(self.headers.get("Content-Length","0"))
                        if not 0<size<=200:raise ValueError()
                        hub.mark_notifications(path,self.rfile.read(size).decode("utf-8"))
                    else:
                        if not native:raise ValueError()
                        choice=self.headers.get("X-Hugin-Action")
                        if choice not in ("on","off"):raise ValueError()
                        hub.set_windows_notices(path,choice=="on")
                        if choice=="off":(folder/"tray-note").unlink(missing_ok=True)
                except (OSError,ValueError,sqlite3.Error):self.send_error(400);return
                self.send_response(204);self.end_headers();return
            if self.path==prefix+"autostart":
                if not hasattr(state,"autostart"):self.send_error(409);return
                try:state["autostart"]=state.autostart(self.headers.get("X-Hugin-Action")=="on")
                except OSError:self.send_error(500);return
                self.send_response(204);self.end_headers();return
            if self.path in (prefix+"pin",prefix+"backup",prefix+"restore",prefix+"rule"):
                try:
                    if self.path in (prefix+"pin",prefix+"rule"):
                        size=int(self.headers.get("Content-Length","0"))
                        if not 0<size<=4096:raise ValueError()
                        data=json.loads(self.rfile.read(size))
                        if self.path==prefix+"pin":hub.pin(path,data)
                        else:hub.set_rule(path,data)
                    elif self.path==prefix+"restore":
                        size=int(self.headers.get("Content-Length","0"))
                        if not 0<size<=64:raise ValueError()
                        hub.request_restore(folder,self.rfile.read(size).decode("utf-8"))
                    else:
                        hub.backup(path,folder)
                except (ValueError,OSError,TypeError,KeyError,sqlite3.Error):
                    self.send_error(400);return
                self.send_response(204);self.end_headers();return
            if self.path in (prefix+"connect",prefix+"browse"):
                if not state.get("setup"):
                    self.send_error(409);return
                try:
                    if self.path==prefix+"browse":
                        result=json.dumps(state.browse()).encode()
                    else:
                        size=int(self.headers.get("Content-Length","0"))
                        if not 0<size<=4096:raise ValueError()
                        state.connect(self.rfile.read(size).decode("utf-8"))
                        result=b'""'
                except (ValueError,OSError,RuntimeError):
                    self.send_error(400);return
                self.send_response(200)
                self.send_header("Content-Type","application/json")
                self.send_header("Cache-Control","no-store")
                self.end_headers();self.wfile.write(result);return
            if self.path==prefix+"icons":
                enable=self.headers.get("X-Hugin-Action")=="on"
                try:
                    if enable:flag.touch()
                    else:flag.unlink(missing_ok=True)
                except OSError:
                    self.send_error(500);return
                state["icons"]=enable
                self.send_response(204);self.end_headers();return
            ok=state.request_update(self.headers.get("X-Hugin-Action"))
            self.send_response(202 if ok else 409)
            self.end_headers()

        def do_GET(self):
            if self.headers.get("Host")!=f"127.0.0.1:{self.server.server_port}":
                self.send_error(404);return
            u=urllib.parse.urlsplit(self.path)
            if u.path==prefix: body=html;ctype="text/html; charset=utf-8"
            elif u.path.startswith(prefix+"icon/") and state and state.get("icons"):
                try:
                    body=classic_icon(folder/"icons",u.path[len(prefix+"icon/"):]);ctype="image/jpeg"
                except (OSError,ValueError,TypeError,KeyError):
                    self.send_error(404);return
            elif u.path in (prefix+"home",prefix+"catalog",prefix+"guide",prefix+"search",prefix+"pins",prefix+"detail",prefix+"account",prefix+"market-news",prefix+"backups",prefix+"rule",prefix+"alerts",prefix+"notifications",prefix+"trade-history") and self.headers.get("X-Forge-Panel")=="1":
                p=urllib.parse.parse_qs(u.query)
                q=p.get("q",[""])[0][:100]
                id=p.get("id",[""])[0][:200]
                if u.path==prefix+"home":x=hub.home_view(path,collector.market,int(time.time()))
                elif u.path==prefix+"catalog":x=hub.catalog(path,q)
                elif u.path==prefix+"guide":
                    x=hub.guide(path,id)
                    if x and x.get("kind")=="profession":
                        char=(state or {}).get("character")
                        if char:
                            cached=next((v for v in hub.account(folder,path,collector.market) if hub.identity(v)==hub.identity(char)),{})
                            char=hub.merge_snapshot(cached,char)
                        x["plan"]=hub.profession_plan(path,x,char,collector.market,int(time.time()))
                    elif x and x.get("kind")=="dungeon":
                        # Namn hämtas ur det lokala indexet, med ID som säker fallback.
                        ids=list({r["id"] for r in x["loot"] if type(r.get("id")) is int})
                        names={}
                        with connect(path) as db:
                            for offset in range(0,len(ids),500):
                                part=ids[offset:offset+500]
                                names.update(db.execute("SELECT id,name FROM knowledge WHERE kind='item' AND id IN ("+','.join('?' for _ in part)+")",part))
                        for r in x["loot"]:r["name"]=names.get(r["id"],"Item #"+str(r["id"]))
                elif u.path==prefix+"search":x=hub.search(path,q,collector.market)
                elif u.path==prefix+"pins":x=hub.pins(path)
                elif u.path==prefix+"account":x=hub.account(folder,path,collector.market)
                elif u.path==prefix+"market-news":x=hub.market_news(path,collector.market)
                elif u.path==prefix+"backups":x=hub.backup_names(folder)
                elif u.path==prefix+"alerts":x=hub.alerts(path,collector.market)
                elif u.path==prefix+"trade-history":x=hub.trade_history(path,{"30":30,"90":90}.get(p.get("days",[""])[0],0))
                elif u.path==prefix+"notifications":
                    x=hub.notification_center(path);x.update(native=native,enabled=hub.windows_notices_enabled(path))
                elif u.path==prefix+"rule":x=hub.get_rule(path,collector.market,id)
                else:
                    with connect(path) as db:
                        r=db.execute("SELECT detail FROM knowledge WHERE kind=? AND id=?",(p.get("kind",[""])[0],id)).fetchone()
                        x=json.loads(r[0]) if r else None
                body=json.dumps(x,ensure_ascii=False).encode();ctype="application/json"
            elif u.path==prefix+"state" and self.headers.get("X-Forge-Panel")=="1":
                body=json.dumps(state or {"log":"Launch Hugin.exe to enable sync"}).encode()
                ctype="application/json"
            elif u.path==prefix+"view" and self.headers.get("X-Forge-Panel")=="1":
                p=urllib.parse.parse_qs(u.query)
                q=p.get("q",[""])[0][:100]
                raw=p.get("id",[""])[0]
                selected=int(raw) if raw.isdigit() and len(raw)<12 else 0
                mode=p.get("mode",["supply"])[0]
                if mode not in ("supply","traded","deals"):mode="supply"
                raw_budget=p.get("budget",["100000"])[0]
                budget=min(int(raw_budget),10**12) if raw_budget.isdigit() and len(raw_budget)<14 else 100000
                raw_fee=p.get("fee",["5"])[0]
                fee=min(30,int(raw_fee)) if raw_fee.isdigit() and len(raw_fee)<3 else 5
                x=panel(path,collector.market,q,selected,mode,budget,fee)
                x["holdings"]=holding_ideas(path,x["market"],(state or {}).get("character"),int(time.time()))
                x["status"]=collector.status+(" · "+collector.context_status if collector.context_status else "")
                body=json.dumps(x,ensure_ascii=False).encode();ctype="application/json"
            else:self.send_error(404);return
            self.send_response(200);self.send_header("Content-Type",ctype)
            self.send_header("Content-Length",str(len(body)));self.send_header("Cache-Control","no-store")
            self.send_header("Content-Security-Policy","default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; img-src 'self' data:; connect-src 'self'; frame-ancestors 'none'; base-uri 'none'")
            self.send_header("Referrer-Policy","no-referrer");self.send_header("X-Content-Type-Options","nosniff")
            self.end_headers();self.wfile.write(body)
    server=ThreadingHTTPServer(("127.0.0.1",0),Handler)
    url=f"http://127.0.0.1:{server.server_port}"+prefix
    if not hasattr(state,"window"):print("FORGE Desktop ·",url,flush=True)
    print("Keep this window running. Ctrl+C stops collection.",flush=True)
    if collector.fetch:threading.Thread(target=collector.run,daemon=True).start()
    if open_browser and hasattr(state,"window"):state.window(server,url)
    elif open_browser:webbrowser.open(url)
    try:server.serve_forever()
    except KeyboardInterrupt:pass
    finally:server.server_close()

def main(state=None,argv=None):
    p=argparse.ArgumentParser()
    p.add_argument("--provider",choices=["offline","umbral","blizzard"],default="offline")
    p.add_argument("--region",choices=["eu","us"],default="eu")
    p.add_argument("--rules",choices=["normal","pvp","rp","rppvp"],default="pvp")
    p.add_argument("--side",choices=["horde","alliance","neutral"],default="horde")
    p.add_argument("--house",type=int)
    p.add_argument("--ruleset",type=int,default=2)
    p.add_argument("--database",type=Path,default=HERE/"local"/"market.sqlite3")
    p.add_argument("--import-community",type=Path)
    p.add_argument("--refresh-community",action="store_true")
    p.add_argument("--auto-community",action="store_true",help="Check community release every 12 hours")
    p.add_argument("--no-browser",action="store_true")
    a=p.parse_args(argv);init(a.database)
    if a.import_community or a.refresh_community:
        n=import_knowledge(a.database,a.import_community) if a.import_community else refresh_knowledge(a.database)
        print(f"Imported {n:,} community reference records.")
    fetch=None
    if a.provider=="umbral":
        fetch=lambda:fetch_umbral(a.region,a.rules,a.side)
    elif a.provider=="blizzard":
        if not a.house or not 1<=a.house<=10000:p.error("--house explicit ID required (verify mapping first)")
        print("Accept Blizzard Developer API terms in your developer portal before using this provider.")
        print(f"EU/US market mapping NOT verified: {a.region.upper()} house {a.house}. Commodities only.")
        client=os.getenv("FORGE_BLIZZARD_ID") or input("Client ID: ").strip()
        secret=os.getenv("FORGE_BLIZZARD_SECRET") or getpass("Client secret (not saved): ")
        if not client or not secret:p.error("Missing credentials")
        fetch=Blizzard(a.region,a.house,a.ruleset,client,secret).fetch
    if a.auto_community:
        def update_loop():
            while True:
                try:print(f"Community index: {refresh_knowledge(a.database):,} records",flush=True)
                except Exception as e:print("Community refresh failed:",type(e).__name__,flush=True)
                time.sleep(12*3600)
        threading.Thread(target=update_loop,daemon=True).start()
    if a.auto_community:
        def guides_loop():
            while True:
                status=[]
                for refresh,label in ((hub.refresh,"Class guides"),(hub.refresh_helper,"Profession & dungeon references")):
                    try:status.append(label+" "+refresh(a.database))
                    except Exception as e:
                        status.append(label+" refresh failed · cache retained")
                        print(label+" refresh failed:",type(e).__name__,flush=True)
                    if state is not None:state["guideStatus"]=" · ".join(status)
                time.sleep(6*3600)
        threading.Thread(target=guides_loop,daemon=True).start()
    def maintenance():
        while True:
            try:
                with connect(a.database) as db:prune(db,int(time.time()))
                if a.auto_community:
                    folder=a.database.parent
                    if not any((folder/"backups").glob(time.strftime("%Y%m%d")+"-*")):hub.backup(a.database,folder)
            except (sqlite3.Error,OSError):pass
            time.sleep(3600)
    threading.Thread(target=maintenance,daemon=True).start()
    serve(a.database,Collector(a.database,fetch,a.provider=="umbral" and (a.region,a.rules,a.side)==("eu","pvp","horde")),not a.no_browser,state)
if __name__=="__main__":main()
