"""Gemensam startpunkt för marknad, lokal spelsynk och privata releaser."""
import hashlib
import json
import os
import re
import subprocess
import tempfile
import threading
import time
import zipfile
from pathlib import Path

import bridge
import forge_desktop
import update_addons as updater

VERSION = "0.28.1"
REPO = "repos/soup-for-hands/Hugin"
MODULES = ("companion.py", "bridge.py", "forge_desktop.py", "update_addons.py", "index.html")


def pick_folder():
    import ctypes as c
    import uuid
    ole=c.OleDLL("ole32")
    ptr=c.c_void_p
    def guid(value):
        return c.create_string_buffer(uuid.UUID(value).bytes_le)
    def call(obj,index,*args):
        table=c.cast(obj,c.POINTER(c.POINTER(ptr)))[0]
        fn=c.WINFUNCTYPE(c.c_long,ptr,*([ptr]*len(args)))(table[index])
        result=fn(obj,*args)
        if result<0:
            raise OSError(result,"Folder selection failed")
    ole.CoInitializeEx(None,2)
    dialog=ptr()
    try:
        ole.CoCreateInstance(guid("dc1c5a9c-e88a-4dde-a5a1-60f82a20aef7"),None,1,
                             guid("d57c7288-d4ad-4768-be02-9d969532d960"),c.byref(dialog))
        options=c.c_uint()
        call(dialog,10,c.byref(options))
        call(dialog,9,options.value|0x20|0x40|0x800|0x2000000)
        call(dialog,17,c.create_unicode_buffer("Choose World of Warcraft or _forever_"))
        try:
            call(dialog,3,None)
        except OSError as exc:
            if exc.errno==-2147023673:
                return ""
            raise
        item=ptr()
        call(dialog,20,c.byref(item))
        try:
            name=ptr()
            call(item,5,0x80058000,c.byref(name))
            try:
                return c.wstring_at(name)
            finally:
                c.windll.ole32.CoTaskMemFree(name)
        finally:
            call(item,2)
    finally:
        if dialog:call(dialog,2)
        c.windll.ole32.CoUninitialize()


def game_path(value):
    value=value.strip().strip('"')
    if not value or len(value)>1024 or any(ord(v)<32 for v in value):
        raise ValueError()
    path=Path(value)
    if not path.is_absolute() or (os.name=="nt" and len(path.drive)!=2):
        raise ValueError()
    if path.name.lower()=="addons":
        return updater.verify_addons(path)
    if path.name.lower()=="interface":
        path=path.parent
    if path.name.lower()!="_forever_":
        path=path/"_forever_"
    return updater.verify_addons(path/"Interface"/"AddOns")


def candidates(root):
    yield root.parent
    if os.name!="nt":
        return
    import winreg
    import ctypes
    for hive in (winreg.HKEY_CURRENT_USER,winreg.HKEY_LOCAL_MACHINE):
        for view in (winreg.KEY_WOW64_32KEY,winreg.KEY_WOW64_64KEY):
            try:
                with winreg.OpenKey(hive,r"SOFTWARE\Blizzard Entertainment\World of Warcraft",0,winreg.KEY_READ|view) as key:
                    location=Path(winreg.QueryValueEx(key,"InstallPath")[0])
                    yield location
                    yield location.parent
            except (OSError,TypeError):
                pass
    for drive in "CDEFGHIJKLMNOPQRSTUVWXYZAB":
        base=Path(drive+":/")
        if ctypes.windll.kernel32.GetDriveTypeW(str(base))==3:
            for parent in ("","Games","Program Files (x86)","Program Files","Blizzard","Spel","Battle.net"):
                yield base/parent/"World of Warcraft"
                yield base/parent/"WoW"
            yield base


def discover(paths):
    found=[]
    for path in paths:
        try:
            addons=game_path(str(path))
            if addons not in found:
                found.append(addons)
        except (OSError,ValueError,RuntimeError):
            continue
    return found


