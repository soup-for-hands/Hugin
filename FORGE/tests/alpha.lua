local function search(q)
 ForgeQuickSearch(q)
 for _,b in ipairs(widgets) do
  if b:visible() and b.scripts.OnArrowPressed then b.scripts.OnEnterPressed(b);return end
 end
 error(q)
end
local s=SlashCmdList.FORGE
function UnitClass() return "Warrior","WARRIOR",1 end
function UnitRace() return "Orc","Orc",2 end
local complete,log={},{}
C_QuestLog={IsQuestFlaggedCompleted=function(i) return complete[i] end,IsOnQuest=function(i) return log[i] end}
local quests=0
for _,q in ipairs(F.byCode.SFK.quests) do
 if F.relevant(q) then quests=quests+1;assert(q[2]==1013 or q[2]==1014 or q[2]==1098) end
end
assert(quests==3)
s("dungeons");click("Shadowfang Keep");click("Quests");click("Arugal Must Die")
assert(F.status(F.byCode.SFK.quests[4])=="Check pickup");log[1014]=true;event("BAG_UPDATE_DELAYED");assert(F.status(F.byCode.SFK.quests[4])=="In log")
click("Seal of Sylvanas");click("Quest source");click("Dungeon quests")
complete[1014]=true;event("QUEST_LOG_UPDATE");click("Hide completed");assert(not find("Arugal Must Die"))
click("Show completed");click("Loot");assert(not find("Seal of Sylvanas"))
complete[1014]=nil;log[1014]=nil;event("BAG_UPDATE_DELAYED")
assert(not find("Seal of Sylvanas"));click("Quests");click("Arugal Must Die");click("Seal of Sylvanas");click("Quest source");assert(find("Arugal Must Die"))
print("PASS: class, race, faction, completion, dungeon drilldown and linked reward")
local spells={}
for _,r in ipairs(F.catalog) do
 assert(F.prof[r[2]] and r[6]>0 and not spells[r[1]] and next(r[8]))
 spells[r[1]]=r
 for i,n in pairs(r[8]) do assert(F.materials[i] and n>0) end
end
for _,r in ipairs(F.route) do
 local match=false
 for _,a in ipairs(F.catalog) do
  if a[5]==r[4] and a[2]==164 then
   match=true;assert(a[6]==1)
   for i,n in pairs(a[8]) do assert(r[6][i]==n) end
   for i,n in pairs(r[6]) do assert(a[8][i]==n) end
  end
 end
 assert(match,r[5])
