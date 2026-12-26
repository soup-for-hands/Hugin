"""Install lupa, then run python tests/run.py from the addon directory."""
from lupa.lua51 import LuaRuntime
from pathlib import Path
lua=LuaRuntime()
lua.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        lua.execute(Path(name).read_text(),'FORGE',lua.globals().F)
lua.execute(Path('tests/check.lua').read_text())
lua.execute(Path('tests/alpha.lua').read_text())
lua.execute(Path('tests/encounters.lua').read_text())
lua.execute(Path("tests/training.lua").read_text())
lua.execute(Path("tests/planner.lua").read_text())
lua.execute(Path("tests/sales.lua").read_text())
lua.execute(Path("tests/tips.lua").read_text())
lua.execute(Path("tests/upgrades.lua").read_text())
lua.execute(Path("tests/weapons.lua").read_text())
lua.execute(Path("tests/dashboard.lua").read_text())
lua.execute(Path("tests/intelligence.lua").read_text())
lua.execute(Path("tests/trading.lua").read_text())
lua.execute(Path("tests/receipts.lua").read_text())
lua.execute(Path("tests/terminal.lua").read_text())
lua.execute(Path("tests/desk.lua").read_text())
fresh=LuaRuntime()
fresh.execute(Path("tests/mock.lua").read_text())
for filename in Path("FORGE.toc").read_text().splitlines():
    if filename.endswith(".lua"): fresh.execute(Path(filename).read_text(),"FORGE",fresh.globals().F)
fresh.execute(Path("tests/core16.lua").read_text())
for scenario in ('accept','decline','enabled','reload','combat'):
    vm=LuaRuntime()
    vm.execute(Path('tests/mock.lua').read_text())
    vm.execute("""
    local m=getmetatable(UIParent).__index; local all={}
    function m:RegisterEvent(k) all[k]=all[k] or {}; table.insert(all[k],self) end
    function event(k,...) for _,v in ipairs(all[k]) do v.scripts.OnEvent(v,k,...) end end
    """)
    for line in Path('FORGE.toc').read_text().splitlines():
        if line.endswith('.lua'):vm.execute(Path(line).read_text(),'FORGE',vm.globals().F)
    vm.globals().scenario=scenario
    vm.execute("""
    ForgeCharacter={notes={{text="keep me"}},sessions={{xp=-12000}}}
    event("PLAYER_LOGIN")
    assert(#F.db.sessions==0 and F.db.legacySessions[1].xp<0 and F.db.notes[1].text=="keep me")
    if scenario=="enabled" or scenario=="reload" then F.db.options.login=true end
    local combat=scenario=="combat"
    function InCombatLockdown() return combat end
    event("PLAYER_ENTERING_WORLD",scenario~="reload",scenario=="reload")
    if combat then assert(not F.ask);combat=false;event("PLAYER_REGEN_ENABLED") end
    if scenario=="enabled" then assert(FORGE_MainPanel:IsShown() and not F.ask)
    elseif scenario=="reload" then assert(not FORGE_MainPanel and not F.ask)
    elseif scenario=="accept" then click("Enable");assert(F.db.options.login and FORGE_MainPanel:IsShown())
    else click("No thanks");assert(F.db.options.login==false and not FORGE_MainPanel) end
    event("PLAYER_ENTERING_WORLD",false,false);assert(not find("Enable"))
    event("PLAYER_LOGOUT");event("PLAYER_LOGOUT");assert(#F.db.sessions==1)
    """)
vm.execute("""
-- Simulate Blizzard's Esc menu loading before the next out-of-combat event.
GameMenuFrame=CreateFrame("Frame",nil,UIParent)
GameMenuFrame.HookScript=GameMenuFrame.SetScript
GameMenuFrame:Hide()
event("PLAYER_REGEN_ENABLED")
local menu
for _,w in ipairs(widgets) do
 if w.kind=="Button" and w.txt=="Hugin" then assert(not menu);menu=w end
end
assert(menu and not menu:visible())
GameMenuFrame:Show();GameMenuFrame.scripts.OnShow()
assert(menu:visible())
menu.scripts.OnClick(menu)
assert(not menu:visible() and not GameMenuFrame:visible() and FORGE_MainPanel:IsShown())
GameMenuFrame:Show();GameMenuFrame.scripts.OnShow()
event("PLAYER_REGEN_DISABLED");assert(not menu:visible())
print("PASS: mocked Esc menu opens Overview, hides with menu and on combat")
""")
print('PASS: opt-in / decline / subsequent login / reload / combat, migration, single save')
market = LuaRuntime()
market.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        market.execute(Path(name).read_text(), 'FORGE', market.globals().F)
market.execute(Path('tests/markets161.lua').read_text())
purchase = LuaRuntime()
purchase.execute(Path("tests/mock.lua").read_text())
for name in Path("FORGE.toc").read_text().splitlines():
    if name.endswith('.lua'):
        purchase.execute(Path(name).read_text(), 'FORGE', purchase.globals().F)
purchase.execute(Path("tests/purchases161.lua").read_text())
crates = LuaRuntime()
crates.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        crates.execute(Path(name).read_text(), 'FORGE', crates.globals().F)
crates.execute(Path("tests/crates162.lua").read_text())