def show_window(local,url):
    for base in ("ProgramFiles(x86)","ProgramFiles","LOCALAPPDATA"):
        if not os.getenv(base):
            continue
        exe=Path(os.environ[base])/"Microsoft/Edge/Application/msedge.exe"
        if exe.is_file():
            try:
                subprocess.Popen([str(exe),"--user-data-dir="+str(local/"window"),
                                  "--no-first-run","--no-default-browser-check","--app="+url])
                return
            except OSError:
                continue
    forge_desktop.webbrowser.open(url)


def stage(payload, root, tag, digest):
    if not re.fullmatch(r"\d+\.\d+\.\d+", tag) or updater.digest(payload) != digest:
        raise ValueError("Invalid update")
    dest = root / "app" / tag
    if dest.exists():
        cached = dest / "addon.zip"
        if updater.digest(cached) != digest:
            raise ValueError("Conflicting cached release")
        return cached
    with tempfile.TemporaryDirectory(dir=root / "app") as tmp, zipfile.ZipFile(payload) as z:
        for name in MODULES:
            entry = z.getinfo("Desktop/" + name)
            if entry.file_size > 4 << 20:
                raise ValueError("Module too large")
            (Path(tmp) / name).write_bytes(z.read(entry))
        if z.read("FORGE/FORGE.toc").decode("utf-8-sig").split("## Version: ")[1].splitlines()[0] != tag:
            raise ValueError("Addon version mismatch")
        if f'VERSION = "{tag}"' not in (Path(tmp) / "companion.py").read_text("utf-8"):
            raise ValueError("Desktop version mismatch")
        (Path(tmp) / "addon.zip").write_bytes(payload.read_bytes())
        os.replace(tmp, dest)
    return dest / "addon.zip"


def github(root, current):
    gh = root / "runtime" / "gh.exe"
    def api(endpoint, accept, output):
        subprocess.run([str(gh), "api", "--hostname", "github.com", "-H", "Accept: "+accept,
                        REPO+endpoint], stdout=output, stderr=subprocess.DEVNULL,
                       stdin=subprocess.DEVNULL, check=True, timeout=100, creationflags=getattr(subprocess,"CREATE_NO_WINDOW",0),
                       env={**os.environ, "GH_PROMPT_DISABLED":"1", "GH_NO_UPDATE_NOTIFIER":"1"})

    with tempfile.TemporaryFile() as f:
        api("/releases/latest", "application/vnd.github+json", f)
        f.seek(0)
        release = json.load(f)
    tag = release["tag_name"].removeprefix("v")
    if release["draft"] or release["prerelease"] or not re.fullmatch(r"\d+\.\d+\.\d+", tag):
        return None
    if tuple(map(int, tag.split("."))) <= current:
        return None
    asset = next(a for a in release["assets"] if a["name"] == f"Hugin-{tag}-update.zip")
    if not (0 < asset["size"] <= 32 << 20 and re.fullmatch(r"sha256:[0-9a-f]{64}", asset["digest"] or "")):
        raise ValueError("Missing or invalid asset digest")
    with tempfile.TemporaryDirectory(dir=root / "local") as tmp:
        payload = Path(tmp) / "update.zip"
        with payload.open("wb") as f:
            api("/releases/assets/"+str(int(asset["id"])), "application/octet-stream", f)
        return tag, stage(payload, root, tag, asset["digest"][7:])


class Panel(dict):
    def __init__(self):
        super().__init__(log="Waiting for game", update="Checking installation", action="")
        self.install_lock = threading.Lock()
        self.closing = False
        self.wake = threading.Event()
        self.lock = threading.Lock()

    def request_update(self, action):
        with self.lock:
            if not action or action != self["action"]:
                return False
            self.update(action="", update="Working…")
            self.wake.set()
            return True


def apply(source, addons, desired):
    updater.install(source, addons, "FORGE", expected_version=desired, closed=lambda: True)
    if updater.version(addons / "FORGE/FORGE.toc") != desired:
        raise ValueError("Verification failed")


