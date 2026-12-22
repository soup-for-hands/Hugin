local now,free,damage,combat,money,mining=1000,10,99,false,60100,119
local bag,spells,ready={},{},{}
function GetTime() return now end
function GetMoney() return money end
function InCombatLockdown() return combat end
function GetInventoryItemDurability(i) return i==16 and damage or 100,100 end
function GetContainerNumFreeSlots(i) if i==0 then return free,0 else return 12,32 end end
function UnitLevel() return 27 end
function UnitClass() return "Warrior","WARRIOR",1 end
function UnitRace() return "Orc","Orc",2 end
C_QuestLog={IsOnQuest=function(id) return id==1014 end,IsComplete=function(id) return ready[id] end}
C_SpellBook={IsSpellKnown=function(id) return spells[id] end}
C_Item.GetItemCount=function(id) return bag[id] or 0 end
C_TradeSkillUI.GetProfessionInfoBySkillLineID=function(id)
 if id==186 then return {skillLevel=mining,maxSkillLevel=150} end
end
ForgeCharacter={v9=true,pin12="SFK"}
event("PLAYER_LOGIN")
local db,cmd=F.db,SlashCmdList.FORGE
local function active(kind)
 local v=assert(F.activeNotice(),kind)
 assert(v.kind==kind,v.kind)
 assert(find(v.title),v.title)
 return v
end
local function quiet() assert(not F.activeNotice(),F.activeNotice() and F.activeNotice().title) end
local function dismiss() click("×");quiet() end
local function advance(n) now=now+(n or 100) end
local function hide() FORGE_MainPanel:Hide() end
local function header() return FORGE_MainPanel.head.txt end
local function shown(s)
 for _,w in ipairs(widgets) do if w:visible() and w.txt==s then return w.parent end end
end
local d,rows=F.dashboard()
assert(rows[4].id=="Advice" and F.noticeMode()=="All tips")
table.insert(rows,6,table.remove(rows,4));d.intel21=nil
F.dashboard();assert(rows[4].id=="Advice")
table.insert(rows,6,table.remove(rows,4));d.intel21=nil;rows[1].size=2
F.dashboard();assert(rows[6].id=="Advice")
db.layout12=nil
free=1;event("PLAYER_ENTERING_WORLD");quiet()
event("BAG_UPDATE_DELAYED");quiet()
free=9;event("BAG_UPDATE_DELAYED");quiet()
damage=0;event("UPDATE_INVENTORY_DURABILITY")
local broken=active("Supplies")
assert(broken.token=="broken" and broken.title:find("Main hand") and F.readiness()=="94%")
assert(F.advice()[1].title==broken.title)
click(broken.title);quiet();assert(header()=="Supplies")
cmd("home");assert(shown("Hugin Intelligence") and find(broken.title))
cmd("intel");assert(header()=="Hugin Intelligence" and find("All tips"))
click("Test")
local preview=assert(find("Hugin   /   Notification preview"))
preview.scripts.OnUpdate(preview,9)
assert(not preview:IsShown())
click("Off");assert(db.options.notices21=="Off")
cmd("settings");click("Notifications");click("Hugin Intelligence")
hide();free=0;event("BAG_UPDATE_DELAYED");quiet()
damage=100;free=7;cmd("next");click("Important");hide()
assert(F.noticeMode()=="Important")
advance()
bag[248683]=1;bag[2770]=20;event("BAG_UPDATE_DELAYED");quiet()
free=1;event("BAG_UPDATE_DELAYED");active("Supplies");dismiss()
advance();free=7;event("BAG_UPDATE_DELAYED");free=0;event("BAG_UPDATE_DELAYED");quiet()
free=9;bag[2770]=0;event("BAG_UPDATE_DELAYED")
mining=150;event("SKILL_LINES_CHANGED");active("Skill");dismiss()
mining=119;event("SKILL_LINES_CHANGED")
print("PASS: layout migration guards, login silence, broken item despite healthy average, mode controls, preview, cooldown and skill cap")

F.setNotices("All tips")
advance()
db.plan={hold={[2770]=1},rev=F.pack.revision,label="Practice",n=1}
bag[2770]=20;event("BAG_UPDATE_DELAYED")
assert(active("Supplies").title=="Ready  ·  Practice");dismiss()
assert(not F.readyCrate())
advance()
bag[2770]=21;event("BAG_UPDATE_DELAYED")
local crate=active("Crate")
click(crate.title);assert(header()=="Crate planner");hide()
db.plan=nil;bag[2770]=nil;event("BAG_UPDATE_DELAYED");quiet()
advance()
db.trackedGear={[6323]=true};bag[6323]=1
event("BAG_UPDATE_DELAYED");active("BagGear");dismiss()
event("BAG_UPDATE_DELAYED");quiet()
advance()
spells[6178]=false;event("SPELLS_CHANGED")
local t=active("Training");assert(t.title:find("Charge R2"))
click(t.title);assert(header()=="Training");hide()
advance()
ready[1014]=true;event("QUEST_LOG_UPDATE")
local q=active("Quest");assert(q.target[2]==1014)
click(q.title);assert(header()=="Quest details");hide()
advance()
event("QUEST_WATCH_UPDATE");quiet()
print("PASS: reserved materials, unreserved crate bundle, tracked item, missing trainer spell and pinned hand-in navigation")

