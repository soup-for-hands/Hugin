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

VERSION = "0.26.0"
REPO = "repos/soup-for-hands/Hugin"
MODULES = ("companion.py", "bridge.py", "forge_desktop.py", "update_addons.py", "index.html")


def pick_folder():
    import ctypes as c
    from ctypes import wintypes as w
    class Browse(c.Structure):
        _fields_ = [("owner",w.HWND),("root",c.c_void_p),("display",w.LPWSTR),
                    ("title",w.LPCWSTR),("flags",w.UINT),("callback",c.c_void_p),
                    ("param",w.LPARAM),("image",c.c_int)]
    shell,ole=c.windll.shell32,c.windll.ole32
    shell.SHBrowseForFolderW.restype=c.c_void_p
    initialized=ole.OleInitialize(None)>=0
    try:
        display=c.create_unicode_buffer(260)
        info=Browse(None,None,c.cast(display,w.LPWSTR),"Select your WoW _forever_ folder (contains Interface and Logs)",0x51)
        ptr=shell.SHBrowseForFolderW(c.byref(info))
        if not ptr:
            raise SystemExit(0)
        try:
            path=c.create_unicode_buffer(260)
            if shell.SHGetPathFromIDListW(c.c_void_p(ptr),path):
                return path.value
            raise ValueError("Invalid game path")
        finally:
            ole.CoTaskMemFree(c.c_void_p(ptr))
    finally:
        if initialized:
            ole.OleUninitialize()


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


def choose_game(local):
    config = local / "game.txt"
    path = config.read_text("utf-8").strip() if config.exists() else ""
    while True:
        if not path:
            path = pick_folder() if os.getenv("HUGIN_TRAY") else input("Paste your WoW _forever_ folder path, then press Enter: ").strip().strip('"')
        try:
            game = Path(path).resolve()
            addons = updater.verify_addons(game / "Interface" / "AddOns")
            config.write_text(str(addons.parent.parent), encoding="utf-8")
            return addons
        except (ValueError, OSError):
            if os.getenv("HUGIN_TRAY"):
                import ctypes
                ctypes.windll.user32.MessageBoxW(None,"Choose a readable _forever_ folder containing Interface/AddOns.", "Hugin",48)
            print("Select _forever_ containing Interface/AddOns.")
            path = ""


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
                state["update"] = "FORGE " + current + notice + " · Checking GitHub…"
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
            message = "FORGE " + current + " · " + status + notice + restart
        except Exception as exc:
            action = "Retry"
            message = "Install failed · " + ("File locked or access denied" if isinstance(exc, PermissionError) else type(exc).__name__)
        state.update(update=message, action=action)
        state.wake.wait(15 if action != "Retry" else 60)
        with state.lock:
            manual = state.wake.is_set()
            state.wake.clear()
            state["action"] = ""


def run(root):
    print("Hugin", VERSION, "· Keep this window open. Press Ctrl+C to exit.", flush=True)
    local = root / "local"
    addons = choose_game(local)
    state = Panel()
    state["desktop"]=VERSION
    if os.getenv("HUGIN_TRAY"):
        def window(server,url):
            def monitor():
                while True:
                    time.sleep(.4)
                    try:
                        if (local/"quit").exists():
                            with state.install_lock:
                                state.closing=True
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
    log = addons.parent.parent / "Logs" / "General.log"
    threading.Thread(target=bridge.watch, args=(log, state, local/"character.json"), daemon=True).start()
    threading.Thread(target=updates, args=(root, addons, state), daemon=True).start()
    forge_desktop.main(state, ["--provider", "umbral", "--database", str(local / "market.sqlite3")])
