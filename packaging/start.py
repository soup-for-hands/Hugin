"""Välj senaste läsbara version och återanvänd aktiv session."""
import os
import re
import sys
import traceback
from pathlib import Path


def latest(folder):
    versions = sorted((p for p in folder.iterdir() if re.fullmatch(r"\d+\.\d+\.\d+", p.name)),
                      key=lambda p: tuple(map(int,p.name.split("."))),reverse=True)
    for version in versions:
        try:
            for name in ("companion.py","forge_desktop.py","bridge.py","update_addons.py","index.html","addon.zip"):
                with (version / name).open("rb") as f:
                    if not f.read(1):
                        raise OSError("Empty file")
            return version
        except OSError as exc:
            print("Skipping",version,exc,file=sys.stderr)
    raise RuntimeError("No complete readable version in app")


def start():
    import msvcrt
    root = Path(__file__).resolve().parents[1]
    local = root / "local"
    local.mkdir(exist_ok=True)
    with (local/"session.lock").open("a+b") as lock:
        lock.seek(0)
        try:
            msvcrt.locking(lock.fileno(),msvcrt.LK_NBLCK,1)
        except OSError:
            (local/"activate").touch()
            return
        with (local/"error.log").open("w",encoding="utf-8",buffering=1) as log:
            sys.stdout=sys.stderr=log
            try:
                (local/"quit").unlink(missing_ok=True)
                os.environ["HUGIN_TRAY"]="1"
                sys.path.insert(0,str(latest(root/"app")))
                import companion
                companion.run(root)
            except Exception:
                traceback.print_exc()
                sys.exit(1)


if __name__=="__main__":
    start()
