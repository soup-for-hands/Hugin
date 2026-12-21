local mode,region,side="PvP","EU","Horde"
Enum={GameRule={HardcoreRuleset=1,RPRuleset=2,PvPRuleset=3}}
C_GameRules={IsGameRuleActive=function(n)
 if n==1 then return mode=="HC" end
 if n==2 then return mode=="RP" end
 return mode=="PvP"
end}
function UnitFactionGroup() return side end
function GetRealmName() return "" end
function GetCurrentRegionName() return region end
function GetCurrentRegion() return 3 end
event("PLAYER_LOGIN")
local cmd=SlashCmdList.FORGE
local function check(want)
 local label,state=F.marketIdentity()
 assert(state==want,label.." "..state)
end
check("Match");assert(F.marketIdentity()=="EU · PvP · Horde")
region="US";check("Conflict");region="EU";mode="RP";check("Other")
mode="PvP";side="Alliance";check("Other");side="Horde"
local f=C_GameRules.IsGameRuleActive;C_GameRules.IsGameRuleActive=nil;check("Unknown");C_GameRules.IsGameRuleActive=f
cmd("realm");cmd("markets");assert(F.marketJSON():find('"status":"Match"'))
print("PASS: blank realm, region conflict, faction, ruleset and no guessed market")
local function has(s)
 for _,w in ipairs(widgets) do
  if w:visible() and type(w.txt)=="string" and w.txt:find(s,1,true) then return true end
 end
end
local pins={}
UiMapPoint={CreateFromCoordinates=function(...) return {...} end}
C_Map={CanSetUserWaypointOnMap=function() return true end,SetUserWaypoint=function(point) pins=point end}
TSM_API={GetCustomPriceValue=function(k,v) assert(k=="DBMarket" and v=="i:3857");return 999 end}
cmd("ask");click("Where can I buy Coal?");click("Coal")
assert(has("TSM market") and has("Undercity"))
local seller=F.vendors22(3857)[1]
click(seller.name);assert(pins[1]==1458)
assert(F.askList("Var köper jag Coal?")[1].key==3857)
click("Ask again");click("What should I do before SFK?");click("Shadowfang Keep");assert(find("Back to upgrades"))
ForgeQuickSearch("Where can I buy Coal?");click("Coal");assert(has("Ask FORGE"))
cmd("ask realm");click("EU · PvP · Horde");assert(has("Expected"))
cmd("ask what can i train");click("Training priorities");assert(has("Core + role"))
print("PASS: Ask FORGE examples, automatic English and Swedish lookup, trainer, prep, TSM and map pin")
F.db.plan={label="Test",hold={[2880]=2},n=1,rev=F.pack.revision}
assert(F.vendorStop().id==2880)
cmd("ask here");click("Undercity");click("2 × Weak Flux");assert(has("Vendor base"))
F.db.plan.rev="old";assert(not F.vendorStop())
assert(F.askList("Where can I buy xyzxyz?")[1].kind=="Search")
for id,r in pairs(F.worldItems) do assert((#r-2)%3==0);for i=3,#r,3 do assert(F.worldPeople[r[i]]) end end
print("PASS: local supply errands, old revision rejection, unknown question fallback and seller links")
