"""Optional UI smoke; needs Playwright + Chromium in development environment only."""
import os
import subprocess
import sys
import tempfile
import time
from pathlib import Path
from playwright.sync_api import sync_playwright
import forge_desktop as f
with tempfile.TemporaryDirectory() as d:
    p=Path(d)/"test.sqlite3";f.init(p);now=int(time.time())
    key="umbral:eu:113"
    f.store(p,key,now,{12:("Copper Ore",100,200,900,20,5)},now)
    day=now//86400*86400
    f.store_reference(p,key,[(key,12,day-i*86400,90,200,99) for i in range(1,6)])
    srv=subprocess.Popen([sys.executable,"forge_desktop.py","--database",str(p),"--no-browser"],stdout=subprocess.PIPE,text=True)
    try:
        url=next(s.split(" · ",1)[1].strip() for s in srv.stdout if "http://" in s)
        with sync_playwright() as pw:
            browser=pw.chromium.launch(executable_path=os.getenv("CHROME") or None,args=["--no-sandbox"])
            page=browser.new_page(viewport={"width":1250,"height":920})
            errors=[];page.on("pageerror",lambda e: errors.append(str(e)))
            page.goto(url);page.get_by_role("button",name="Copper Ore").wait_for(timeout=5000)
            page.get_by_role("button",name="Copper Ore").click()
            page.wait_for_selector("#chart rect");assert "Copper Ore" in page.inner_text("#detail")
            assert "Earlier daily reference data" in page.inner_text("#refs")
            page.select_option("#viewMode","deals");page.wait_for_function("document.querySelector('#offers').textContent.includes('50%')")
            page.fill("#search","nonexistent");page.wait_for_function("document.querySelector('#offers').children.length===0")
            page.fill("#search","Copper");page.get_by_role("button",name="Copper Ore").wait_for()
            page.screenshot(path="/tmp/forge024-desktop-test.png")
            assert not errors,errors
            # Validate UI is readable at smaller width, no body overflow.
            page.set_viewport_size({"width":750,"height":950})
            assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
            browser.close()
        print("PASS: offline dashboard, search, quote candles, historical leads and responsive browser layout")
    finally:
        srv.terminate();srv.wait(timeout=5)
