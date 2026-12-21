local _,F=...
-- Positive recipe knowledge lasts only for this play session.
local known={}
local function foreign(api)
 return F.safe(api.IsTradeSkillLinked) or F.safe(api.IsTradeSkillGuild) or F.safe(api.IsTradeSkillGuildMember)
end
function F.scanKnown()
 local api=C_TradeSkillUI
 if not api or InCombatLockdown() or foreign(api) then return end
 local ids=F.safe(api.GetAllRecipeIDs)
 if type(ids)~="table" then return end
 for _,id in ipairs(ids) do
  local r=F.bySpell[id]
  if r then
   local info=F.safe(api.GetRecipeInfo,id)
   if info and type(info.learned)=="boolean" then known[id]=info.learned end
  end
 end
end
local observer=CreateFrame("Frame")
local queued
for _,e in ipairs({"TRADE_SKILL_SHOW","TRADE_SKILL_LIST_UPDATE","TRADE_SKILL_DATA_SOURCE_CHANGED","NEW_RECIPE_LEARNED","SKILL_LINES_CHANGED"}) do F.safe(observer.RegisterEvent,observer,e) end
observer:SetScript("OnEvent",function()
 if queued then return end
 queued=true;C_Timer.After(.25,function() queued=false;F.scanKnown() end)
end)
function F.learned(r)
 local api=C_TradeSkillUI
 if api and not foreign(api) then
  local info=F.safe(api.GetRecipeInfo,r[1])
  if info and type(info.learned)=="boolean" then
   if info.learned then known[r[1]]=true;return true end
   known[r[1]]=false;return false
  end
 end
 if known[r[1]]~=nil then return known[r[1]] end
 if F.safe(C_SpellBook and C_SpellBook.IsSpellKnown or IsPlayerSpell,r[1]) then return true end
end
function F.myBooks()
 local list={};local ranks=F.ranks()
 for _,s in ipairs(F.specs) do
  if ranks[s[2]] and #F.byProf[s[1]]>0 then list[#list+1]=s[1] end
 end
 return list
