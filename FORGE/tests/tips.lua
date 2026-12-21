local a={ITEM_MOD_STRENGTH_SHORT=8,ITEM_MOD_STAMINA_SHORT=8,RESISTANCE0_NAME=173}
local b={ITEM_MOD_STRENGTH_SHORT=3,ITEM_MOD_STAMINA_SHORT=4,RESISTANCE0_NAME=130}
local n=0
for cls in pairs(F.gearProfiles) do
 local score,delta=F.assess(cls,a,b)
 assert(score and delta=="+5 Str  +4 Sta  +43 Armor")
 n=n+1
end
assert(n==9 and not F.assess("WARRIOR",a,a))
local cb
Enum={TooltipDataType={Item=0}}
TooltipDataProcessor={AddTooltipPostCall=function(_,f) cb=f end}
F.enableGearTips()
local loc="INVTYPE_SHOULDER"
C_Item={GetItemInfoInstant=function() return 1,nil,nil,loc end,GetItemStats=function(link) return link=="item:1" and a or b end}
function UnitClass() return "Warrior","WARRIOR" end
function GetInventoryItemLink() return "item:2" end
function InCombatLockdown() return false end
local lines={}
GameTooltip={GetItem=function() return "Shoulders","item:1" end,AddLine=function(_,s) lines[#lines+1]=s end}
function GameTooltip:AddDoubleLine(name,value) lines[#lines+1]=name.." "..value end
function IsShiftKeyDown() return false end
cb(GameTooltip)
assert(#lines==5 and lines[3]:find("+132%  Upgrade",1,true) and lines[5]:find("Protection"))
local reversed=F.assess("WARRIOR",b,a)
assert(not reversed)
assert(not F.assess("WARRIOR",a,{OTHER=1}))
function IsShiftKeyDown() return true end
loc="INVTYPE_FINGER";cb(GameTooltip);assert(#lines==17 and lines[17]:find("43 Armor"))
F.db.options.noGearTips=true;cb(GameTooltip);assert(#lines==17)
print("PASS: class scores, +132%, downgrade, no baseline, Shift, rings and disable")
F.db.options.noGearTips=false
C_PlayerInfo={CanUseItem=function() return false end}
local req=37
function UnitLevel() return 26 end
C_Item.GetItemInfo=function() return "Herod's Shoulder","item:1",3,42,req end
C_Item.GetItemInfoInstant=function() return 1,nil,nil,"INVTYPE_SHOULDER",1,4,3 end
lines={};cb(GameTooltip);assert(#lines==6 and lines[2]:find("Lv 37"))
function UnitClass() return "Mage","MAGE" end
lines={};cb(GameTooltip);assert(#lines==0)
function UnitClass() return "Warrior","WARRIOR" end
req=26;cb(GameTooltip);assert(#lines==0)
print("PASS: future mail, class restriction, current eligibility")
C_PlayerInfo.CanUseItem=function() return true end
C_Item.GetItemInfoInstant=function() return 5956,nil,nil,"INVTYPE_WEAPONMAINHAND",1,2,4 end
cb(GameTooltip);assert(#lines==0)
local mixed=F.assess("WARRIOR",{ITEM_MOD_STRENGTH_SHORT=10},{ITEM_MOD_STAMINA_SHORT=10})
assert(#mixed==2 and mixed[1][1]:find("Arms"))
print("PASS: tools hidden, positive specs only")
