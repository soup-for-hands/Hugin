"""Starta den senaste kompletta appversionen från den uppackade mappen."""
import os
import re
import sys
import traceback
from pathlib import Path

root = Path(__file__).resolve().parent
local = root / "local"
local.mkdir(exist_ok=True)
try:
    if os.name == "nt":
        import msvcrt
        lock = (local / "session.lock").open("a+b")
        try:
            msvcrt.locking(lock.fileno(), msvcrt.LK_NBLCK, 1)
        except OSError:
            input("Hugin is already running. Press Enter to close.")
            sys.exit(0)
    versions = [d for d in (root / "app").iterdir()
                if re.fullmatch(r"\d+\.\d+\.\d+", d.name) and (d / "companion.py").is_file()]
    current = max(versions, key=lambda d: tuple(map(int, d.name.split("."))))
    sys.path.insert(0, str(current))
    import companion
    companion.run(root)
except KeyboardInterrupt:
    pass
except Exception:
    (local / "error.log").write_text(traceback.format_exc(), encoding="utf-8")
    raise