end
function F.myCrafts(prof,bags,fee)
 local list,quotes={},{}
 local function price(id)
  if quotes[id]==nil then quotes[id]=F.quote(id) or false end
  return quotes[id] or nil
 end
 for _,id in ipairs(F.myBooks()) do
  if prof==0 or id==prof then
   for _,r in ipairs(F.byProf[id]) do
    if F.learned(r)==true then
     local fit=F.fit(r)
     if not bags or (fit and fit>0) then
      local cost=0
      for item,n in pairs(r[8]) do
       local v=price(item)
       if not v then cost=nil;break end
       cost=cost+n*v
      end
      local unit=price(r[5])
      list[#list+1]={r=r,cost=cost,price=unit,fit=fit,net=F.margin(cost,unit,r[6],fee)}
     end
    end
   end
  end
 end
 table.sort(list,function(a,b)
  if a.net==b.net then return a.r[7]==b.r[7] and a.r[1]<b.r[1] or a.r[7]<b.r[7] end
  if not a.net then return false elseif not b.net then return true end
  return a.net>b.net
 end)
 return list
end
-- Only count stacks that the client explicitly accepts for auction.
local function auctionBags()
 local c=C_Container
 local validate=C_AuctionHouse and C_AuctionHouse.IsSellItemValid
 local locate=ItemLocation and ItemLocation.CreateFromBagAndSlot
 local info=C_Item and C_Item.GetItemInfo or GetItemInfo
 local counts={}
 if not (c and c.GetContainerItemInfo and c.GetContainerNumSlots and validate and locate and info) then
  return counts,"Auction checks unavailable. Materials and Watchlist still show prices."
 end
 if InCombatLockdown() then return counts,"Refresh after combat to check your bags." end
 local unknown=false
 for bag=0,NUM_BAG_SLOTS or 4 do
  for slot=1,F.safe(c.GetContainerNumSlots,bag) or 0 do
   local item=F.safe(c.GetContainerItemInfo,bag,slot)
   if item and item.itemID and not item.isBound and not item.isLocked then
    local loc=F.safe(locate,ItemLocation,bag,slot)
    local valid
    if loc then valid=F.safe(validate,loc,false) end
    if valid==true then
     counts[item.itemID]=(counts[item.itemID] or 0)+(item.stackCount or 1)
    elseif valid==nil then unknown=true end
   end
  end
 end
 return counts,nil,unknown
end
local function saleHold()
 local hold=F.db.plan and F.db.plan.hold or {}
 if F.db.trade15 and next(F.db.trade15.queue) then
  local q=F.tradeQueue(F.tradeContext())
  return q.hold,q.unverified or q.unknownBags
 end
 return hold,false
end
local function protectedSale(id,class,subclass,bind)
 return class==12 or bind==4 or class==0 or (class==7 and subclass==8) or id==6291 or id==2901 or id==5956 or id==6219 or id==7005 or id==6948
end
-- Scanner hints only; no permanent watch entries or transaction calls.
function F.sellableBagIDs()
 local counts=auctionBags()
 if not next(counts) then return counts end
 local hold,unclear=saleHold()
 if unclear then return {} end
 local info=C_Item and C_Item.GetItemInfo or GetItemInfo
 for id,n in pairs(counts) do
  local ok,name,_,_,_,_,_,_,_,_,_,_,class,subclass,bind=pcall(info,id)
  if n<=(hold[id] or 0) or not ok or not name or not class or protectedSale(id,class,subclass,bind) then counts[id]=nil end
 end
 return counts
end
local function paidEvidence(a)
 if not a or not a.recent or not a.median then return end
 local days,count,units={},0,0
 for _,r in ipairs(a.recent) do
  if r.qty and r.qty>0 and r.net and r.net>0 then
   days[math.floor(r.at/86400)]=true;count=count+1;units=units+r.qty
  end
 end
 local n=0;for _ in pairs(days) do n=n+1 end
 if count>=3 and n>=2 then return units/7,a.median end
end
function F.saleCandidates(decisions)
 local counts,blocked,unknown=auctionBags()
 local list={}
 if blocked then return list,blocked end
 local info=C_Item and C_Item.GetItemInfo or GetItemInfo
 local sales=decisions and F.sales(7) or {}
 local positions=decisions and F.desk().positions or {}
 local nameIDs={}
 if decisions then
  for id in pairs(counts) do
   local name=F.safe(info,id)
   if name then if nameIDs[name]~=nil then nameIDs[name]=false else nameIDs[name]=id end end
  end
  for id,p in pairs(positions) do
   if p.name and nameIDs[p.name] and nameIDs[p.name]~=id then nameIDs[p.name]=false end
  end
 end
 local hold,unclear=saleHold()
 local priced=false
 for id,count in pairs(counts) do
  local n=math.max(0,count-(hold[id] or 0))
  if n>0 or decisions then
   local ok,name,link,quality,ilvl,req,kind,sub,stack,equip,icon,vendor,class,subclass,bind=pcall(info,id)
   if ok and name and class and vendor then
    if class~=12 and bind~=4 then
     local price=F.quote(id)
     local gain
     if price then
      priced=true
      gain=math.floor(price*n*(100-F.db.options.fee)/100)-vendor*n
     end
     local hidden=protectedSale(id,class,subclass,bind)
     local row={id=id,name=name,n=n,price=price,gain=gain,show=not hidden and gain and gain>=500}
     if decisions then
      row.owned=count;row.reserved=count-n
      row.decision="Hold";row.reason="Need exact quote";row.priority=1;row.gain=nil
      if n==0 or hidden then row.decision="Keep";row.reason=n==0 and "Reserved" or "Supplies / tools";row.priority=0
      elseif unclear then row.reason="Craft reserves unclear"
      elseif F.inventoryQuote then
       local ask,dep,activity,own,bestAsk,rate,pressure=F.inventoryQuote(id,n)
       if ask then
        row.price=ask;row.exact=true;priced=true
        local fee=100-F.db.options.fee
        local p=positions[id]
        local basis=p and p.qty>0 and math.ceil(p.cost/p.qty) or nil
        local ownRate,paid
        if nameIDs[name]==id then ownRate,paid=paidEvidence(sales[name]) end
        local marketRate=activity and rate and rate>0 and rate or nil
        local cap=ownRate and marketRate and math.min(ownRate,marketRate) or ownRate or marketRate
        row.basisRef=basis
        if own then row.reason="Own listings"
        elseif vendor>0 and math.floor((bestAsk or ask)*n*fee/100)<vendor*n then
         if basis and vendor<basis then row.reason="Below avg cost"
         else row.decision="Vendor";row.reason="Higher fixed return";row.priority=3
          row.listQty=n;row.net=vendor*n
         end
        elseif pressure then row.reason="Refill pressure"
        elseif not cap then row.reason=dep==nil and "Deposit unknown" or "Demand unproven"
        elseif not marketRate and paid and ask*fee/100>paid*1.25 then row.reason="Above paid history"
        else
         -- Size only the next batch; all remaining and reserved stock stays untouched.
         local batch=math.min(n,math.max(1,math.floor(cap)))
         if batch~=n then
          local check,newDep=F.inventoryQuote(id,batch)
          dep=check==ask and newDep or nil
         end
         if dep==nil then row.reason="Deposit unknown"
         else
          local net=math.floor(ask*batch*fee/100)-dep
          local gain=net-vendor*batch
          if basis and net<basis*batch then row.reason="Below avg cost"
          elseif gain<500 then row.reason="Small margin"
          else
           row.decision="Sell";row.reason=ownRate and "Paid history" or "Activity observed";row.priority=4
           row.listQty=batch;row.net=net;row.gain=gain;row.deposit=dep
           row.waitQty=n-batch
           -- A recorded average is a reference, not proof which bag units were bought.
           if basis then row.basisDelta=net-basis*batch end
          end
         end
        end
       end
      end
     end
     list[#list+1]=row
    end
   else unknown=true end
  end
 end
 table.sort(list,function(a,b)
  if a.gain==b.gain then return a.name<b.name end
  return (a.gain or -math.huge)>(b.gain or -math.huge)
 end)
 if unknown then return list,"Some checks are pending. Refresh when item data is ready." end
 if #list==0 then return list,"No free stacks passed the auction check. Try Refresh at the auction house." end
 if not priced then return list,"No prices yet. Scan with Auctionator, then Refresh. Search to see unpriced items." end
 return list
end
function F.smartSaleSummary()
 local rows=F.saleCandidates(true)
 local result={items=0,units=0,net=0,vendorItems=0,vendorNet=0}
 for _,r in ipairs(rows) do
  if r.decision=="Sell" and r.listQty then
   result.items=result.items+1;result.units=result.units+r.listQty;result.net=result.net+r.net
   if not result.top or r.gain>result.top.gain then result.top=r end
  elseif r.decision=="Vendor" then
   result.vendorItems=result.vendorItems+1;result.vendorNet=result.vendorNet+r.net
  end
 end
 return result
end
function F.marketItems(tab,decisions)
 local items,seen={},{}
 local function add(id,name)
  if not id or seen[id] then return end
  seen[id]=true
  items[#items+1]={id=id,name=name or F.materials[id] or F.safe(C_Item and C_Item.GetItemInfo or GetItemInfo,id) or ("Item #"..id)}
 end
 if tab==1 then return F.saleCandidates(decisions)
 elseif tab==2 then
  for id,n in pairs(F.materials) do add(id,n) end
  -- The consolidated research catalog includes personal watches, even non-materials.
  if decisions then
   for id,n in pairs(F.db.watch or {}) do add(id,n) end
   for _,r in ipairs(items) do r.watched=(F.db.watch or {})[r.id] and 1 or 0 end
  end
 else
  for id,n in pairs(F.db.watch or {}) do add(id,n) end
 end
 table.sort(items,function(a,b) return a.name==b.name and a.id<b.id or a.name<b.name end)
 return items
end

function F.sortMarket(list,key,ascending,sell)
 if not sell and (key=="n" or key=="stack" or key=="price") then
  for _,row in ipairs(list) do
   if key~="price" and row.n==nil then row.n=F.count(row.id) end
   if key~="n" and not row.quoted then row.price=F.quote(row.id);row.quoted=true end
  end
 end
 if key=="stack" then
  for _,row in ipairs(list) do
   row.stack=row.n and row.n>0 and row.price and row.price*row.n or nil
  end
 end
 table.sort(list,function(a,b)
  local x,y=a[key],b[key]
  if x==y then
   if sell and key=="priority" then
    local v,w=a.gain or a.net or 0,b.gain or b.net or 0
    if v~=w then return v>w end
   end
   if a.name==b.name then return a.id<b.id end
   return a.name<b.name
  end
  if x==nil then return false end
  if y==nil then return true end
  if ascending then return x<y end
  return x>y
 end)
end
