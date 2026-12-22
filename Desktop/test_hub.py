import json
import hashlib
import tempfile
import unittest
import sqlite3
from pathlib import Path
import forge_desktop as f
import bridge as h

class Hub(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.path=Path(self.tmp.name)/"store.sqlite3"
        f.init(self.path)
    def tearDown(self):
        self.tmp.cleanup()
    def test_parser(self):
        self.assertEqual(h.parse_table('{a={1,2},b=T[1]}',{"T":["abc"]}),{"a":[1,2],"b":"abc"})
        with self.assertRaises(ValueError):h.parse_table('{x=os.execute("danger")}')
    def test_identity_and_account(self):
        cache=self.path.with_name("character.json")
        a={"stamp":100,"name":"Bengt","class":"Warrior","guid":"A","money":100,"bags":[]}
        b=dict(a,guid="B",money=200)
        h.remember(cache,[a,b])
        h.remember(cache,[dict(a,stamp=90,money=5)])
        self.assertEqual(sum(r["money"] for r in h.account(cache.parent,self.path,"")),300)
    def test_bank_snapshot_survives_closed_bank(self):
        cache=self.path.with_name("character.json")
        a={"stamp":100,"name":"Bengt","class":"Warrior","guid":"A","money":100,"bags":[],"bank":[{"id":1,"count":3}]}
        h.remember(cache,[a]);h.remember(cache,[dict(a,stamp=105,bank=None)])
        row=h.account(cache.parent,self.path,"")[0]
        self.assertEqual(row["bank"][0]["count"],3)
        self.assertEqual(row["bankStamp"],100)
    def test_pin_backup_search(self):
        h.pin(self.path,{"kind":"guide","id":"warrior:arms","name":"Arms"})
        self.assertEqual(h.pins(self.path)[0]["name"],"Arms")
        dest=h.backup(self.path,self.path.parent)
        self.assertEqual(h.pins(dest/"market.sqlite3"),h.pins(self.path))
        with sqlite3.connect(self.path) as db:
            db.execute("INSERT INTO guides VALUES('warrior:arms','Warrior Arms','{}')")
            db.execute("INSERT INTO knowledge VALUES('item',2770,'Copper Ore','{}')")
        self.assertEqual(h.search(self.path,"Copper","")[0]["id"],"2770")
        self.assertEqual(h.catalog(self.path,"arms")["rows"][0]["id"],"warrior:arms")
    def test_restore(self):
        path=self.path.parent/"market.sqlite3"
        f.init(path);h.pin(path,{"kind":"market","id":"1","name":"One"})
        backup=h.backup(path,path.parent)
        h.pin(path,{"kind":"market","id":"2","name":"Two"})
        h.request_restore(path.parent,backup.name)
        self.assertEqual(h.restore_pending(path.parent),backup.name)
        self.assertEqual(len(h.pins(path)),1)
        self.assertTrue(list(path.parent.glob("before-restore-*")))
        with self.assertRaises(ValueError):h.request_restore(path.parent,"../bad")
    def test_hourly_rule(self):
        import time
        now=int(time.time())
        market="umbral:eu:113"
        h.set_rule(self.path,{"id":12,"market":market,"below":100,"above":200})
        with sqlite3.connect(self.path) as db:
            db.execute("UPDATE price_rules SET created=?",(now-7200,))
            db.executemany("INSERT INTO watch_hour VALUES(?,?,?,?,?,?)",[(market,12,now-7200,150,150,5),(market,12,now-3600,90,90,5),(market,12,now,80,80,5)])
        h.eval_price_rules(self.path,market);h.eval_price_rules(self.path,market)
        self.assertEqual(len(h.alerts(self.path,market)),1)
        self.assertEqual(h.alerts(self.path,market)[0]["price"],90)
        data={"region":"eu","house":113,"item":12,"res":"1h","bkey":"","fields":["ts","minp","mkt","med","qty"],"points":[[now,80,90,100,5]]}
        self.assertEqual(f.parse_watch_history(data,"eu",113,market,12,now),[(market,12,now,80,90,5)])
        with self.assertRaises(ValueError):f.parse_watch_history(data,"eu",113,market,13,now)
    def test_holdings_require_owned_fresh_and_correct_scope(self):
        import time
        now=int(time.time())
        key=f.CONTEXT_MARKET; day=now//86400*86400
        f.store_reference(self.path,key,[(key,1,day-i*86400,100,100,10) for i in range(1,6)])
        f.store(self.path,key,now,{1:("Ore",150,150,10,3,5)},now)
        char={"stamp":now,"market":{"status":"Match","region":"EU","rules":"PvP","side":"Horde","fee":5},"bags":[{"id":1,"count":2}]}
        self.assertEqual(f.holding_ideas(self.path,key,char,now)[0]["net"],285)
        self.assertEqual(f.holding_ideas(self.path,key,dict(char,bags=[]),now),[])
        self.assertEqual(f.holding_ideas(self.path,key,dict(char,stamp=now-301),now),[])
    def test_manifest_corruption_keeps_old(self):
        with sqlite3.connect(self.path) as db:
            db.execute("INSERT INTO guides VALUES('old','Old','{}')")
        manifest={"data":{"version":"new","files":[{"path":"Data/"+n,"url":"downloads/addon-data/"+n+"?v=ab","bytes":3,"sha256":hashlib.sha256(b"abc").hexdigest()} for n in h.FILES]}}
        with self.assertRaises(ValueError):h.refresh(self.path,lambda url,limit:json.dumps(manifest).encode() if url==h.MANIFEST else b"bad")
        self.assertEqual(h.catalog(self.path,"")["rows"][0]["name"],"Old")
