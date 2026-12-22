-- MKT-004/005: automatic sell sizing, actual bag ownership, and basis guard.
local now=1811000000
function GetServerTime() return now end
function GetMoney() return 1000000 end
event("PLAYER_LOGIN")
local stacks={{11,30},{12,10},{13,4},{14,8},{15,5},{16,9},{17,9},{18,2,true},{19,6},{20,1},{21,20}}
NUM_BAG_SLOTS=0
ItemLocation={CreateFromBagAndSlot=function(_,_,i) return {slot=i} end}
C_AuctionHouse={IsSellItemValid=function(loc) return loc.slot~=10 end}
C_Container={GetContainerNumSlots=function() return #stacks end,GetContainerItemInfo=function(_,i)
 local b=stacks[i];return {itemID=b[1],stackCount=b[2],isBound=b[3]}
end}
C_Item={GetItemInfo=function(id) return tostring(id),nil,1,1,1,"","",20,"",1,100,7,5,0 end}
F.quote=function() return 1000 end
F.db.plan={hold={[11]=10,[14]=8}}
F.db.options.fee=5
local db=F.tradeDB()
db.receipts={{name="12",at=now-86400,qty=7,net=6300},{name="12",at=now,qty=7,net=6300},{name="12",at=now,qty=7,net=6300},
 {name="21",at=now-86400,qty=21,net=18900},{name="21",at=now,qty=21,net=18900},{name="21",at=now,qty=21,net=18900}}
assert(F.bookTrade(13,"13","Buy",4,5000))
assert(F.bookTrade(11,"11","Buy",30,18000))
assert(F.bookTrade(17,"17","Buy",9,1000))
local depositCalls={}
function F.inventoryQuote(id,n)
 depositCalls[id]=n
 if id==11 then return 1000,n*5,true,false,1001,4
 elseif id==12 then return 1000,n*5,false,false,1001,nil
 elseif id==13 then return 1000,n*5,true,false,1001,5
 elseif id==15 then return 1000,n*5,true,false,1001,5,true
 elseif id==16 then return 50,n*5,false,false,51
 elseif id==17 then return 50,n*5,true,false,51,10
 elseif id==19 then return 1000,nil,true,false,1001,5
 elseif id==21 then return 1000,n*5,true,false,1001,3 end
end
local decisions={}
for _,r in ipairs(F.saleCandidates(true)) do decisions[r.id]=r end
local r=decisions[11]
assert(r.decision=="Sell" and r.n==20 and r.listQty==4 and r.waitQty==16 and r.reserved==10)
assert(r.net==3780 and r.gain==3380 and r.deposit==20 and r.basisRef==600 and r.basisDelta==1380 and depositCalls[11]==4)
assert(decisions[12].decision=="Sell" and decisions[12].listQty==3 and decisions[12].reason=="Paid history")
assert(decisions[13].decision=="Hold" and decisions[13].reason=="Below avg cost")
assert(decisions[14].decision=="Keep" and decisions[15].reason=="Refill pressure")
assert(decisions[16].decision=="Vendor" and decisions[16].net==900)
assert(decisions[17].decision=="Hold" and decisions[17].reason=="Below avg cost")
assert(not decisions[18] and not decisions[20] and decisions[19].reason=="Deposit unknown")
assert(decisions[21].listQty==3,"use lower rate when own and market evidence coexist")
local sum=F.smartSaleSummary()
assert(sum.items==3 and sum.units==10 and sum.net==9450 and sum.top.id==11 and sum.vendorItems==1)
local bag=F.sellableBagIDs()
assert(bag[11] and not bag[14] and not bag[18] and not bag[20] and not (F.db.watch or {})[11])
-- The recommended owned sale is surfaced on the Markets home view, no new tab.
SlashCmdList.FORGE("markets")
assert(find("Opportunities") and find("My items") and find("Portfolio"))
assert(not find("All ideas") and not find("Snipe") and not find("Price browser") and not find("Scan & alerts") and not find("Trade ideas"))
local vendorVisible=false
for _,w in ipairs(widgets) do
 if w:visible() and type(w.txt)=="string" and w.txt:match("^Vendor from bags:") then vendorVisible=true end
end
assert(vendorVisible,"Vendor should be visible even when AH sell suggestions exist")
local btn
for _,w in ipairs(widgets) do
 if w:visible() and type(w.txt)=="string" and w.txt:match("^Sell from bags:") then btn=w.parent end
end
assert(btn and btn.scripts.OnClick);btn.scripts.OnClick(btn)
local found=false
for _,w in ipairs(widgets) do if w:visible() and type(w.txt)=="string" and w.txt:match("^Sell 4") then found=true end end
assert(found)
local searched
F.searchAuction=function(rows) searched=rows[1];return "Search sent." end
local sellButton
for _,w in ipairs(widgets) do
 if w:visible() and type(w.txt)=="string" and w.txt:match("^Sell 4") then sellButton=w.parent end
end
assert(sellButton and sellButton.scripts.OnClick);sellButton.scripts.OnClick(sellButton)
assert(searched and searched.id==11 and searched.source=="AH" and find("Search sent."))
-- Overview uses the same sale batch; it links to inventory, not a transaction.
AuctionHouseFrame=CreateFrame("Frame",nil,UIParent)
SlashCmdList.FORGE("home")
local tip=F.marketNextAction();assert(tip and tip.kind=="Sell" and tip.id==11 and tip.value==3780)
local tipButton
for _,w in ipairs(widgets) do
 if w:visible() and type(w.txt)=="string" and w.txt:match("^Sell 11") then tipButton=w.parent end
end
assert(tipButton and tipButton.scripts.OnClick,"Overview sell recommendation")
tipButton.scripts.OnClick(tipButton);assert(find("In bags"))
AuctionHouseFrame:Hide();assert(not F.marketNextAction())
assert(find("All items") and not find("13") and not find("Watchlist"))
click("All items")
assert(find("Actions only"))
enter("13");assert(find("13"),"search includes holds without requiring a filter")
click("13");click("< Back");assert(find("13"),"return restores inventory search")
click("Clear");assert(find("Actions only"))
click("Actions only");assert(not find("13"))
-- Direct navigation resets traders to actionable opportunities, while Back stays contextual.
click("Opportunities");assert(find("Research") and not find("All research"))
searched=nil;click("Check AH >");assert(searched and searched.id==11 and searched.source=="AH")
click("Research");assert(find("Price browser"))
click("Opportunities");assert(find("Research") and not find("Price browser"))
-- When crafting reservations cannot be verified, do not produce a sell batch.
db.queue={[9999999]=1}
local blocked=F.saleCandidates(true)
for _,v in ipairs(blocked) do assert(v.decision~="Sell" and v.decision~="Vendor") end
assert(not next(F.sellableBagIDs()))
print("PASS: Overview and both guarded AH shortcuts, hidden after AH closes")
print("PASS: MKT-004/005 sized sell batches, deposit, own receipts, cost guard, vendor, uncertain reserves, bag hints and direct Markets action")
