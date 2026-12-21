import json
import tempfile
import unittest
import zipfile
from pathlib import Path
import update_addons as u

class Tests(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory()
        self.root=Path(self.temp.name);self.addons=self.root/"_forever_"/"Interface"/"AddOns";self.addons.mkdir(parents=True)
        self.wtf=self.root/"_forever_"/"WTF";self.wtf.mkdir();(self.wtf/"keep").write_text("unchanged")
    def tearDown(self):self.temp.cleanup()
    def archive(self,name="FORGE",v="0.24.0",extra=None):
        p=self.root/f"{name}-{v}-Test.zip"
        with zipfile.ZipFile(p,"w") as z:
            z.writestr(f"{name}/{name}.toc",f"## Version: {v}\nCore.lua")
            z.writestr(f"{name}/Core.lua","-- fixture")
            if name=="ForeverDB":z.writestr("ForeverDB/ForeverDB_API.lua","-- fixture")
            if extra:z.writestr(extra,"invalid")
        return p
    def test_backup_digest_and_version(self):
        closed=lambda:True
        a=self.archive(v="0.23.0");u.install(a,self.addons,"FORGE",closed=closed)
        b=self.archive()
        with self.assertRaises(ValueError):u.install(b,self.addons,"FORGE",expected="bad",closed=closed)
        self.assertIn("Installed",u.install(b,self.addons,"FORGE",expected=u.digest(b),closed=closed))
        self.assertEqual(u.version(self.addons/"FORGE"/"FORGE.toc"),(0,24,0))
        self.assertIn("Already current",u.install(a,self.addons,"FORGE",closed=closed))
        self.assertEqual(len(list((self.addons.parent/"FORGE-backups").iterdir())),1)
        self.assertEqual((self.wtf/"keep").read_text(),"unchanged")
    def test_running_game_and_traversal(self):
        a=self.archive()
        with self.assertRaises(RuntimeError):u.install(a,self.addons,"FORGE",closed=lambda:False)
        b=self.archive(extra="FORGE/../bad")
        with self.assertRaises(ValueError):u.install(b,self.addons,"FORGE",closed=lambda:True)
        self.assertFalse((self.addons/"FORGE").exists())
    def test_community_collision(self):
        a=self.archive("ForeverDB")
        target=self.addons/"ForeverDB";target.mkdir();(target/"ForeverDB.toc").write_text("## Title: other")
        with self.assertRaises(ValueError):u.install(a,self.addons,"ForeverDB",closed=lambda:True)
        self.assertEqual((target/"ForeverDB.toc").read_text(),"## Title: other")
    def test_friend_manifest(self):
        a=self.archive()
        (self.root/"forge-latest.json").write_text(json.dumps({"filename":a.name,"version":"0.24.0","sha256":u.digest(a)}))
        self.assertIn("Installed",u.shared_update(self.addons,self.root,closed=lambda:True))
        self.assertIn("Already current",u.shared_update(self.addons,self.root,closed=lambda:True))
if __name__=="__main__":unittest.main(verbosity=2)
