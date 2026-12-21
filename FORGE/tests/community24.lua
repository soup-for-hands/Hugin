event("PLAYER_LOGIN")
assert(not F.db.options.communityData and #F.communitySearch("Copper")==0)
local old=F.askList("Where can I buy Coal?")
assert(#old>0 and old[1].key==3857)
ForeverDB={item={},npc={},quest={}}
ForeverDBAPI={VERSION=2,SCHEMA=1}
local _,ok=F.communityEnable();assert(not ok and not F.db.options.communityData)
ForeverDBAPI={VERSION=1,SCHEMA=1,Build=function() return "fixture" end}
ForeverDB.item={[900001]={"Fixture Ingot",1,5,8,7},[900002]={"Fixture Ore",1,1,1,7}}
ForeverDB.npc={[900003]={"Fixture Smith"},[900004]={"Fixture Enemy"}}
ForeverDB.quest={[900005]={"Fixture Quest",10,8},[900006]={"Fixture Excluded",10,8}}
ForeverDB.recipe={[900007]={m=900001,s=164}}
local api=ForeverDBAPI
function api.GetItem(id) local r=ForeverDB.item[id]; if r then return {id=id,name=r[1],quality=r[2],reqLevel=r[3],itemLevel=r[4]} end end
function api.GetNPC(id) local r=ForeverDB.npc[id];if r then return {id=id,name=r[1],friendTo=id==900004 and "A" or "H"} end end
function api.QuestFlags(id) return {allianceOnly=id==900006} end
function api.GetQuest(id) local r=ForeverDB.quest[id];return r and {id=id,title=r[1],level=r[2],minLevel=r[3],givers={"c900003"},enders={"c900003"},flags=api.QuestFlags(id)} end
function api.GetSources(id) return {vendors={900003,900004},recipes={900007},quests={900005,900006},drops={{source="c900003",chance=.25,looted=120}}} end
function api.GetRecipe() return {skill=164,learnAt=15,yellow=35,grey=60,makes=900001,reagents={[900002]=2},trainers={900003},recipeItems={}} end
function api.Spots(k) return {map={[1411]={345,678,-1,50,1001,500}}} end
function UnitFactionGroup() return "Horde" end
C_Map={GetBestMapForUnit=function()return 1411 end,GetMapInfo=function()return {name="Durotar"}end,CanSetUserWaypointOnMap=function()return true end,SetUserWaypoint=function()end}
local text,ok=F.communityEnable();assert(ok and text:find("fixture"))
local seen={}
for _,r in ipairs(F.communitySearch("fixture")) do seen[r.key]=r end
assert(seen[900001] and seen[900003] and seen[900005] and seen[900007] and not seen[900006])
assert(F.communitySearch("blacksmithing fixture")[1].kind=="DBRecipe")
assert(#F.communityPoints("c900003",true)==1 and #F.communityPoints("c900004",true)==0)
local _,_,_,rows=F.communityDetail(seen[900001])
local found={}
for _,r in ipairs(rows) do if r.link then found[r.link.kind]=r.link end end
assert(found.DBRecipe and found.DBQuest and found.DBNPC)
local _,_,_,recipe=F.communityDetail(found.DBRecipe)
assert(#recipe==2 and recipe[2].title=="2 × Fixture Ore")
assert(F.bySpell[900007]==nil and not F.materials[900002])
SlashCmdList.FORGE("data fixture ingot");click("Fixture Ingot");assert(find("Community sources")==nil)
SlashCmdList.FORGE("data off")
assert(#F.communitySearch("fixture")==0)
print("PASS: optional community schema validation, bounded searches, faction filters, recipe references, no mutation or automatic planner trust")
