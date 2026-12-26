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

    def test_optional_attribute_payload(self):
        r=Reader()
        def feed(stats,seq):
            raw=json.dumps(dict(name="Bengt Hoven",money=3,level=27,stats=stats)).encode()
            r.line(f"FORGE2 1700000000 {seq} 1/1 {raw.hex()}".encode())
        feed([{"key":"dodge","value":0},{"key":"strength","value":120}],1)
        self.assertEqual(r.packet["stats"][0]["value"],0)
        feed([{"key":["wrong"],"value":5}],2)
        self.assertIsNone(r.packet["stats"])
        feed([{"key":"strength","value":"unknown"}],3)
        self.assertIsNone(r.packet["stats"])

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


class UpdateTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.addons = self.root/"_forever_/Interface/AddOns"
        self.toc = self.addons/"FORGE/FORGE.toc"
        self.toc.parent.mkdir(parents=True)
        self.toc.write_text("## Version: 0.25.2\n")
        self.payload = self.root/"addon.zip"
        with ZipFile(self.payload, "w") as z:
            z.writestr("FORGE/FORGE.toc", "## Version: 0.25.3\n")
            z.writestr("WTF/settings", "bad")

    def test_running(self):
        c.apply(self.payload,self.addons,(0,25,3))
        self.assertEqual(c.updater.version(self.toc),(0,25,3))
        self.assertFalse((self.root/"_forever_/WTF").exists())

    def test_lock(self):
        with patch.object(c.os,"replace",side_effect=PermissionError):
            with self.assertRaises(PermissionError):
                c.apply(self.payload,self.addons,(0,25,3))
        self.assertEqual(c.updater.version(self.toc),(0,25,2))

    def test_rollback(self):
        replace = os.replace
        def fail(src,dst):
            if dst == self.toc.parent and src.name == "FORGE":
                raise PermissionError()
            replace(src,dst)
        with patch.object(c.os,"replace",fail):
            with self.assertRaises(PermissionError):
                c.apply(self.payload,self.addons,(0,25,3))
        self.assertEqual(c.updater.version(self.toc),(0,25,2))

    def test_mismatch(self):
        with self.assertRaises(ValueError):
            c.apply(self.payload,self.addons,(0,25,4))
        self.assertEqual(c.updater.version(self.toc),(0,25,2))

    def test_panel(self):
        state = c.Panel()
        state["action"]="Update"
        self.assertFalse(state.request_update("Install"))
        self.assertTrue(state.request_update("Update"))
        self.assertFalse(state.request_update("Update"))

class DesktopWindowTests(unittest.TestCase):
    def test_incomplete_release(self):
        import runpy
        latest=runpy.run_path(str(Path(__file__).resolve().parents[1]/"packaging/start.py"))["latest"]
        with tempfile.TemporaryDirectory() as folder:
            root=Path(folder)
            for name in ("0.9.9","0.10.0","0.11.0"):
                (root/name).mkdir()
                for module in (*c.MODULES,"addon.zip"):
                    (root/name/module).write_bytes(b"test")
            (root/"0.11.0/index.html").unlink()
            self.assertEqual(latest(root).name,"0.10.0")

    def test_offline_snapshot(self):
        import json
        with tempfile.TemporaryDirectory() as folder:
            root=Path(folder)
            cache=root/"character.json"
            cache.write_text(json.dumps({"name":"Bengt","stamp":42}))
            state={}
            with patch("bridge.time.sleep",side_effect=KeyboardInterrupt),self.assertRaises(KeyboardInterrupt):
                c.bridge.watch(root/"missing",state,cache)
            self.assertEqual(state["character"]["name"],"Bengt")

    def test_icon_cache(self):
        with tempfile.TemporaryDirectory() as folder:
            root=Path(folder)
            with self.assertRaises(ValueError):
                c.forge_desktop.classic_icon(root,"../1")
            (root/"42.jpg").write_bytes(b"cache")
            self.assertEqual(c.forge_desktop.classic_icon(root,"42"),b"cache")

class GameDiscoveryTests(unittest.TestCase):
    def test_multiple_and_duplicates(self):
        with tempfile.TemporaryDirectory() as folder:
            roots=[Path(folder)/n for n in ('Game A','Game B')]
            for p in roots:
                (p/'_forever_/Interface/AddOns').mkdir(parents=True)
            folders=[p/'_forever_/Interface/AddOns' for p in roots]
            self.assertEqual(c.discover([*roots,*folders,roots[0]/'_forever_',Path(folder)/'unknown']),folders)
            self.assertEqual(c.game_path('"'+str(folders[0].parent)+'"'),folders[0])

    def test_reject_unrelated(self):
        with tempfile.TemporaryDirectory() as folder:
            retail=Path(folder)/'_retail_/Interface/AddOns'
            retail.mkdir(parents=True)
            for value in (str(retail),str(retail.parent.parent),'','relative',str(retail)+'\nother'):
                with self.assertRaises(ValueError):
                    c.game_path(value)

