-- Simulated server events and secure post-hooks. No live client or trading.
local tick,now,coin=100,1811000000,100000
function GetTime() return tick end
function GetServerTime() return now end
function GetMoney() return coin end
function GetRealmName() return "Test" end
function F.count() return 0 end
local function advance(n) tick=tick+n;now=now+n end
local calls,ready,full,items,rows={},true,false,{},{}
local function method(k)
 return function(...) calls[#calls+1]={k,...} end
end
local function last() return calls[#calls] and calls[#calls][1] end
function hooksecurefunc(obj,k,fn)
 local old=obj[k]
 obj[k]=function(...) local a,b,c=old(...);fn(...);return a,b,c end
end
C_Timer.NewTicker=function(_,fn) return {Cancel=function() end} end
Enum={AuctionStatus={Active=0},AuctionHouseSortOrder={Price=0}}
C_AuctionHouse={
 IsThrottledMessageSystemReady=function() return ready end,
 SendBrowseQuery=method("browse"),
 GetBrowseResults=function() return rows end,
 HasFullBrowseResults=function() return full end,
 RequestMoreBrowseResults=method("page"),
 SearchForItemKeys=method("keys"),
 SendSearchQuery=method("exact"),
 QueryOwnedAuctions=method("owned"),
 HasFullOwnedAuctionResults=function() return true end,
 GetNumOwnedAuctions=function() return 0 end,
 GetItemKeyInfo=function() return {isCommodity=true,isEquipment=false,isPet=false} end,
 HasFullCommoditySearchResults=function() return full end,
 GetNumCommoditySearchResults=function() return #items end,
 GetCommoditySearchResultInfo=function(_,i) return items[i] end,
 RequestMoreCommoditySearchResults=method("depthpage"),
 HasFullItemSearchResults=function() return full end,
 GetNumItemSearchResults=function() return #items end,
 GetItemSearchResultInfo=function(_,i) return items[i] end,
 CalculateCommodityDeposit=function(_,_,n) return n*5 end,
 StartCommoditiesPurchase=method("startbuy"),PlaceBid=method("buy"),ConfirmCommoditiesPurchase=method("confirm"),
 PostCommodity=method("post"),CancelAuction=method("cancel"),
 GetQuoteDurationRemaining=function() return 0 end}
local function emit(e,...)
 local f=assert(events[e],e);f.scripts.OnEvent(f,e,...)
end
event("PLAYER_LOGIN")
local d=F.desk()
local db=F.tradeDB()
F.db.watch={[2770]="Copper Ore"};d.auto=true;d.minFlip=100;db.budget=100
-- A non-seed, un-watched, auction-valid bag item is learned opportunistically.
local bagHint=55555
F.sellableBagIDs=function() return {[bagHint]=6} end
local tradeHint,recipeHint,unlearnedHint=55556,55557,55558
assert(F.bookTrade(tradeHint,"Recent trade","Buy",1,100))
local myBooks,learned=F.myBooks,F.learned
F.myBooks=function() return {9999} end
F.byProf[9999]={{999991,9999,0,0,recipeHint,1,"Known",{[55559]=1}},{999992,9999,0,0,unlearnedHint,1,"Unknown",{[55560]=1}}}
F.learned=function(r) return r[1]==999991 end
local smart,score=F.smartWatchCandidates()
assert(score[tradeHint] and score[recipeHint] and score[55559] and not score[unlearnedHint] and #smart<=40)
assert(not F.db.watch[tradeHint] and not F.db.watch[recipeHint])
local function row(id,p,own)
 return {itemKey={itemID=id,itemLevel=0,itemSuffix=0,battlePetSpeciesID=0},minPrice=p,totalQuantity=100,containsOwnerItem=own or false}
end
-- First broad snapshot is not a buy signal.
F.deskAH("AUCTION_HOUSE_SHOW");advance(5);F.nativeTick();assert(last()=="owned")
emit("OWNED_AUCTIONS_UPDATED");advance(2);F.nativeTick();assert(last()=="browse")
rows={row(2770,1000),row(2589,300)}
emit("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
assert(F.nativeStats().prices==0 and #F.scoutState().rounds==0)
advance(2);ready=false;F.nativeTick();assert(last()=="browse")
ready=true;F.nativeTick();assert(last()=="page")
full=true;emit("AUCTION_HOUSE_BROWSE_RESULTS_ADDED",{row(2771,2000),row(2772,4000,true)})
assert(F.nativeStats().prices==3 and #F.scoutState().rounds==1 and F.quote(2770)==1000, F.nativeStats().prices)
assert(not F.quote(2772) and #F.radar("Flips")==0)
print("PASS: native open, owned query, browse pagination, readiness, no premature snapshot or own-price recommendation")
advance(2);F.nativeTick();assert(last()=="keys")
local asked=calls[#calls][2];local found,bagFound,tradeFound,recipeFound=false,false,false,false
for _,k in ipairs(asked) do if k.itemID==2770 then found=true elseif k.itemID==bagHint then bagFound=true elseif k.itemID==tradeHint then tradeFound=true elseif k.itemID==recipeHint then recipeFound=true end end
assert(found and bagFound and tradeFound and recipeFound and #asked<=50 and not F.db.watch[bagHint])
F.myBooks,F.learned=myBooks,learned
F.byProf[9999]=nil;F.desk().positions[tradeHint]=nil;F.desk().log={}
print("PASS: smart watch priority from learned recipes, trade history and bags; no saved watch mutation")
rows={row(2770,900)};emit("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
assert(F.quote(2770)==900)
advance(6);F.nativeTick();assert(last()=="exact")
local checkedID=calls[#calls][2].itemID
full=false;items={{auctionID=11,quantity=2,unitPrice=900,numOwnerItems=0,timeLeftSeconds=3600}}
emit("COMMODITY_SEARCH_RESULTS_UPDATED",checkedID)
advance(2);F.nativeTick();assert(last()=="depthpage")
full=true;emit("COMMODITY_SEARCH_RESULTS_ADDED",checkedID)
assert(F.nativeStats().checked==1)
print("PASS: personal key batching and exact search continuation, proper full result event")
-- A foreign search displaces our request; do not keep sending during player use.
advance(6);F.nativeTick()
C_AuctionHouse.SendSearchQuery({itemID=1234},{},true)
local n=#calls
advance(10);F.nativeTick();assert(#calls==n)
advance(22);ready=false;F.nativeTick();assert(#calls==n)
ready=true;F.nativeTick();assert(#calls>n)
-- Closing the AH cancels all future requests, and does not keep a live quote.
F.deskAH("AUCTION_HOUSE_CLOSED");n=#calls;advance(120);F.nativeTick()
assert(#calls==n and not F.scoutSafeQuote(2770))
print("PASS: foreign query pause, no throttle bypass, close invalidates live price and stops scheduler")
-- Cold history is discovery only, and snapshots stay bounded.
local r={p=1000,commodity=true}
for i=1,10 do advance(3600);F.scoutObserve({[2770]=r},true) end
local ref,samples,days,span=F.scoutReference(2770)
assert(ref==1000 and samples>=3 and span>=7200 and #F.scoutState().rounds==6)
-- Use only unique, unexpired lots and discount disappearance.
local function book(at,qty,left,own)
 return {at=at,commodity=true,levels={{p=1000,n=qty}},lots={[1]={p=1000,n=qty,left=left}},unknown=own}
end
local before=now;F.scoutDepth(2770,book(now,80,40000))
for i=1,4 do advance(3600);F.scoutDepth(2770,book(now,80-i*10,40000-i*3600)) end
local rate,adequate,cap=F.scoutDemand(2770)
assert(adequate and rate>1 and cap>=999 and cap<=1000,tostring(rate).." "..tostring(adequate).." "..tostring(cap))
F.scoutDepth(2589,book(now,50,5));advance(3600)
F.scoutDepth(2589,{at=now,commodity=true,levels={},lots={}})
local rate2,ok2=F.scoutDemand(2589);assert(rate2==0 and not ok2)
local id=2588
local function replacement(key)
 return {at=now,commodity=true,levels={{p=1200,n=100}},lots={[key]={p=1200,n=100,left=40000}}}
end
F.scoutDepth(id,replacement(1))
for i=2,5 do advance(3600);F.scoutDepth(id,replacement(i)) end
local cancelRate,cancelAdequate=F.scoutDemand(id)
assert(cancelRate==0 and not cancelAdequate,"disappearance-only must not support trial")
print("PASS: bounded historical observations, partial-lot decay, expiry and cancellation-only evidence excluded from trial")
-- Simulate current book and own-auctions visibility. Small test cost at 10g.
F.deskAH("AUCTION_HOUSE_SHOW");full=true
items={{auctionID=22,quantity=4,unitPrice=300,numOwnerItems=0,timeLeftSeconds=20000}}
F.captureBook(2770,true);F.captureOwned()
assert(not F.flipInfo(2770).trial,"remaining cheap unit")
items[1].quantity=3;F.captureBook(2770,true)
local a=F.flipInfo(2770)
assert(not a.profit and a.trial and a.trial.n<=3 and a.trial.cost+a.trial.deposit<=coin*.10 and a.trial.profit>0, a.reason or "?")
coin=1000;assert(not F.flipInfo(2770).trial);coin=100000
items[1].containsAccountItem=true;F.captureBook(2770,true)
a=F.flipInfo(2770);assert(a.book.unknown and not a.trial and not a.profit)
items={{auctionID=33,quantity=5,buyoutAmount=4399,containsOwnerItem=false}}
F.captureBook({itemID=2770},false)
a=F.flipInfo(2770);assert(a.book.grouped and a.ask==4399 and not a.profit and not a.trial)
print("PASS: 10g trial cap, positive buffered gain, insufficient gold, alternate-owner ambiguity, grouped auction blocked")
-- Confirmed recommendations include a known deposit, stock, and single item budget.
db.receipts={{name="Copper Ore",at=now-86400,qty=20,net=20000},{name="Copper Ore",at=now,qty=10,net=10000},{name="Copper Ore",at=now,qty=10,net=10000}}
items={{auctionID=44,quantity=3,unitPrice=300,numOwnerItems=0,timeLeftSeconds=20000}}
F.captureBook(2770,true);F.captureOwned()
a=F.flipInfo(2770);assert(a.profit and a.deposit==15 and a.units==3 and a.outlay==900, a.reason or "?")
local recommendation=F.marketNextAction();assert(recommendation and recommendation.kind=="Buy" and recommendation.id==2770)
advance(91);assert(not F.flipInfo(2770).profit and not F.marketNextAction())
C_AuctionHouse.CalculateCommodityDeposit=function() return nil end
F.captureBook(2770,true);assert(not F.flipInfo(2770).profit)
d.auto=false;n=#calls;advance(10);F.nativeTick();assert(#calls==n)
for _,c in ipairs(calls) do assert(c[1]~="buy" and c[1]~="startbuy" and c[1]~="post" and c[1]~="confirm" and c[1]~="cancel") end
print("PASS: paid-sales recommendation, posting deposit, 90s expiry, disabled auto scan, no transaction calls")
-- Explicit checks are still read-only and cannot bypass the rolling cap.
advance(100);full=true
local start=#calls
for i=1,45 do
 F.nativeCheck({{id=2770}})
 assert(last()=="exact" and #calls==start+i,i)
 emit("COMMODITY_SEARCH_RESULTS_UPDATED",2770)
 advance(1.25)
end
F.nativeCheck({{id=2770}});assert(#calls==start+45)
advance(5);F.nativeTick();assert(#calls==start+46)
emit("COMMODITY_SEARCH_RESULTS_UPDATED",2770)
print("PASS: explicit checks respect 45 requests per rolling minute, even when every query succeeds")
-- Large browse can be processed page by page without generating one exact
-- query per item. Native history is capped and no scan is saved on timeout.
F.deskAH("AUCTION_HOUSE_CLOSED");advance(100);d.auto=true
F.deskAH("AUCTION_HOUSE_SHOW");advance(5);F.nativeTick();assert(last()=="owned")
emit("OWNED_AUCTIONS_UPDATED");advance(2);F.nativeTick();assert(last()=="browse")
local function page(i)
 local data={}
 for j=1,500 do data[j]=row(100000+i*500+j,100+j) end
 return data
end
full=false;rows=page(0);local t0=os.clock()
emit("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
for i=1,15 do
 advance(2);F.nativeTick();assert(last()=="page",last())
 full=i==15;emit("AUCTION_HOUSE_BROWSE_RESULTS_ADDED",page(i))
end
assert(F.nativeStats().prices==8000)
print("Mock native 8000-row browse CPU ms",math.floor(1000*(os.clock()-t0)))
local stamp=d.last
advance(61);F.nativeTick() -- own refresh or browse depending on scheduling
if last()=="owned" then emit("OWNED_AUCTIONS_UPDATED");advance(2);F.nativeTick() end
assert(last()=="browse")
advance(11);F.nativeTick();assert(d.last==stamp)
local n=#calls;advance(5);F.nativeTick();assert(#calls==n)
F.deskAH("AUCTION_HOUSE_CLOSED");assert(not F.nativeIsOpen())
print("PASS: paged 8k-market discovery, timeout and backoff, completed data unaffected")
