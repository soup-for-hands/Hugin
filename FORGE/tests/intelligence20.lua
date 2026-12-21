local lv,zone=40,"Undercity"
local wear,bags,log,done,ready={[16]=6323,[17]=6320},{},{},{},{}
function UnitClass() return "Warrior","WARRIOR",1 end
function UnitRace() return "Orc","Orc",2 end
function UnitLevel() return lv end
function GetZoneText() return zone end
function GetInventoryItemID(unit,k) return wear[k] end
function GetInventoryItemLink(unit,k) return wear[k] and "item:"..wear[k] end
function CanDualWield() return true end
C_Item.GetItemCount=function(id) return bags[id] or 0 end
C_QuestLog={IsOnQuest=function(id) return log[id] end,IsQuestFlaggedCompleted=function(id) return done[id] end,IsComplete=function(id) return ready[id] end}
C_SpecializationInfo={GetSpecialization=function() return 3 end,GetSpecializationInfo=function(i) return 73,"Protection" end}
C_TradeSkillUI.GetProfessionInfoBySkillLineID=function(id)
 if id==186 then return {skillLevel=119,maxSkillLevel=150} end
end
event("PLAYER_LOGIN")
local db=F.db
local cmd=SlashCmdList.FORGE
local function opt(data,slot,id)
 for _,v in ipairs(data.slots[slot].list) do if v.id==id then return v end end
