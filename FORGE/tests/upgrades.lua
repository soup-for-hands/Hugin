local priorStats=C_Item.GetItemStats
C_Item.GetItemIconByID=nil;GetItemIcon=nil
function IsShiftKeyDown() return false end
function IsControlKeyDown() return false end
function UnitFactionGroup() return "Horde" end
function UnitClass() return "Warrior","WARRIOR",1 end
function UnitRace() return "Orc","Orc",2 end
function UnitLevel() return 26 end
local wear={[3]=3480,[16]=6323,[17]=6320,[11]=6414}
function GetInventoryItemID(_,slot) return wear[slot] end
function GetInventoryItemLink(_,slot) return wear[slot] and "item:"..wear[slot] end
C_PlayerInfo.CanUseItem=function() return true end
C_Item.GetItemStats=function(link)
 if link=="item:3480" then return {ITEM_MOD_STRENGTH_SHORT=3,ITEM_MOD_STAMINA_SHORT=4,RESISTANCE0_NAME=130} end
end
C_Item.GetItemInfoInstant=function() return nil end
function GetPrimaryTalentTree() return 3 end
F.db.hidden={};F.db.gearSource=1;F.db.gearProfile=nil
local function match(data,slot,id)
 for _,o in ipairs(data.slots[slot].list) do if o.id==id then return o end end
end
local live=F.gearIndex(1)
assert(live.spec==3 and live.detected and live.index>=0 and live.index<=100)
local en=assert(match(live,3,6747))
assert(en.gain==83 and en.sources[1].qid==1488 and en.sources[1].prior==1484 and en.sources[1].point[1]==1443)
assert(not match(live,3,7718) and not match(live,3,3480))
local quests=F.gearIndex(3)
assert(quests.index==live.index and match(quests,3,6747))
function UnitFactionGroup() return "Alliance" end
assert(not match(F.gearIndex(3),3,6747))
function UnitFactionGroup() return "Horde" end
F.db.lookAhead=15
local ahead=F.gearIndex(2)
assert(match(ahead,3,7718) and not match(ahead,3,7718).levelOK and ahead.index==live.index)
F.db.lookAhead=0
local bs=F.gearIndex(5)
assert(#bs.rows>0)
for _,a in ipairs(bs.rows) do for _,o in ipairs(a.list) do assert(o.sources[1].recipe[2]==164) end end
for _,run in ipairs(live.runs) do
 local slots={};local n=0
 for _,o in ipairs(run.list) do if not slots[o.slot] then n=n+1;slots[o.slot]=true end end
 assert(run.count==n)
end
print("PASS: live catalog, protection, 83% shoulders, level, faction, profession and route counts")
local real=F.gear
F.gear={{7718,"Herod's Shoulder","Shoulder",3,"Herod","Mail",nil,nil,37,"SM"}}
F.db.gearSource=2;F.db.lookAhead=15
SlashCmdList.FORGE("gear")
assert(find("Herod's Shoulder"))
click("Herod's Shoulder");click("Track");assert(F.db.trackedGear[7718])
click("Tracked");click("Herod's Shoulder");click("Dismiss");assert(F.db.hidden[7718])
click("Dungeon loot  >");click("Dismissed items");click("Restore");click("Back")
click("Runs");click("Herod's Shoulder");assert(find("Loot"))
click("< Back");assert(not find("Loot"));click("Herod's Shoulder")
local oldMap,oldPoint=C_Map,UiMapPoint
local point
UiMapPoint={CreateFromCoordinates=function(...) return {...} end}
C_Map={CanSetUserWaypointOnMap=function(id) return id==1420 end,SetUserWaypoint=function(p) point=p end}
click("Map");assert(point and point[1]==1420)
C_Map,UiMapPoint=oldMap,oldPoint
click("Loot");assert(find("Herod's Shoulder"));click("< Back")
click("Dungeon loot  >");click("Blacksmithing");click("Slots");assert(find("Blacksmithing  >"))
F.gear=real
print("PASS: gear UI, track, dismiss, restore, run, boss, return, filters")
F.db.lookAhead=0
local oldClass=UnitClass
local specs=0
for cls,profiles in pairs(F.gearProfiles) do
 UnitClass=function() return cls,cls end
 for i in ipairs(profiles) do
  F.db.gearProfile=i
  local index=F.gearIndex(1)
  assert(index.spec==i and index.index>=0 and index.index<=100)
  for _,row in ipairs(index.rows) do
   for _,opt in ipairs(row.list) do
    assert(not opt.gain or opt.gain>0)
    assert(#opt.sources>0 and opt.levelOK)
   end
  end
  specs=specs+1
 end
end
UnitClass=oldClass;F.db.gearProfile=nil
local oldQuote=F.quote
F.quote=function(id) return GetMoney()+1 end
F.db.gearBudget=true
assert(#F.gearIndex(11).rows==0)
F.db.gearBudget=false
assert(#F.gearIndex(11).rows>0)
F.quote=oldQuote
local q=F.gearIndex(3)
local dungeonReward=false
for _,row in ipairs(q.rows) do for _,opt in ipairs(row.list) do
 for _,s in ipairs(opt.sources) do if s.quest then dungeonReward=true end end
end end
assert(dungeonReward)
local previous=F.qstate
F.qstate=function(id) if id==1488 then return "Complete" end end
assert(not match(F.gearIndex(3),3,6747))
F.qstate=previous
print("PASS: waypoint, back, AH budget, dungeon quest, completion and "..specs.." spec profiles")
C_Item.GetItemStats=priorStats
