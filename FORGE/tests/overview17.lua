local lv,money,skills=27,61143,{[164]=101,[186]=119,[129]=134}
function UnitLevel() return lv end
function GetMoney() return money end
function UnitRace() return "Orc","Orc",2 end
function UnitClass() return "Warrior","WARRIOR",1 end
function GetPrimaryTalentTree() return 3 end
C_TradeSkillUI.GetProfessionInfoBySkillLineID=function(id)
 if skills[id] then return {skillLevel=skills[id],maxSkillLevel=150} end
end
local known={[6178]=false,[5308]=true}
C_SpellBook={IsSpellKnown=function(id) return known[id] end}
ForgeCharacter={v9=true,goals16={Level=28,Gold=7,Mining=125},sessions={{rank=2,day="2026-12-19"}}}
event("PLAYER_LOGIN")
local db=F.db
local cmd=SlashCmdList.FORGE
assert(F.trainingTip()=="Check trainer  ·  Charge R2",F.trainingTip())
assert(F.trainingPlan(4).due==10000)
cmd("study");click("Core  >");click("Later")
assert(db.trainChoices["WARRIOR/Charge"]=="Later" and F.trainingTip():find("At 28"))
db.trainChoices={}
known[6178]=nil
assert(F.trainingTip():find("At 28") and F.trainingPlan(4).due==0)
known[6178]=false
assert(select(3,F.trainingTip())[6]==6178)
local states=F.spellStates("WARRIOR",27,1,27)
known[6178]=true;known[100]=false
states=F.spellStates("WARRIOR",27,1,27)
for _,r in ipairs(F.training.WARRIOR) do if r[6]==100 then assert(states[r]) end end
known[6178]=false
db.gearProfile=3
assert(F.trainingPlan(4).source=="Manual")
cmd("home")
assert(find("Check trainer  ·  Charge R2") or find("Training"))
cmd("training");assert(find("Check trainer"))
for _,v in ipairs(F.advice(F.ranks(),{Training=true})) do assert(v.kind~="Training") end
print("PASS: missed core rank, unknown state, higher known rank, deferral, profile and non-duplicated training advice")

local active,ready,done={[1014]=true},{[1014]=true},{}
C_QuestLog={
 IsQuestFlaggedCompleted=function(id) return done[id] end,
 IsOnQuest=function(id) return active[id] end,
 IsComplete=function(id) return ready[id] end,
 GetQuestObjectives=function() return {{text="Slay Arugal",finished=true}} end
}
db.pin12="SFK"
ForgeQuickSearch("")
assert(find("Arugal Must Die") and find("Charge R2") and find("Shadowfang Keep"))
click("Arugal Must Die");assert(find("Map turn-in"))
local v=F.runAction(F.runInfo(F.byCode.SFK))
assert(v.q[2]==1014 and v.state=="Turn in")
cmd("home")
local copies=0
for _,w in ipairs(widgets) do
 if w:visible() and w.txt=="Turn in  ·  Arugal Must Die" then copies=copies+1 end
end
assert(copies==1)
click("Turn in  ·  Arugal Must Die")
local title=F.turnIn(1014)
assert(title:find("Dalar Dawnweaver") and title:find("44.2, 39.8",1,true) and find(title))
click("Map turn-in");assert(find("Use the coordinates above."))
local placed
UiMapPoint={CreateFromCoordinates=function(...) return {...} end}
C_Map={CanSetUserWaypointOnMap=function() return true end,SetUserWaypoint=function(point) placed=point end}
click("Map turn-in");assert(placed[1]==1421 and placed[2]==.442 and placed[3]==.398)
done[1014]=true;event("QUEST_TURNED_IN");cmd("home")
assert(not find("Turn in  ·  Arugal Must Die"))
cmd("run rfc");click("Chains");click("Hidden Enemies")
local q
for _,x in ipairs(F.byCode.RFC.quests) do if x[2]==5728 then q=x end end
click(F.questHint(q,"Check chain"));assert(find("Quest #5726"))
print("PASS: pinned turn-in, recorded NPC, map placement, coordinate fallback, removal on completion and direct prerequisite")

