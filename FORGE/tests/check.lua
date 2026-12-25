event("PLAYER_LOGIN")
assert(F.stage(94)==4 and F.stage(95)==5 and F.stage(300)==nil)
for rank=1,299 do local i=assert(F.stage(rank));assert(F.batch(F.route[i],rank)>0) end
for i,r in ipairs(F.route) do
 assert(not F.route[i+1] or F.route[i+1][1]==r[2])
 for id in pairs(r[6]) do assert(F.materials[id]) end
end
assert(F.money(-61143)=="-6g 11s 43c")
local r=F.gear[1]
assert(not F.visible(r,"Alliance","WARRIOR",26,false))
assert(not F.visible(r,"Horde","WARRIOR",26,true))
assert(not F.visible(r,"Horde","WARRIOR",17,false))
assert(F.visible(r,"Horde","WARRIOR",26,false))
assert(not F.visible(F.gear[3],"Horde","MAGE",26))
local p=F.reserve(F.route[5],5)
local rows,total,buy=F.rows(p.hold)
assert(rows[1].miss==5 and rows[2].free==50 and not total and not buy)
assert(not F.margin(total,100,5,5))
Auctionator={API={v1={GetAuctionPriceByItemID=function(w,id)
 assert(w=="FORGE");return ({[2841]=100,[3478]=10,[2868]=640})[id]
end}}}
rows,total,buy=F.rows(p.hold)
assert(total==2600 and buy==500 and F.margin(total,F.quote(2868),5,5)==440)
print("PASS: 299 skill ranks, material totals, profit, missing prices, faction and class filters")
local cmd=SlashCmdList.FORGE
cmd("");cmd("bs");assert(find("Craft 1 x Rough Bronze Leggings"))
assert(not find(">"));click("Edit batch");click(">");click("Reserve materials");assert(F.db.plan.hold[2841]==25)
click("Open guide");click("Check sale price");assert(find("Estimated profit if sold    4s 40c    (+16.9%)"))
click("Edit batch");click("Browse recipes");click("Next");click("Prev")
cmd("sfk");click("Baron Silverlaine");click("Silverlaine's Family Seal");click("Dismiss");assert(not find("Silverlaine's Family Seal"))
click("Show dismissed");click("Silverlaine's Family Seal");click("Restore");assert(find("Silverlaine's Family Seal"))
cmd("note");enter("Save for mount");click("[  ]   Save for mount")
assert(F.db.notes[1].done)
cmd("settings");dragSetting("scale",7);assert(F.db.options.scale==105);assert(not find("< Back"));cmd("recap")
event("BAG_UPDATE_DELAYED");cmd("reset")
for _,n in ipairs({"Overview","Training","Professions","Blacksmithing","Professions","Tools","Supplies","Markets","Dungeons","Journal","Overview","Session recap"}) do
 if n=="Blacksmithing" then cmd("bs") else click(n) end
 for _,w in ipairs(widgets) do
  if w:visible() and w.scripts.OnEnter then w.scripts.OnEnter(w);w.scripts.OnLeave(w) end
 end
end
local before=#widgets
for i=1,100 do cmd("bs");click("Markets");event("PLAYER_MONEY") end
assert(#widgets==before)
for i=1,102 do F.saved=false;event("PLAYER_LOGOUT") end
assert(#F.db.sessions==100)
assert(not F.review("abc",16001));assert(F.review("def",16001))
F.pack.revision="next";F.init(ForgeCharacter,"def")
assert(F.db.notes[1].done and F.db.plan.rev~=F.pack.revision and F.db.plan.hold[2841]==25)
assert(F.review("def",16002))
Auctionator=nil;C_Item=nil;C_TradeSkillUI=nil;cmd("bs");click("Check sale price")
print("PASS: simulated login, navigation, search, edits, widget reuse, logout, build and pack changes, fallback paths")
C_Item={GetItemInfo=function(id) return "item",id end}
Auctionator={API={v1={GetAuctionPriceByItemLink=function(name,id)
 return ({[2841]=100,[3478]=10,[2868]=640,[2865]=300})[id] end}}}
local list=F.compare(5)
assert(#list==21 and list[1].net==88 and list[2].net==-315 and list[3].net==nil)
C_TradeSkillUI={GetProfessionInfoBySkillLineID=function(id) if id==164 then return {skillLevel=96} end end,GetRecipeInfo=function(id) return {learned=id==2672} end}
assert(not find("Compare crafts"))
C_TradeSkillUI={GetProfessionInfoBySkillLineID=function() return {skillLevel=94} end}
cmd("bs");click("Edit batch");click("+1");click("Check sale price")
click("< Back")
assert(find("Craft 2 x Rough Bronze Leggings"))
cmd("sfk")
function IsControlKeyDown() return true end
function DressUpItemLink(i) preview=i end
click("Silverlaine's Family Seal");assert(preview==6321)
function IsControlKeyDown() return false end
function IsShiftKeyDown() return true end
function ChatEdit_InsertLink(i) linkout=i end
click("Silverlaine's Family Seal");assert(linkout==6321)
Minimap=UIParent
function LibStub(n)
 if n=="LibDataBroker-1.1" then return {NewDataObject=function(_,k,o) return o end} end
 return {Register=function(_,k,o) launcher=o end}
end
F.launch();launcher.OnClick(nil,"RightButton");assert(launcher.icon==F.raven and find("Help"));click("Help");assert(find("About"))
print("PASS: history preserves batch, dressing room, linking, launcher registration")
function IsShiftKeyDown() return false end
C_TradeSkillUI=nil
local skills={{"Blacksmithing",94,150,164},{"Cooking",23,75,185},{"Mining",110,150,186},{"First Aid",128,150,129},{"Fishing",48,75,356}}
function GetProfessions() return 1,3,nil,2,4,5 end
function GetProfessionInfo(i) local a=skills[i];return a[1],0,a[2],a[3],nil,nil,a[4] end
cmd("prof")
for _,p in ipairs(skills) do assert(find(p[1]));assert(F.ranks()[p[1]][1]==p[2]) end
assert(not find("Alchemy") and not find("Database"))
click("Mining");assert(find("Mine Tin and Silver"));click("Next step");assert(find("Mine Iron"))
click("< Back");click("First Aid");assert(find("Heavy Wool Bandage"))
click("Professions");click("Fishing");assert(find("Fish in a starting zone"))
click("Professions");click("Cooking");assert(find("Brilliant Smallfish"))
local function search(q)
 ForgeQuickSearch(q)
 for _,b in ipairs(widgets) do
  if b:visible() and b.scripts.OnArrowPressed then
   b.scripts.OnArrowPressed(b,"DOWN");b.scripts.OnArrowPressed(b,"UP")
   b.scripts.OnEnterPressed(b);return
  end
 end
 error("no search box")
end
search("> bs");assert(find("Craft 1 x Rough Bronze Leggings"))
search("@ copper ore");assert(find("Copper Ore"))
search("# sfk");click("Quests");assert(find("Arugal Must Die"))
search("+ save for mount");assert(F.db.notes[1].text=="save for mount")
print("PASS: Bengt professions, skill lookup, four quick search prefixes")
C_Log={LogMessage=function() end}
function time() return 1800000000 end
function UnitXPMax() return 36400 end
local lines=0
C_Log.LogMessage=function() lines=lines+1 end
cmd("sync auto");assert(lines>25 and F.db.autoBridge)
local old=lines
event("PLAYER_LOGIN");assert(lines>old and F.db.autoBridge)
cmd("sync off");assert(not F.db.autoBridge)
print("PASS: optional auto sync resumes at login and can be disabled")
