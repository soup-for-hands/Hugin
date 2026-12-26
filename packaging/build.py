"""Bygg från repots rot med Python 3.11+ och Zig 0.13.0."""
import hashlib
import os
from pathlib import Path
import subprocess
import sys
import urllib.request
from zipfile import ZipFile, ZIP_DEFLATED

sys.path.insert(0, str(Path("Desktop").resolve()))
from companion import VERSION, MODULES, GAME_FILES
from nattvarvet import package_game

dist = Path("dist")
dist.mkdir(exist_ok=True)
assert Path("packaging/VERSION").read_text().strip() == VERSION
prefix = f"Hugin-{VERSION}"
update = dist / (prefix+"-update.zip")
full = dist / (prefix+"-Windows-x64.zip")


def download(name, url, expected):
    target = dist / name
    if not target.is_file():
        urllib.request.urlretrieve(url, target)
    if hashlib.sha256(target.read_bytes()).hexdigest() != expected:
        raise ValueError(f"Felaktig kontrollsumma för {name}")
    return ZipFile(target)


if os.environ.get("GITHUB_ACTIONS"):
    subprocess.run([sys.executable,"Desktop/test_window.py"],check=True)

zig = os.environ.get("ZIG", "zig")
subprocess.run([zig, "rc", "/fo", "../dist/hugin.res", "hugin.rc"], cwd="packaging", check=True)
subprocess.run([zig,"cc","-target","x86_64-windows-gnu","-municode","-mwindows",
                "-Os","-s","packaging/hugin.c","dist/hugin.res","-o",str(dist / "Hugin.exe"),"-luser32","-lshell32"],check=True)
toc = Path("FORGE/FORGE.toc").read_text()
assert f"## Version: {VERSION}" in toc.splitlines()
with ZipFile(update,"w",ZIP_DEFLATED) as z:
    for name in MODULES:
        z.write("Desktop/"+name)
    package_game(z, dist, GAME_FILES)
    assert Path("FORGE/Art/Hugin.tga").is_file()
    assert Path("FORGE/Art/Mark.tga").is_file()
    z.write("FORGE/FORGE.toc")
    for line in toc.splitlines():
        if line.endswith(".lua"):
            z.write("FORGE/"+line)
    for folder in ("Art","Fonts","docs"):
        for p in sorted(Path("FORGE",folder).iterdir()):
            if folder != "docs" or p.name.endswith("-LICENSE.txt"):
                z.write(p)

with ZipFile(full,"w",ZIP_DEFLATED) as z:
    z.write(dist/"Hugin.exe","Hugin.exe")
    z.write("packaging/start.py","runtime/start.py")
    for name in ("START.txt",):
        z.write("packaging/"+name,name)
    for name in MODULES:
        z.write("Desktop/"+name,"app/"+VERSION+"/"+name)
    z.write(update,"app/"+VERSION+"/addon.zip")
    with download("pywin.zip","https://www.python.org/ftp/python/3.13.12/python-3.13.12-embed-amd64.zip",
                  "76f238f606250c87c6beac75dccd35ee99070a13490555936abb6cb64ecce3d0") as py:
        for entry in py.namelist():
            z.writestr("runtime/"+entry,py.read(entry))
    with download("gh.zip","https://github.com/cli/cli/releases/download/v2.108.0/gh_2.108.0_windows_amd64.zip",
                  "fbf16c540c4c167fd0b55da15e52cd62ee47a36bdb54e3092583699eff301ef7") as gh:
        z.writestr("runtime/gh.exe",gh.read("bin/gh.exe"))
        z.writestr("runtime/gh-LICENSE.txt",gh.read("LICENSE"))
for p in (full,update):
    with ZipFile(p) as z:
        assert z.testzip() is None
    print(p,hashlib.sha256(p.read_bytes()).hexdigest())
