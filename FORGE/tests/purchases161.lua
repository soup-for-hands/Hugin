local now=1811000000
function GetServerTime() return now end
local hooks={}
function hooksecurefunc(obj,k,fn) assert(not hooks[k]);hooks[k]=fn end
local function noop() end
local id,ore=990015,990016
C_AuctionHouse={PlaceBid=noop,StartCommoditiesPurchase=noop,ConfirmCommoditiesPurchase=noop,CancelCommoditiesPurchase=noop,
 HasFullItemSearchResults=function() return true end,
 GetNumItemSearchResults=function() return 1 end,
 GetItemSearchResultInfo=function() return {auctionID=11,buyoutAmount=60000,quantity=1,itemLink="|Hitem:990015|h[Plate shoulders]|h",containsOwnerItem=false} end}
C_Item.GetItemInfo=function(i) return i==ore and "Ore" or "Plate shoulders" end
event("PLAYER_LOGIN")
local function send(k,...) local f=events[k];f.scripts.OnEvent(f,k,...) end
F.checkoutHooks();F.checkoutHooks()
local d=F.desk()
F.captureBook({itemID=id,itemSuffix=97},false)
hooks.PlaceBid(11,59999);send("AUCTION_HOUSE_PURCHASE_COMPLETED",11);assert(#d.log==0)
hooks.PlaceBid(11,60000);send("AUCTION_HOUSE_PURCHASE_COMPLETED",23);assert(#d.log==0)
send("AUCTION_HOUSE_PURCHASE_COMPLETED",11);send("AUCTION_HOUSE_PURCHASE_COMPLETED",11)
assert(#d.log==1 and d.log[1].checkout and d.positions[id].cost==60000)
print("PASS: confirmed buyout ID captured with panel closed, including suffixed gear, lower bid, wrong ID and duplicate signal excluded")
local function offer(n)
 hooks.StartCommoditiesPurchase(ore,n)
 send("COMMODITY_PRICE_UPDATED",100,310)
end
offer(3);hooks.CancelCommoditiesPurchase();send("COMMODITY_PURCHASE_SUCCEEDED")
offer(3);hooks.ConfirmCommoditiesPurchase(ore,3);send("COMMODITY_PURCHASE_FAILED");send("COMMODITY_PURCHASE_SUCCEEDED")
offer(3);hooks.ConfirmCommoditiesPurchase(ore,4);send("COMMODITY_PURCHASED",ore,4)
offer(3);now=now+61;hooks.ConfirmCommoditiesPurchase(ore,3);send("COMMODITY_PURCHASED",ore,3)
assert(#d.log==1)
offer(3);hooks.ConfirmCommoditiesPurchase(ore,3);send("COMMODITY_PURCHASE_SUCCEEDED");send("COMMODITY_PURCHASED",ore,3)
assert(#d.log==2 and #d.pending==2 and d.positions[ore].qty==3 and d.positions[ore].cost==310)
print("PASS: commodity actual total across tiers, stale quote, different quantity, cancellation, failure and duplicate success")
local mail={{"buyer","Plate shoulders",id,1,60000},{"buyer","Ore",ore,3,310}}
local expires=now+30*86400
function GetInboxNumItems() return #mail end
function GetInboxHeaderInfo(i)
 local m=mail[i];return nil,nil,nil,"subject",m[1]=="seller" and m[5] or 0,0,(expires-now)/86400,m[1]=="buyer" and 1 or 0
end
function GetInboxInvoiceInfo(i)
 local m=mail[i];return m[1],m[2],nil,m[5],nil,0,m[6],nil,nil,nil,m[4]
end
function GetInboxItem(i) local m=mail[i];return m[2],m[3],nil,m[4] end
now=now+20;event("MAIL_SHOW");event("MAIL_INBOX_UPDATE");event("MAIL_CLOSED")
assert(#d.pending==0 and #d.log==2 and #d.buySeen==2)
mail={{"seller","Plate shoulders",nil,1,70000,3500},{"seller","Unknown",nil,1,10000,500},
 {"buyer","Ore",ore,3,310},{"buyer","Ore",ore,3,310}}
now=now+30;event("MAIL_SHOW");event("MAIL_INBOX_UPDATE")
assert(d.positions[id].qty==0 and d.positions[id].real==6500 and d.positions[ore].qty==6 and d.positions[ore].cost==620)
local receipts=F.tradeDB().receipts
assert(#receipts==2 and receipts[1].gain==6500 and not receipts[2].gain)
SlashCmdList.FORGE("portfolio")
assert(find("Unknown") and not find("Read receipts") and not find("Log sale") and not find("Log trade") and not find("Log by item ID"))
event("MAIL_CLOSED")
mail={{"seller","Ore",nil,1,230,10}}
now=now+7200;event("MAIL_SHOW")
assert(d.positions[ore].qty==5 and d.positions[ore].cost==517 and d.positions[ore].real==117)
event("MAIL_CLOSED")
F.tradeDB().autoSales=false
mail={{"seller","Extra",nil,1,240,10}}
event("MAIL_SHOW");assert(#receipts==3)
print("PASS: default automatic mailbox, matching live buys once, parallel identical mail, partial resale, unknown cost, opt-out and no manual UI")
