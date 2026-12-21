"""Run from Bridge with a native test binary path as argv[1]. Uses mock game events."""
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
 srv=subprocess.Popen([sys.argv[1],str(p)],stdout=subprocess.PIPE,text=True)
 try:
  url=next(s.strip() for s in srv.stdout if 'http://' in s)
  with sync_playwright() as pw:
   br=pw.chromium.launch(executable_path=os.getenv('CHROME'),args=['--no-sandbox'])
   page=br.new_page(viewport={'width':1150,'height':920}); errors=[]
   page.on('pageerror',lambda e: errors.append(str(e)))
   page.goto(url);page.wait_for_selector('#card:not([hidden])',timeout=4000)
   assert 'Bengt Hoven' in page.inner_text('#name')
   assert '6g 11s 43c' in page.inner_text('#gold')
   assert 'Fishing' in page.inner_text('#ranks')
   assert "Commander's Crest" in page.inner_text('#gear')
   assert 'Testföremål' in page.inner_text('#bags')
   page.fill('#search','copp');assert '× 14' in page.inner_text('#bags')
   lua.globals().change()
   with p.open('ab') as fp:fp.write(lua.globals().flush().encode())
   page.get_by_text('× 16',exact=True).wait_for(timeout=5000)
   assert page.inner_text('#mname')=='EU · PvP · Horde'
   # Screen fixture never contacts a provider. Go tests cover the original feed separately.
   def sample(route):
    assert route.request.headers.get('x-forge-panel')=='1'
    row={'ID':2770,'Name':'Copper Ore','Low':145,'Reference':330,'Gain':168,'Qty':170,'Daily':8.9}
    route.fulfill(json={'Status':'','Stamp':int(time.time()),'Demand':int(time.time())-7200,'Count':13000,'Matched':1,'Rows':[row]})
   page.route('**/market?*',sample)
   page.click('#activate')
   page.wait_for_selector('#offers tr')
   assert '1s 68c' in page.inner_text('#offers')
   assert page.locator('#offers a').get_attribute('href').endswith('/item/2770')
   assert 'Data by Umbral Market' in page.inner_text('#msource')
   page.fill('#lookup','copper')
   page.locator('#mstate').filter(has_text='träff').wait_for(timeout=5000)
   page.screenshot(path='/tmp/preview.png')
   lua.execute('function UnitFactionGroup() return "Alliance" end;change()')
   with p.open('ab') as fp:fp.write(lua.globals().flush().encode())
   page.locator('#activate:disabled').wait_for(timeout=6000)
   assert page.locator('#quotes').is_hidden()
   print('PASS: desktop detection, synthetic quotes, attribution, search and faction lock')
   lua.execute('timeout();event("PLAYER_MONEY");assert(#log==0)')
   assert not errors,errors
   print('PASS: Lua 5.1 -> simulated General.log -> Go loopback server -> Chromium, 14 to 16 ore, timeout')
   br.close()
 finally:
  srv.terminate();srv.wait()