def updates(root, addons, state):
    tag = VERSION
    source = Path(__file__).with_name("addon.zip")
    check = 0
    status = "Checking GitHub"
    manual = False
    notice = ""
    while True:
        action = "Check for updates"
        try:
            target = addons / "FORGE/FORGE.toc"
            installed = updater.version(target) if target.is_file() else None
            if target.is_file() and not installed:
                raise ValueError("Unrecognized version")
            desired = tuple(map(int, tag.split(".")))
            if installed is None or installed < desired:
                if manual or updater.game_closed():
                    state["update"] = "Installing " + tag + "…"
                    with state.install_lock:
                        if state.closing: return
                        apply(source, addons, desired)
                    installed = desired
                    notice = " · If playing, type /reload"
                else:
                    action = "Update" if installed else "Install"
            current = ".".join(map(str, installed)) if installed else "Not installed"
            if action == "Check for updates" and (manual or time.monotonic() >= check):
                state["update"] = "Hugin " + current + notice + " · Checking GitHub…"
                check = time.monotonic() + 3600
                try:
                    new = github(root, desired)
                    status = "Up to date"
                    if new:
                        tag, source = new
                        manual = False
                        notice = ""
                        continue
                except subprocess.CalledProcessError:
                    status = "GitHub unavailable · sign in via the tray icon or check network"
                    action = "Retry"
                except Exception as exc:
                    status = "GitHub check failed · " + type(exc).__name__
                    action = "Retry"
            if action in ("Update", "Install"):
                status = tag + " available"
            restart = " · Restart Hugin Desktop for " + tag if tag != VERSION else ""
            message = "Hugin " + current + " · " + status + notice + restart
        except Exception as exc:
            action = "Retry"
            message = "Install failed · " + ("File locked or access denied" if isinstance(exc, PermissionError) else type(exc).__name__)
        state.update(update=message, action=action, availableVersion=tag if action in ("Update","Install") or tag!=VERSION else None)
        state.wake.wait(15 if action != "Retry" else 60)
        with state.lock:
            manual = state.wake.is_set()
            state.wake.clear()
            state["action"] = ""



# These assets travel inside addon.zip so earlier five-module updaters can stage them.
GAME_FILES = ("index.html", "js/world.js", "js/sim.js", "js/render.js", "js/audio.js", "js/main.js")


def prepare_game(local, archive=None):
    archive = archive or Path(__file__).with_name("addon.zip")
    folder = local / "Nattvarvet"
    folder.mkdir(exist_ok=True)
    with zipfile.ZipFile(archive) as z:
        files = {}
        for name in (*GAME_FILES, "frame.html", "crest.webp", "game.css", "three.min.js", "THREE-LICENSE.txt"):
            entry = z.getinfo("Desktop/Nattvarvet/" + name)
            if entry.file_size > 2 << 20:
                raise ValueError("Invalid game asset")
            files[name] = z.read(entry)
    # Keep the six original files intact. Only the local entry point uses bundled WebGL code.
    cdn = b"https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js"
    if files["index.html"].count(cdn) != 1:
        raise ValueError("Unexpected Nattvarvet renderer")
    files["play.html"] = files["index.html"].replace(cdn, b"three.min.js").replace(
        b'</body>', b"""<script>
document.addEventListener('visibilitychange',()=>{
 if(typeof AC!=='undefined' && AC && document.hidden) AC.suspend().catch(()=>{})
})
</script></body>""")
    files["play.html"] = files["play.html"].replace(
        b"</head>", b'<link rel="stylesheet" href="game.css"></head>')
    for name in files:
        dest = folder / name
        dest.parent.mkdir(exist_ok=True)
        if not dest.is_file() or dest.read_bytes() != files[name]:
            tmp = dest.with_suffix(".tmp")
            tmp.write_bytes(files[name])
            tmp.replace(dest)
    return folder / "frame.html"


