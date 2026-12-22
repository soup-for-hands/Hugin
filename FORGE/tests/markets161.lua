local now,coin=1811000000,79000
function GetServerTime() return now end
function GetMoney() return coin end
event("PLAYER_LOGIN")
local cmd=SlashCmdList.FORGE
local db=F.tradeDB()
local v,g,h,plain=990001,990002,990003,990004
local quotes={[v]=50,[g]=12000,[h]=70000,[plain]=100,[2770]=200}
local names={[v]="Vendor sword",[g]="Gap gem",[h]="Plate shoulders",[plain]="Old boots"}
C_Item.GetItemInfo=function(id)
 if names[id] then return names[id],nil,nil,nil,nil,nil,nil,nil,nil,nil,id==v and 99999 or 0 end
end
local listener,scans,queries=nil,0,0
local api={
 GetAuctionPriceByItemID=function(_,id) return quotes[id] end,
 GetAuctionAgeByItemID=function(_,id) return 0 end,
 MultiSearch=function(_,t) queries=queries+1;assert(#t==2 and t[1]=="Plate shoulders" and t[2]=="Gap gem") end}
Auctionator={API={v1=api}}
AuctionHouseFrame={IsShown=function() return true end}
cmd("markets");assert(find("Opportunities") and find("My items") and find("Portfolio") and find("Auto scan: Off"))
for _,x in ipairs({"Sample","Scan mats","Profit board","Scanner","Watchlist","Timing","Market terminal","Leads","Steps","Sales","Sample raids","More tools","Queue","Depth","Restock","Craft order"}) do assert(not find(x),x) end
F.deskAH("AUCTION_HOUSE_SHOW");assert(not next(F.terminal().series) and not F.desk().last)
F.deskAH("AUCTION_HOUSE_CLOSED")
print("PASS: clean Markets landing, passive Auctionator fallback, no fabricated history")
Auctionator.EventBus={Register=function(self,l) listener=l end}
Auctionator.FullScan={Events={ScanComplete="full"}}
Auctionator.Config={Options={REPLICATE_SCAN=1},Get=function() return true end}
local frame={InitiateScan=function() scans=scans+1 end,IsAutoscanReady=function() return true end}
Auctionator.State={FullScanFrameRef=frame}
F.db.watch={[2770]="Copper Ore"}
F.deskAH("AUCTION_HOUSE_SHOW");assert(scans==0)
frame.inProgress=true;assert(F.scanStatus():find("scanning"));frame.inProgress=false
click("Auto scan: Off");assert(scans==1 and find("Auto scan: On"))
local function lot(id,n,total,name) return {replicateInfo={[1]=name,[3]=n,[10]=total,[17]=id}} end
local function row(id) for _,a in ipairs(F.radar("Research")) do if a.id==id then return a end end end
local rows={lot(g,1,25000),lot(g,2,24000),lot(g,4,48000),lot(g,1,17700),lot(plain,5,500),lot(plain,1,107),
 lot(g,2,0),lot(g,0,333),{itemKey={itemID=v}},{itemKey={itemID=2770}},{itemKey={itemID=h}},false,{}}
listener:ReceiveEvent("full",rows)
local t=F.radar("Research")
assert(#t==1 and t[1].id==g and t[1].researchRef==17700 and not t[1].profit and not t[1].relist and t[1].researchGap==5700 and #F.radar("Find")==0)
assert(F.terminal().series[2770][1][2]==200 and F.db.prices[2770][1].value==200)
assert(not F.terminal().series[h] and not F.terminal().series[g])
assert(#F.radar("Flips")==0 and queries==0 and not row(v) and not row(plain))
now=now+1801;quotes[h]=60000;quotes[g]=9000;rows[2]=lot(g,2,18000);listener:ReceiveEvent("full",rows)
assert(#F.radar("Research")==2 and row(h).researchGap==10000 and row(h).signal=="Past ask")
click("Research");click("Check 2 in Auctionator");assert(queries==1)
click("Gap gem");assert(not find("Timing") and not find("Log trade") and find("Search AH"))
click("My items");assert(find("In bags"));click("Opportunities")
cmd("settings");click("Market settings");dragSetting("minFlip",5);assert(#F.radar("Research")==0)
dragSetting("minFlip",2);cmd("markets");assert(#F.radar("Research")==2 and F.desk().auto)
print("PASS: scan status, 1g cheaper single shoulders, ask-gap research, no vendor or pennies, watch history, guarded batch check, minimum and navigation")
local full,items=true,{}
C_AuctionHouse={
 GetNumCommoditySearchResults=function() return #items end,
 GetCommoditySearchResultInfo=function(_,i) return items[i] end,
 HasFullCommoditySearchResults=function() return full end,
 GetNumItemSearchResults=function() return #items end,
 GetItemSearchResultInfo=function(_,i) return items[i] end,
 HasFullItemSearchResults=function() return full end}
items={{quantity=2,unitPrice=9000,numOwnerItems=0},{quantity=9,unitPrice=15800,numOwnerItems=0}}
F.captureBook(g,true);assert(row(g) and not row(g).profit)
full=false;F.captureBook(g,true);assert(not row(g))
full=true;items[1].numOwnerItems=nil;F.captureBook(g,true);assert(not row(g))
items[1].numOwnerItems=2;F.captureBook(g,true);assert(not row(g))
items[1].numOwnerItems=0;items[2].unitPrice=9001;F.captureBook(g,true);assert(not row(g))
items={};F.captureBook(g,true);assert(not row(g))
items={{quantity=1,buyoutAmount=60000,containsOwnerItem=false}}
F.captureBook({itemID=h},false);assert(row(h))
coin=59999;assert(not row(h));coin=79000
F.db.goals16={Gold=2};assert(not row(h));F.db.goals16=nil
quotes[h]=71000;listener:ReceiveEvent("full",{{itemKey={itemID=h}}})
assert(not row(h) and not F.flipInfo(h).fresh)
print("PASS: newer price overrides live tip, empty books, owners, partial results, stock, savings, affordability")
now=now+1801
local tasks={}
C_Timer.After=function(_,fn) tasks[#tasks+1]=fn end
local function flush() while #tasks>0 do table.remove(tasks,1)() end end
local big={}
for i=1,50000 do big[i]={itemKey={itemID=1000000+i%8000}} end
local id=990009
big[50001]=lot(id,2,24000,"Blue gem");big[50002]=lot(id,1,22000,"Blue gem")
local thenTime=os.clock()
listener:ReceiveEvent("full",big);table.remove(tasks,1)()
assert(F.scanStatus():find("Reading auctions"));flush()
assert(row(id) and row(id).signal=="Higher ask")
print("Mock 50002-row scan CPU ms",math.floor(1000*(os.clock()-thenTime)))
listener:ReceiveEvent("full",big);table.remove(tasks,1)()
listener:ReceiveEvent("full",{{itemKey={itemID=2770}}});flush()
assert(not row(id) and F.desk().count==1 and F.screenCount==1)
local last=F.desk().last
now=now+7200
listener:ReceiveEvent("full",{});flush()
assert(F.desk().last==last and #F.db.prices[2770]==1)
listener:ReceiveEvent("full",{lot(id,1,6000,"Green gem"),lot(id,1,22000,"Blue gem")});flush()
assert(not row(id))
print("PASS: batched 50k market, superseded scan, empty event, variant exclusion and deduplicated watch prices")
local k="AUCTION_HOUSE_BROWSE_RESULTS_ADDED"
local f=events[k]
coin=79000
f.scripts.OnEvent(f,k,{{itemKey={itemID=h},minPrice=49000,containsOwnerItem=false}})
flush();assert(row(h) and row(h).ask==49000 and not row(h).profit)
f.scripts.OnEvent(f,k,{{itemKey={itemID=h},minPrice=49000,containsOwnerItem=true}})
flush();assert(not row(h))
AuctionHouseFrame=CreateFrame("Frame",nil,UIParent)
F.showAuctionShortcut("AUCTION_HOUSE_SHOW");click("Hugin   /   Markets")
assert(find("Opportunities"))
cmd("settings");click("Market settings");click("Auction house shortcut")
assert(not find("Hugin   /   Markets"))
click("Auction house shortcut");F.showAuctionShortcut("AUCTION_HOUSE_CLOSED")
assert(not find("Hugin   /   Markets"))
print("PASS: live browse discount, own listing removal, auctioneer shortcut and settings")
