local now=1811000000
function GetServerTime() return now end
function GetPrimaryTalentTree() return 3 end
event("PLAYER_LOGIN")
local cmd=SlashCmdList.FORGE
local db=F.db
local names={}
for _,v in ipairs(F.specs) do
 local g=v[1]==164 and F.route or F.guides[v[2]]
 assert(g and g[1][1]==1,v[2])
 for k,r in ipairs(g) do
  assert((k==1 or g[k-1][1]<r[1]) and r[1]<300,v[2])
  if r.recipe then assert(r.recipe[2]==v[1]) end
 end
 for i=1,299 do assert(v[1]==164 and F.stage(i) or g[F.step(v[2],i)]) end
 names[v[2]]=true
end
print("PASS: guide coverage and ordered checkpoints at every skill for 12 professions")
local bags={[10]=1,[2840]=1,[3576]=1}
local prices={[10]=50,[11]=60,[12]=200,[2840]=50,[3576]=50,[2841]=100,[2865]=900}
local r1={1,999,3,7,11,2,"Parts",{[10]=1}}
local r2={2,999,5,9,12,1,"Final",{[11]=2}}
F.byProf[999]={r1,r2}
F.learned=function() return true end
F.count=function(id) return bags[id] or 0 end
F.quote=function(id) return prices[id] end
local p=F.skillRoute(999,1,7,"cash")
assert(p.stop==5 and p.cash==50 and p.cost==100 and p.hold[10]==2 and not p.hold[11])
assert(#p.steps==2 and p.steps[1].n==2 and p.steps[2].n==2)
prices[10]=nil
assert(F.skillRoute(999,1,5,"value").cash==480)
prices[11]=nil
local free=F.skillRoute(999,1,5,"cash")
assert(free.stop==3 and free.cash==0 and free.cost==nil and free.hold[10]==1 and not free.hold[11])
bags[10]=0;assert(#F.skillRoute(999,1,5,"cash").steps==0)
bags[10]=1
F.byProf[999]=nil
F.learned=function(r) return r[1]==2668 or r[1]==2659 end
F.ranks=function() return {Blacksmithing={94,150},Mining={110,150},Alchemy={90,150}} end
cmd("prof");click("Tools");click("Plan skill");click("Full route");click("Reserve route")
assert(db.plan.route==164 and db.plan.hold[2841]>0)
click("Open guide");click("< Back");click("Release batch")
cmd("prof");click("Alchemy");click("Not learned   /   Preview")
print("PASS: intermediate reuse, shortfall, no missing-price shopping, route reservation, back, guide drilldown")
cmd("goals");enter("5");assert(F.spendable()==11143)
click("Gold  >");enter("27");assert(db.goals16.Level==27)
assert(not select(2,F.goalLabel({kind="Level",target=27})))
assert(select(2,F.goalLabel({kind="Level",target=26})))
local _,budget=F.tradeBoard(F.tradeContext(),nil,1,"Budget","net")
assert(budget==11143)
cmd("training");click("Priorities");click("Next 4 levels")
local count=0
for cls,profiles in pairs(F.gearProfiles) do
 for _,profile in ipairs(profiles) do
  local tagged=0
  for _,r in ipairs(F.training[cls]) do
   if F.trainPriority(cls,r,profile)~="Review" then tagged=tagged+1 end
  end
  assert(tagged>0,cls);count=count+1
 end
end
assert(count==28)
C_SpellBook={IsSpellKnown=function(id) return id~=6178 end}
local t=F.trainingPlan(4)
assert(t.profile=="Protection" and t.due>0)
db.trainChoices={["WARRIOR/Charge"]="Later"}
assert(F.trainingPlan(4).due==0)
print("PASS: goals, protected gold, 28 profile lookups, training state and deferral")
local a=F.materialChoice(2840)
assert(a.best and a.best[1]==2659 and a.edge>0)
db.plan={hold={[2840]=1}}
assert(not F.materialChoice(2840).best);db.plan=nil
local graph={}
for i,v in ipairs({100,70,95,101,70,100}) do graph[#graph+1]={now-(7-i)*86400,v} end
local dates,recoveries,fall=F.recovery(graph,now)
assert(#dates==6 and recoveries==2 and not fall)
graph[5][2]=90;graph[6][2]=80
assert(select(3,F.recovery(graph,now)))
F.terminal().series[2840]=graph
F.selectTicker(2840);assert(not find("Sell plan"));click("Price history");click("Manual notes");click("Scan history");click("Worth it?")
print("PASS: opportunity cost versus sale, reservations, bounce count, falling trend and history navigation")
local r={name="Copper Bar",qty=3,net=390,at=now,gross=410,expires=now+200}
F.tradeDB().receipts={r}
assert(F.bookTrade(2840,r.name,"Buy",5,500))
local m=F.marketRecord({id=2840,ask=100})
assert(m.atAsk==-25 and m.minimum==106)
assert(select(2,F.matchReceipt(r))==90)
cmd("sales");assert(F.postReceipt(r))
assert(not F.postReceipt(r) and F.portfolio().real==90 and F.desk().positions[2840].qty==2)
F.undoTrade();assert(not r.booked and F.portfolio().real==0)
F.bookTrade(99999,r.name,"Buy",1,100);assert(not F.matchReceipt(r))
print("PASS: break-even after cut, confirmed receipt, double-book prevention, undo, ambiguous name")
local bundles=0
for _,c in ipairs(F.crates) do
 local ids={}
 for _,v in ipairs(c[3]) do assert(F.materials[v[1]] and not ids[v[1]] and v[2]>0);ids[v[1]]=true;bundles=bundles+1 end
end
assert(#F.crates==30 and bundles==96)
local ore=F.crates[2]
bags[2770]=25;bags[2771]=1;prices[2770]=100;prices[2771]=50
local c=F.fillPlan(ore,3,{[2770]=5},"cash")
assert(c.forgone==1947 and c.cash==1950 and c.value==4000 and c.list[2].buy==39 and c.list[1].n==1)
local v=F.fillPlan(ore,3,{},"value")
assert(v.value==3000 and v.cash==2950)
prices[2771]=nil;prices[2770]=nil
assert(not F.fillPlan(ore,3,{},"cash").cash)
assert(F.fillPlan(ore,1,{},"cash").cash==0)
C_Container={GetContainerNumSlots=function(bag) return bag==0 and 2 or 0 end,GetContainerItemInfo=function(bag,i) return {itemID=248683,stackCount=i} end}
assert(F.crateInventory()[ore].n==3)
cmd("crates");click("Apprentice Ore");click("Spend less");click("Owned: 3");click("Check prices");click("All crates")
print("PASS: 30 crates, 96 bundles, three ore crates, mixed fill, reserved stock, unknown prices and bag detection")
cmd("dungeons");click("Compare runs");click("Tracked");click("Active");click("All dungeons")
cmd("runs");click("Slots")
db.gearSort16=true;db.gearBudget=true
F.quote=function(i) return i%1000+1 end
local index=F.gearIndex(11)
local found=0
for _,row in ipairs(index.rows) do
 local prev=math.huge
 for _,o in ipairs(row.list) do
  local p=o.sources[1].price
  assert(p<=F.spendable() and (o.gain or o.score)/p<=prev)
  prev=(o.gain or o.score)/p;found=found+1
 end
end
assert(found>0)
print("PASS: run ranking and AH gear value ordering within savings budget")

cmd("home");cmd("help")
cmd("prof");click("Waylaid crates");click("Apprentice Ore")
cmd("study");cmd("goals");cmd("scanner");cmd("trades");cmd("acc")
for _,v in ipairs(F.specs) do
 F.ranks=function() return {[v[2]]={94,150}} end
 cmd("prof");click(v[2]);click("< Back")
end
print("PASS: core panel navigation and all profession entry points")
