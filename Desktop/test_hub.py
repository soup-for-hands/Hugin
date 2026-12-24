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
    def test_home_layout_and_watch(self):
        now=1800000000
        self.assertEqual(h.home_view(self.path,"",now)["panels"],list(h.HOME_PANELS))
        h.save_layout(self.path,["prices","favorites"])
        for bad in ([],["prices","prices"],["unknown"],[{}],"roster",None):
            with self.assertRaises(ValueError):h.save_layout(self.path,bad)
        h.pin(self.path,dict(kind="market",id="2770",name="Copper Ore"))
        h.pin(self.path,dict(kind="item",id="2841",name="Bronze Bar"))
        f.store(self.path,"horde",now,{2770:("Copper Ore",120,110,5,1,1)},now)
        with sqlite3.connect(self.path) as db:
            db.executemany("INSERT INTO watch_hour VALUES(?,?,?,?,?,?)",
                [("horde",2770,now-age,price,110,5) for age,price in ((604800,150),(86400,100),(3600,110))])
        view=h.home_view(self.path,"",now)
        self.assertEqual(view["panels"],["prices","favorites"])
        self.assertEqual(len(view["watches"]),1)
        w=view["watches"][0]
        self.assertEqual((w["low"],w["day"],w["week"]),(120,20.0,-20.0))
        self.assertEqual(w["history"],[[now-86400,100],[now-3600,110]])
        for key,t in (("other",now),("horde",now+7201),("horde",now-1)):
            self.assertIsNone(h.home_view(self.path,key,t)["watches"][0]["low"])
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

    def test_profession_projection(self):
        import time
        now=int(time.time());market="umbral:eu:113"
        step={"a":100,"b":112,"y":100,"g":115,"materials":[{"id":2838,"name":"Item #2838","count":1}]}
        d={"name":"Blacksmithing","mode":"craft","routes":{"h":[step]},"ranks":[{"max":150},{"max":225}]}
        x={"name":"Bengt Hoven","stamp":now,"skills":[{"name":"Blacksmithing","rank":101,"cap":150}],"bags":[{"id":2838,"count":4,"name":"Heavy Stone"}],"bank":[{"id":2838,"count":8}],"bankStamp":now-20000,"market":{"status":"Match","side":"Horde","region":"EU","rules":"PvP"}}
        f.store(self.path,market,now,{2838:("Heavy Stone",150,150,100,10,5)},now)
        plan=h.profession_plan(self.path,d,x,market,now)
        self.assertEqual((plan["target"],plan["crafts"]),(112,22))
        m=plan["materials"][0]
        self.assertEqual((m["needed"],m["missing"],m["afterBank"],m["price"],m["name"]),(22,18,10,150,"Heavy Stone"))
        self.assertIsNone(h.profession_plan(self.path,d,dict(x,bags=None),market,now)["materials"][0]["missing"])
        self.assertIsNone(h.profession_plan(self.path,d,x,market,now+7201)["materials"][0]["price"])
        self.assertIsNone(h.profession_plan(self.path,d,x,"other",now)["materials"][0]["price"])
        capped=dict(x,skills=[{"name":"Blacksmithing","rank":150,"cap":150}])
        self.assertEqual(h.profession_plan(self.path,d,capped,market,now)["training"]["max"],225)
        limited=dict(x,skills=[{"name":"Blacksmithing","rank":101,"cap":105}])
        self.assertEqual(h.profession_plan(self.path,d,limited,market,now)["target"],105)

    def test_helper_checksum_and_atomic_replacement(self):
        import io,zipfile
        from unittest.mock import patch
        data=io.BytesIO()
        with zipfile.ZipFile(data,"w") as z:
            for k in h.HELPER_FILES:z.writestr("ForeverDB_Helper/Data/"+k,"fake")
            z.writestr("ForeverDB_Helper/NOTICE.txt","notice")
            z.writestr("ForeverDB_Helper/LICENSE.txt","license")
        raw=data.getvalue()
        manifest={"addon":{"version":"1","url":"downloads/ForeverDB.zip?v=ab","bytes":len(raw),"sha256":hashlib.sha256(raw).hexdigest()}}
        def get(url,limit):return json.dumps(manifest).encode() if url==h.MANIFEST else raw
        with sqlite3.connect(self.path) as db:
            db.execute("INSERT INTO guides VALUES('warrior:arms','Warrior Arms','{}')")
            db.execute("INSERT INTO guides VALUES('profession:old','Old','{}')")
        with patch.object(h,"parse_helper",return_value=[{"id":"profession:new","name":"New"}]):
            self.assertEqual(h.refresh_helper(self.path,get),"1")
        self.assertEqual({r["id"] for r in h.catalog(self.path,"")["rows"]},{"warrior:arms","profession:new"})
        manifest["addon"]["sha256"]="0"*64
        with self.assertRaises(ValueError):h.refresh_helper(self.path,get)
        self.assertEqual(len(h.catalog(self.path,"")["rows"]),2)
        with self.assertRaises(ValueError):h.embedded_table('ns.foo = [=[return os.execute("bad")]=]','ns.foo')

    def test_notification_center_and_windows_queue(self):
        import time
        now=int(time.time());market="umbral:eu:113"
        h.add_notification(self.path,"release:1","update","Update","Restart",now)
        h.add_notification(self.path,"release:1","update","Duplicate","Restart",now)
        with sqlite3.connect(self.path) as db:
            db.execute("INSERT INTO price_alerts VALUES(?,?,?,?,?,?)",(market,1,now,"below",100,90))
        h.sync_notifications(self.path,now);h.sync_notifications(self.path,now)
        self.assertEqual(h.notification_center(self.path)["unread"],2)
        h.set_windows_notices(self.path,True)
        self.assertTrue(h.windows_notices_enabled(self.path))
        self.assertEqual(h.queue_windows_notice(self.path,self.path.parent,True,now),2)
        note=self.path.parent/"tray-note"
        self.assertIn("2 new Hugin notifications",note.read_bytes().decode("utf-16-le"))
        self.assertEqual(h.queue_windows_notice(self.path,self.path.parent,True,now),0)
        note.unlink();self.assertEqual(h.queue_windows_notice(self.path,self.path.parent,True,now),0)
        h.mark_notifications(self.path,"release:1")
        self.assertEqual(h.notification_center(self.path)["unread"],1)
        h.mark_notifications(self.path,"all")
        self.assertEqual(h.notification_center(self.path)["unread"],0)
        h.set_windows_notices(self.path,False)
        self.assertFalse(h.windows_notices_enabled(self.path))
        note.write_text("pending")
        h.queue_windows_notice(self.path,self.path.parent,False,now)
        self.assertFalse(note.exists())

    def test_persistent_archive_id_undo_and_rotation(self):
        import time
        now=int(time.time());epoch="1797930000-123456"
        t={"uid":1,"id":1,"kind":"Sell","name":"Ore","count":1,"total":100,"at":now,"gain":-20,"evidence":"receipt","receipt":1}
        r={"uid":2,"name":"Ore","at":now,"gross":110,"net":100,"count":1,"gain":-20,"booked":1}
        x={"name":"Bengt Hoven","guid":"A","stamp":now,"money":100,"level":27,"ledger":{"epoch":epoch,"serial":3,"undone":[]},"trades":[t],"receipts":[r,dict(r,uid=3)]}
        self.assertTrue(h.archive_packet(self.path,x));self.assertTrue(h.archive_packet(self.path,x))
        d=h.trade_history(self.path)
        self.assertEqual((d["receiptCount"],d["receiptNet"],d["matchedGain"],d["matchedCount"]),(2,200,-20,1))
        self.assertTrue(h.archive_packet(self.path,dict(x,stamp=now+1,trades=[],receipts=[])))
        self.assertEqual(h.trade_history(self.path)["records"],3)
        self.assertTrue(h.archive_packet(self.path,dict(x,stamp=now+2,trades=[],ledger=dict(x["ledger"],serial=4,undone=[1]))))
        self.assertEqual(h.trade_history(self.path)["matchedCount"],0)
        self.assertEqual(h.trade_history(self.path)["receiptNet"],200)
        self.assertFalse(h.archive_packet(self.path,x))
        self.assertTrue(h.archive_packet(self.path,dict(x,guid="B",name="Alt")))
        self.assertEqual(h.trade_history(self.path)["receiptCount"],4)
        # En resetad epoch får inte räknas ihop med den äldre för samma karaktär.
        self.assertTrue(h.archive_packet(self.path,dict(x,stamp=now+3,ledger=dict(x["ledger"],epoch="1797930001-654321"))))
        d=h.trade_history(self.path);self.assertEqual(d["receiptCount"],4);self.assertEqual(d["excluded"],2)
        changed=dict(x,stamp=now+4,trades=[dict(t,total=101)],ledger=dict(x["ledger"],epoch="1797930001-654321"))
        self.assertFalse(h.archive_packet(self.path,changed));self.assertEqual(h.trade_history(self.path)["conflicts"],1)

    def test_inventory_valuation_is_partial(self):
        import time
        now=int(time.time());cache=self.path.with_name("character.json");market="umbral:eu:113"
        x={"name":"Bengt","guid":"B","stamp":now,"money":100,"level":27,"market":{"status":"Match","side":"Horde","region":"EU","rules":"PvP"},"bags":[{"id":1,"name":"Ore","count":3},{"id":2,"name":"Unknown","count":5}],"bank":[{"id":1,"name":"Ore","count":6}]}
        h.remember(cache,[x]);f.store(self.path,market,now,{1:("Ore",100,100,10,3,5)},now)
        a=h.account(cache.parent,self.path,market)[0]
        self.assertEqual((a["bagAskValue"],a["bagPricedUnits"],a["bagUnits"],a["bankAskValue"]),(300,3,8,600))
        self.assertIsNone(h.account(cache.parent,self.path,"other")[0]["bankAskValue"])