class FlightTests(unittest.TestCase):
    def test_flight_log(self):
        reader=c.bridge.Reader()
        reader.line(b"2026 [Info] HUGIN_FLIGHT 1700000000 1")
        self.assertEqual(reader.flight,(1700000000,True))
        reader.line(b"HUGIN_FLIGHT 1700000001 0 trailing")
        self.assertEqual(reader.flight,(1700000000,True))
        reader.line(b"HUGIN_FLIGHT 1700000002 0")
        self.assertEqual(reader.flight,(1700000002,False))
        self.assertIsNone(reader.packet)

    def test_flight_transitions(self):
        from unittest.mock import Mock
        with tempfile.TemporaryDirectory() as d,patch.object(c.time,"time",return_value=1000) as now:
            panel=c.Panel()
            window=Mock()
            controller=c.FlightOverlay(Path(d),panel,window)
            self.assertTrue(panel["flightAuto"])
            controller.tick("off")
            controller.flight(1000,True)
            controller.tick()
            window.open.assert_not_called()
            controller.flight(1000,False)
            controller.tick("on")
            self.assertTrue(c.FlightOverlay(Path(d),c.Panel(),window).panel["flightAuto"])
            controller.flight(998,True)
            controller.tick()
            window.open.assert_not_called()
            controller.flight(1001,True)
            controller.tick()
            controller.tick()
            window.open.assert_called_once_with(True)
            controller.flight(1002,False)
            controller.tick()
            window.hide.assert_called_once()
            controller.tick("open")
            self.assertTrue(panel["flightVisible"])
            controller.tick("hide")
            controller.flight(1003,True)
            controller.tick()
            controller.tick("hide")
            controller.tick()
            self.assertFalse(panel["flightVisible"])
            controller.tick("open")
            now.return_value=1070
            controller.tick()
            self.assertFalse(panel["flightVisible"])
            self.assertFalse(controller.request("arbitrary"))
            controller.tick("off")
            self.assertFalse(panel["flightAuto"])

    def test_game_package(self):
        with tempfile.TemporaryDirectory() as d:
            folder=Path(d)
            archive=folder/"addon.zip"
            src=Path(c.__file__).parent/"Nattvarvet"
            with ZipFile(archive,"w") as z:
                for name in c.GAME_FILES:
                    z.write(src/name,"Desktop/Nattvarvet/"+name)
                for name in ("frame.html","crest.webp","game.css"):
                    z.write(src.parent/"FlightFrame"/name,"Desktop/Nattvarvet/"+name)
                z.writestr("Desktop/Nattvarvet/three.min.js","// fixture")
                z.writestr("Desktop/Nattvarvet/THREE-LICENSE.txt","fixture")
                z.writestr("Desktop/Nattvarvet/../unexpected","bad")
            page=c.prepare_game(folder,archive)
            self.assertFalse((folder/"unexpected").exists())
            self.assertEqual(page.name,"frame.html")
            self.assertIn('src="play.html"',page.read_text("utf-8"))
            self.assertIn('src="crest.webp"',page.read_text("utf-8"))
            page=page.with_name("play.html")
            self.assertIn('href="game.css"',page.read_text("utf-8"))
            self.assertIn('src="three.min.js"',page.read_text("utf-8"))
            self.assertNotIn("cdnjs.cloudflare.com",page.read_text("utf-8"))
            for name in c.GAME_FILES:
                self.assertEqual((page.parent/name).read_bytes(),(src/name).read_bytes())

    def test_overlay_preferences_and_landing(self):
        from unittest.mock import Mock
        with tempfile.TemporaryDirectory() as d,patch.object(c.time,'time',return_value=1000):
            w=Mock()
            controller=c.FlightOverlay(Path(d),c.Panel(),w)
            for action in ('land-off','top-off','compact'):
                controller.tick(action)
            w.configure.assert_called_with('compact',False,True)
            panel=c.Panel()
            controller=c.FlightOverlay(Path(d),panel,w)
            self.assertFalse(panel['flightTop'] or panel['flightLand'])
            self.assertEqual(panel['flightSize'],'compact')
            controller.flight(1000,True)
            controller.tick()
            controller.flight(1001,False)
            controller.tick()
            w.open.assert_called_once_with(True)
            w.hide.assert_not_called()
            self.assertTrue(panel['flightVisible'])
            w.shown.return_value=False
            controller.tick()
            self.assertFalse(panel['flightVisible'])
            controller.tick('off')
            self.assertFalse(c.FlightOverlay(Path(d),c.Panel(),w).panel['flightAuto'])