class FlightWindow:
    """Manage only the Edge app started with our dedicated profile."""
    def __init__(self, local):
        self.local = local
        self.process = None

    def find(self):
        import ctypes as c
        from ctypes import wintypes as w
        if not self.process or self.process.poll() is not None:
            return None
        user = c.windll.user32
        found = []
        @c.WINFUNCTYPE(w.BOOL, w.HWND, w.LPARAM)
        def visit(hwnd, unused):
            h = w.HWND(hwnd)
            pid = w.DWORD()
            user.GetWindowThreadProcessId(h, c.byref(pid))
            if pid.value == self.process.pid and user.IsWindowVisible(h):
                title = c.create_unicode_buffer(256)
                user.GetWindowTextW(h, title, len(title))
                if "Nattvarvet" in title.value:
                    found.append(h)
                    return False
            return True
        user.EnumWindows(visit, 0)
        return found[0] if found else None

    def open(self, automatic):
        import ctypes as c
        from ctypes import wintypes as w
        user = c.windll.user32
        handle = self.find()
        if not handle:
            edge = next((p for key in ("ProgramFiles(x86)", "ProgramFiles", "LOCALAPPDATA")
                         if os.getenv(key) and (p := Path(os.environ[key]) / "Microsoft/Edge/Application/msedge.exe").is_file()), None)
            if not edge:
                raise RuntimeError("Microsoft Edge is required for Nattvarvet.")
            page = prepare_game(self.local)
            start = subprocess.STARTUPINFO()
            start.dwFlags |= subprocess.STARTF_USESHOWWINDOW
            start.wShowWindow = 4 if automatic else 1
            self.process = subprocess.Popen([str(edge), "--user-data-dir="+str(self.local/"flight-profile"),
                "--no-first-run", "--no-default-browser-check", "--disable-background-mode",
                "--window-size=1040,740", "--app="+page.as_uri()], startupinfo=start)
            for _ in range(100):
                handle = self.find()
                if handle:
                    break
                time.sleep(.1)
            if not handle:
                raise RuntimeError("Could not attach the game window. Close Nattvarvet and retry.")
        user.ShowWindow(handle, 4 if automatic else 9)
        if not user.SetWindowPos(handle, w.HWND(-1), 0, 0, 0, 0, 0x13):
            raise OSError("Always-on-top unavailable")

    def hide(self, close=False):
        import ctypes as c
        handle = self.find()
        if handle:
            if close:
                c.windll.user32.PostMessageW(handle, 0x10, 0, 0)
            else:
                # Minimizing fires the original game's blur/visibility pause handlers.
                c.windll.user32.ShowWindow(handle, 6)


class FlightOverlay:
    def __init__(self, local, panel, window=None):
        import queue
        self.panel = panel
        self.pref = local / "flight-overlay"
        self.window = window or FlightWindow(local)
        self.commands = queue.Queue(maxsize=8)
        self.started = int(time.time())
        self.last = 0
        self.signal = (0, False)
        self.flying = self.visible = False
        panel.update(flightAuto=self.pref.is_file(), flightStatus="Ready", flightVisible=False)

    def request(self, action):
        import queue
        if action not in ("open", "hide", "on", "off"):
            return False
        try:
            self.commands.put_nowait(action)
            return True
        except queue.Full:
            return False

    def flight(self, stamp, active):
        # Coalesce buffered log lines. Never launch from saved character snapshots.
        if stamp >= max(self.started, self.signal[0]) and -3 <= time.time()-stamp <= 55:
            self.signal = (stamp, active)

    def show(self, automatic):
        self.window.open(automatic)
        self.visible = True
        self.panel.update(flightVisible=True, flightStatus="Playing · landing minimizes the game" if self.flying else "Game open")

    def hide(self):
        if self.visible:
            self.window.hide()
            self.visible = False
            self.panel.update(flightVisible=False, flightStatus="Minimized")

    def tick(self, action=None):
        if action in ("on","off"):
            if action == "on":
                self.pref.touch()
            else:
                self.pref.unlink(missing_ok=True)
            self.panel["flightAuto"] = action == "on"
        stamp, active = self.signal
        if stamp >= self.last:
            self.last = stamp
            active = active and time.time()-stamp <= 60
            if active != self.flying:
                self.flying = active
                if not active:
                    self.hide()
                elif self.panel["flightAuto"] and not self.visible and action != "hide":
                    self.show(True)
        if action == "open":
            self.show(False)
        elif action == "hide":
            self.hide()
        if self.visible and not self.window.find():
            self.visible = False
            self.panel.update(flightVisible=False, flightStatus="Ready")

    def run(self):
        import queue
        while not self.panel.closing:
            try:
                action = self.commands.get(timeout=.5)
            except queue.Empty:
                action = None
            try:
                self.tick(action)
            except (OSError, ValueError, RuntimeError, KeyError, zipfile.BadZipFile) as exc:
                self.panel["flightStatus"] = str(exc) if isinstance(exc,RuntimeError) else "Cannot open overlay. Check the game package and Edge."
        self.window.hide(close=True)


