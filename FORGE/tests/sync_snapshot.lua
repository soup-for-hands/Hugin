-- Isolerat test av exportformatet med simulerade bank- och talentfunktioner.
local F={}
local event
function CreateFrame() return {SetScript=function(_,_,cb) event=cb end,RegisterEvent=function()end} end
F.safe=function(fn,...) if fn then return fn(...) end end
F.marketJSON=function()return "{}" end
F.db={}
F.skill=function()return 0 end
F.ensureLedger=function()return {epoch="1797930000-123456",serial=3,undone={3}} end
F.desk=function()return {log={{uid=1,id=1,name="Example",kind="Sell",n=1,total=100,at=10,gain=-20,receipt=1}}} end
F.tradeDB=function()return {receipts={{uid=2,name="Example",at=10,gross=110,net=100,qty=1,gain=-20}}} end
function UnitName()return "Bengt Hoven" end
function UnitGUID()return "Player-1" end
function GetRealmName()return "Forever" end
function UnitLevel()return 27 end
function UnitClass()return "Warrior" end
function GetZoneText()return "Orgrimmar" end
function UnitXP()return 1 end
function UnitXPMax()return 100 end
function GetMoney()return 123 end
function GetInventoryItemID(_,slot)if slot==16 then return 42 end end
function GetInventoryItemQuality()return 3 end
function GetInventoryItemLink()return "item:42" end
function UnitRace()return "Orc" end
function UnitPowerType()return 1,"RAGE" end
function UnitStat(_,i)if i==2 then return 10,48 elseif i==3 then error("restricted field") else return 20,120 end end
function UnitHealthMax()return 1994 end
function UnitPowerMax()return 100 end
function UnitArmor()return 600,725 end
function UnitAttackPower()return 300,100,-4 end
function GetCritChance()return 12.345 end
function GetDodgeChance()return 0 end
function InCombatLockdown()return false end
function GetTime()return 10 end
function time()return 1797930000 end
C_Timer={After=function()end}
NUM_BAG_SLOTS=4;NUM_BANKBAGSLOTS=1;BANK_CONTAINER=-1
C_Container={GetContainerNumSlots=function(b)return b==0 and 1 or b==-1 and 2 or b==5 and 1 or 0 end,
 GetContainerItemInfo=function(b,j)if j==1 then return {itemID=b==0 and 2 or 3,stackCount=b==0 and 4 or 5}end end}
C_Item={GetItemInfo=function(id)return "Item "..id end,GetDetailedItemLevelInfo=function()return 29 end}
C_ClassTalents={GetActiveConfigID=function()return 1 end}
C_Traits={GetConfigInfo=function()return {treeIDs={1}} end,GetTreeNodes=function()return {10} end,GetNodeInfo=function()return {currentRank=2} end}
local parts={}
C_Log={LogMessage=function(s)
 local payload=s:match("^FORGE2 %d+ %d+ %d+/%d+ ([a-f0-9]+)$")
 if payload then parts[#parts+1]=payload:gsub("..",function(h)return string.char(tonumber(h,16))end)end
end}
assert(loadfile("Sync.lua"))("FORGE",F)
F.sync("push")
local text=table.concat(parts)
assert(text:find('"bank":null',1,true) and text:find('"guid":"Player-1"',1,true))
assert(text:find('"uid":1',1,true) and text:find('"uid":2',1,true) and text:find('"undone":[3]',1,true))
assert(text:find('"gain":-20',1,true) and text:find('"node":10,"rank":2',1,true))
assert(text:find('"race":"Orc"',1,true) and text:find('"powerType":"RAGE"',1,true))
assert(text:find('"quality":3,"itemLevel":29',1,true))
assert(text:find('"key":"health","value":1994',1,true) and text:find('"key":"agility","value":48',1,true))
assert(text:find('"key":"attackPower","value":396',1,true) and text:find('"key":"dodge","value":0',1,true))
assert(text:find('"key":"crit","value":12.35',1,true) and not text:find('"key":"stamina"',1,true))
parts={};event(nil,"BANKFRAME_OPENED");F.sync("push")
assert(table.concat(parts):find('"bank":[{"id":3,"name":"Item 3","count":10',1,true))
parts={};event(nil,"BANKFRAME_CLOSED");F.sync("push")
assert(table.concat(parts):find('"bank":null',1,true))
print("PASS: optional bank, receipt, talent and attribute snapshot")
-- Äldre klient, saknad statfunktion eller enskild begränsad utrustningsmetadata.
UnitStat=nil;UnitRace=nil;GetInventoryItemQuality=function()error("restricted field")end
C_Item.GetDetailedItemLevelInfo=nil
parts={};F.sync("push")
text=table.concat(parts)
assert(text:find('"gear":[{"id":42',1,true) and not text:find('"itemLevel"',1,true) and not text:find('"key":"strength"',1,true))
assert(text:find('"key":"health","value":1994',1,true))
print("PASS: missing optional attributes do not stop snapshots")

-- Flight edges, heartbeat and cancellation are independent of snapshot contents.
local tick, riding, cancelled, clock, flights = nil, false, false, 10, {}
function GetTime() return clock end
function UnitOnTaxi(unit) assert(unit=="player");return riding end
C_Timer.NewTicker=function(seconds,callback)
 assert(seconds==1 and not tick)
 tick=callback
 return {Cancel=function() cancelled=true end}
end
C_Log.LogMessage=function(s)
 if s:match("^HUGIN_FLIGHT ") then flights[#flights+1]=s end
end
F.sync("auto")
F.sync("auto")
assert(tick and #flights==0)
riding=true;tick();tick()
assert(#flights==1 and flights[1]=="HUGIN_FLIGHT 1797930000 1")
clock=50;tick()
assert(#flights==2 and flights[2]==flights[1])
riding=false;tick();tick()
assert(#flights==3 and flights[3]=="HUGIN_FLIGHT 1797930000 0")
riding=true;tick();F.sync("off")
assert(cancelled and #flights==5 and flights[5]==flights[3])
print("PASS: taxi takeoff, heartbeat, landing and sync cancellation")
