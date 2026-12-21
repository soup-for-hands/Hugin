local cmd=SlashCmdList.FORGE
local now=1810000000
function GetServerTime() return now end
local quote=100
local coin=100000
function GetMoney() return coin end
function F.quote(id) if id==2841 then return quote else return 10 end end
C_Item.GetItemInfo=function(id) return "Bronze Bar",nil,nil,nil,nil,nil,nil,nil,nil,nil,2 end
local db=F.tradeDB()
db.terminal=nil;db.receipts={};F.db.watch={[2841]="Bronze Bar"}
local state=F.terminal();F.desk().minFlip=1
cmd("markets");assert(find("Find flips"));F.terminalSample();F.terminalSample()
assert(#state.series[2841]==1 and F.ticker(2841,{}).flag=="Sampling")
for i=1,2 do now=now+86400;F.terminalSample() end
now=now+86400;quote=65
local t=F.ticker(2841,{})
assert(t.base==100 and t.gap==-35 and t.edge==30 and t.flag=="Discount" and t.vendor==2)
assert(#F.radar("Flips")==0 and #F.radar("Leads")==1);click("Find flips");click("Research");click("Bronze Bar");assert(not find("Timing"));cmd("radar")
quote=400;click("Risk");assert(find("Spike"))
local results={{unitPrice=60,quantity=1,numOwnerItems=0,owners={"A"}},{unitPrice=95,quantity=48,numOwnerItems=8},{unitPrice=95,quantity=6,numOwnerItems=0,owners={"A","B"}}}
C_AuctionHouse={
 GetNumCommoditySearchResults=function() return #results end,
 GetCommoditySearchResultInfo=function(id,i) return results[i] end,
 HasFullCommoditySearchResults=function() return true end}
F.captureBook(2841,true)
t=F.ticker(2841,{})
assert(t.flag=="Thin low" and t.book.total==47 and t.book.sellers==2 and #t.book.levels==2 and t.book.levels[2].n==46)
assert(#F.radar("Flips")==0)
assert(F.terminalSample()==0)
click("Refresh");click("Bronze Bar");assert(find("Thin low") or find("Search AH"))
results={{quantity=10,unitPrice=67,numOwnerItems=0}}
C_AuctionHouse.HasFullCommoditySearchResults=function() return false end
F.captureBook(2841,true);assert(F.ticker(2841,{}).flag=="Partial")
C_AuctionHouse.GetNumItemSearchResults=function() return 1 end
C_AuctionHouse.GetItemSearchResultInfo=function() return {quantity=5,buyoutAmount=301,containsOwnerItem=false} end
C_AuctionHouse.HasFullItemSearchResults=function() return true end
F.captureBook({itemID=2841},false)
t=F.ticker(2841,{});assert(t.lot==1 and t.ask==301 and t.book.grouped and t.book.unknown and not F.flipInfo(2841).profit)
now=now+301;assert(F.ticker(2841,{}).flag=="Spike")
print("PASS: baseline, hourly dedup, thin low, price spike, own stock subtraction, partial books, sellers, ambiguous grouped prices and expiry")
quote=120
for i=1,3 do db.receipts[i]={name="Bronze Bar",at=now,qty=10,net=1000} end
function F.count(id) return id==2841 and 2 or 0 end
db.queue={};db.budget=100
local r=F.restock()[1]
assert(r and not r.ok and not r.listed and r.sold==30)
Enum={AuctionStatus={Active=0}}
C_AuctionHouse.HasFullOwnedAuctionResults=function() return true end
C_AuctionHouse.GetNumOwnedAuctions=function() return 2 end
C_AuctionHouse.GetOwnedAuctionInfo=function(i) return {status=i-1,itemKey={itemID=2841},quantity=4} end
F.captureOwned()
r=F.restock()[1]
assert(r.target==12 and r.bags==2 and r.listed==4 and r.k==3 and r.ok)
cmd("restock");click("+3");assert(db.queue[2659]==3 and F.restock()[1].k==0)
db.queue={};now=now+301;assert(not F.restock()[1].ok)
print("PASS: stock targets, active listings, expired data, batch rounding, queue and inventory")
local tick=100
function GetTime() return tick end
local qty=1
C_Container={GetContainerNumSlots=function(i) return i==0 and 1 or 0 end,GetContainerItemInfo=function() return {itemID=2841,stackCount=qty} end}
cmd("gph");click("Start run");click("Finish");assert(F.activity() and not F.activity().rate)
tick=tick+3600;coin=coin+10000;qty=3;click("Refresh");click("Finish")
local a=F.activityRank()[1]
assert(a.rate==10000 and a.estimate==10228)
click("Start run");tick=tick+1800;coin=coin-1000;click("Finish")
assert(F.activityRank()[1].rate==6000)
print("PASS: timed runs, short sample guard, separate bag value and cash, duration weighted rates")
F.terminalSample(true);cmd("radar");click("All")
local count=0;for _ in pairs(F.terminal().series) do count=count+1 end
assert(count>400)
cmd("radar");click("Watch");click("Bronze Bar");F.selectTicker(2841,"Timing")
print("PASS: market radar sample covers "..count.." materials and watched items")
Enum.AuctionHouseNotification={AuctionSold=3,AuctionExpired=4}
local f=events.AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION
for _,k in ipairs({1,3,3,4}) do f.scripts.OnEvent(f,"AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION",k) end
local grid,sold,expired=F.signalGrid();assert(sold==2 and expired==1)
click("Sale signals");assert(find("2 / 1"));click("Show prices")
now=now+28*86400
local _,n=F.signalGrid();assert(n==0)
print("PASS: online sold and expired signals kept separate from sampled prices and receipts")
-- Test the decision against the actual tier, not just a rounded unit quote.
db.terminal=nil;db.receipts={};db.budget=100;db.minROI=0;db.queue={}
state=F.terminal()
quote=60
for i=1,3 do db.receipts[i]={name="Bronze Bar",at=now,qty=10,net=1000} end
F.captureBook({itemID=2841},false);F.captureOwned()
assert(not F.flipInfo(2841).profit)
db.receipts[1].at=now-86400
assert(not F.flipInfo(2841).profit)
results={{quantity=5,unitPrice=60,numOwnerItems=0}}
C_AuctionHouse.HasFullCommoditySearchResults=function() return true end
C_AuctionHouse.CalculateCommodityDeposit=function() return 0 end
F.captureBook(2841,true)
local x=F.flipInfo(2841)
assert(x.units==5 and x.outlay==300 and x.limit==80 and x.profit==150 and x.room==6)
assert(#F.radar("Flips")==1)
cmd("terminal");click("Find flips");click("Trade ideas");click("Bronze Bar");assert(find("Search AH"))
coin=299;assert(#F.radar("Flips")==0);coin=100000
db.minROI=60;assert(not F.flipInfo(2841).profit);db.minROI=0
db.queue[2659]=1;assert(not F.flipInfo(2841).profit);db.queue={}
results={{quantity=5,unitPrice=60,numOwnerItems=0},{quantity=10,unitPrice=63,numOwnerItems=0}}
C_AuctionHouse.HasFullCommoditySearchResults=function() return true end
F.captureBook(2841,true);assert(not F.flipInfo(2841).profit)
results={{quantity=5,unitPrice=60}}
F.captureBook(2841,true);assert(not F.flipInfo(2841).profit)
results={{quantity=5,unitPrice=60,numOwnerItems=0}}
F.captureBook(2841,true);assert(F.flipInfo(2841).profit==150)
now=now+301;assert(not F.flipInfo(2841).profit)
print("PASS: receipt dates, exact lot price, ROI, queue, budget, competition, ownership and expiry")
local function sample(id,p)
 state.series[id]={{now, p},{now-3600,p},{now-90000,100},{now-180000,100},{now-270000,100}}
end
local function herb()
 for _,v in ipairs(F.raidWatch()) do if v.id==13463 then return v end end
end
local oldQuote=F.quote
F.quote=function(id) if id==13463 then return 101 end;return oldQuote(id) end
sample(13463,101);sample(13511,130);sample(13512,100)
state.series[13512][1][2]=200;table.remove(state.series[13512],2)
assert(not herb().lag)
sample(13512,100);state.series[13512][1][2]=200;assert(not herb().lag)
sample(13512,110)
assert(herb().lag and herb().rising==2)
F.quote=function() return 180 end;assert(not herb().lag)
F.quote=oldQuote
sample(13463,150);assert(herb().signal=="Spike" and not herb().lag)
cmd("raids");click("Mark start now");assert(state.raidStart==now and not herb().move)
click("Rolling 24h");assert(state.raidStart==nil)
F.terminalSample("raid");click("Search watch signals");click("< Find flips");cmd("raids")
print("PASS: real flask links, single sample rejected, lag, spike, raid window and UI")