local log=db.progress12.log
assert(#log==0)
money=70000;event("PLAYER_MONEY");assert(#log==1 and F.spendable()==0)
money=60000;event("PLAYER_MONEY");money=82000;event("PLAYER_MONEY")
assert(#log==1 and F.spendable()==12000)
lv=28;event("PLAYER_LEVEL_UP")
skills[186]=125;skills[129]=135;event("SKILL_LINES_CHANGED")
assert(#log==3 and log[1][2]=="Goal  ·  Mining 125")
F.observeProgress();assert(#log==3)
cmd("recap");assert(find("Mining +6   ·   First Aid +1") and find("Smithing +2") and find(log[1][2]))
click("Milestones");click("Live goals");enter("4");assert(#log==3)
local mining=skills[186];skills[186]=nil;event("SKILL_LINES_CHANGED")
assert(F.snapshot().skills.Mining==6)
skills[186]=mining
local days=F.daily({{skills={Mining=2},day="a"},{skills={Mining=1,Cooking=4},day="a"},{rank=1,day="a"}})
assert(F.skillSummary(days[1])=="Mining +3   ·   Cooking +4  (partial)")
print("PASS: goal crossings, no duplicates at skill and level thresholds, gold protection, session gains and mixed legacy days")

local a={990000,164,3,7,11,2,"Parts",{[10]=1}}
local b={990001,164,5,9,12,1,"Final",{[11]=2}}
F.bySpell[a[1]]=a;F.bySpell[b[1]]=b
local t={start=1,stop=5,hold={[10]=2},steps={{r=a,n=2,from=1},{r=b,n=2,from=3}}}
local p=F.reserveRoute(t,164,7,"cash");db.plan=p
F.updateRoute({});assert(p.at==1)
F.updateRoute({Blacksmithing={2}});assert(p.hold[10]==1 and p.hold[11]==2)
F.updateRoute({Blacksmithing={3}});assert(not p.hold[10] and p.hold[11]==4)
F.updateRoute({Blacksmithing={4}});assert(p.hold[11]==2)
F.updateRoute({Blacksmithing={5}});assert(not db.plan and F.finishedRoute.stop==5)
local manual={n=2,hold={[10]=1}}
db.plan=manual;F.updateRoute({Blacksmithing={6}});assert(db.plan==manual)
p.rev="old";db.plan=p;F.updateRoute({Blacksmithing={7}});assert(db.plan==p)
cmd("gear");click("Protection  >");click("Arms")
assert(db.gearProfile==1 and F.trainingPlan(4).profile=="Arms")
click("Arms  >");click("Auto spec")
assert(db.gearProfile==nil and F.trainingPlan(4).profile=="Protection")
local added=#log
db.trackedGear[7718]=true
C_Item.GetItemCount=function(id) return id==7718 and 1 or 0 end
event("BAG_UPDATE_DELAYED");assert(db.trackedGear[7718] and #log==added)
function GetInventoryItemID(unit,slot) if slot==3 then return 7718 end end
event("PLAYER_EQUIPMENT_CHANGED");event("PLAYER_EQUIPMENT_CHANGED")
assert(not db.trackedGear[7718] and #log==added+1 and log[1][2]=="Equipped  ·  Herod's Shoulder")
cmd("milestones");assert(find(log[1][2]))
print("PASS: direct role selection, automatic spec, no milestone for resale stock, equipped upgrade completed once")
event("PLAYER_MONEY");event("PLAYER_LOGOUT");assert(db.sessions[1].skills.Mining==6)
print("PASS: route input reduction, intermediate protection, partial end, missing ranks, old revision, manual batch and saved recap")

local oldClass=UnitClass
C_SpellBook={IsSpellKnown=function(id) return false end}
local checks=0
for cls,rows in pairs(F.training) do
 UnitClass=function() return cls,cls end
 for i=1,60 do
  lv=i
  local t=F.trainingPlan(4)
  local _,key,r=F.trainingTip()
  if r then
   assert(key==cls and r[1]>=lv-4 and r[4]=="trainer")
   if r[1]<lv then
    local ix,profiles=F.upSpec()
    local priority=F.trainPriority(key,r,profiles[ix])
    assert(priority=="Core" or priority=="Role")
   end
  end
  assert(t.level<=60 and t.due>=0 and t.future>=0)
  checks=checks+1
 end
end
assert(checks==540)
UnitClass=oldClass;lv=28
cmd("check")
print("PASS: class reminder and training plan sweep across 9 classes and 60 levels")
