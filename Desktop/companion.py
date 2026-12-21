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

VERSION = "0.25.1"
REPO = "repos/soup-for-hands/Hugin"
MODULES = ("companion.py", "bridge.py", "forge_desktop.py", "update_addons.py", "index.html")


def choose_game(local):
    config = local / "game.txt"
    path = config.read_text("utf-8").strip() if config.exists() else ""
    while True:
        if not path:
            path = input("Paste your WoW _forever_ folder path, then press Enter: ").strip().strip('"')
        try:
            game = Path(path).resolve()
            addons = updater.verify_addons(game / "Interface" / "AddOns")
            config.write_text(str(addons.parent.parent), encoding="utf-8")
            return addons
        except (ValueError, OSError):
            print("Select _forever_ containing Interface/AddOns.")
            path = ""


def stage(payload, root, tag, digest):
    if not re.fullmatch(r"\d+\.\d+\.\d+", tag) or updater.digest(payload) != digest:
        raise ValueError("Invalid update")
    dest = root / "app" / tag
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
                       stdin=subprocess.DEVNULL, check=True, timeout=100,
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


def updates(root, addons, state):
    tag = VERSION
    source = Path(__file__).with_name("addon.zip")
    check = 0
    status = "Checking GitHub"
    while True:
        desired = tuple(map(int, tag.split(".")))
        try:
            target = addons / "FORGE" / "FORGE.toc"
            installed = updater.version(target) if target.is_file() else None
            if target.is_file() and not installed:
                raise ValueError("Unrecognized version")
            if not installed or installed < desired:
                state["update"] = f"Close WoW to install FORGE {tag}"
                if not updater.game_closed():
                    time.sleep(10)
                    continue
                print(updater.install(source, addons, "FORGE", expected_version=desired), flush=True)
                installed = desired
            if not check or time.monotonic() >= check:
                check = time.monotonic() + 3600
                try:
                    new = github(root, desired)
                    status = "GitHub checked"
                    if new:
                        tag, source = new
                        continue
                except subprocess.CalledProcessError:
                    status = "GitHub unavailable · check GitHub-Login.bat or network"
                except Exception as exc:
                    status = "GitHub update paused · "+type(exc).__name__
            note = " · restart Hugin for "+tag if tag != VERSION else ""
            state["update"] = "FORGE "+ ".".join(map(str, installed))+" · "+status+note
        except Exception as exc:
            state["update"] = "Install paused · "+str(exc)[:120]
        time.sleep(15)


def run(root):
    print("Hugin", VERSION, "· Keep this window open. Press Ctrl+C to exit.", flush=True)
    local = root / "local"
    addons = choose_game(local)
    state = {"log": "Waiting for game", "update": "Checking installation"}
    log = addons.parent.parent / "Logs" / "General.log"
    threading.Thread(target=bridge.watch, args=(log, state), daemon=True).start()
    threading.Thread(target=updates, args=(root, addons, state), daemon=True).start()
    forge_desktop.main(state, ["--provider", "umbral", "--database", str(local / "market.sqlite3")])
