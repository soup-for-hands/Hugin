import json
import subprocess
import sys
import sqlite3
import tempfile
import time
import urllib.error
import urllib.request
from pathlib import Path
import forge_desktop as f
with tempfile.TemporaryDirectory() as d:
    p=Path(d)/"test.sqlite3";f.init(p);now=int(time.time())
    f.store(p,"umbral:eu:113",now,{12:("Copper Ore",100,200,900,20,5)},now)
    with sqlite3.connect(p) as db:db.execute("INSERT INTO guides VALUES(?,?,?)",("profession:test","Test profession",json.dumps({"id":"profession:test","name":"Test profession","kind":"profession","mode":"craft"})))
    f.hub.add_notification(p,"event:1","update","Test update","Test",now)
    srv=subprocess.Popen([sys.executable,"forge_desktop.py","--database",str(p),"--no-browser"],stdout=subprocess.PIPE,text=True)
    try:
        url=next(s.split(" · ",1)[1].strip() for s in srv.stdout if "http://" in s)
        page=urllib.request.urlopen(url,timeout=5)
        assert b'Market overview' in page.read() and "frame-ancestors 'none'" in page.headers["Content-Security-Policy"]
        req=urllib.request.Request(url+"view?q=Copper&id=12",headers={"X-Forge-Panel":"1"})
        data=json.load(urllib.request.urlopen(req,timeout=5))
        assert data["rows"][0]["label"]=="Copper Ore" and data["candles"][0]["open"]==100
        for route in ("catalog?q=Test","guide?id=profession%3Atest"):
            x=json.load(urllib.request.urlopen(urllib.request.Request(url+route,headers={"X-Forge-Panel":"1"}),timeout=5))
            if route.startswith("catalog"):assert x["rows"][0]["id"]=="profession:test"
            else:assert x["plan"]["skill"] is None
        request=lambda route,**kw:urllib.request.Request(url+route,headers={"X-Forge-Panel":"1","Origin":url.split("/",3)[0]+"//"+url.split("/",3)[2]},**kw)
        assert urllib.request.urlopen(request("layout",data=b'["prices","roster"]'),timeout=5).status==204
        assert json.load(urllib.request.urlopen(request("home"),timeout=5))["panels"]==["prices","roster"]
        for code in (400,403):
            bad=request("layout",data=b'["prices","prices"]')
            if code==403:bad.add_header("Origin","https://example.invalid")
            try:urllib.request.urlopen(bad,timeout=5);raise AssertionError("Not denied")
            except urllib.error.HTTPError as e:assert e.code==code
        assert json.load(urllib.request.urlopen(request("notifications"),timeout=5))["unread"]==1
        assert urllib.request.urlopen(request("notification-read",data=b"all",method="POST"),timeout=5).status==204
        assert json.load(urllib.request.urlopen(request("notifications"),timeout=5))["unread"]==0
        for bad in [urllib.request.Request(url+"view"),urllib.request.Request(url+"view",headers={"X-Forge-Panel":"1","Host":"evil.example"})]:
            try:urllib.request.urlopen(bad,timeout=5);raise AssertionError("Not denied")
            except urllib.error.HTTPError as e:assert e.code==404
        print("PASS: loopback HTTP dashboard serves stored data without WoW; header and host restrictions")
    finally:srv.terminate();srv.wait(timeout=5)
