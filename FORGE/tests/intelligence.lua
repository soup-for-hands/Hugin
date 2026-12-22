local cmd=SlashCmdList.FORGE
function UnitClass() return "Warrior","WARRIOR",1 end
function UnitFactionGroup() return "Horde" end
function UnitRace() return "Orc","Orc",2 end
function UnitLevel() return 26 end
function GetInventoryItemID() end
function GetInventoryItemLink() end
function GetInventoryItemDurability() return 95,100 end
local bags,log,done,ready={},{[1014]=true,[1013]=true},{},{}
C_Item.GetItemCount=function(id) return bags[id] or 0 end
C_QuestLog={
 IsQuestFlaggedCompleted=function(id) return done[id] end,
 IsOnQuest=function(id) return log[id] end,
 IsComplete=function(id) return ready[id] end,
 GetQuestObjectives=function(id) if id==1014 then return {{text="First step",finished=true},{text="Arugal slain: 0/1",finished=false}} end end
}
F.db.hidden={};F.db.trackedGear={};F.db.lookAhead=15;F.db.focus14=nil
F.invalidateRuns()
local d=F.byCode.SFK
local list,c=F.questList(d,"Log")
assert(#list==2 and c.active==2 and c.pickup==1 and c.ready==0)
cmd("run sfk");click("Pickup");click("Deathstalkers in Shadowfang");click("Focus quest")
cmd("home");click("Check pickup  ·  Deathstalkers in Shadowfang");click("Unfocus")
cmd("quests");assert(find("Arugal Must Die") and find("SFK  ·  Arugal slain: 0/1"))
click("Arugal Must Die");click("Objective 1 / 2  >");assert(find("Arugal slain: 0/1"))
click("Focus quest");assert(F.db.focus14==1014)
cmd("advice");click("In log  ·  Arugal Must Die");assert(find("Unfocus"))
ready[1014]=true;event("QUEST_LOG_UPDATE")
assert(F.qstate(1014)=="Turn in")
cmd("advice");click("Turn in  ·  Arugal Must Die");cmd("run sfk")
click("Log");assert(find("Turn in") or find("* Turn in"))
click("Log   ·   Show all");cmd("run sfk");click("Pickup");assert(not find("Arugal Must Die"));click("Pickup   ·   Show all");cmd("run sfk")
local run=F.runInfo(d)
assert(run.c.ready==1 and run.c.active==2 and #run.items>0)
for _,v in ipairs(run.items) do assert(v.src.level<=26 and v.src.code=="SFK") end
local id=run.items[1].item.id
click("Track");assert(F.db.trackedGear[id]);click("Untrack");assert(not F.db.trackedGear[id])
bags[id]=1;assert(not F.runInfo(d).ids[id]);bags[id]=nil
done[1014]=true;event("QUEST_LOG_UPDATE")
assert(not F.db.focus14 and not F.runInfo(d).ids[6414])
cmd("quests");assert(not find("Arugal Must Die"))
C_QuestLog.IsFailed=function(q) return q==1013 end
assert(F.qstate(1013)=="Failed")
local old=C_QuestLog
C_QuestLog=nil
function GetQuestLogIndexByID(q) return q==1013 and 4 or 0 end
function GetNumQuestLeaderBoards(i) assert(i==4);return 1 end
function GetQuestLogLeaderBoard(j,i) assert(j==1 and i==4);return "Find the book","item",false end
assert(F.qstate(1013)=="In log" and F.objectives(1013)[1].text=="Find the book")
GetQuestLogIndexByID=nil;assert(not F.qstate(1013))
C_QuestLog=old
function GetInventoryItemDurability(i) return 7,100 end
local priorities=F.advice({Mining={120,150},["First Aid"]={130,150}})
assert(#priorities==3 and priorities[1].kind=="Supplies" and priorities[2].kind=="Quest")
for _,x in ipairs(F.instances) do
 cmd("run "..x[1]);assert(find("Pickup") and find("Quests"))
 local seen={}
 for _,v in ipairs(F.runInfo(x).items) do
  assert(not seen[v.item.id] and v.src.code==x[1] and (v.src.quest or v.src.gear))
  seen[v.item.id]=true
 end
end
print("PASS: live objectives, focus, turn-in, failed, log fallback, completed rewards, filters, top three and all run planners")
local pins,prereqs,goals,doors,turn=0,0,0,0,0
local seenQuest={}
for _,q in ipairs(F.quests) do
 if not seenQuest[q[2]] then seenQuest[q[2]]=true
 local n=assert(F.routes[q[2]])
 if n[5] then pins=pins+1 end
 if #n[6]>0 then prereqs=prereqs+1 end
 if #n[8]>0 then goals=goals+1 end
 if #n[9]>0 then turn=turn+1 end
 assert(F.routes[F.firstStep(q[2])])
 for _,v in ipairs(F.routePoints(q[2],q)) do
  if v[2] then assert(v[2][2]>0 and v[2][2]<1 and v[2][3]>0 and v[2][3]<1) end
 end
end
end
for _,dungeon in ipairs(F.instances) do
 if F.doors[dungeon[2]] or dungeon[1]=="LBRS" or dungeon[1]=="UBRS" then doors=doors+1 end
end
assert(pins==261 and prereqs==148 and goals==30 and turn==324 and doors==29)
for id,n in pairs(F.routes) do
 for _,req in ipairs(n[6]) do assert(F.routes[req]) end
 assert(F.routes[F.firstStep(id)])
end
assert(#F.missingSteps(6163)==2)
done[6135]=true;assert(#F.missingSteps(6163)==1)
done[6136]=true;assert(#F.missingSteps(6163)==0)
done[3981]=true;assert(#F.missingSteps(4001)==0)
assert(F.firstStep(5728)==5726)
cmd("run rfc");click("Chains");click("Hidden Enemies");click("Route & prereqs")
click("First pending step");assert(find("Quest #5726") and find("Start  ·  Thrall"))
click("Back one step");click("#5727   Hidden Enemies");assert(find("Quest #5727"))
click("Quest details");assert(find("Route & prereqs"))
done[5726]=true;assert(F.firstStep(5728)==5727)
done[5727]=true;assert(F.firstStep(5728)==5728)
done[1014]=nil;ready[1014]=nil
cmd("quests");click("Arugal Must Die");click("Route & prereqs")
assert(find("Start  ·  Dalar Dawnweaver"))
local point
C_Map=nil;click("Map start");assert(find("Use the coordinates above."))
UiMapPoint={CreateFromCoordinates=function(...) return {...} end}
C_Map={CanSetUserWaypointOnMap=function(id) return id==1421 end,SetUserWaypoint=function(p) point=p end}
click("Map start");assert(point[1]==1421 and point[2]==.442 and point[3]==.398)
assert(find("Objective  ·  Inside Shadowfang Keep"));click("1 / 3  >");click("Map");assert(point[2]==.45 and point[3]==.68)
click("2 / 3  >");click("Map");assert(point[2]==.442)
click("Quest #1014");click("Done");assert(find("Map start"))
print("PASS: prerequisites, alternatives, all required, route history, map fallback, start, entrance and turn-in. Entrances: "..doors)
local targets,coords,finish=0,0,0
for id in pairs(seenQuest) do
 local v=F.routes[id]
 if v[14] or #v[8]>0 then targets=targets+1 end
 if v[14] and v[14][2] or not v[14] and #v[8]>0 then coords=coords+1 end
 if v[9][1] and v[9][1][2] then finish=finish+1 end
end
assert(targets==233 and coords==53 and finish==256)
print("Coverage: objective areas or positions, objective pins, turn-in pins",targets,coords,finish)
cmd("run sfk");click("Map entry");assert(point[2]==.45)
