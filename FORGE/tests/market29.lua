-- MKT-005/006: sample flow, replenishment and multilevel reset observation.
local now,coin=1811000000,1000000
function GetServerTime() return now end
function GetMoney() return coin end
function F.count() return 0 end
function F.nativeAvailable() return true end
event("PLAYER_LOGIN")
local db=F.tradeDB()
db.budget=100;db.minROI=10
F.desk().minFlip=100
F.db.watch={[2770]="Copper Ore"}
local function snapshot(q,step,extra)
 local lots={[1]={n=q,p=1000,left=45000-step*3600}}
 -- Newly visible near-floor supply can be a relist, not necessarily fresh production.
 if extra then lots[100+step]={n=30,p=1000,left=45000} end
 return {at=now,commodity=true,levels={{p=1000,n=q+(extra and 30 or 0)}},lots=lots}
end
for step=0,4 do
 if step>0 then now=now+3600 end
 F.scoutDepth(2770,snapshot(80-step*10,step,step>0))
end
local f=F.scoutFlow(2770)
assert(f.ready and f.adequate and f.pressure and f.near>100 and f.reduced>35 and f.vanished>75)
assert(f.added==f.near and f.age==0)
-- Disappear/relist only is not qualified demand, even if replenishment is visible.
for step=0,4 do
 if step>0 then now=now+3600 end
 F.scoutDepth(2589,{at=now,commodity=true,levels={{p=200,n=20}},lots={[step+1]={n=20,p=200,left=45000}}})
end
f=F.scoutFlow(2589)
assert(f.pressure and f.reduced==0 and not f.adequate and f.rate==0 and f.vanished>0)
-- Partial, duplicate and too-long intervals do not bridge evidence.
local prior=f.hours
now=now+3600
F.scoutDepth(2589,{at=now,commodity=true,partial=true,levels={},lots={}})
now=now+3600
F.scoutDepth(2589,{at=now,commodity=true,levels={},lots={}})
assert(F.scoutFlow(2589).hours==prior)
now=now+3600
F.scoutDepth(2589,{at=now,commodity=true,levels={},lots={[1]=false}})
now=now+3600
F.scoutDepth(2589,{at=now,commodity=true,levels={{p=100,n=1}},lots={[2]={n=1,p=100,left=40000}}})
assert(F.scoutFlow(2589).hours==prior)
now=now+4*3600
F.scoutDepth(2589,{at=now,commodity=true,levels={},lots={}})
assert(F.scoutFlow(2589).hours==prior)
-- Prior completed sampled days; today's spike and extra same-day samples cannot dominate.
local prices={}
local day=math.floor(now/86400)*86400
for i=1,6 do prices[#prices+1]={day-i*86400+60,i<=3 and 1200 or 1000,true} end
prices[#prices+1]={now,999999,true}
local t=F.askTrend(2770,prices)
assert(t.days==6 and t.prior==1000 and t.recent==1200 and t.change==20 and t.low==1000 and t.high==1200)
assert(not F.askTrend(2770,{{now,9000}}).change)
-- Multi-tier exact wall below 5000; no trade/relist even if gap looks profitable.
local rows={}
C_AuctionHouse={
 GetNumCommoditySearchResults=function() return #rows end,
 GetCommoditySearchResultInfo=function(_,i) return rows[i] end,
 HasFullCommoditySearchResults=function() return true end,
 HasFullOwnedAuctionResults=function() return true end,GetNumOwnedAuctions=function() return 0 end,
 CalculateCommodityDeposit=function(_,_,n) return n*5 end}
F.captureOwned()
function F.scoutReference() return 5000,4,2,86400,5000 end
local function lot(n,p) return {quantity=n,unitPrice=p,numOwnerItems=0} end
local function book(r) rows=r;F.captureBook(2770,true);return F.flipInfo(2770) end
local a=book({lot(3,1000),lot(12,1001),lot(5,5000)})
assert(a.strategy=="Wall watch" and a.wall.tiers==2 and a.wall.units==15 and a.wall.cost==15012 and a.wall.remaining==5)
assert(not a.profit and not a.trial and not a.relist and #F.radar("Research","Wall watch")==1)
assert(#F.radar("Research","Observation")==0)
-- UI filter, demand view, and return preserve research semantics.
local cmd=SlashCmdList.FORGE
local function visible(s) for _,v in ipairs(widgets) do if v:visible() and v.txt==s then return true end end end
cmd("markets");click("Research");click("All research");assert(find("Wall watch") and visible("Removal cost") and visible("Wall qty / tiers"))
click("Copper Ore");click("Demand")
assert(find("Trade details") and visible("Changes are not confirmed sales. Wall removal cost is an observation, not a buy plan."))
click("Trade details");assert(visible("No supported buy size, exit price or profit estimate."))
click("< Back");assert(find("Wall watch") and visible("Removal cost"),"Back restores expert research state")
click("Opportunities");assert(find("Research") and not find("Wall watch"),"home opens recommendations, not the last expert filter")
-- Fresh exact small trade otherwise eligible; learned refill pressure blocks Trial.
function F.scoutDemand() return 20,true,5000 end
local realFlow=F.scoutFlow
function F.scoutFlow() return {pressure=true} end
a=book({lot(3,1000),lot(5,5000)})
assert(not a.trial and not a.profit and a.trialBlocked:match("replenishment"))
F.scoutFlow=realFlow
local _,_,_,_,_,_,pressure=F.inventoryQuote(2770,3)
assert(pressure==true)
now=now+2*86400+1
assert(not F.scoutFlow(2770) and not F.flipInfo(2770).wall)
print("PASS: MKT-005/006 partial reductions, replenishment, disappearance, invalid intervals, daily trend, multi-tier wall, demand UI and stale evidence")