db.goals16={Gold=7};event("PLAYER_MONEY");quiet()
money=70999;event("PLAYER_MONEY");active("Milestones");dismiss()
advance()
for _,r in ipairs(F.training.WARRIOR) do if r[6] and r[6]~=6178 and r[1]<=27 then spells[r[6]]=true end end
event("SPELLS_CHANGED");quiet()
local threshold,plan=F.trainingBudget()
assert(threshold==80000 and plan.partial==0,plan.partial)
money=79999;event("PLAYER_MONEY");quiet()
money=80000;event("PLAYER_MONEY");local budget=active("Study")
click(budget.title);assert(header()=="Training priorities");hide()
advance()
db.watch={[2770]="Copper Ore"};F.tradeDB().targets[2770]=200
F.desk().alert=true;F.scanNotices({[2770]=140});quiet()
F.desk().alert=false;F.scanNotices({[2770]=225});quiet()
F.scanNotices({[2770]=180});active("Deals");dismiss()
advance();F.scanNotices({[2770]=150});quiet()
print("PASS: actual gold milestone and confirmed cost crossing, named scan threshold, old bell suppression and duplicate scan silence")

local jobs={}
C_Timer.After=function(s,f) jobs[#jobs+1]=f end
local function drain()
 while #jobs>0 do table.remove(jobs,1)() end
end
advance(1000)
event("PLAYER_LEAVING_WORLD")
event("PLAYER_ENTERING_WORLD");drain();quiet()
combat=true;event("PLAYER_REGEN_DISABLED")
free=1;event("BAG_UPDATE_DELAYED");drain();quiet()
free=8;event("BAG_UPDATE_DELAYED");combat=false;event("PLAYER_REGEN_ENABLED");drain();quiet()
combat=true;event("PLAYER_REGEN_DISABLED");damage=0;event("UPDATE_INVENTORY_DURABILITY");drain();quiet()
combat=false;event("PLAYER_REGEN_ENABLED")
for i=1,20 do event("BAG_UPDATE_DELAYED") end
assert(#jobs==1,#jobs)
free=0;drain();assert(active("Supplies").token=="broken")
event("PLAYER_REGEN_DISABLED");quiet();event("PLAYER_REGEN_ENABLED");drain();quiet()
damage=100;free=8;event("BAG_UPDATE_DELAYED");drain();advance(1000)
free=1;event("BAG_UPDATE_DELAYED");event("PLAYER_LEAVING_WORLD");drain();quiet()
event("PLAYER_ENTERING_WORLD");drain();quiet()
print("PASS: stale combat state discarded, deferred priority winner, burst coalescing, interrupted toast and zoning cancellation")

advance(1000)
local oldZone=GetZoneText
function GetZoneText() return "Silverpine Forest" end
event("ZONE_CHANGED_NEW_AREA");drain()
local nearby=active("Quest");assert(nearby.here and nearby.title:find("Turn in here"))
dismiss();advance(1000)
event("ZONE_CHANGED_NEW_AREA");drain();quiet()
GetZoneText=oldZone;event("ZONE_CHANGED_NEW_AREA");drain();quiet()
ready[1014]=false;event("QUEST_LOG_UPDATE");drain()
free=8;event("BAG_UPDATE_DELAYED");drain()
F.skipTip({token="quest/1014",signature="sample"})
ready[1014]=true;event("QUEST_LOG_UPDATE");drain();quiet()
F.restoreTips();ready[1014]=false;event("QUEST_LOG_UPDATE");drain()
ready[1014]=true;event("QUEST_LOG_UPDATE");drain()
local stale=active("Quest");ready[1014]=false
click(stale.title);assert(header()=="Hugin Intelligence");hide()
cmd("settings");click("Appearance");click("Edit layout");click("Merchant");click("Done")
click("Intelligence  >");assert(header()=="Hugin Intelligence");hide()
local function expensive() error("Unexpected full advice or inventory check") end
F.setNotices("Important");drain()
F.readyCrate=expensive;F.runPicks=expensive;F.gearIndex=expensive
event("BAG_UPDATE_DELAYED");drain();quiet()
event("PLAYER_XP_UPDATE");drain();quiet()
print("PASS: arrival in hand-in zone, skip, restore, stale click fallback, alternate layout and restricted background work")

F.setNotices("Off")
event("BAG_UPDATE_DELAYED");event("QUEST_LOG_UPDATE");quiet()
assert(#jobs==0)
print("PASS: Off schedules no work while the panel is closed")