end
local function has(prefix)
 for _,w in ipairs(widgets) do
  if w:visible() and type(w.txt)=="string" and w.txt:sub(1,#prefix)==prefix then return w.txt end
 end
end
assert(F.upSpec()==3 and not opt(F.gearIndex(2),16,7717))
db.gearProfile=1
local g=F.gearIndex(2)
local axe=assert(opt(g,16,7717))
assert(axe.off==6320 and axe.base==g.slots[16].score+g.slots[17].score and axe.values[1]==7)
assert(F.gearReasons("WARRIOR",1,axe):find("Weapon DPS"))
assert(F.describeSwap(axe):find("104–157 damage") and F.describeSwap(axe):find("Bladestorm") and F.describeSwap(axe):find("1 PPM"))
assert(F.effectText(11815):find("situational") and F.effectText(11815):find("2s ICD"))
assert(F.effectText(19019):find("uncertain") and not F.effectText(19019):find("6 PPM"))
local x,loss=F.setChanges(7717,12940,12939,{[41]=2})
assert(loss and x[1]:find("lose 2pc") and x[1]:find("50 AP"))
assert(F.setChanges(12939,0,nil,{[41]=1})[1]:find("gain 2pc"))
assert(not select(2,F.setChanges(16731,16730,nil,{[189]=3})))
assert(F.setChanges(16731,nil,nil,{[189]=2})[1]:find("15 Str"))
for _,s in pairs(F.setInfo) do
 local last=0
 for _,step in ipairs(s[2]) do assert(step[1]>last and step[1]<=9);last=step[1] end
end
print("PASS: shield cost, tank guard, profile fallback, speed, proc evidence, named set changes and threshold order")
wear[16]=7717;wear[17]=nil
local ctx=F.slotContext(F.gearIndex(2).slots,"WARRIOR",1)
local base,off=F.swapBase(ctx,F.gearFacts[6323],ctx.slots[16])
assert(base==ctx.slots[16].score and not off)
assert(not F.swapBase(ctx,F.gearFacts[6320],ctx.slots[17]))
lv=60;wear[16]=12940;wear[17]=6323
local dual=F.gearIndex(2)
assert(opt(dual,17,12939))
CanDualWield=function() return false end
assert(not opt(F.gearIndex(2),17,12939))
print("PASS: two-hand downgrade baseline, no phantom shield and off-hand proficiency gate")
wear={};lv=40
event("PLAYER_EQUIPMENT_CHANGED")
db.gearSource=2
cmd("gear")
local first=F.gearIndex(2).rows[1].list[1]
click(first.f[2]);click("Why this item?")
assert(has("Top score changes") and find("Back to item"))
click("Back to item");assert(find("Why this item?"))
print("PASS: upgrade explanation and return to selected gear")
local brd=F.byCode.BRD
assert(#brd.byName["Ring of Law"].items==25)
assert(#brd.byName["The Vault"].items>0 and #F.byCode.DIREM.byName["Guard Fengus"].items==8)
local count=0
for _,d in ipairs(F.instances) do
 for _,r in ipairs(d.loot) do
  if r[11]=="WoWSims Forever" then
   assert(F.gearFacts[r[1]] and F.visuals[r[1]] and r[12] and r[13]);count=count+1
  end
 end
end
assert(count==162)
local function row(id,slot,quest)
 return {item={slot=slot,id=id},src={choice=quest~=nil,qid=quest}}
end
local choices={row(1,1,100),row(2,2,100),row(3,3,100)}
assert(F.runSlots(choices)==1)
choices[4]=row(4,1,101);choices[5]=row(5,2)
assert(F.runSlots(choices)==3)
print("PASS: 162 additional links, arena, coffer, Fengus and exclusive reward matching")
lv=27;db.gearProfile=3;db.pin12="SFK"
local sfk=F.byCode.SFK
local prep=F.preparation(F.runInfo(sfk))
assert(prep[1].here and prep[1].id==1013)
cmd("run sfk");click("Before you go  ·  3 stops")
click("Check pickup  ·  The Book of Ur");assert(find("Focus quest"))
click("< Back");assert(find("Back to upgrades"))
zone="Silverpine Forest";event("ZONE_CHANGED_NEW_AREA")
assert(F.preparation(F.runInfo(sfk))[1].here and F.preparation(F.runInfo(sfk))[1].id~=1013)
log[1014]=true;assert(F.runInfo(sfk).ids[6414])
ready[1014]=true;event("QUEST_LOG_UPDATE")
local run=F.runInfo(sfk)
assert(not run.ids[6414] and run.rewards[1014][6414])
cmd("next");click("Turn in  ·  Arugal Must Die");assert(find("Map turn-in"))
done[1014]=true;event("QUEST_TURNED_IN");assert(not F.runInfo(sfk).ids[6414])
print("PASS: local quest stops, navigation, zone changes, ready rewards removed from repeat-run totals")
zone="Undercity";db.pin12=nil;log[6563]=true
assert(F.runPicks()[1].d[1]=="BFD")
db.pin12="SFK";assert(F.runPicks()[1].d[1]=="SFK")
db.pin12="BRD";assert(F.runPicks()[1].d[1]~="BRD")
cmd("runs");assert(find("Best fit"));click("Active");click("Best fit")
db.pin12="SFK";log[6563]=nil
cmd("next");assert(find("Check pickup  ·  The Book of Ur"))
click("Skip");assert(not find("Check pickup  ·  The Book of Ur"))
click("Restore skipped");assert(find("Check pickup  ·  The Book of Ur"))
log[1013]=true;ready[1013]=true;event("QUEST_LOG_UPDATE")
assert(find("Turn in  ·  The Book of Ur"))
done[1013]=true;event("QUEST_TURNED_IN")
assert(not find("Turn in  ·  The Book of Ur") and not F.view20)
print("PASS: best fit, active dungeon, pin, range gate, skip, restore and live advice invalidation")
db.trackedGear[6323]=true;bags[6323]=1
cmd("home");cmd("advice");click("In bags  ·  Baron's Scepter")
assert(find("Untrack") and has("Main hand"))
click("Untrack");assert(not db.trackedGear[6323])
bags[248683]=1;bags[2770]=20
assert(F.readyCrate()==F.crates[2])
cmd("next");click("Ready to fill  ·  Apprentice Ore")
assert(has("Apprentice Ore"))
db.plan={hold={[2770]=1},rev=F.pack.revision,label="Practice",n=1}
assert(not F.readyCrate())
local function advice(kind)
 for _,v in ipairs(F.advice()) do if v.kind==kind then return v end end
end
bags[2770]=0
F.quote=function(id) if id==2770 then return 3000 end end
db.goals16={Gold=6,Mining=125}
local tip=assert(advice("Supplies"))
assert(tip.reason:find("Exceeds free gold"))
local skill=assert(advice("Skill"));assert(skill.title:find("Mining"))
db.plan=nil;db.goals16=nil;bags[248683]=nil
print("PASS: tracked inventory comparison, crate shortcut, reserves, protected gold and skill target")


local instance=33
function IsInInstance() return true,"party" end
function GetInstanceInfo() return "Localized dungeon","party",1,"Normal",5,false,false,instance end
done[1014]=nil;ready[1014]=nil;log[1014]=true;db.pin12="BFD"
function C_QuestLog.GetQuestObjectives(id)
 if id==1014 then return {{text="Arugal slain: 0/1",finished=false}} end
end
event("PLAYER_ENTERING_WORLD");F.invalidateRuns()
local active=F.advice()
assert(F.insideRun()==sfk and active[1].target[2]==1014 and active[1].title:find("Arugal slain"))
assert(db.pin12=="BFD")
cmd("run");assert(find("Shadowfang Keep") and find("Log"))
cmd("next");click(active[1].title);assert(find("Arugal slain: 0/1"))
instance=229;assert(not F.insideRun());db.pin12="LBRS";assert(F.insideRun()==F.byCode.LBRS)
instance=987654;assert(not F.insideRun())
instance=33
for _,v in ipairs(F.runInfo(sfk).items) do
 if v.src.gear then
  db.trackedGear[v.item.id]=true
  local drop=assert(advice("Drop"))
  assert(drop.target[1]==v.item.id)
  cmd("next");click(drop.title);assert(find("Dungeon loot"))
  db.trackedGear[v.item.id]=nil
  break
 end
end
IsInInstance=nil;db.pin12=nil;log[1014]=nil
print("PASS: localized current dungeon, live objective and boss target, ambiguous Spire, preserved outdoor pin")

local queries=0
local oldRun=F.runCandidate
F.runCandidate=function(...) queries=queries+1;return oldRun(...) end
cmd("next");local count=queries;assert(count>0)
event("PLAYER_MONEY");assert(queries==count and not F.view20)
event("BAG_UPDATE_DELAYED");assert(queries>count);count=queries
event("QUEST_LOG_UPDATE");assert(queries>count);count=queries
cmd("next");assert(queries>count);count=queries
function GetTime() return 205 end
event("PLAYER_MONEY");assert(queries>count)
F.runCandidate=oldRun
print("PASS: reuse on unrelated redraws, explicit navigation and event or time invalidation")
