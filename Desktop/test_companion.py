import os
import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from zipfile import ZipFile
import companion as c
from bridge import Reader


class CompanionTests(unittest.TestCase):
    def test_log(self):
        with tempfile.TemporaryDirectory() as d:
            p = Path(d)/"General.log"
            def frame(name, seq):
                raw = json.dumps(dict(name=name, money=3, level=2)).encode().hex()
                return f"FORGE2 1700000000 {seq} 1/1 {raw}\r\n".encode()
            r = Reader()
            p.write_bytes(frame("Bengt", 1)[:-1])
            self.assertIsNone(r.poll(p))
            with p.open("ab") as f:
                f.write(b"\n"+b"\x00"*70)
            self.assertEqual(r.poll(p)["name"], "Bengt")
            p.write_bytes(frame("Erik", 2)+b"\n"*200)
            self.assertEqual(r.poll(p)["name"], "Erik")
            p.write_bytes(b"FORGE2 1700000000 1 2/2 00\n")
            self.assertIsNone(r.poll(p))

    def test_private_release(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            for name in ("app", "local"):
                (root/name).mkdir()
            payload = root/"test.zip"
            with ZipFile(payload, "w") as z:
                for name in c.MODULES:
                    z.writestr("Desktop/"+name, 'VERSION = "1.2.3"')
                z.writestr("FORGE/FORGE.toc","## Version: 1.2.3\n")
            asset = dict(id=45, size=payload.stat().st_size, name="Hugin-1.2.3-update.zip",
                         digest="sha256:"+"0"*64)
            def remote(cmd, stdout, **kwargs):
                if cmd[-1].endswith("/latest"):
                    stdout.write(json.dumps(dict(tag_name="v1.2.3", draft=False,
                                prerelease=False, assets=[asset])).encode())
                else:
                    self.assertTrue(cmd[-1].endswith("/assets/45"))
                    stdout.write(payload.read_bytes())
            with patch.object(c.subprocess,"run",remote):
                with self.assertRaises(ValueError):
                    c.github(root,(1,0,0))
                self.assertFalse(list((root/"app").iterdir()))
                asset["digest"] = "sha256:"+c.updater.digest(payload)
                tag, staged = c.github(root,(1,0,0))
                self.assertEqual(staged.read_bytes(),payload.read_bytes())
                self.assertIsNone(c.github(root,(1,2,3)))
                addons = root/"_forever_"/"Interface"/"AddOns"
                addons.mkdir(parents=True)
                c.updater.install(staged,addons,"FORGE",closed=lambda:True)
                self.assertEqual(c.updater.version(addons/"FORGE/FORGE.toc"),(1,2,3))
