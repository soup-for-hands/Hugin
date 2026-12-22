local _,F=...
local floor,ceil,max,min=math.floor,math.ceil,math.max,math.min
local function clock() return F.safe(GetServerTime) or time() end
local function median(t)
 table.sort(t)
 if #t>0 then return floor((t[ceil(#t/2)]+t[floor(#t/2)+1])/2) end
end
local function state()
 local db=F.tradeDB()
 db.terminal=db.terminal or {series={},runs={},days=3,cut=20}
 return db.terminal
end
F.terminal=state
local products,inputs={},{}
local function nameOf(id)
 return (F.db.watch or {})[id] or F.materials[id] or products[id] or (F.gearFacts[id] and F.gearFacts[id][2]) or F.safe(C_Item and C_Item.GetItemInfo or GetItemInfo,id) or ("Item "..id)
end
local books,owned,ownedTime={},nil,nil
-- Snapshot hints never become live order books or set an alert by themselves.
-- Keep up to four full-scan price snapshots separate from hourly history.
-- These are asking prices. Never count them as receipts or available stock.
function F.pastAsk(id)
 local native=F.scoutReference and F.scoutReference(id)
 if native then return native end
 local values={}
 local now=clock()
 for _,snap in ipairs(state().asks or {}) do
  local dt=now-snap.at
  if dt>=1800 and dt<=14*86400 and snap.prices[id] then values[#values+1]=snap.prices[id] end
 end
 return median(values)
end
function F.storeAsks(prices,now)
 if not next(prices) then return end
 local d=state()
 d.asks=d.asks or {}
 if d.asks[1] and now-d.asks[1].at<1800 then return end
 table.insert(d.asks,1,{at=now,prices=prices})
 d.asks[5]=nil
end
local screened,screenTime={},0
function F.publishScreen(rows,count,passive)
 local now=clock()
 if passive then
  for id,r in pairs(screened) do
   if (r.second or r.base) and r.untilTime and r.untilTime>=now and not rows[id] then rows[id]=r end
  end
 end
 for _,r in pairs(rows) do r.untilTime=r.untilTime or now+1800 end
 screened,screenTime=rows,now
 F.screenCount=count
end
function F.mergeNativeScreen(hints,rows,count)
 local now=clock()
 for id in pairs(rows) do screened[id]=nil end
 for id,r in pairs(hints) do screened[id]=r end
 screenTime=now;F.screenCount=count
end
function F.invalidateBooks()
 for _,b in pairs(books) do b.invalid=true end
 owned=nil;ownedTime=nil
 screened={};screenTime=0
end
local function screening()
 local age=clock()-screenTime
 if age>=0 and age<=1800 then return screened end
end
local function observe(id,p,live)
 if not p or p<1 then return end
 local all=state().series
 local t=all[id]
 if not t then
  local n,oldest,old=0,nil,nil
  for k,v in pairs(all) do
   n=n+1
   if not (F.db.watch or {})[k] and (not old or v[1][1]<old) then oldest,old=k,v[1][1] end
  end
  if n>=800 then if not oldest then return end;all[oldest]=nil;books[oldest]=nil end
  t={};all[id]=t
 end
 local now=clock()
 if t[1] and floor(now/3600)==floor(t[1][1]/3600) then
  if t[1][3] and not live then return end
  table.remove(t,1)
 end
 table.insert(t,1,{now,p,live})
 t[169]=nil
 return true
end
for _,r in ipairs(F.catalog) do
 local name=r[7]:lower()
 if (r[2]==171 or r[2]==129) and (name:find("potion") or name:find("elixir") or name:find("flask")) then
  products[r[5]]=r[7]
  for id in pairs(r[8]) do
   if not F.vendor15[id] then
    inputs[id]=inputs[id] or {}
    inputs[id][r[5]]=r[7]
   end
  end
 end
end
local function cacheQuote(id)
 local native=F.scoutSafeQuote and F.scoutSafeQuote(id)
 if native then return native end
 local api=Auctionator and Auctionator.API and Auctionator.API.v1
 local age=F.safe(api and api.GetAuctionAgeByItemID,"FORGE",id)
 if type(age)=="number" and age>0 then return end
 return F.quote(id)
end
F.cacheQuote=cacheQuote
F.saveSample=observe
function F.deskAsk(id)
 local b=books[id]
 if b and not b.invalid and clock()>=b.at and clock()-b.at<=300 then
  if b.partial or b.unknown or not b.levels[1] then return nil,false end
  return b.levels[1].p,true
 end
 return cacheQuote(id),false
end
function F.sampleIDs(materials)
 local ids={}
 if materials then
  for id in pairs(products) do ids[id]=true end
  if materials=="raid" then for id in pairs(inputs) do ids[id]=true end
  else for id in pairs(F.materials) do ids[id]=true end end
 end
 for id in pairs(F.db.watch or {}) do ids[id]=true end
 return ids
end
function F.terminalSample(materials)
 local ids=F.sampleIDs(materials)
 local n=0
 for id in pairs(ids) do if observe(id,cacheQuote(id),false) then n=n+1 end end
 return n
end
-- An intervening price change invalidates size and profit even inside five minutes.
function F.recheckQuote(id,p,started)
 if F.scoutInvalidatePrice then F.scoutInvalidatePrice(id,p,started) end
 local b=books[id]
 if b and b.at<=started and b.levels[1] and b.levels[1].p~=p then b.invalid=true end
end
-- Aggregate only results already delivered to the client. Never submit or page AH queries.
function F.captureBook(key,commodity)
 local api=C_AuctionHouse
 local id=commodity and key or key and key.itemID
 if not api or type(id)~="number" or id<=0 then return end
 local variant=not commodity and ((key.battlePetSpeciesID or 0)>0 or (key.itemSuffix or 0)~=0 or (key.itemLevel or 0)>0)
 local kind=commodity and "Commodity" or "Item"
 local n=F.safe(api["GetNum"..kind.."SearchResults"],key)
 if type(n)~="number" or n<0 or n~=floor(n) then
  if not variant then
   if books[id] then books[id].invalid=true end
   if F.scoutInvalidatePrice then F.scoutInvalidatePrice(id,nil,clock()) end
  end
  return
 end
 local b={at=clock(),levels={},total=0,sellers=0,ownSupply=0,commodity=commodity,lots={},partial=F.safe(api["HasFull"..kind.."SearchResults"],key)~=true or n>1000}
 local names,prices={},{}
 for i=1,min(n,1000) do
  local v=F.safe(api["Get"..kind.."SearchResultInfo"],key,i)
  if v and not commodity then F.noteOffer(v,key) end
  if not v then b.partial=true
  elseif type(v.quantity)=="number" and v.quantity>0 and v.quantity==floor(v.quantity) then
   -- Forever groups non-commodity single auctions into rows. Do not divide
   -- by the visible quantity. Until calibrated in game, grouped rows are
   -- ambiguous for actionable trade sizing and are never certified.
   local p=commodity and v.unitPrice or not commodity and v.buyoutAmount
   if not commodity and v.quantity>1 then b.unknown=true;b.grouped=true;b.groupQuantity=b.groupQuantity or v.quantity;b.groupBuyout=b.groupBuyout or v.buyoutAmount end
   local own=v.numOwnerItems
   if v.containsAccountItem==true or v.containsOwnerItem==true and own==0 then b.unknown=true;b.accountAmbiguous=true end
   if own~=nil and (type(own)~="number" or own<0 or own>v.quantity or own~=floor(own)) then b.unknown=true;own=v.quantity end
   if own==nil then
    if v.containsOwnerItem==true then own=v.quantity;b.partial=true
    elseif v.containsOwnerItem==nil then b.unknown=true end
   end
   b.ownSupply=b.ownSupply+(own or 0)
   local count=v.quantity-(own or 0)
   if commodity and (type(p)~="number" or p<=0) then b.partial=true end
   if type(p)=="number" and p>0 and count>0 then
    local level=prices[p]
    if not level then level={p=p,n=0,cost=0};prices[p]=level;b.levels[#b.levels+1]=level end
    level.cost=level.cost+p*count
    level.n=level.n+count;b.total=b.total+count
    if not commodity then level.lot=1 end
    if commodity and type(v.auctionID)=="number" and v.auctionID>0 and
       type(v.timeLeftSeconds)=="number" and v.timeLeftSeconds>0 and (own or 0)==0 and not v.containsAccountItem then
     if b.lots[v.auctionID]~=nil then b.lots[v.auctionID]=false;b.lotIncomplete=true
     else b.lots[v.auctionID]={p=p,n=count,left=v.timeLeftSeconds} end
    elseif commodity then b.lotIncomplete=true end
    if (own or 0)==0 and type(v.owners)=="table" then
     for _,name in ipairs(v.owners) do
      if type(name)=="string" and name~="" and not names[name] then names[name]=true;b.sellers=b.sellers+1 end
     end
    end
   end
  else b.partial=true end
 end
 if variant then return end
 table.sort(b.levels,function(a,c) return a.p<c.p end)
 screened[id]=nil
 books[id]=b
 if F.scoutExactQuote then F.scoutExactQuote(id,b) end
 if F.scoutDepth then F.scoutDepth(id,b) end
 if b.levels[1] and not b.partial and not b.unknown then
  observe(id,b.levels[1].p,true);F.safe(F.snipe,id)
 end
 return b
end
function F.captureOwned()
 owned=nil
 local api=C_AuctionHouse
 if not api or not F.safe(api.HasFullOwnedAuctionResults) then return end
 local n=F.safe(api.GetNumOwnedAuctions)
 if not n then return end
 local sum={}
 local active=Enum and Enum.AuctionStatus and Enum.AuctionStatus.Active
 if active==nil and n>0 then return end
 for i=1,n do
  local v=F.safe(api.GetOwnedAuctionInfo,i)
  if not v or v.status==nil then return end
  if v.status==active then
   local id=v.itemKey and v.itemKey.itemID
   if not id or not v.quantity then return end
   sum[id]=(sum[id] or 0)+v.quantity
  end
 end
 owned,ownedTime=sum,clock()
end
local calendar={}
local summaries=setmetatable({},{__mode="k"})
local function hours(t,now,brief)
 local a,grid,days,live={}, {},{},0
 for _,v in ipairs(t or {}) do
  if now-v[1]<28*86400 and now>=v[1] then
   local hour=floor(v[1]/3600)
   local slot=calendar[hour]
   if not slot then
    local di=date("*t",v[1])
    slot={day=di.year*1000+di.yday,cell=((di.wday+5)%7)*6+floor(di.hour/4)+1};calendar[hour]=slot
   end
   if not brief then
    local g=grid[slot.cell] or {};grid[slot.cell]=g;g[#g+1]=v[2]
   end
   if v[3] then live=live+1 end
   if floor(now/3600)>floor(v[1]/3600) then
    a[#a+1]=v[2];days[slot.day]=true
   end
  end
 end
 local count=0;for _ in pairs(days) do count=count+1 end
 return median(a),#a,grid,count,live
end
local function vendor(id)
 local info=C_Item and C_Item.GetItemInfo or GetItemInfo
 if not info then return end
 local ok,_,_,_,_,_,_,_,_,_,_,p=pcall(info,id)
 if ok and type(p)=="number" and p>0 then return p end
end
function F.marketSamples(id)
 local t=state().series[id] or {}
 if F.scoutHistory then
  local h=F.scoutHistory(id)
  if #h>0 then
   local joined,used={},{}
   for _,v in ipairs(t) do joined[#joined+1]=v;used[floor(v[1]/3600)]=true end
   for _,v in ipairs(h) do
    if not used[floor(v[1]/3600)] then joined[#joined+1]=v;used[floor(v[1]/3600)]=true end
   end
   table.sort(joined,function(a,b) return a[1]>b[1] end);return joined
  end
 end
 return t
end
-- Compare completed sampled days, not intraday spikes or interpolated dates.
function F.askTrend(id,history)
 local now=clock()
 local groups,keys={},{}
 for _,v in ipairs(history or F.marketSamples(id)) do
  local day=floor(v[1]/86400)
  if day<floor(now/86400) and day>=floor(now/86400)-14 and type(v[2])=="number" and v[2]>0 then
   if not groups[day] then groups[day]={};keys[#keys+1]=day end
   groups[day][#groups[day]+1]=v[2]
  end
 end
 table.sort(keys,function(a,b) return a>b end)
 local daily={}
 for i,k in ipairs(keys) do daily[i]=median(groups[k]) end
 local out={days=#daily}
 if #daily>=6 then
  out.recent=median({daily[1],daily[2],daily[3]})
  out.prior=median({daily[4],daily[5],daily[6]})
  out.change=floor(100*(out.recent/out.prior-1)+.5)
 end
 if #daily>=3 then
  table.sort(daily)
  out.low=daily[ceil(#daily*.25)];out.high=daily[ceil(#daily*.75)]
 end
 return out
end
function F.ticker(id,sales,brief)
 local d=state()
 local now=clock()
 local t=F.marketSamples(id)
 local base,n,grid,days,live
 local prev=brief and summaries[t]
 if prev and prev.first==t[1] and prev.count==#t and prev.hour==floor(now/3600) and now>=prev.at and now-prev.at<60 then
  base,n,days,live=prev.base,prev.n,prev.days,prev.live
 else
  base,n,grid,days,live=hours(t,now,brief)
  if brief and t[1] then summaries[t]={first=t[1],count=#t,hour=floor(now/3600),at=now,base=base,n=n,days=days,live=live} end
 end
 local b=books[id]
 local fresh=b and not b.invalid and now-b.at>=0 and now-b.at<=(F.nativeAvailable and F.nativeAvailable() and 90 or 300)
 local l=b and b.levels[1]
 local ask
 local hint=screening() and screened[id]
 if hint and hint.untilTime<now then hint=nil end
 if fresh then ask=l and l.p else
  ask=cacheQuote(id)
  if hint and hint.browse then ask=hint.p
  elseif hint and hint.raw and not ask then ask=hint.p end
 end
 local name=hint and hint.name or nameOf(id)
 local a=sales[name]
 local fee=100-F.db.options.fee
 local ref=n>=3 and days>=2 and base or nil
 local net=ref and floor(ref*fee/100)
 if a and #a.prices>=3 then net=min(net or a.median,a.median) end
 local v=vendor(id)
 local exit=net
 local gap=ask and ref and floor(100*(ask/ref-1)+.5)
 local thin=fresh and l and b.levels[2] and l.n<=max(1,b.total*.05) and b.levels[2].p>=l.p*1.35
 local edge=exit and ask and exit-ask
 local flag=fresh and b.partial and "Partial" or fresh and b.unknown and "Check own" or not ask and "No quote" or gap and gap>=50 and "Spike" or thin and "Thin low" or
  gap and gap<=-d.cut and edge>0 and "Discount" or not ref and "Sampling" or "Steady"
 local lot=fresh and l and (l.lot or 1) or 1
 return {id=id,name=name,source="AH",hint=hint,ask=ask,base=base,n=n,days=days,grid=grid,live=live,book=b,fresh=fresh,
  gap=gap,rawGap=ref and ask and ref-ask,edge=edge,flag=flag,lot=lot,exit=exit,vendor=v,sales=a,history=t,spend=ask and ask*lot,
  cheapUnits=fresh and l and l.n,cheapCost=fresh and l and l.cost,bookAge=b and now-b.at,
  nextAsk=fresh and b.levels[2] and b.levels[2].p,nextUnits=fresh and b.levels[2] and b.levels[2].n}
end
-- A candidate must clear the cheapest tier in full. No fractional stack purchases.
local function funds()
 local db=F.tradeDB()
 local cash=floor(F.spendable()*db.budget/100)
 local queued={}
 if next(db.queue) then
  local q=F.tradeQueue(F.tradeContext())
  if not q.cash or q.unverified or q.unknownBags then return 0,{},false end
  cash=cash-q.cash
  for _,j in ipairs(q.jobs) do
   local id=j.r[5];queued[id]=(queued[id] or 0)+j.n*j.r[6]
  end
 end
 return max(0,cash),queued,true
end
local function assess(a,cash,queue,known)
 local d=F.tradeDB()
 local b=a.book
 local l=b and b.levels[1]
 local now=clock()
 local sales=a.sales
 local recent,dates={},{}
 for _,r in ipairs(sales and sales.recent or {}) do
  if r.qty and r.qty>0 and now>=r.at and now-r.at<7*86400 then
   recent[#recent+1]=r.net/r.qty
   dates[date("%Y-%m-%d",r.at)]=true
  end
 end
 local days=0;for _ in pairs(dates) do days=days+1 end
 a.saleDays=days;a.saleCount=#recent;a.volume=sales and sales.week or 0
 a.paid=median(recent)
 local target=a.paid and min(a.paid,sales.median)
 local fee=100-F.db.options.fee
 if target and a.n>=3 and a.days>=2 then target=min(target,floor(a.base*fee/100)) end
 if target and a.fresh and b.levels[2] then target=min(target,floor((b.levels[2].p-1)*fee/100)) end
 local exit=target and floor(target*.9)
 a.safeExit=exit
 local cap=exit and min(exit-1,floor(exit*100/(100+d.minROI)))
 if cap then cap=min(cap,floor(target*(100-state().cut)/100)) end
 a.limit=cap
 local function stop(reason,lead)
  a.reason=reason;a.lead=lead
  if lead then a.flag="Check" elseif a.flag=="Discount" then a.flag="Pass" end
 end
 if not a.ask then return stop("No current quote. Search at the AH.") end
 if a.fresh and (b.partial or b.unknown) then return stop("Incomplete results or own listings unclear.") end
 if a.fresh and (b.ownSupply or 0)>0 then return stop("Own auctions compete with this trade. Review stock.") end
 if #recent<3 or days<2 then
  return stop("Need 3 paid receipts on 2 import dates in 7 days.",a.flag=="Discount")
 end
 if not cap or a.ask>cap then return stop("Below the required margin or discount.") end
 if not a.fresh or a.bookAge>90 then return stop("Search this item for exact depth within 90 seconds.",true) end
 if not b.commodity then return stop("Deposit and exact checkout for item auctions unverified.",true) end
 if b.partial or b.unknown then return stop("Incomplete results or own listings unclear.") end
 if a.flag=="Spike" or a.flag=="Thin low" then return stop("Unusual price gap. Review market depth.") end
 local units,outlay=l.n,l.cost
 local deposit=F.safe(C_AuctionHouse and C_AuctionHouse.CalculateCommodityDeposit,a.id,1,units)
 do
  if type(deposit)~="number" or deposit<0 or deposit~=floor(deposit) then return stop("Posting deposit unknown. Manual review only.",true) end
  if outlay+deposit>cash*.25 then return stop("Exceeds the cautious per-item budget.",true) end
  if exit*units-outlay-deposit<F.minFlip() or (exit*units-outlay-deposit)*100<(outlay+deposit)*d.minROI then
   return stop("Margin is too small after a failed posting deposit.") end
 end
 if not known or units<1 or outlay>cash then return stop("Insufficient budget after the crafting queue.") end
 do
  local bags=F.count(a.id)
  if not bags or not owned or now<ownedTime or now-ownedTime>300 then a.checkStock=true;return stop("Refresh My Auctions and check bags.",true) end
  local pos=F.desk().positions[a.id]
  local stock=max(bags+(owned[a.id] or 0),pos and pos.qty or 0)
  local room=max(0,floor(a.volume*state().days/7)-stock-(queue[a.id] or 0))
  a.room=room
  if l.n>room then return stop("Low tier exceeds your stock target ("..room.." free).") end
 end
 a.flag="Flip"
 a.units=units;a.outlay=outlay;a.deposit=deposit;a.profit=exit*units-outlay-deposit
 -- Round the gross listing upward only enough to realize the conservative net.
 a.relist=ceil(exit*100/fee);a.preview=floor(a.profit/units)
 a.rank=0;a.signal="Own sales";a.lead=nil;a.roi=floor(100*a.profit/(outlay+deposit))
 a.reason="Estimate after AH fee, 10% buffer and one lost posting deposit."
end
-- The minimum gain is a batch threshold for supported trades; research uses
-- it only to filter hypothetical gaps. No order is ever created.
function F.minFlip()
 return F.desk().minFlip or (F.nativeAvailable and F.nativeAvailable() and 100 or 1000)
end
-- Market demand is weaker evidence than own receipts. A small, separately
-- labelled trial can build a real sales record without tying up much gold.
local function trial(a,cash,queue,known)
 if a.profit or a.flag=="Spike" or not known or not a.fresh or a.bookAge>90 or not a.book or not a.book.commodity or
    a.book.partial or a.book.unknown or (a.book.ownSupply or 0)>0 or not a.ask or a.ask<=0 or not F.scoutDemand then return end
 local rate,adequate,saleCap=F.scoutDemand(a.id)
 local flow=F.scoutFlow(a.id)
 if flow and flow.pressure then a.trialBlocked="Repeated near-floor replenishment. Wait for more evidence.";return end
 local ref,samples,_,span,lowerQuartile=F.scoutReference(a.id)
 if not adequate or not ref or samples<3 or span<7200 or not saleCap then return end
 local now=clock()
 local bags=F.count(a.id)
 if not bags or not owned or now<ownedTime or now-ownedTime>300 then return end
 local p=F.desk().positions[a.id]
 local stock=max(bags+(owned[a.id] or 0),p and p.qty or 0)+(queue[a.id] or 0)
 if stock>0 then return end
 local level=a.book.levels[1]
 local riskBudget=cash*.20
 for _,holding in pairs(F.desk().positions) do if holding.qty>0 then riskBudget=riskBudget-holding.cost end end
 local cap=min(cash*.10,max(0,riskBudget))
 local n=min(level.n,3,max(1,floor(rate*.25)),floor(cap/a.ask))
 -- Never buy a fraction of the cheapest tier and then assume the next
 -- distinct price is reachable. Remaining cheap units would undercut us.
 if n<level.n then
  a.trialBlocked="Price wall: "..level.n.." units at the lowest ask."
  return
 end
 if n<1 then return end
 local target=min(ref,saleCap,lowerQuartile or ref)
 if a.book.levels[2] then target=min(target,a.book.levels[2].p-1) end
 target=floor(target*.90)
 if target<=a.ask then return end
 local deposit=F.safe(C_AuctionHouse and C_AuctionHouse.CalculateCommodityDeposit,a.id,1,n)
 if type(deposit)~="number" or deposit<0 or deposit~=floor(deposit) then return end
 local cost=a.ask*n
 local gain=floor(target*n*(100-F.db.options.fee)/100)-cost-deposit
 if cost+deposit>cap or gain<F.minFlip() or gain*100<(cost+deposit)*max(15,F.tradeDB().minROI) then return end
 a.trial={n=n,cost=cost,price=target,profit=gain,deposit=deposit,rate=rate}
 a.roi=floor(100*gain/(cost+deposit))
 a.relist=target;a.preview=floor(gain/n);a.signal="Small trial";a.rank=1;a.lead=nil
 a.reason="Observed activity, not confirmed sales. Small exposure; wait for resale."
end
-- Discovery never sets a relist, profit, rank or buy size. Distinct ask
-- levels are observations, not evidence that the lower tier will clear.
local function prospect(a,cash,known)
 if a.profit or a.trial then return end
 local p,b=a.ask,a.book
 if not p or not known or p>cash or a.flag=="Spike" then return end
 if a.fresh and (b.partial or b.unknown or not b.levels[1]) then return end
 local fee=100-F.db.options.fee
 local ref=a.gap and a.base
 local h=a.hint
 local previous=h and h.base or F.pastAsk(a.id)
 local nextAsk=a.fresh and a.nextAsk or not a.fresh and h and h.p==p and h.second
 local paid=a.paid and min(a.paid,a.sales.median)
 local price,why
 local function lower(v,kind)
  if v and v>0 and (not price or v<price) then price=v;why=kind end
 end
 lower(ref,"Median ask")
 lower(previous,"Past ask")
 if paid and fee>0 then lower(floor(paid*100/fee),"Past sale")
 end
 lower(nextAsk,"Higher ask")
 if not price then return end
 local hypothetical=floor(price*fee/100)-p
 if hypothetical<F.minFlip() or hypothetical*100<p*F.tradeDB().minROI then return end
 a.research=true;a.researchRef=price;a.researchGap=price-p;a.signal=why
 a.researchRank=why=="Higher ask" and 2 or 1
 a.lead=true
 if a.trialBlocked then a.reason=a.trialBlocked.." No supported trade."
 elseif a.fresh and (b.ownSupply or 0)>0 then a.reason="Own listings present. No supported trade."
 elseif a.fresh then a.reason=a.reason or "Current depth does not support a trade."
 else a.reason="Historical or browse observation. Exact depth and demand unverified." end
 if a.flag=="Pass" or a.flag=="Discount" or a.flag=="Steady" then a.flag="Check" end
end
-- MKT-005: describe the first sizeable wall across at most five price tiers.
-- This is observed removal cost, not a reset recommendation or projected exit.
local function wall(a,cash,known)
 local b=a.book
 if not a.fresh or a.bookAge>90 or not b.commodity or b.partial or b.unknown or (b.ownSupply or 0)>0 then return end
 local q,cost=0,0
 for i=1,min(5,#b.levels-1) do
  local level,nextLevel=b.levels[i],b.levels[i+1]
  q=q+level.n;cost=cost+level.cost
  if q>=4 and nextLevel.p>=level.p*1.25 then
   local rate,adequate=F.scoutDemand(a.id)
   local flow=F.scoutFlow(a.id)
   return {units=q,cost=cost,tiers=i,from=level.p,nextPrice=nextLevel.p,nextUnits=nextLevel.n,
    remaining=b.total-q,share=known and cash>0 and cost*100/cash or nil,
    coverage=adequate and rate>0 and q/rate or nil,pressure=flow and flow.pressure}
  end
 end
end
-- Strategy and risk are derived from supported trades, never from an ask gap.
local function describe(a,cash,known)
 a.wall=wall(a,cash,known)
 if a.profit or a.trial then
  local flow=F.scoutFlow(a.id)
  a.refillPressure=flow and flow.pressure
  if a.refillPressure then a.reason=a.reason.." Refill pressure: extra competition." end
  local q=a.units or a.trial.n
  local cost=a.outlay or a.trial.cost
  local dep=a.deposit or a.trial.deposit
  a.strategy=a.profit and (q==1 and "Snipe" or "Flip") or "Trial"
  a.capital=cost+dep
  a.stress=floor(floor(a.relist*.8)*q*(100-F.db.options.fee)/100)-a.capital
  local rate=a.profit and a.volume/7 or a.trial.rate
  if rate and rate>0 then a.coverage=q/rate end
 elseif a.wall and known and a.ask<=cash and a.flag~="Spike" then
  -- A multi-tier wall may be invisible to the ordinary next-ask gap filter.
  if not a.research then
   a.research=true;a.researchRef=a.wall.nextPrice;a.researchGap=a.wall.nextPrice-a.ask
   a.signal="Higher ask";a.researchRank=2;a.lead=true
   a.reason=a.trialBlocked or "Multiple tiers below a higher ask. No supported reset."
  end
  a.strategy="Wall watch"
 elseif a.research then a.strategy="Observation"
 end
end
-- Inventory quotes require complete, recent commodity depth. A cached ask is
-- useful research but must never trigger vendor or auction advice.
function F.inventoryQuote(id,n)
 local b=books[id]
 local now=clock()
 if not b or b.invalid or now<b.at or now-b.at>90 or not b.commodity or b.partial or b.unknown or not b.levels[1] then return nil end
 local ask=b.levels[1].p
 if not ask or ask<=0 then return end
 local price=max(1,ask-1)
 local dep=F.safe(C_AuctionHouse and C_AuctionHouse.CalculateCommodityDeposit,id,1,n)
 if type(dep)~="number" or dep<0 or dep~=floor(dep) then dep=nil end
 local rate,activity=F.scoutDemand(id)
 local flow=F.scoutFlow(id)
 return price,dep,activity,(b.ownSupply or 0)>0,ask,rate,flow and flow.pressure
end
function F.flipInfo(id)
 local a=F.ticker(id,(F.sales(30)))
 local cash,queue,known=funds()
 assess(a,cash,queue,known)
 trial(a,cash,queue,known)
 prospect(a,cash,known)
 describe(a,cash,known)
 return a
end
function F.radar(mode,strategy,liveOnly)
 local sales=F.sales(30)
 local d=state()
 local ids,rows={},{}
 if not liveOnly then
 for id in pairs(F.db.watch or {}) do ids[id]=true end
 for id in pairs(d.series) do ids[id]=true end
 end
 for id,b in pairs(books) do
  if not liveOnly or (not b.invalid and clock()-b.at>=0 and clock()-b.at<=90) then ids[id]=true end
 end
 if mode=="Hot" and F.nativeHotlist then for id in pairs(F.nativeHotlist()) do ids[id]=true end end
 if not liveOnly and (mode=="Find" or mode=="Research" or mode=="Leads") then
  for id in pairs(F.tradeDB().targets) do ids[id]=true end
  for id in pairs(screening() or {}) do ids[id]=true end
 end
 local priced=0
 local hot=mode=="Hot" and F.nativeHotlist and F.nativeHotlist() or {}
 local cash,queued,known=funds()
 for id in pairs(ids) do
  local a=F.ticker(id,sales,true)
  assess(a,cash,queued,known)
  if mode=="Find" or mode=="Research" or mode=="Leads" then
   if a.ask then priced=priced+1 end
   trial(a,cash,queued,known)
   prospect(a,cash,known)
   describe(a,cash,known)
   if mode=="Find" and a.rank and (not strategy or a.strategy==strategy) or mode~="Find" and a.research and (not strategy or a.strategy==strategy) then rows[#rows+1]=a end
  elseif mode=="Hot" and hot[id] or mode=="All" or mode=="Watch" and (F.db.watch or {})[id] or mode=="Flips" and a.profit
    or mode=="Risk" and (a.flag=="Spike" or a.flag=="Thin low") then rows[#rows+1]=a end
 end
 table.sort(rows,function(a,b)
  if mode=="Hot" and hot[a.id]~=hot[b.id] then return hot[a.id]>hot[b.id] end
  if mode=="Find" then
   if a.rank~=b.rank then return a.rank<b.rank end
   if (not not a.refillPressure)~=(not not b.refillPressure) then return not a.refillPressure end
   local x,y=a.profit or a.trial.profit,b.profit or b.trial.profit
   if x~=y then return x>y end
  elseif mode=="Research" or mode=="Leads" then
   if strategy=="Wall watch" then
    local x,y=a.wall,b.wall
    -- Prefer lower exposure and observed coverage; never rank by hypothetical profit.
    if (not not x.pressure)~=(not not y.pressure) then return not x.pressure end
    if (x.coverage~=nil)~=(y.coverage~=nil) then return x.coverage~=nil end
    if x.coverage and x.coverage~=y.coverage then return x.coverage<y.coverage end
    if x.cost~=y.cost then return x.cost<y.cost end
   end
   if a.researchRank~=b.researchRank then return a.researchRank<b.researchRank end
   if (not not a.fresh)~=(not not b.fresh) then return not not a.fresh end
   if a.researchGap~=b.researchGap then return a.researchGap>b.researchGap end
  end
  if (a.profit~=nil)~=(b.profit~=nil) then return a.profit~=nil end
  local x,y=a.profit or a.preview or a.edge or -math.huge,b.profit or b.preview or b.edge or -math.huge
  if x==y then return a.id<b.id end
  return x>y
 end)
 if mode=="Research" or mode=="Leads" then return rows,max(priced,screening() and F.screenCount or 0),cash end
 if mode=="Flips" or mode=="Find" then
  local list={}
  local available=cash
  local trials=cash*.20
  for _,p in pairs(F.desk().positions) do if p.qty>0 then trials=max(0,trials-p.cost) end end
  for _,v in ipairs(rows) do
   local amount=v.outlay and v.outlay+(v.deposit or 0) or v.trial and v.trial.cost+v.trial.deposit or 0
   if amount<=cash and (not v.trial or amount<=trials) then
    if v.trial then trials=trials-amount end
    cash=cash-amount;list[#list+1]=v
   end
  end
  return list,max(priced,screening() and F.screenCount or 0),available
 end
 return rows
end

-- Compare a short window against preceding days. All values are asking prices.
function F.raidWatch()
 local d=state()
 local now=clock()
 local pivot=d.raidStart or now-86400
 local stats={}
 local function trend(id)
  if stats[id] then return stats[id] end
  local before,after,dates={},{},{}
  for _,v in ipairs(d.series[id] or {}) do
   if v[1]>=pivot-7*86400 and v[1]<pivot then
    before[#before+1]=v[2];dates[date("%Y-%m-%d",v[1])]=true
   elseif v[1]>=max(pivot,now-86400) and v[1]<=now then after[#after+1]=v[2] end
  end
  local days=0;for _ in pairs(dates) do days=days+1 end
  local base,latest=median(before),median(after)
  local move
  if days>=2 and #before>=3 and #after>=2 then move=floor(100*(latest/base-1)+.5) end
  local high=0
  if base then for _,p in ipairs(after) do if p*100>=base*110 then high=high+1 end end end
  stats[id]={base=base,latest=latest,move=move,n=#before,m=#after,high=high}
  return stats[id]
 end
 local rows={}
 for id,recipes in pairs(inputs) do
  local a=trend(id)
  a.id=id;a.source="AH";a.name=nameOf(id);a.links={};a.rising=0
  for product,name in pairs(recipes) do
   local s=trend(product)
   if s.move and s.move>=10 and s.high>=2 then a.rising=a.rising+1 end
   a.links[#a.links+1]={id=product,name=name,move=s.move}
  end
  local function order(x,y)
   if x.move~=y.move then return (x.move or -math.huge)>(y.move or -math.huge) end
   return x.name<y.name
  end
  table.sort(a.links,order)
  local b=books[id]
  local recent=b and not b.invalid and now>=b.at and now-b.at<=300
  if recent then
   if not b.partial and not b.unknown and b.levels[1] then a.ask=b.levels[1].p end
  else a.ask=cacheQuote(id) end
  a.live=recent and a.ask~=nil
  a.lag=a.move and a.move>=-10 and a.move<=5 and a.rising>=2 and a.ask and a.ask*100<=a.base*105 and a.ask*100>=a.base*90
  a.signal=a.lag and "Watch" or not a.move and "Sampling" or a.move>=50 and "Spike" or a.move>=10 and "Rising" or a.move<=-10 and "Falling" or "Flat"
  rows[#rows+1]=a
 end
 table.sort(rows,function(a,b)
  if (a.lag==true)~=(b.lag==true) then return a.lag==true end
  if a.rising~=b.rising then return a.rising>b.rising end
  if a.move~=b.move then return (a.move or -math.huge)>(b.move or -math.huge) end
  return a.name<b.name
 end)
 return rows
end
function F.markRaid()
 local d=state()
 if d.raidStart then d.raidStart=nil else d.raidStart=clock() end
end
function F.restock()
 local ctx=F.tradeContext()
 local queue=F.tradeQueue(ctx)
 local rows,seen={},{}
 local fresh=owned and clock()-ownedTime<=300
 for _,a in ipairs(F.tradeBoard(ctx,nil,1,"Proven","net")) do
  local r=a.r;local id=r[5]
  if not seen[id] then
   seen[id]=true
   local n=0
   for _,j in ipairs(queue.jobs) do if j.r[5]==id then n=n+j.n*j.r[6] end end
   local bags=ctx.count(id)
   local listed=fresh and (owned[id] or 0) or nil
   local target=floor(a.sold*state().days/7)
   local k=bags and max(0,floor((target-bags-n-(listed or 0))/r[6])) or 0
   k=min(k,999-(F.tradeDB().queue[r[1]] or 0))
   local cost,profitable
   if k>0 then
    local plan=F.tradePlan(ctx,{{r=r,n=k}},queue.hold)
    cost=plan.cash
    local conservative=plan.revenue and min(plan.revenue,a.revenue*k)
    profitable=conservative and plan.cost and conservative>plan.cost and conservative*100>=plan.cost*(100+F.tradeDB().minROI)
       and (not plan.edge or plan.edge>plan.revenue-conservative)
   end
   local ok=profitable and fresh and bags and k>0 and not queue.unverified and queue.cash and cost and cost+queue.cash<=F.spendable()*F.tradeDB().budget/100
   rows[#rows+1]={r=r,sold=a.sold,target=target,bags=bags,queued=n,listed=listed,k=k,ok=ok,cost=cost}
  end
 end
 return rows
end
-- Update a single-listing estimate while browsing at the auctioneer.
-- Never use browse summaries to certify stock or a purchase.
local function browse(rows)
 if type(rows)~="table" then return end
 local now=clock()
 local limit=F.spendable()
 local fee=100-F.db.options.fee
 local added=0
 if not screening() then screened={};screenTime=now end
 for i=1,min(#rows,500) do
  local r=rows[i]
  local k=r.itemKey
  local id=k and k.itemID
  if id and id>0 and (k.battlePetSpeciesID or 0)==0 and (k.itemSuffix or 0)==0 and type(r.minPrice)=="number" and r.minPrice>0 then
   local p=r.minPrice
   F.recheckQuote(id,p,now)
   if screened[id] and (screened[id].p~=p or r.containsOwnerItem) then screened[id]=nil end
   local v=F.pastAsk(id)
   if v and not r.containsOwnerItem and p<=limit and floor(v*fee/100)-p>=F.minFlip() and added<40 then
    screened[id]={p=p,base=v,browse=true,untilTime=now+120}
    added=added+1
   end
  end
 end
end
local pendingRefresh=false
local f=CreateFrame("Frame")
for _,e in ipairs({"AUCTION_HOUSE_BROWSE_RESULTS_UPDATED","AUCTION_HOUSE_BROWSE_RESULTS_ADDED","COMMODITY_SEARCH_RESULTS_UPDATED","COMMODITY_SEARCH_RESULTS_ADDED","ITEM_SEARCH_RESULTS_UPDATED","ITEM_SEARCH_RESULTS_ADDED","AUCTION_HOUSE_BROWSE_FAILURE","AUCTION_HOUSE_DISABLED","AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED","AUCTION_HOUSE_SHOW_ERROR","OWNED_AUCTIONS_UPDATED","AUCTION_HOUSE_SHOW","AUCTION_HOUSE_AUCTION_CREATED"}) do F.safe(f.RegisterEvent,f,e) end
f:SetScript("OnEvent",function(_,e,key)
 if not F.db or InCombatLockdown() then return end
 if F.nativeAvailable and F.nativeAvailable() and F.nativeIsOpen and not F.nativeIsOpen() and e~="AUCTION_HOUSE_SHOW" then return end
 if F.nativeEvent and F.nativeEvent(e,key) then return end
 if e=="AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" then F.safe(browse,F.safe(C_AuctionHouse and C_AuctionHouse.GetBrowseResults))
 elseif e=="AUCTION_HOUSE_BROWSE_RESULTS_ADDED" then F.safe(browse,key)
 elseif e=="OWNED_AUCTIONS_UPDATED" then F.safe(F.captureOwned)
 elseif e=="AUCTION_HOUSE_AUCTION_CREATED" or e=="AUCTION_HOUSE_SHOW" then owned=nil
 elseif e=="COMMODITY_SEARCH_RESULTS_UPDATED" or e=="COMMODITY_SEARCH_RESULTS_ADDED" or e=="ITEM_SEARCH_RESULTS_UPDATED" or e=="ITEM_SEARCH_RESULTS_ADDED" then
  F.safe(F.captureBook,key,e=="COMMODITY_SEARCH_RESULTS_UPDATED" or e=="COMMODITY_SEARCH_RESULTS_ADDED")
 end
 if not pendingRefresh and F.refreshDesk then
  pendingRefresh=true
  C_Timer.After(.45,function() pendingRefresh=false;F.refreshDesk() end)
 end
end)
-- Activity accounting separates actual wallet change from remaining bag value.
local running
local function inventory()
 local c=C_Container
 if not c or not c.GetContainerNumSlots or not c.GetContainerItemInfo then return end
 local t={}
 for bag=0,NUM_BAG_SLOTS or 4 do
  local n=F.safe(c.GetContainerNumSlots,bag)
  if not n then return end
  for i=1,n do
   local v=F.safe(c.GetContainerItemInfo,bag,i)
   if v and v.itemID and not v.isBound then t[v.itemID]=(t[v.itemID] or 0)+(v.stackCount or 1) end
  end
 end
 return t
end
function F.beginActivity(tag)
 if running then return end
 running={tag=tag,zone=GetZoneText(),tick=GetTime(),cash=GetMoney(),bags=inventory()}
end
function F.activity(stop)
 if not running then return end
 local s=running
 local elapsed=floor(GetTime()-s.tick)
 local v={tag=s.tag,zone=s.zone,seconds=elapsed,net=GetMoney()-s.cash,at=clock(),unknown=0}
 local now=inventory()
 if now and s.bags then
  for id,n in pairs(s.bags) do now[id]=(now[id] or 0)-n end
  v.goods=0
  for id,n in pairs(now) do
   if n~=0 then
    local p=F.quote(id)
    local each=p and (n>0 and floor(p*(100-F.db.options.fee)/100) or p) or vendor(id)
    if each then v.goods=v.goods+n*each else v.unknown=v.unknown+1 end
   end
  end
 end
 if elapsed>=60 then
  v.rate=floor(v.net*3600/elapsed)
  if v.goods and v.unknown==0 then v.estimate=floor((v.net+v.goods)*3600/elapsed) end
 end
 if stop and elapsed>=60 then
  local t=state().runs;table.insert(t,1,v);t[101]=nil;running=nil
 end
 return v
end
function F.activityRank()
 local totals,rows={},{}
 for _,v in ipairs(state().runs) do
  local key=v.tag.." / "..v.zone
  local a=totals[key] or {tag=key,seconds=0,cash=0,goods=0,n=0}
  totals[key]=a;a.n=a.n+1;a.seconds=a.seconds+v.seconds;a.cash=a.cash+v.net
  if a.goods and v.estimate then a.goods=a.goods+v.goods else a.goods=nil end
 end
 for _,a in pairs(totals) do
  a.rate=floor(3600*a.cash/a.seconds)
  a.estimate=a.goods and floor(3600*(a.cash+a.goods)/a.seconds)
  rows[#rows+1]=a
 end
 table.sort(rows,function(a,b) return a.rate>b.rate end)
 return rows
end
-- Only count typed AH notifications. Never infer a sale from a delisting or mail collection time.
local notices=CreateFrame("Frame")
F.safe(notices.RegisterEvent,notices,"AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION")
notices:SetScript("OnEvent",function(_,_,kind)
 local types=Enum and Enum.AuctionHouseNotification
 if not F.db or not types or kind==nil then return end
 if kind~=types.AuctionSold and kind~=types.AuctionExpired then return end
 owned=nil
 local d=state()
 d.signals=d.signals or {}
 local hour=floor(clock()/3600)
 local t=d.signals[hour] or {0,0}
 local index=kind==types.AuctionSold and 1 or 2
 t[index]=t[index]+1;d.signals[hour]=t
 for h in pairs(d.signals) do if hour-h>=672 then d.signals[h]=nil end end
end)
function F.signalGrid()
 local hour=floor(clock()/3600)
 local grid,sum,expired={},0,0
 for h,t in pairs(state().signals or {}) do
  if hour>=h and hour-h<672 then
   local dt=date("*t",h*3600)
   local k=((dt.wday+5)%7)*6+floor(dt.hour/4)+1
   local v=grid[k] or {0,0}
   v[1]=v[1]+t[1];v[2]=v[2]+t[2];grid[k]=v
   sum=sum+t[1];expired=expired+t[2]
  end
 end
 return grid,sum,expired
end

-- Overview shares the supported trade engine, never promotes research or stale asks.
function F.marketNextAction()
 local f=AuctionHouseFrame or AuctionFrame
 if not (F.nativeIsOpen and F.nativeIsOpen()) and not (f and F.safe(f.IsShown,f)) then return end
 local sale=F.smartSaleSummary().top
 if sale then return {kind="Sell",id=sale.id,name=sale.name,n=sale.listQty,value=sale.net,page="Inventory"} end
 local a=F.radar("Find",nil,true)[1]
 if a then
  return {kind=a.trial and "Trial buy" or "Buy",id=a.id,name=a.name,n=a.units or a.trial.n,
   value=a.profit or a.trial.profit,page="Markets"}
 end
end