class DesktopUpdates(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root=Path(tmp.name)
        self.panel=c.Panel()
        self.session=c.UpdateSession(self.root,self.panel)
        self.payload=self.root/"addon.zip"
        with ZipFile(self.payload,"w") as z:
            z.writestr("FORGE/FORGE.toc","## Version: 9.1.0\n")
        env=patch.dict(os.environ,HUGIN_TRAY="1")
        env.start()
        self.addCleanup(env.stop)
        self.remote=patch.object(c,"github",return_value=("9.1.0",self.payload))
        self.gh=self.remote.start()
        self.addCleanup(self.remote.stop)

    def test_check_without_wow_and_restart(self):
        self.assertFalse(self.panel.request_update("Restart Desktop"))
        self.session.cycle("Check for updates")
        self.gh.assert_called_once_with(self.root,tuple(map(int,c.VERSION.split("."))))
        self.assertTrue(self.panel["restartReady"])
        self.assertIn("Not connected",self.panel["update"])
        self.assertTrue(self.panel.request_update("Restart Desktop"))
        self.assertFalse(self.panel.request_update("Restart Desktop"))
        with patch.object(c,"schedule_restart") as restart:
            self.session.cycle(self.panel.pending)
            restart.assert_called_once_with(self.root)
        self.assertTrue(self.panel.closing)

    def test_desktop_update_with_current_addon(self):
        self.panel.addons=self.root/"_forever_/Interface/AddOns"
        toc=self.panel.addons/"FORGE/FORGE.toc"
        toc.parent.mkdir(parents=True)
        toc.write_text("## Version: 9.1.0")
        with patch.object(c,"apply") as install:
            self.session.cycle()
            install.assert_not_called()
        self.assertIn("Desktop 9.1.0 ready",self.panel["update"])
        self.assertNotIn("/reload",self.panel["update"])
        with patch.object(c,"schedule_restart",side_effect=OSError):
            self.session.cycle("Restart Desktop")
        self.assertFalse(self.panel.closing)
        self.assertIn("Restart failed",self.panel["update"])

    def test_both_with_game_open(self):
        self.panel.addons=self.root/"_forever_/Interface/AddOns"
        self.panel.addons.mkdir(parents=True)
        with patch.object(c.updater,"game_closed",return_value=False):
            self.session.cycle()
            self.assertEqual(self.panel["action"],"Install")
            self.assertTrue(self.panel["restartReady"])
            self.session.cycle("Install")
        self.assertIn("/reload",self.panel["update"])
        self.assertTrue(self.panel["restartReady"])
        self.assertEqual(c.updater.version(self.panel.addons/"FORGE/FORGE.toc"),(9,1,0))

    def test_offline_retry_and_no_downgrade(self):
        self.gh.side_effect=OSError()
        self.session.cycle()
        self.assertEqual(self.panel["action"],"Retry")
        self.assertFalse(self.panel["restartReady"])
        self.gh.side_effect=None
        self.gh.return_value=None
        self.session.cycle("Retry")
        self.assertEqual(self.panel["action"],"Check for updates")
        self.assertFalse(self.panel["restartReady"])

class OverlayLog(unittest.TestCase):
    def test_only_recent_new_commands(self):
        from unittest.mock import Mock,call
        state=Mock()
        state.overlay.started=1797930000
        with tempfile.TemporaryDirectory() as d:
            path=Path(d)/'General.log'
            path.write_bytes(b'HUGIN_OVERLAY 1797930010 open\n')
            def tick(_):
                if state.update.call_count==2:
                    raise KeyboardInterrupt
                with path.open('ab') as log:
                    log.write(b'HUGIN_OVERLAY 1797930001 hide\nHUGIN_OVERLAY 1797930010 bad\n'
                              b'HUGIN_OVERLAY 1797930010 large extra\nHUGIN_OVERLAY 1797930010 compact\n'
                              b'HUGIN_OVERLAY 1797930010 land-off\n')
            with patch.object(c.bridge.time,'time',return_value=1797930010),patch.object(c.bridge.time,'sleep',side_effect=tick):
                with self.assertRaises(KeyboardInterrupt):
                    c.bridge.watch(path,state)
            self.assertEqual(state.overlay.request.call_args_list,[call('compact'),call('land-off')])
