"""Private addon updater, never writes WTF. Windows only for real installs.
Accepts a user-selected zip or a trusted shared folder with forge-latest.json.
Community updates use GitHub's published release digest. No public FORGE hosting.
"""
import argparse
import csv
import hashlib
import io
import json
import os
import re
import shutil
import stat
import subprocess
import tempfile
import time
import urllib.request
import zipfile
from pathlib import Path, PurePosixPath
from forge_desktop import RELEASE, http_json

def game_closed():
    if os.name!="nt":return False
    try:
        p=subprocess.run(["tasklist","/FO","CSV","/NH"],capture_output=True,check=True,timeout=10,creationflags=getattr(subprocess,"CREATE_NO_WINDOW",0))
        output=p.stdout.decode("utf-8",errors="replace")
        rows=list(csv.reader(io.StringIO(output)))
        if not rows or not any(len(r)>1 and r[1].strip().isdigit() for r in rows):return False
        return not any(row and row[0].lower().startswith("wow") and row[0].lower().endswith(".exe") for row in rows)
    except Exception:return False

def verify_addons(path):
    path=path.resolve()
    if path.name.lower()!="addons" or path.parent.name.lower()!="interface" or path.parent.parent.name.lower()!="_forever_" or not path.is_dir():
        raise ValueError("Select the existing _forever_/Interface/AddOns directory")
    return path

def digest(path):
    h=hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda:f.read(1<<20),b""):h.update(chunk)
    return h.hexdigest()

def version(toc):
    for line in toc.read_text("utf-8-sig",errors="replace").splitlines():
        m=re.match(r"^##\s*Version:\s*(\d+)\.(\d+)\.(\d+)",line,re.I)
        if m:return tuple(map(int,m.groups()))
    return None

def install(archive,addons,name,*,expected=None,expected_version=None,closed=game_closed):
    addons=verify_addons(addons)
    if name not in ("FORGE","ForeverDB"):raise ValueError("Unknown addon")
    if not closed():raise RuntimeError("Close WoW completely, then retry")
    if expected and digest(archive)!=expected:raise ValueError("ZIP digest mismatch")
    target=addons/name
    if target.is_symlink():raise ValueError("Refusing to overwrite a symlink")
    if target.exists():
        if not (target/(name+".toc")).is_file():raise ValueError("Existing folder is not a recognized addon")
        if name=="ForeverDB" and not (target/"ForeverDB_API.lua").is_file():
            raise ValueError("An incompatible ForeverDB addon is installed; not overwriting it")
    with tempfile.TemporaryDirectory(prefix="forge-update-",dir=addons.parent) as tmp:
        stage=Path(tmp)/name;stage.mkdir()
        with zipfile.ZipFile(archive) as z:
            extracted=0;seen=set();total=0
            for entry in z.infolist():
                raw=entry.filename
                if "\\" in raw or ":" in raw or raw.startswith("/") or re.search(r"[\x00-\x1f]",raw):raise ValueError("Unsafe ZIP path")
                parts=PurePosixPath(raw).parts
                if ".." in parts or not parts:raise ValueError("Unsafe ZIP path")
                if parts[0]!=name:continue
                if stat.S_ISLNK(entry.external_attr>>16):raise ValueError("ZIP contains symlink")
                if len(parts)==1 or entry.is_dir():continue
                rel=Path(*parts[1:]);normalized=str(rel).lower()
                if normalized in seen or any(x.endswith((" ",".")) or x.split(".")[0].lower() in {"con","prn","aux","nul",*[f"com{i}" for i in range(1,10)],*[f"lpt{i}" for i in range(1,10)]} for x in rel.parts):
                    raise ValueError("Conflicting or unsafe Windows ZIP path")
                seen.add(normalized);total+=entry.file_size;extracted+=1
                if total>80<<20 or extracted>5000:raise ValueError("Addon extraction limit exceeded")
                out=stage/rel;out.parent.mkdir(parents=True,exist_ok=True)
                with z.open(entry) as src,out.open("xb") as dst:shutil.copyfileobj(src,dst)
        toc=stage/(name+".toc")
        if not toc.is_file():raise ValueError("Expected addon folder/TOC missing")
        if name=="ForeverDB":
            if not (stage/"ForeverDB_API.lua").is_file():raise ValueError("Not the supported community data pack")
            if expected:(stage/".forge-release-sha256").write_text(expected)
        else:
            new=version(toc)
            if new is None or expected_version and new!=expected_version:raise ValueError("FORGE version mismatch")
            if target.exists():
                old=version(target/(name+".toc"))
                if old and new<=old:return "Already current or newer; not overwritten"
        if not closed():raise RuntimeError("WoW opened during extraction; no changes made")
        backup=None
        if target.exists():
            backup_dir=addons.parent/"FORGE-backups";backup_dir.mkdir(exist_ok=True)
            backup=backup_dir/f"{name}-{time.strftime('%Y%m%d-%H%M%S')}-{time.time_ns()%1000000}"
            os.replace(target,backup)
        try:
            os.replace(stage,target)
            if name=="FORGE" and version(target/"FORGE.toc")!=new:
                os.replace(target,stage)
                raise ValueError("Installed version mismatch")
        except Exception:
            if backup and not target.exists():os.replace(backup,target)
            raise
        return f"Installed {name}. Backup: {backup or 'none'}"