end
local ore=assert(spells[2659])
C_Item.GetItemCount=function(id) return ({[2840]=3,[3576]=5})[id] or 0 end
local values={[2841]=100,[2840]=41,[3576]=39}
Auctionator.API.v1={GetAuctionPriceByItemID=function(_,id) return values[id] end}
local rows,total,buy,net=F.estimate(ore,4)
assert(ore[6]==2 and total==320 and buy==41 and net==440 and F.fit(ore)==3)
s("prof");click("Tools");click("Recipes");click("Next");click("Prev");click("In stock");click("Learned");click("All")
search("> smelt bronze")
assert(find("Bags: 3"));click("Bags: 3");click("Replace reservation")
assert(F.db.plan.n==3 and F.db.plan.spell==2659)
click("Open guide");click("Price history");click("Record price");click("Record price")
values[2841]=150;click("Record price");assert(#F.db.prices[2841]==2)
click("Wowhead item");click("Done");click("< Back");assert(find("Bags: 3"))
print("PASS: complete pack, all guide reagents, output count, bag limits, price tracking, recipe reservation")
s("home")
local msg=F.remark();event("BAG_UPDATE_DELAYED");assert(F.remark()==msg)
local tips=F.tips(F.ranks());assert(#tips>=2)
F.db.plan=nil
assert(#F.tips({Cooking={1,75}})==0)
C_Item.GetItemStats=function(link) return {ITEM_MOD_STAMINA_SHORT=link=="item:6320" and 7 or 4} end
function GetInventoryItemLink() return "item:100" end
assert(F.deltas(6320,17):find("+3",1,true))
function GetBindingAction(k) return k=="CTRL-A" and "TEST" or "" end
function ClearOverrideBindings() active=nil end
function SetOverrideBindingClick(_,_,key,btn) assert(btn=="ForgeSearchShortcut09");active=key end
F.bind("CTRL-A");assert(not active)
F.bind("CTRL-F");assert(F.key()=="CTRL-F");F.bind(nil);assert(not active)
print("PASS: stable greeting, conditional tips, equipped delta and shortcut checks")
local start=os.clock()
for i=1,10 do search("# sfk") end
print("Timing: ten mock search opens and selections, ms",math.floor(1000*(os.clock()-start)))
C_TradeSkillUI={GetRecipeInfo=function(id) return {learned=id==2659} end}
local market=F.myCrafts(186,true,5)
assert(market[1].r[1]==2659 and market[1].net==205)
s("prof");click("Tools");click("Recipes");assert(not find("Compare prices"));click("< Back")
s("help");s("settings");if not find("About") then click("Help") end;click("About");click("Slash commands")
local cash,xp=GetMoney(),UnitXP()
function GetMoney() return cash end
function UnitXP() return xp end
cash=cash+120;event("PLAYER_MONEY");local good=F.lastSession.balance
cash=0;xp=0;event("PLAYER_LEAVING_WORLD");assert(F.lastSession.balance==good)
assert(F.snapshot().xp==nil)
print("PASS: quote comparison, settings pages, pre-logout last reading and negative XP guard")
for _,d in ipairs(F.instances) do
 search("# "..d[1])
 if #d.loot>0 then assert(find(d.bosses[1].name),d[1]);click("Quests");assert(find("Loot")) else assert(not find("Loot")) end;click("Dungeons")
end
local seen={}
for _,q in ipairs(F.quests) do
 assert(F.byCode[q[1]] and q[3]~="")
 seen[q[2]]=true
 for _,a in ipairs(q[10]) do assert(a[1]>0 and a[3]>0) end
end
local count=0;for _ in pairs(seen) do count=count+1 end
assert(count==340 and #F.gear==1367)
print("PASS: 29 dungeon tabs, 340 distinct quests, 1367 gear records")
local function checkScene(race,height)
 for _,w in ipairs(widgets) do
  if w.shown and w.texturePath and tostring(w.texturePath):find(race..".tga",1,true) and w.uv then
   assert(w.drawHeight==height and w.drawWidth==842)
   local expected=(race=="Dusk" and 768/210 or 512/256)*height/842
   assert(w.uv[3]>0 and math.abs(w.uv[4]-w.uv[3]-expected)<.001);return
  end
 end
 error("Saknar bakgrund för "..race)
end
local oldRace=UnitRace
function UnitRace() return "Undead","Scourge",5 end
assert(F.homeArt()=="Undead");s("home")
checkScene("Undead",155)
function UnitRace() return "Tauren","Tauren",6 end
assert(not F.homeArt());s("home")
UnitRace=oldRace;assert(F.homeArt()=="Orc")
s("home");checkScene("Dusk",155);s("markets")
for _,w in ipairs(widgets) do
 assert(not (w:visible() and w.texturePath and tostring(w.texturePath):find("Dusk.tga",1,true)))
 assert(not (w:visible() and w.texturePath and tostring(w.texturePath):find("PortraitTrim.tga",1,true)))
end
s("settings");click("Appearance");click("IBM Plex Sans");click("WoW")
s("home");click("Markets");assert(find("My items") and not find("Edit batch"))
click("My items");click("Prices & watch");enter("Bronze Bar");click("Bronze Bar");click("Watch item")
click("< Back");assert(not find("Watchlist"));click("Bronze Bar");click("Unwatch");click("< Back")
assert(find("Bronze Bar") and not (F.db.watch or {})[2841])
local known={[2659]=true,[2668]=true}
C_TradeSkillUI.GetRecipeInfo=function(id) return {learned=known[id]==true} end
local ready=F.myCrafts(0,true,5)
assert(#ready==1 and ready[1].r[1]==2659)
local all=F.myCrafts(0,false,5)
assert(#all==2)
for _,a in ipairs(all) do assert(known[a.r[1]] and a.r[5]~=12429) end
assert(not find("Compare crafts"))
ForgeQuickSearch("copper ore")
local box
for _,w in ipairs(widgets) do if w:visible() and w.scripts.OnArrowPressed then box=w end end
assert(box)
click("@ Prices");assert(box:GetText()=="@ copper ore")
click("# Dungeons");assert(box:GetText()=="# copper ore")
click("# Dungeons");assert(box:GetText()=="copper ore")
click("> Guides");click("+ Note");assert(box:GetText()=="+ copper ore")
function IsAltKeyDown() return true end
F.bind("ALT-SPACE");box.scripts.OnKeyDown(box,"SPACE");assert(not box:visible())
ForgeQuickSearch("sword");assert(box:visible())
function box:ClearFocus() self.released=true end
box.parent.IsMouseOver=function() return false end
event("GLOBAL_MOUSE_DOWN");assert(box.released and box:visible())
box.scripts.OnEscapePressed(box)
print("PASS: Orc, Undead and fallback; font switch; watchlist; known-only vs bag-ready; prefix buttons, focus release and Alt+Space")
