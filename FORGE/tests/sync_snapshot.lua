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
function GetInventoryItemID()end
function InCombatLockdown()return false end
function GetTime()return 10 end
function time()return 1797930000 end
C_Timer={After=function()end}
NUM_BAG_SLOTS=4;NUM_BANKBAGSLOTS=1;BANK_CONTAINER=-1
C_Container={GetContainerNumSlots=function(b)return b==0 and 1 or b==-1 and 2 or b==5 and 1 or 0 end,
 GetContainerItemInfo=function(b,j)if j==1 then return {itemID=b==0 and 2 or 3,stackCount=b==0 and 4 or 5}end end}
C_Item={GetItemInfo=function(id)return "Item "..id end}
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
parts={};event(nil,"BANKFRAME_OPENED");F.sync("push")
assert(table.concat(parts):find('"bank":[{"id":3,"name":"Item 3","count":10',1,true))
parts={};event(nil,"BANKFRAME_CLOSED");F.sync("push")
assert(table.concat(parts):find('"bank":null',1,true))
print("PASS: optional bank, receipt and talent snapshot")
