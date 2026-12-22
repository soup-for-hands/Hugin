local cmd=SlashCmdList.FORGE
local prices={[2770]=10,[2771]=20,[2840]=75,[3576]=85,[2841]=100,[2865]=1000}
local bags={}
local learned={[2657]=true,[3304]=true,[2659]=true,[2668]=true}
local db=F.db
db.plan=nil;db.trade15=nil;db.watch={};db.prices={};db.options.fee=5
function F.quote(id) return prices[id] end
function F.count(id) return bags[id] or 0 end
function F.ranks() return {Blacksmithing={94,150},Mining={110,150}} end
function F.learned(r) return learned[r[1]] end
function GetMoney() return 500 end
local ctx=F.tradeContext()
local leg=F.bySpell[2668]
local jobs={{r=leg,n=1}}
local function calc() return F.tradePlan(F.tradeContext(),jobs,{}) end
local s=calc()
assert(s.net==860 and s.revenue==950 and s.cost==90 and s.ah[2770]==3 and s.ah[2771]==3)
local row={source="AH",cost=30,n=3}
assert(F.buyLimit(s,row,0)==296 and F.buyLimit(s,row,100)==138)
assert(s.made[2659]==3 and s.floor==95 and s.edge==860)
assert(F.tradePlan(ctx,jobs,{},true).cost==600)
assert(s.steps[1].r[1]==2657 and s.steps[3].r[1]==2659 and s.steps[4].final)
bags[2841]=1;bags[2770]=5
s=calc();assert(s.cash==60 and s.cost==190 and s.edge==950-60-95-28 and s.spare[2841]==1)
s=F.tradePlan(F.tradeContext(),{{r=leg,n=1},{r=leg,n=1}},{})
assert(s.bags[2770]==5 and s.ah[2770]==1 and s.made[2659]==6 and s.bags[2841]==1)
db.plan={hold={[2841]=1,[2770]=4}}
F.queueCraft(leg,1)
local queue=F.tradeQueue(F.tradeContext())
assert(queue.hold[2770]==5 and queue.cash==80 and queue.ah[2770]==2)
assert(#F.tradeBoard(F.tradeContext(),164,1,"In bags","net")==0)
F.tradeDB().budget=10
assert(#F.tradeBoard(F.tradeContext(),164,1,"Budget","net")==0)
F.tradeDB().budget=100
assert(#F.tradeBoard(F.tradeContext(),164,1,"Budget","net")==1)
learned[2659]=nil;assert(calc().cost==600)
learned[2668]=nil;assert(#F.tradeBoard(F.tradeContext(),164,1,"All learned","net")==0 and F.tradeQueue(F.tradeContext()).unverified)
learned[2659]=true;learned[2668]=true
prices[2865]=nil;assert(calc().net==nil);prices[2865]=1000
bags={};db.plan=nil
local sample={90001,164,1,1,90000,2,"Sample",{[3371]=6}}
prices[90000]=200;prices[3371]=9
s=F.tradePlan(F.tradeContext(),{{r=sample,n=1}},{})
assert(s.vendor[3371]==5 and s.ah[3371]==1 and s.cost==29 and s.floor==16 and s.net==351)
prices[3371]=3;s=F.tradePlan(F.tradeContext(),{{r=sample,n=1}},{})
assert(s.ah[3371]==6 and s.cash==18)
F.bound15[90000]=true;assert(not F.tradePlan(F.tradeContext(),{{r=sample,n=1}},{}).net)
local first={90002,164,1,1,99,1,"Cycle",{[98]=1}}
local other={90003,164,1,1,98,1,"Cycle",{[99]=1}}
ctx.recipes[98]={other};ctx.recipes[99]={first}
assert(not F.tradePlan(ctx,{{r=first,n=1}},{}).cost)
print("PASS: cost, raw sale, budget, missing quotes, vendor packs, multi-output, reservations, intermediate reuse and cycles")
cmd("queue");click("Clear queue");click("Confirm clear");cmd("gold")
click("Rough Bronze Leggings");click("Buy or craft");click("Queue batch")
assert(F.tradeDB().queue[2668]==1)
click("+");assert(F.tradeDB().queue[2668]==2)
click("Shopping");click("Stack totals");click("AH cap each");assert(find("Copper Ore") and find("Tin Ore"))
local called=0
Auctionator={API={v1={MultiSearch=function(c,terms) assert(c=="FORGE" and #terms==2);called=called+1 end}}}
AuctionHouseFrame={IsShown=function() return false end}
click("Search AH");assert(called==0)
AuctionHouseFrame.IsShown=function() return true end
click("Search AH");assert(called==1)
click("Queue");assert(find("6 x Bronze Bar"));click("Done");assert(not next(F.tradeDB().queue))
assert(F.parseTarget("1g 2s 3c")==10203 and F.parseTarget("210")==210 and not F.parseTarget("-3s"))
assert(not F.parseTarget("5c2g") and not F.parseTarget("100000000g"))
db.watch[2841]="Bronze Bar";cmd("deals")
for _,p in ipairs({120,130,140}) do prices[2841]=p;click("Snapshot") end
prices[2841]=100;local w=F.watchSignals()[1];assert(w.hit and w.median==130)
click("Bronze Bar");click("Set target");enter("95c");assert(not F.watchSignals()[1].hit)
prices[2841]=95;assert(F.watchSignals()[1].hit)
click("Bronze Bar");click("Unwatch");assert(not F.tradeDB().targets[2841])
print("PASS: profession board, queue editing, shopping, Auctionator search guard, steps, median, price target and removal")
prices[2841]=100
assert(F.tradePlan(F.tradeContext(),jobs,{},false,20).net==670)
prices[2865]=100;assert(#F.tradeBoard(F.tradeContext(),164,1,"Profit","net",0)==1)
assert(#F.tradeBoard(F.tradeContext(),164,1,"Profit","net",10)==0)
prices[2865]=1000
cmd("gold");click("Filters");click("-10%");click("-20%");click("-30%");click("Listed");click("Show crafts");assert(find("Filters"))
cmd("prof");click("Tools");click("Profit board");click("+1");assert(next(F.tradeDB().queue))
click("Queue");click("Clear queue");click("Confirm clear")
bags[2770]=10;F.queueCraft(leg,2)
NUM_BAG_SLOTS=0
C_Container={GetContainerNumSlots=function() return 1 end,GetContainerItemInfo=function() return {itemID=2770,stackCount=10} end}
ItemLocation={CreateFromBagAndSlot=function() return {} end}
C_AuctionHouse={IsSellItemValid=function() return true end}
C_Item.GetItemInfo=function() return "Copper Ore",nil,1,1,1,"","",20,"",1,1,7,0,0 end
assert(F.saleCandidates()[1].n==4)
F.tradeDB().queue={}
function F.myBooks() local t={};for id in pairs(F.byProf) do t[#t+1]=id end;return t end
function F.learned() return true end
function F.quote(id) return 1+id%500 end
local all=F.tradeContext()
local board=F.tradeBoard(all,nil,10,"All learned","net")
for _,p in ipairs(board) do assert(not F.bound15[p.r[5]] and p.net and p.cash>=0) end
assert(#board>1000)
print("PASS: stress prices, profession shortcuts, queue sale protection and "..#board.." simulated recipes")
