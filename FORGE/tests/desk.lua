local cmd=SlashCmdList.FORGE
local now=1811000000
function GetServerTime() return now end
local db=F.tradeDB()
db.desk=nil;db.terminal=nil;db.receipts={};db.targets={};db.queue={}
local d=F.desk()
local price=100
function F.quote(id) if id==2770 then return price end end
F.db.options.fee=5;F.db.watch={[2770]="Copper Ore"}
assert(F.bookTrade(2770,"Copper Ore","Buy",10,500))
local firstUID=d.log[1].uid;assert(firstUID and firstUID>0)
assert(F.bookTrade(2770,"Copper Ore","Buy",5,1000));assert(d.log[1].uid>firstUID and d.log[2].uid==firstUID)
assert(F.bookTrade(2770,"Copper Ore","Sell",6,800))
local t=F.portfolio()
assert(t.cost==900 and t.real==200 and t.open==-45 and t.list[1].qty==9 and t.list[1].share==100 and t.list[1].cost==900 and t.cached==1)
assert(not F.bookTrade(2770,"Copper Ore","Sell",10,800))
price=nil;assert(F.portfolio().missing==1)
cmd("portfolio");assert(not find("Log sale"));click("Transactions");assert(find("Matched P/L"));click("Positions");assert(find("Ask mark P/L"));F.bookTrade(2770,"Copper Ore","Sell",9,1200)
assert(F.portfolio().real==500 and #F.portfolio().list==0)
local undoUID=d.log[1].uid
cmd("trades");click("Undo latest trade");click("Confirm undo latest");assert(F.portfolio().real==200 and F.ensureLedger().undone[1]==undoUID)
cmd("portfolio");assert(not find("Log by item ID"));F.bookTrade(2770,"Copper Ore","Buy",1,100);assert(F.portfolio().cost==1000)
print("PASS: weighted cost, partial sales, missing mark, close, undo, manual entry and oversell")
local t={}
F.terminal().series[2770]=t
for i=1,4 do t[i]={now-i*86400,100} end
price=70;assert(#F.accumulation()==0)
t[5]={now-5*86400,100}
assert(F.accumulation()[1].discount==30)
for i=1,10 do t[#t+1]={now-86400,200} end
assert(F.accumulation()[1].base==100)
price=90;assert(#F.accumulation()==0)
cmd("acc");click("Scanner")
print("PASS: prior dates, equal daily weighting, discount gate and navigation")
local scans,bells,cancel,listener=0,0,false
function PlaySound(id) bells=bells+1 end
local frame={InitiateScan=function() scans=scans+1 end,IsAutoscanReady=function() return true end}
Auctionator={EventBus={Register=function(self,l,keys) listener=l;assert(#keys==2) end},
 FullScan={Events={ScanComplete="full"}},IncrementalScan={Events={ScanComplete="summary"}},
 Config={Get=function() return false end,Options={REPLICATE_SCAN="replicate"}},
 State={IncrementalScanFrameRef=frame}}
C_Timer.NewTicker=function(_,fn) return {Cancel=function() cancel=true end} end
event("AUCTION_HOUSE_SHOW");assert(scans==0)
click("Auto scan: Off");assert(scans==1,F.scanStatus()..scans);F.scanTick();assert(scans==1,F.scanStatus()..scans)
click("Sniper bell: Off");db.targets[2770]=95
listener:ReceiveEvent("summary",{{itemKey={itemID=2770}}})
assert(d.last==now and d.count==1 and bells==1)
listener:ReceiveEvent("full",{{replicateInfo={[17]=2770}}})
assert(bells==1)
now=now+1801;F.scanTick();assert(scans==2)
event("AUCTION_HOUSE_CLOSED");now=now+1801;F.scanTick();assert(cancel and scans==2)
event("AUCTION_HOUSE_SHOW");assert(scans==3)
now=now+1801;frame.doingFullScan=true;F.scanTick();assert(scans==3)
frame.doingFullScan=false;local prev=InCombatLockdown;InCombatLockdown=function() return true end
F.scanTick();assert(scans==3);InCombatLockdown=prev
local old=F.flipInfo
F.flipInfo=function() return {profit=499,name="Copper Ore",flag="Flip"} end
F.snipe(2770);assert(bells==1)
F.flipInfo=function() return {profit=501,name="Copper Ore",flag="Flip"} end
F.snipe(2770);F.snipe(2770);assert(bells==2);F.flipInfo=old
print("PASS: summary and replicate completion, AH open/close, scan cooldown, busy, combat, target, min gain and bell debounce")
local mails={"buy","buy","expired","cancelled","return","cod","gift","unknown","badqty"}
local exp=now+86400
function GetInboxNumItems() return #mails,#mails end
function GetInboxHeaderInfo(i)
 local k=mails[i]
 return nil,nil,nil,k=="expired" and "Auction expired: Ore" or k=="cancelled" and "Auction cancelled: Ore" or "Other",0,k=="cod" and 20 or 0,(exp-now)/86400,1,nil,k=="return"
end
function GetInboxInvoiceInfo(i)
 local k=mails[i]
 if k=="gift" or k=="expired" or k=="cancelled" then return end
 return "buyer","Ore",nil,200,500,nil,nil,nil,nil,nil,k=="badqty" and 3 or 2
end
function GetInboxItem(i) return "Ore",mails[i]~="unknown" and 99888 or nil,123,2 end
F.readSales()
assert(d.positions[99888].qty==4 and d.positions[99888].cost==400 and d.log[1].mail)
assert(F.mailStats.expired==1 and F.mailStats.cancelled==1 and F.mailStats.returned==1)
now=now+600;F.readSales();assert(F.mailStats.buy==0)
table.remove(mails,1);F.readSales();assert(d.positions[99888].qty==4)
F.undoTrade();F.readSales();assert(d.positions[99888].qty==2 and #db.receipts==0)
cmd("portfolio");assert(not find("Mailbox"))
print("PASS: buyer invoice, exact paid bid, duplicate stacks, partial pickup, undo, expired, cancelled, returned, COD, gifts and missing data")

-- /hg är Hugins nya genväg och ska inte följa gamla kommandots toggle.
assert(SLASH_HUGIN1=="/hg" and SLASH_HUGIN2=="/hugin")
SlashCmdList.HUGIN("");assert(FORGE_MainPanel:IsShown())
SlashCmdList.HUGIN("");assert(FORGE_MainPanel:IsShown())