def community_update(addons):
    addons=verify_addons(addons)
    if not game_closed():return "WoW running or process status unavailable; skipped"
    release,_=http_json(RELEASE,limit=4<<20)
    asset=next((x for x in release["assets"] if x["name"]=="forever.zip"),None)
    url="https://github.com/foreverfraddons/forever-db/releases/download/latest/forever.zip"
    if not asset or asset["browser_download_url"]!=url or not re.fullmatch("sha256:[a-f0-9]{64}",asset.get("digest","")):
        raise ValueError("Community release lacks a verified digest")
    sha=asset["digest"].split(":")[1]
    marker=addons/"ForeverDB"/".forge-release-sha256"
    if marker.is_file() and marker.read_text().strip()==sha:return "Community data already current"
    if not 0<asset["size"]<=20<<20:raise ValueError("Unexpected addon ZIP size")
    with tempfile.TemporaryDirectory() as d:
        path=Path(d)/"forever.zip"
        req=urllib.request.Request(url,headers={"User-Agent":"FORGE-Desktop/0.26.0"})
        with urllib.request.urlopen(req,timeout=90) as r:
            if not r.geturl().startswith("https://"):raise ValueError("Unencrypted download")
            data=r.read(asset["size"]+1)
        if len(data)!=asset["size"]:raise ValueError("Truncated or oversized addon ZIP")
        path.write_bytes(data)
        return install(path,addons,"ForeverDB",expected=sha)

def shared_update(addons,folder,*,closed=game_closed):
    manifest=json.loads((folder/"forge-latest.json").read_text())
    filename=manifest["filename"];sha=manifest["sha256"]
    if not re.fullmatch(r"FORGE-[0-9]+\.[0-9]+\.[0-9]+-[A-Za-z0-9-]+\.zip",filename) or not re.fullmatch("[a-f0-9]{64}",sha):
        raise ValueError("Invalid trusted-folder manifest")
    v=manifest["version"]
    if not re.fullmatch(r"\d+\.\d+\.\d+",v):raise ValueError("Invalid release version")
    archive=folder/filename
    if not archive.is_file():raise ValueError("ZIP missing from shared folder")
    return install(archive,addons,"FORGE",expected=sha,expected_version=tuple(map(int,v.split("."))),closed=closed)

def main():
    p=argparse.ArgumentParser();p.add_argument("--addons",type=Path);p.add_argument("--community",action="store_true")
    p.add_argument("--shared",type=Path);p.add_argument("--watch",action="store_true");p.add_argument("--zip",type=Path)
    a=p.parse_args()
    if not a.addons:a.addons=Path(input("Drag/drop the Forever Interface\\AddOns folder here: ").strip().strip('"'))
    if not (a.community or a.zip or a.shared):p.error("Select an update source")
    if a.watch and a.zip:p.error("Watch mode requires a shared release folder or community source")
    if a.watch:print("Watching once each hour; installs only with WoW closed. Ctrl+C to stop.")
    def run():
        if a.community:
            try:print(community_update(a.addons),flush=True)
            except Exception as e:print("Community update skipped:",e,flush=True)
        if a.shared:
            try:print(shared_update(a.addons,a.shared),flush=True)
            except Exception as e:print("Shared release skipped:",e,flush=True)
        if a.zip:print(install(a.zip,a.addons,"FORGE"),flush=True)
    try:
        while True:
            run()
            if not a.watch:break
            time.sleep(3600)
    except KeyboardInterrupt:pass
if __name__=="__main__":main()
