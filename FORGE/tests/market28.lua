-- MKT-001/002/003/007: observed asks are not exits, and remaining depth matters.
local now,coin=1811000000,1000000
function GetServerTime() return now end
function GetMoney() return coin end
function F.count() return 0 end
function F.nativeAvailable() return true end
function F.scoutDemand() return 20,true,5000 end
function F.scoutReference() return 5000,4,2,86400 end
local items,full,deposit={},true,5
C_AuctionHouse={
 GetNumCommoditySearchResults=function() return #items end,
 GetCommoditySearchResultInfo=function(_,i) return items[i] end,
 HasFullCommoditySearchResults=function() return full end,
 HasFullOwnedAuctionResults=function() return true end,
 GetNumOwnedAuctions=function() return 0 end,
 CalculateCommodityDeposit=function(_,_,n) return deposit and n*deposit end}
event("PLAYER_LOGIN")
F.db.watch={[2770]="Copper Ore"}
local db=F.tradeDB();db.budget=100;db.minROI=10
F.desk().minFlip=100
F.captureOwned()
local function lot(n,p,own)
 return {quantity=n,unitPrice=p,numOwnerItems=own or 0}
end
local function book(rows)
 items=rows;F.captureBook(2770,true);return F.flipInfo(2770)
end
local a=book({lot(323,1000),lot(5,5000)})
assert(not a.trial and not a.profit and not a.relist,"MKT-007: 320 cheaper units would remain")
assert(a.cheapUnits==323 and a.cheapCost==323000 and #F.radar("Find")==0)
a=book({lot(11,1000),lot(5,5000)})
assert(not a.trial and not a.profit and not a.relist)
assert(a.research and a.researchRef==5000 and #F.radar("Research")==1)
local cmd=SlashCmdList.FORGE
local function visible(s)
 for _,w in ipairs(widgets) do if w:visible() and w.txt==s then return true end end
end
cmd("markets");assert(visible("No supported trades") and not find("Copper Ore"))
click("Research");assert(find("Copper Ore") and visible("Ref / ea") and not visible("Exit / ea"))
click("Copper Ore");assert(visible("No supported buy size, exit price or profit estimate."))
a=book({lot(3,1000),lot(12,1001),lot(5,5000)})
assert(not a.trial and not a.profit and not a.relist)
a=book({lot(3,1000),lot(5,5000)})
assert(a.trial and a.trial.n==3 and a.trial.price<5000 and a.trial.profit>0 and a.trial.deposit==15)
assert(#F.radar("Find")==1)
cmd("markets");click("Trade ideas");assert(find("Copper Ore") and visible("Exit / ea"))
click("Copper Ore");assert(visible("Potential net "..F.money(a.trial.profit).."   ·   Capital "..F.money(a.trial.cost+a.trial.deposit).."   ·   ROI "..a.roi.."%"))
a=book({lot(3,1000),lot(1,900,1),lot(5,5000)})
assert(not a.trial and not a.profit)
full=false;a=book({lot(3,1000),lot(5,5000)});assert(not a.trial and not a.profit and not a.research)
full=true;deposit=nil;a=book({lot(3,1000),lot(5,5000)});assert(not a.trial and not a.profit)
deposit=5
db.receipts={{name="Copper Ore",at=now-86400,qty=20,net=100000},{name="Copper Ore",at=now,qty=10,net=50000},{name="Copper Ore",at=now,qty=10,net=50000}}
a=book({lot(3,1000),lot(5,5000)})
assert(a.profit and a.relist<5000 and a.deposit==15 and a.units==3)
assert(a.profit<=math.floor(a.relist*(100-F.db.options.fee)/100)*3-a.outlay-a.deposit)
now=now+91;a=F.flipInfo(2770);assert(not a.profit and not a.trial and not a.relist)
F.captureOwned();a=book({lot(3,1000),lot(5,5000)});assert(a.profit)
local num=C_AuctionHouse.GetNumCommoditySearchResults
C_AuctionHouse.GetNumCommoditySearchResults=function() return nil end
assert(not F.captureBook(2770,true) and not F.flipInfo(2770).profit)
C_AuctionHouse.GetNumCommoditySearchResults=num
deposit=500000;a=book({lot(3,1000),lot(5,5000)});assert(not a.profit and not a.trial)
deposit=5
-- Screenshot-inspired noncommodity rows: several cheaper price levels,
-- and grouped checkout semantics must never produce a trade.
C_AuctionHouse.GetNumItemSearchResults=function() return 3 end
C_AuctionHouse.HasFullItemSearchResults=function() return true end
C_AuctionHouse.GetItemSearchResultInfo=function(_,i)
 return ({ {quantity=4,buyoutAmount=39999,containsOwnerItem=false},
  {quantity=4,buyoutAmount=40000,containsOwnerItem=false},
  {quantity=3,buyoutAmount=78000,containsOwnerItem=false}})[i]
end
F.captureBook({itemID=2770},false)
a=F.flipInfo(2770);assert(a.book.grouped and not a.profit and not a.relist)
print("PASS: MKT-001/002/003/007 price walls, exact tier clearance, research separation, own supply, partial depth, deposit and expiry")