def run(root):
    print("Hugin", VERSION, "· Keep this window open. Press Ctrl+C to exit.", flush=True)
    local = root / "local"
    state = Panel()
    state["desktop"]=VERSION
    if os.name=="nt":
        import winreg
        state.overlay = FlightOverlay(local, state)
        flight_thread = threading.Thread(target=state.overlay.run, daemon=True)
        flight_thread.start()
        command='"'+str((root/"Hugin.exe").resolve())+'"'
        key=r"Software\Microsoft\Windows\CurrentVersion\Run"
        def autostart(enabled=None):
            with winreg.OpenKey(winreg.HKEY_CURRENT_USER,key,0,winreg.KEY_READ | (winreg.KEY_SET_VALUE if enabled is not None else 0)) as reg:
                try:value=winreg.QueryValueEx(reg,"Hugin")[0]
                except FileNotFoundError:value=None
                if enabled is True:winreg.SetValueEx(reg,"Hugin",0,winreg.REG_SZ,command);value=command
                elif enabled is False and value==command:winreg.DeleteValue(reg,"Hugin");value=None
                return value==command
        try:
            state["autostart"]=autostart()
            state.autostart=autostart
        except OSError:pass
    try:
        restored=bridge.restore_pending(local)
        if restored:state["guideStatus"]="Restored backup "+restored
    except (OSError,ValueError,RuntimeError,bridge.sqlite3.Error):
        state["guideStatus"]="Restore failed · current data retained"
    if os.getenv("HUGIN_TRAY"):
        def window(server,url):
            def monitor():
                while True:
                    time.sleep(.4)
                    try:
                        if (local/"quit").exists():
                            with state.install_lock:
                                state.closing=True
                            if hasattr(state,"overlay"):
                                flight_thread.join(timeout=12)
                            server.shutdown()
                            return
                        if (local/"activate").exists():
                            (local/"activate").unlink()
                            show_window(local,url)
                    except OSError:
                        continue
            threading.Thread(target=monitor,daemon=True).start()
            show_window(local,url)
        state.window=window
    config=local/"game.txt"
    state.update(setup=True,paths=[],update="",log="Choose your WoW installation")
    def connect(value):
        addons=game_path(value)
        with state.lock:
            if not state["setup"]:raise ValueError()
            game=addons.parent.parent
            temp=local/"game.tmp"
            temp.write_text(str(game),encoding="utf-8")
            temp.replace(config)
            state.update(setup=False,game=str(game),update="Checking installation",log="Waiting for game")
            threading.Thread(target=bridge.watch,args=(game/"Logs"/"General.log",state,local/"character.json"),daemon=True).start()
            threading.Thread(target=updates,args=(root,addons,state),daemon=True).start()
    state.connect=connect
    state.browse=pick_folder
    def locate():
        if config.exists():
            try:
                connect(config.read_text("utf-8"))
                return
            except (OSError,ValueError,RuntimeError):
                pass
        found=discover(candidates(root))
        state.update(paths=[str(a.parent.parent) for a in found],scanned=True)
    threading.Thread(target=locate,daemon=True).start()
    forge_desktop.main(state, ["--provider", "umbral", "--auto-community", "--database", str(local / "market.sqlite3")])