# Personal overview and cross-panel behavior
overview = LuaRuntime()
overview.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        overview.execute(Path(name).read_text(), 'FORGE', overview.globals().F)
overview.execute(Path("tests/overview17.lua").read_text())

# Character-wide recommendations and the 0.18–0.20 gear and dungeon views
personal = LuaRuntime()
personal.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        personal.execute(Path(name).read_text(), 'FORGE', personal.globals().F)
personal.execute(Path('tests/intelligence20.lua').read_text())

# Transition detection and clickable in-game alerts
alerts=LuaRuntime()
alerts.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        alerts.execute(Path(name).read_text(), 'FORGE', alerts.globals().F)
alerts.execute(Path('tests/notices21.lua').read_text())
world=LuaRuntime()
world.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        world.execute(Path(name).read_text(), 'FORGE', world.globals().F)
world.execute(Path('tests/ask22.lua').read_text())

# Native auction scan and cautious low-capital market model.
native=LuaRuntime()
native.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        native.execute(Path(name).read_text(),'FORGE',native.globals().F)
native.execute(Path('tests/market23.lua').read_text())
# Community dataset is optional and intentionally mocked using the documented API.
db24=LuaRuntime()
db24.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        db24.execute(Path(name).read_text(),'FORGE',db24.globals().F)
db24.execute(Path('tests/community24.lua').read_text())

# Workspace redesign and live layout preview (independent fixture).
ui25=LuaRuntime()
ui25.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        ui25.execute(Path(name).read_text(),'FORGE',ui25.globals().F)
ui25.execute(Path('tests/ui25.lua').read_text())

# Virtualized dungeon, quest and market lists; independent fixture.
ui26=LuaRuntime()
ui26.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        ui26.execute(Path(name).read_text(),'FORGE',ui26.globals().F)
ui26.execute(Path('tests/ui26.lua').read_text())

# Appearance themes and Overview density; independent fixture.
ui27=LuaRuntime()
ui27.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        ui27.execute(Path(name).read_text(),'FORGE',ui27.globals().F)
ui27.execute(Path('tests/ui27.lua').read_text())

# P0 market risk regressions, independent fixture.
market28=LuaRuntime()
market28.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        market28.execute(Path(name).read_text(),'FORGE',market28.globals().F)
market28.execute(Path('tests/market28.lua').read_text())

# Supply flow, daily ask trend and multi-tier wall research (independent fixture).
market29=LuaRuntime()
market29.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        market29.execute(Path(name).read_text(),'FORGE',market29.globals().F)
market29.execute(Path('tests/market29.lua').read_text())

# Smart Selling, owned stock and direct Markets action (independent fixture).
market30=LuaRuntime()
market30.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        market30.execute(Path(name).read_text(),'FORGE',market30.globals().F)
market30.execute(Path('tests/market30.lua').read_text())

LuaRuntime().execute(Path("tests/sync_snapshot.lua").read_text())

# Independent leveling fixture, including the player's saved layout settings.
leveling = LuaRuntime()
leveling.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        leveling.execute(Path(name).read_text(), 'FORGE', leveling.globals().F)
leveling.execute(Path('tests/leveling31.lua').read_text())

# Independent leveling fixture, including right-click and pooled button reuse.
leveling = LuaRuntime()
leveling.execute(Path('tests/mock.lua').read_text())
for name in Path('FORGE.toc').read_text().splitlines():
    if name.endswith('.lua'):
        leveling.execute(Path(name).read_text(), 'FORGE', leveling.globals().F)
leveling.execute(Path('tests/leveling32.lua').read_text())

overlay=LuaRuntime()
overlay.execute(Path("tests/mock.lua").read_text())
overlay.execute(Path("Startup.lua").read_text(),"FORGE",overlay.globals().F)
overlay.execute("""
F.db={autoBridge=true}
local function find(s) for _,w in ipairs(widgets) do if w:visible() and w.txt==s then return w end end end
local function click(s) local b=assert(find(s),s);b.scripts.OnClick(b) end
local taken=true
local keys={}
function GetBindingAction(k) return taken and "existing" or "" end
function ClearOverrideBindings() end
function SetOverrideBindingClick(_,_,key,button) keys[key]=button end
F.bindOverlay()
assert(not keys["ALT-H"])
taken=false;F.bindOverlay()
assert(keys["ALT-H"]=="HuginOverlayShortcut")
local log={}
C_Log={LogMessage=function(msg) if msg:find("^HUGIN_OVERLAY") then table.insert(log,msg) end end}
function GetTime() return 30 end
function time() return 1797930000 end
F.toggleOverlay();assert(find("Minimize on landing"))
click("Compact");assert(log[1]=="HUGIN_OVERLAY 1797930000 compact")
F.toggleOverlay();assert(not find("Minimize on landing"))
F.db.autoBridge=false;F.toggleOverlay();click("Large");assert(#log==1)
F.hideOverlaySettings()
function InCombatLockdown() return true end
F.toggleOverlay();assert(not find("Minimize on landing"))
print("PASS: overlay key conflict, panel, command, sync and combat guards")
""")
