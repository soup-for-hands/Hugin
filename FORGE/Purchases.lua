-- Observe the player's own checkout. Never start, submit or confirm a trade.
local _,F=...
local function clock() return F.safe(GetServerTime) or time() end
local function recent(t) return t and clock()>=t.at and clock()-t.at<=60 end
local function title(id,link)
 return type(link)=="string" and link:match("%[(.-)%]") or
   F.safe(C_Item and C_Item.GetItemInfo or GetItemInfo,id) or F.materials[id] or
   F.gearFacts[id] and F.gearFacts[id][2] or ("Item "..id)
end
local function record(t)
 if not F.db or not recent(t) or not t.total or not t.confirmed then return end
 local d=F.desk()
 d.pending=d.pending or {}
 for i=#d.pending,1,-1 do if clock()-d.pending[i].at>31*86400 then table.remove(d.pending,i) end end
 if #d.pending>=500 then return end -- mailbox is authoritative when no match can be kept
 if not F.bookTrade(t.id,title(t.id,t.link),"Buy",t.n,t.total) then return end
 d.log[1].checkout=true
 d.pending[#d.pending+1]={id=t.id,n=t.n,total=t.total,at=clock()}
 F.recheckQuote(t.id,0,clock())
 if F.refreshSales then F.refreshSales() end
 if F.refreshDesk then F.refreshDesk() end
end
function F.matchPurchase(r,now)
 local list=F.desk().pending or {}
 for i=#list,1,-1 do if now-list[i].at>31*86400 then table.remove(list,i) end end
 for i,v in ipairs(list) do
  if v.id==r.id and v.n==r.n and v.total==r.total and v.at<=now then
   table.remove(list,i)
   local p=F.desk().positions[r.id]
   if p and p.name=="Item "..r.id then p.name=r.name end
   return true
  end
 end
end
local offers,order,purchase={}, {},nil
function F.noteOffer(v,key)
 if not v.auctionID or not v.buyoutAmount or v.buyoutAmount<=0 or not v.quantity or v.quantity<=0 then return end
 -- A grouped row is not a stack purchase. Mail invoice is authoritative
 -- until the exact client grouping/checkout semantics have been verified.
 if v.quantity~=1 or v.containsOwnerItem or v.containsAccountItem or (key.battlePetSpeciesID or 0)>0 then
  offers[v.auctionID]=nil;return
 end
 offers[v.auctionID]={at=clock(),id=key.itemID,link=v.itemLink,n=v.quantity,total=v.buyoutAmount}
end
local hooks={}
function F.checkoutHooks()
 local ah=C_AuctionHouse
 if not ah or not hooksecurefunc then return end
 local function watch(k,fn)
  if type(ah[k])~="function" or hooks[k] then return end
  hooks[k]=pcall(hooksecurefunc,ah,k,function(...) F.safe(fn,...) end)
 end
 watch("PlaceBid",function(auction,amount)
  local v=offers[auction]
  if not recent(v) then
   local r=F.safe(ah.GetAuctionInfoByID,auction)
   if r and r.itemKey and r.quantity==1 and not r.containsAccountItem and not r.containsOwnerItem and (r.itemKey.battlePetSpeciesID or 0)==0 and r.buyoutAmount then
    local maxStack=select(8,(C_Item and C_Item.GetItemInfo or GetItemInfo)(r.itemKey.itemID))
    if maxStack~=1 then return end
    v={at=clock(),id=r.itemKey.itemID,link=r.itemLink,n=1,total=r.buyoutAmount}
   else return end
  end
  if amount==v.total then v.confirmed=true;v.at=clock();order[auction]=v end
 end)
 watch("StartCommoditiesPurchase",function(id,n) purchase={id=id,n=n,at=clock()} end)
 watch("CancelCommoditiesPurchase",function() purchase=nil end)
 watch("ConfirmCommoditiesPurchase",function(id,n)
  if recent(purchase) and purchase.id==id and purchase.n==n and purchase.total then purchase.confirmed=true
  else purchase=nil end
 end)
end
local frame=CreateFrame("Frame")
for _,e in ipairs({"AUCTION_HOUSE_SHOW","AUCTION_HOUSE_PURCHASE_COMPLETED","COMMODITY_PRICE_UPDATED","COMMODITY_PRICE_UNAVAILABLE","COMMODITY_PURCHASED","COMMODITY_PURCHASE_SUCCEEDED","COMMODITY_PURCHASE_FAILED","AUCTION_HOUSE_SHOW_ERROR"}) do F.safe(frame.RegisterEvent,frame,e) end
frame:SetScript("OnEvent",function(_,e,x,y)
 if e=="AUCTION_HOUSE_SHOW" then offers={};order={};purchase=nil;F.checkoutHooks()
 elseif e=="AUCTION_HOUSE_PURCHASE_COMPLETED" then
  if x and order[x] then local t=order[x];order[x]=nil;offers[x]=nil;record(t) end
 elseif e=="COMMODITY_PRICE_UPDATED" then
  if recent(purchase) and not purchase.confirmed and type(y)=="number" and y>0 then purchase.total=y end
 elseif e=="COMMODITY_PURCHASED" or e=="COMMODITY_PURCHASE_SUCCEEDED" then
  local t=purchase;purchase=nil
  if t and (e=="COMMODITY_PURCHASE_SUCCEEDED" or t.id==x and t.n==y) then record(t) end
 else purchase=nil;if e=="AUCTION_HOUSE_SHOW_ERROR" then order={} end end
end)
