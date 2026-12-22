import gzip
import json
import sqlite3
import tempfile
import time
import unittest
from pathlib import Path
from unittest.mock import patch
import forge_desktop as f

NOW=int(time.time())
def house():
    return {"region":"eu","sets":[{"ruleset":"pvp","set":"A","label":"PvP","houses":{"horde":113},"empty":False}]}
def prices(ts=NOW):
    return {"region":"eu","set":"A","label":"PvP","house":113,"faction":"horde","ts":ts,
      "fields":["id","name","bkey","sfx","minp","mkt","qty","n","sold_per_day"],
      "rows":[[1,"Copper Ore","","",100,125,90,8,2.4],[2,"Fixture","","",50,90,7,2,3],
              [2,"Fixture of Bear","x","Bear",5,15,1,1,99]]}

class Tests(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory();self.path=Path(self.temp.name)/"forge.db";f.init(self.path)
    def tearDown(self):self.temp.cleanup()
    def test_umbral_identity_and_variants(self):
        k,t,rows=f.parse_umbral(house(),prices(),"eu","pvp","horde",NOW)
        self.assertEqual((k,t),("umbral:eu:113",NOW))
        self.assertEqual(set(rows),{1})
        self.assertEqual(rows[1],("Copper Ore",100,125,90,8,2.4))
        for change in ({"house":114},{"ts":NOW-8000},{"faction":"alliance"},{"label":"PvE"}):
            with self.assertRaises(ValueError):f.parse_umbral(house(),{**prices(),**change},"eu","pvp","horde",NOW)
    def test_commodity_units_and_dupes(self):
        rows=f.parse_commodities({"auctions":[{"id":1,"item":{"id":12},"quantity":4,"unit_price":80},{"id":2,"item":{"id":12},"quantity":96,"unit_price":120}]})
        self.assertEqual(rows[12],("Item #12",80,120,100,2,None))
        with self.assertRaises(ValueError):f.parse_commodities({"auctions":[{"id":1,"item":{"id":12},"quantity":4,"buyout":320}]})
        with self.assertRaises(ValueError):f.parse_commodities({"auctions":[{"id":1,"item":{"id":12},"quantity":4,"unit_price":80}]*2})
    def test_persistence_history_isolated(self):
        stamp=NOW//3600*3600+10
        if stamp>NOW:stamp-=3600
        key="umbral:eu:113";row={1:("Copper Ore",100,125,90,8,2.4)}
        self.assertTrue(f.store(self.path,key,stamp,row,stamp))
        self.assertFalse(f.store(self.path,key,stamp,row,stamp))
        self.assertTrue(f.store(self.path,key,stamp+60,{1:("Copper Ore",180,200,40,5,4)},stamp+60))
        self.assertTrue(f.store(self.path,key,stamp+120,{1:("Copper Ore",70,100,80,7,4)},stamp+120))
        f.store(self.path,"blizzard:eu:113",stamp+120,{1:("Item #1",900,None,2,1,None)},stamp+120)
        out=f.panel(self.path,key,"Copper",1)
        self.assertEqual(out["rows"][0]["low"],70)
        c=out["candles"][-1]
        self.assertEqual((c["open"],c["high"],c["low"],c["close"],c["samples"]),(100,180,70,70,3))
        self.assertEqual(f.panel(self.path,"blizzard:eu:113","1",1)["candles"][-1]["close"],900)
        with f.connect(self.path) as db:f.prune(db,NOW+31*86400)
        self.assertEqual(f.panel(self.path,key,"",1)["count"],0)
    def test_import_atomic(self):
        file=Path(self.temp.name)/"community.gz"
        data={"meta":{"schema":1,"build":"fixture"},"item":{"12":["Copper Ore",1,1,1,7]},
              "npc":{"3":["Trainer",None,10,10]},"quest":{"5":["Quest",10,8]},
              "recipe":{"9":{"m":12,"s":164,"l":1,"y":25,"g":40,"r":45,"re":{"12":2}}}}
        with gzip.open(file,"wt") as w:json.dump(data,w)
        self.assertEqual(f.import_knowledge(self.path,file),4)
        f.store(self.path,"blizzard:eu:113",NOW,{12:("Item #12",100,None,9,1,None)},NOW)
        out=f.panel(self.path,"blizzard:eu:113","Copper",12)
        self.assertEqual(out["rows"][0]["label"],"Copper Ore");self.assertEqual(out["community_build"],"fixture")
        self.assertEqual(len(out["knowledge"]),2)
        data["meta"]["schema"]=99
        with gzip.open(file,"wt") as w:json.dump(data,w)
        with self.assertRaises(ValueError):f.import_knowledge(self.path,file)
        self.assertEqual(len(f.panel(self.path,"blizzard:eu:113","Copper",12)["knowledge"]),2)
    def test_history_and_leads(self):
        day=NOW//86400*86400
        fixture={"region":"eu","house":113,"fields":["minp","mkt","qty"],"days":[day-i*86400 for i in range(1,6)],"items":{"1":[[100,200.3,25.5]]*5}}
        key="umbral:eu:113"
        rows=f.parse_umbral_history(fixture,"eu",113,key,NOW)
        f.store_reference(self.path,key,rows)
        f.store(self.path,key,NOW,{1:("Copper Ore",100,200,90,8,2.4)},NOW)
        out=f.panel(self.path,key,"",1,"deals",100)
        self.assertEqual(len(out["references"]),5)
        self.assertEqual(out["rows"][0]["gap"],50)
        self.assertEqual(f.panel(self.path,key,"",0,"deals",99)["rows"],[])
        self.assertEqual(len(f.panel(self.path,key,"",0,"traded")["rows"]),1)
        with self.assertRaises(ValueError):f.parse_umbral_history(fixture,"eu",114,key,NOW)
    def test_blizzard_flow(self):
        client=f.Blizzard("eu",113,2,"id","fake")
        def fake(url,**kw):
            if "oauth.battle.net" in url:
                self.assertEqual(kw["data"],b"grant_type=client_credentials")
                return {"access_token":"fake-token","expires_in":3600},{}
            self.assertEqual(kw["headers"]["Authorization"],"Bearer fake-token")
            if "/index?" in url:return {"auctions":[{"id":113}]},{}
            self.assertIn("/113/commodities?",url)
            return {"auctions":[{"id":1,"item":{"id":20},"quantity":5,"unit_price":100}]},{}
        with patch.object(f,"http_json",fake):
            k,t,rows=client.fetch()
            self.assertEqual(k,"blizzard:eu:113");self.assertEqual(rows[20][1],100)
    def test_external_context_scoped_fresh_and_separate(self):
        h={"key":"eu-2-113","region":"eu","ruleset":2,"grp":1,"house":113,"faction":"horde","snapshot":NOW*1000}
        fields=["ask","median","listed","vol24","sure24","flowHours","added24","cancelled24","expired24","depth5","ask2","open7d"]
        tk={"house":h,"t":NOW*1000,"f":fields,"items":[{"id":12,"o":[100,120,90,35,12,24,44,7,3,20,110,125]},{"id":13,"nc":1,"o":[1]*12}]}
        gold={"market":"forever.pvp.horde.eu","cut":0.05,"updated":NOW,"items":[{"id":12,"min":100,"median":120,"qty":90,"perDay":55},{"id":13,"mixed":True,"min":1,"median":1,"qty":1}]}
        stamp,rows=f.parse_tk(tk,NOW)
        self.assertEqual(set(rows),{12});self.assertTrue(f.store_context(self.path,"tk",stamp,rows,NOW))
        self.assertFalse(f.store_context(self.path,"tk",stamp,rows,NOW))
        stamp,grows=f.parse_gold(gold,NOW);self.assertEqual(set(grows),{12})
        f.store_context(self.path,"gold",stamp,grows,NOW)
        f.store(self.path,f.CONTEXT_MARKET,NOW,{12:("Copper",100,200,90,8,2.4)},NOW)
        out=f.panel(self.path,f.CONTEXT_MARKET,"Copper",12)
        self.assertEqual(out["rows"][0]["daily"],2.4)
        self.assertEqual([r["estimated"] for r in out["external_context"]],[55,35])
        self.assertEqual(out["external_context"][1]["sure"],12)
        self.assertEqual(f.panel(self.path,"umbral:eu:114","",12)["external_context"],[])
        with patch.object(f.time,"time",return_value=NOW+7201):
            self.assertTrue(all(r["stale"] for r in f.panel(self.path,f.CONTEXT_MARKET,"",12)["external_context"]))
        for invalid in ({**tk,"house":{**h,"grp":2}},{**tk,"t":(NOW-8000)*1000},
                        {**tk,"items":[{"id":12,"o":[100,120,90,10,12,24,44,7,3,20,110,125]}]}):
            with self.assertRaises(ValueError):f.parse_tk(invalid,NOW)
        with self.assertRaises(ValueError):f.parse_gold({**gold,"market":"forever.pvp.alliance.eu"},NOW)
        with f.connect(self.path) as db:f.prune(db,NOW+31*86400)
        self.assertEqual(f.panel(self.path,f.CONTEXT_MARKET,"",12)["external_context"],[])
    def test_forever_history_completed_days_and_scope(self):
        from datetime import datetime, timezone
        iso=lambda t:datetime.fromtimestamp(t,timezone.utc).isoformat()
        day=NOW//86400*86400
        h={"region":"eu","house_id":113,"house_key":21,"ruleset_id":2,"house_type":"real","last_snapshot":iso(NOW)}
        d={"house":h,"item":{"item_id":12},"resolution":"day","points":[{"ts":iso(x),"min_unit":100,"median_unit":150,"quantity":20} for x in (day-86400,day)]}
        self.assertEqual(f.parse_forever_history(d,21,12,NOW),[(f.CONTEXT_MARKET,12,day-86400,100,150,20)])
        with self.assertRaises(ValueError):f.parse_forever_history(d,21,13,NOW)
        with self.assertRaises(ValueError):f.parse_forever_history({**d,"house":{**h,"house_type":"unified"}},21,12,NOW)
    def test_supplement_failure_isolation(self):
        gold={"market":"forever.pvp.horde.eu","cut":0.05,"updated":NOW,"items":[{"id":12,"min":100,"median":120,"qty":90,"perDay":55}]}
        def fetch(url,**kwargs):
            if url==f.GOLD:return gold,{}
            raise OSError("fixture offline")
        with patch.object(f,"http_json",fetch):
            status=f.supplement(self.path)
        self.assertIn("tk: cached",status);self.assertIn("gold: active",status)
        self.assertEqual(f.panel(self.path,f.CONTEXT_MARKET,"",12)["external_context"][0]["estimated"],55)
if __name__=="__main__":unittest.main(verbosity=2)
