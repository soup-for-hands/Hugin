"""Kör från Desktop med lupa, Playwright och Chromium."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import subprocess,tempfile,time,sys,os
from playwright.sync_api import sync_playwright
root=Path('../FORGE')
lua=LuaRuntime()
lua.execute((root/'tests/mock.lua').read_text())
lua.execute("""local m=getmetatable(UIParent).__index; local all={}
function m:RegisterEvent(k) all[k]=all[k] or {}; table.insert(all[k],self) end
function event(k) for _,v in ipairs(all[k]) do v.scripts.OnEvent(v,k) end end""")
for name in (root/'FORGE.toc').read_text().splitlines():
 if name.endswith('.lua'):lua.execute((root/name).read_text(),'FORGE',lua.globals().F)
lua.globals().stamp=int(time.time())
lua.execute('''
local clock=200
function GetTime() return clock end
function time() return stamp end
function UnitXPMax() return 22000 end
function UnitName() return "Bengt Hoven" end
function GetCurrentRegion() return 3 end
function GetRealmName() return "" end
Enum={GameRule={HardcoreRuleset=1,RPRuleset=2,PvPRuleset=3}}
C_GameRules={IsGameRuleActive=function(n) return n==3 end}
function GetInventoryItemID(_,slot) if slot==17 then return 6320 end end
function GetProfessions() return 1,2,nil,4 end
function GetProfessionInfo(i) return ({"Blacksmithing","Mining",nil,"Fishing"})[i],1,94,150 end
local amount=14
C_Container={GetContainerNumSlots=function(b) return b==0 and 12 or 0 end,
 GetContainerItemInfo=function(b,i) return {itemID=i<3 and 2770 or 3100+i,stackCount=i<3 and amount/2 or 1} end}
C_Item.GetItemInfo=function(i) return i==2770 and 'Copper Ore' or i==6320 and "Commander's Crest" or "Testföremål "..i end
log={};C_Log={LogMessage=function(s) table.insert(log,"12:00 [N][Lua] "..s) end}
C_Timer.After=function(t,f) if t<120 then clock=clock+t;f() else timeout=f end end
function change() amount=16;event("BAG_UPDATE_DELAYED") end
event("PLAYER_LOGIN")
event("BAG_UPDATE_DELAYED")
assert(#log==0)
SlashCmdList.FORGE("sync test")
assert(#log>26)
function flush() local s=table.concat(log,"\\r\\n").."\\r\\n";log={};return s end
''')
with tempfile.TemporaryDirectory() as d:
 p=Path(d)/'General.log'
 p.write_bytes(lua.globals().flush().encode())
 import bridge,forge_desktop,threading
 db=Path(d)/'db'
 forge_desktop.init(db)
 forge_desktop.store(db,"umbral:eu:113",int(time.time()),{2770:("Copper Ore",100,200,900,20,5)},int(time.time()))
 state={}
 threading.Thread(target=bridge.watch,args=(p,state),daemon=True).start()
 import webbrowser
 with sync_playwright() as pw:
  br=pw.chromium.launch(executable_path=os.getenv("CHROME"),args=["--no-sandbox"])
  page=br.new_page()
  errors=[]
  page.on("pageerror",lambda e: errors.append(str(e)))
  def check(url):
   page.goto(url)
   page.locator("#hero").filter(has_text="Bengt Hoven").wait_for(timeout=6000)
   assert '6g 11s 43c' in page.inner_text('#gold')
   assert 'Fishing' in page.inner_text('#skills')
   assert "Commander's Crest" in page.text_content('#gear')
   page.fill('#filterBag','copp')
   page.get_by_text("Copper Ore × 14",exact=True).click(timeout=3000)
   page.locator("#detail").filter(has_text="Copper Ore").wait_for(timeout=4000)
   lua.globals().change()
   with p.open('ab') as fp:fp.write(lua.globals().flush().encode())
   page.get_by_text('Copper Ore × 16',exact=True).wait_for(timeout=5000)
   assert page.is_enabled('#funds')
   lua.execute('function UnitFactionGroup() return "Alliance" end;change()')
   with p.open('ab') as fp:fp.write(lua.globals().flush().encode())
   page.locator('#funds:disabled').wait_for(timeout=5000)
   assert not errors,errors
   print("PASS: Lua -> General.log -> dashboard -> Copper Ore 14 to 16, faction check")
   br.close()
   raise SystemExit(0)
  import queue
  addresses=queue.Queue()
  webbrowser.open=addresses.put
  threading.Thread(target=forge_desktop.serve,args=(db,forge_desktop.Collector(db,None),True,state),daemon=True).start()
  check(addresses.get(timeout=5))
