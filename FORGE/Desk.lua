local _,F=...
local floor=math.floor
local function clock() return F.safe(GetServerTime) or time() end
local function desk()
 local d=F.tradeDB()
 d.desk=d.desk or {positions={},log={},threshold=500}
 return d.desk
end
F.desk=desk
-- Buyer invoices and manual trades. Seller receipts never book a second sale.
function F.bookTrade(id,name,kind,n,total)
 local d=desk()
 if type(id)~="number" or id<=0 or type(n)~="number" or n<1 or n>100000 or n~=floor(n) or
    type(total)~="number" or total<1 or total~=floor(total) or total>=2147483648 then return false,"Enter quantity and total, e.g. 20 1g 40s." end
 local p=d.positions[id] or {qty=0,cost=0,real=0,name=name}
 local row={id=id,name=name,kind=kind,n=n,total=total,at=clock(),before=d.positions[id]}
 local q={name=name,qty=p.qty,cost=p.cost,real=p.real}
 if kind=="Buy" then
  q.qty=p.qty+n;q.cost=p.cost+total
 elseif kind=="Sell" then
  if n>p.qty then return false,"Sale exceeds recorded holdings." end
  local basis=n==p.qty and p.cost or floor(p.cost*n/p.qty+.5)
  q.qty=p.qty-n;q.cost=p.cost-basis;row.gain=total-basis;q.real=p.real+row.gain
 else return false,"Unknown transaction." end
 d.positions[id]=q;table.insert(d.log,1,row);d.log[501]=nil
 return true
end
function F.undoTrade()
 local d=desk();local r=table.remove(d.log,1)
 if r then
  d.positions[r.id]=r.before
  if r.receipt then
   for _,v in ipairs(F.tradeDB().receipts or {}) do if v.booked==r.receipt then v.booked=nil;v.gain=nil;break end end
  end
 end
end
function F.portfolio()
 local t={list={},real=0,cost=0,open=0,missing=0}
 for id,p in pairs(desk().positions) do
  t.real=t.real+p.real;t.cost=t.cost+p.cost
  if p.qty>0 then
   local ask,fresh=F.deskAsk(id)
   local gain=ask and floor(ask*p.qty*(100-F.db.options.fee)/100)-p.cost
   if gain then t.open=t.open+gain else t.missing=t.missing+1 end
   t.list[#t.list+1]={id=id,name=p.name,qty=p.qty,avg=floor(p.cost/p.qty+.5),gain=gain,real=p.real,fresh=fresh}
  end
 end
 table.sort(t.list,function(a,b) return a.id<b.id end)
 return t
end
-- Each day counts once. Exclude today so the current dip cannot set its own baseline.
function F.accumulation()
 local out={}
 local now=clock()
 local function median(v)
  table.sort(v);return floor((v[math.ceil(#v/2)]+v[floor(#v/2)+1])/2)
 end
 for id,series in pairs(F.terminal().series) do
  local days,recovered,falling=F.recovery(series,now)
  if #days>=5 and not falling then
   local base=median(days)
   local limit=math.min(days[math.ceil(#days/4)],floor(base*(100-F.terminal().cut)/100))
   local ask,live=F.deskAsk(id)
   if ask and ask<=limit then
    local a=F.ticker(id,{},true)
    if a.flag~="Thin low" and a.flag~="Spike" then
     out[#out+1]={name=a.name,id=id,source="AH",ask=ask,live=live,recovered=recovered,days=#days,base=base,limit=limit,discount=floor(100*(1-ask/base))}
    end
   end
  end
 end
 table.sort(out,function(a,b)
  if (a.recovered>0)~=(b.recovered>0) then return a.recovered>0 end
  if a.discount~=b.discount then return a.discount>b.discount end
  if a.days~=b.days then return a.days>b.days end
  return a.id<b.id
 end)
 return out
end
function F.playBell() F.safe(PlaySound,(SOUNDKIT and SOUNDKIT.AUCTION_WINDOW_OPEN) or 5274) end
local seen,lastBell={},0
local function ping(id,label,amount,kind)
 local d=desk()
 if not d.alert or InCombatLockdown() then return end
 local now=clock()
 local key=kind..id
 if seen[key] and now-seen[key]<900 then return end
 seen[key]=now
 local line=label.."  ·  "..F.money(amount)
 d.lastAlert=line;d.alertAt=now;d.alertID=id
 print("|cffffcf70FORGE|r  "..line)
 if now-lastBell>=30 then
  lastBell=now
  F.playBell()
 end
end
function F.nativeTargetAlerts(prices)
 for id,p in pairs(prices) do
  local limit=F.tradeDB().targets[id]
  if limit and p<=limit then ping(id,((F.db.watch or {})[id] or F.materials[id] or ("Item "..id)).."  ·  target, check AH",p,"price") end
 end
end
function F.snipe(id)
 if not desk().alert then return end
 local a=F.flipInfo(id)
 if a.profit and a.profit>=desk().threshold then ping(id,a.name.."  ·  "..a.flag.." est.",a.profit,"lot")
 elseif a.trial and a.trial.profit>=desk().threshold then ping(id,a.name.."  ·  Small trial est.",a.trial.profit,"trial") end
end
local bus,opened,timer,scanToken,lastCache
local status="Open the AH to check Auctionator."
local progress,monitor
local function activeScan()
 local st=Auctionator and Auctionator.State
 if st then
  for _,k in ipairs({"FullScanFrameRef","IncrementalScanFrameRef"}) do
   local f=st[k]
   if f and (f.inProgress==true or f.doingFullScan==true or F.safe(f.IsScanning,f)==true) then return true end
  end
 end
end
F.scannerExternalBusy=activeScan
function F.scanStatus()
 if F.nativeAvailable and F.nativeAvailable() then return F.nativeStatus() end
 if opened and activeScan() then return "Auctionator is scanning the AH…" end
 return progress or status
end
local function changed(scanDone)
 if F.refreshDesk then F.refreshDesk(scanDone) end
end
local function completed(prices,n)
 local d=desk();d.last=clock();d.count=n;d.priced=F.screenCount
 if F.scanNotices then F.scanNotices(prices) end
  if d.alert then
   local best
   local sales=F.sales(7)
   for _,r in ipairs(F.accumulation()) do
    local a=sales[r.name]
    if prices[r.id]==r.ask and r.recovered>0 and a and #a.prices>=3 then
     local days={}
     for _,v in ipairs(a.recent) do if v.qty then days[date("%Y%m%d",v.at)]=true end end
     local edge=floor(math.min(a.median,r.base*(100-F.db.options.fee)/100)*.90)-r.ask
     local first=next(days)
     if first and next(days,first) and edge>=d.threshold and edge*100>=r.ask*F.tradeDB().minROI and (not best or edge>best.edge) then best={r=r,edge=edge} end
    end
   end
   if best then ping(best.r.id,best.r.name.."  ·  Rebound lead, verify AH / unit",best.r.ask,"dip") end
  end
 status="Scan complete    ·    "..(F.screenCount or 0).." items priced at "..date("%H:%M",d.last)
end

-- Cache reads never submit AH queries or synthesize new price history. In a
-- replicate scan count and buyout are stack values. Retain two distinct asks
-- for discovery only, as item variants and owners may be mixed.
local function screen(rows)
 local token,started={},clock();scanToken=token
 local wanted=F.sampleIDs(true)
 for id,p in pairs(desk().positions) do if p.qty>0 then wanted[id]=true end end
 for id in pairs(F.tradeDB().targets) do wanted[id]=true end
 local ids,seen,raw,prices,hints={},{},{},{},{}
 local sampled,checked=0,0
 local snapshot,stored,variants={},0,{}
 local floorGain,spendable=100,F.spendable()
 local fee=100-F.db.options.fee
 local lastProgress=0
 local function report(s)
  progress=s
  if GetTime()-lastProgress>=.75 then lastProgress=GetTime();changed() end
 end
 local function add(id)
  if type(id)=="number" and id>0 and not seen[id] then
   ids[#ids+1]=id;seen[id]=true
  end
 end
 local function collect(r)
  if type(r)~="table" then return end
  local k,v=r.itemKey,r.replicateInfo
  local id=type(k)=="table" and k.itemID or type(v)=="table" and v[17] or r.itemID
  if type(id)~="number" or id<=0 then return end
  if type(k)=="table" and ((k.itemSuffix or 0)~=0 or (k.battlePetSpeciesID or 0)>0) then variants[id]=true;return end
  add(id)
  if type(v)~="table" and type(r.minPrice)=="number" and r.minPrice>0 then
   if r.containsOwnerItem then variants[id]=true;return end
   if not raw[id] or r.minPrice<raw[id].p then raw[id]={p=r.minPrice} end
  end
  if type(v)~="table" or type(v[3])~="number" or v[3]<=0 or type(v[10])~="number" or v[10]<=0 then return end
  local p=math.ceil(v[10]/v[3])
  local x=raw[id]
  local name=type(v[1])=="string" and v[1]~="" and v[1] or nil
  if x and x.name and name and name~=x.name then variants[id]=true;return end
  if not x then raw[id]={p=p,raw=true,name=name}
  elseif p<x.p then x.second=x.p;x.p=p
  elseif p>x.p and (not x.second or p<x.second) then x.second=p end
 end
 local api=Auctionator and Auctionator.API and Auctionator.API.v1
 local function check(id)
  if variants[id] then return end
  local r=raw[id]
  local p
  if wanted[id] then p=F.cacheQuote(id)
  elseif api and api.GetAuctionPriceByItemID then
   local age=F.safe(api.GetAuctionAgeByItemID,"FORGE",id)
   if type(age)~="number" or age<=0 then p=F.safe(api.GetAuctionPriceByItemID,"FORGE",id) end
  end
  if type(p)~="number" or p<=0 then p=r and r.p end
  if not p then return end
  p=math.floor(p)
  if p<1 then return end
  checked=checked+1
  if rows then F.recheckQuote(id,r and r.p or p,started) end
  if r and r.p~=p then return end
  if rows and wanted[id] then prices[id]=p end
  -- Save high-value asks across the scanned market, including single pieces
  -- of gear. Current scan is held out of its own reference until the next scan.
  if rows and p>=1000 and stored<8000 then snapshot[id]=p;stored=stored+1 end
  local prior=F.pastAsk(id)
  local second=r and r.second
  local target=second and math.min(second-1,prior or second-1) or prior
  if target and floor(target*fee/100)-p>=floorGain and p<=spendable then
   hints[#hints+1]={id=id,p=p,raw=r and r.p==p,name=r and r.name,second=second,base=prior,
     weight=floor(target*fee/100)-p}
  end
 end
 local function save(id,p)
  if F.saveSample(id,p,false) then
   sampled=sampled+1
   local limit=F.tradeDB().targets[id]
   if limit and p<=limit then ping(id,((F.db.watch or {})[id] or F.materials[id] or ("Item "..id)).."  ·  target, check AH",p,"price") end
   if (F.db.watch or {})[id] and F.cacheQuote(id)==p then F.record(id,p) end
  end
 end
 local i,j=1,1
 local function step()
  if token~=scanToken then return end
  if InCombatLockdown() then
   scanToken=nil;progress=nil;status="Screening stopped in combat.";return
  end
  if rows and i<=#rows then
   for k=i,math.min(i+399,#rows) do collect(rows[k]) end
   i=i+400
   if i<=#rows then report("Reading auctions    "..(i-1).." / "..#rows);C_Timer.After(.02,step);return end
  end
  if j==1 and #ids==0 then
   -- Unknown event payloads get a passive cache pass, never a fake scan.
   rows=nil
   for id in pairs(wanted) do add(id) end
   for _,prev in ipairs(F.terminal().asks or {}) do for id in pairs(prev.prices) do add(id) end end
  end
  for k=j,math.min(j+79,#ids) do check(ids[k]) end
  j=j+80
  if j<=#ids then report((rows and "Comparing prices    " or "Checking cache    ")..(j-1).." / "..#ids);C_Timer.After(.025,step);return end
  local found={}
  table.sort(hints,function(a,b) if a.weight==b.weight then return a.id<b.id end;return a.weight>b.weight end)
  for k=1,math.min(120,#hints) do local h=hints[k];found[h.id]=h end
  F.publishScreen(found,checked,not rows)
  scanToken=nil;progress=nil;lastCache=clock()
  if rows then
   F.storeAsks(snapshot,started)
   for id,p in pairs(prices) do save(id,p) end
   completed(prices,sampled)
  end
  changed(rows~=nil)
 end
 step()
end
local function complete(_,event,rows)
 if not F.db then return end
 progress=nil;status="Reading Auctionator prices…"
 if type(rows)~="table" or not rows[1] then status="No scan rows. Using cached prices.";rows=nil end
 -- Give Auctionator's price DB handlers the same event before reading it.
 local pending={};scanToken=pending
 C_Timer.After(0,function() if scanToken==pending then screen(rows) end end)
end
local function listen()
 local a=Auctionator
 if not a or not a.EventBus then return false end
 if bus==a.EventBus then return true end
 local keys={}
 for _,k in ipairs({"FullScan","IncrementalScan"}) do
  local e=a[k] and a[k].Events
  if e and e.ScanComplete then keys[#keys+1]=e.ScanComplete end
 end
 if #keys==0 or not pcall(a.EventBus.Register,a.EventBus,{ReceiveEvent=complete},keys) then return false end
 bus=a.EventBus;return true
end
local function tick()
 if not opened or not F.db or InCombatLockdown() then return end
 local d=desk()
 if not listen() then status=Auctionator and "No scan hook. Using cached prices." or "Auctionator unavailable. Search items at the AH.";return end
 if activeScan() then status="Waiting for scan results.";return end
 if not d.auto then status="Listening for Auctionator scans.";return end
 local a=Auctionator
 local cfg=a.Config
 local opts=cfg and cfg.Options
 local rep=opts and F.safe(cfg.Get,opts.REPLICATE_SCAN)
 local st=a.State
 local frame=st and type(rep)=="boolean" and st[rep and "FullScanFrameRef" or "IncrementalScanFrameRef"]
 if not frame or not frame.InitiateScan or not frame.IsAutoscanReady then status="Unsupported scan frame. Use Auctionator Full Scan.";return end
 if frame.inProgress or frame.doingFullScan then status="Scanning…";return end
 local now=clock()
 if now-math.max(d.last or 0,d.request or 0)<1800 then status="30 min cooldown. Listening for fresh scans.";return end
 if not F.safe(frame.IsAutoscanReady,frame) then status="Waiting for Auctionator cooldown.";return end
 if C_AuctionHouse and C_AuctionHouse.IsThrottledMessageSystemReady and not F.safe(C_AuctionHouse.IsThrottledMessageSystemReady) then status="AH busy. Waiting.";return end
 d.request=now;status="Scan requested. Waiting for results."
 if not pcall(frame.InitiateScan,frame) then status="Scan failed. Use Full Scan manually." end
end
function F.scanTick()
 if F.nativeAvailable and F.nativeAvailable() then F.nativeTick();if opened then changed() end;return end
 tick()
 if opened and F.db and not InCombatLockdown() and not scanToken and
    (not lastCache or clock()-lastCache>=300) then screen(nil) end
 if opened then changed() end
end
function F.deskAH(event)
 if timer then timer:Cancel();timer=nil end
 if monitor then monitor:Cancel();monitor=nil end
 opened=event=="AUCTION_HOUSE_SHOW"
 if F.nativeAvailable and F.nativeAvailable() then
  F.nativeSession(opened);changed();return
 end
 if not opened then status="AH closed.";changed();return end
 status="Checking Auctionator…"
 listen()
 C_Timer.After(4,F.scanTick)
 if C_Timer.NewTicker then
  timer=C_Timer.NewTicker(60,F.scanTick)
  local busy=false
  monitor=C_Timer.NewTicker(1,function()
   if not opened or InCombatLockdown() then return end
   local working=activeScan() or false
   if working~=busy then
    busy=working
    if not busy and not scanToken and (not desk().last or clock()-desk().last>5) then
     status="Scan ended. Checking cached prices.";screen(nil)
    end
    changed()
   end
  end)
 end
end

-- Only a positive buyer invoice identifies purchased stock. A subject can
-- describe a return for display, but can never alter cost or holdings.
local function mailItem(i,now)
 local _,_,_,subject,cash,cod,left,items,_,returned=GetInboxHeaderInfo(i)
 if not items or items<1 or (cash or 0)>0 or (cod or 0)>0 then return end
 if returned then return "returned" end
 local kind,title,_,paid,_,_,_,_,_,_,units=GetInboxInvoiceInfo(i)
 if kind==nil or kind=="" then
  local s=(subject or ""):lower()
  if s:match("^auction expired:") then return "expired" end
  if s:match("^auction cancelled:") or s:match("^auction canceled:") or s:match("^auction removed:") then return "cancelled" end
  return
 end
 if kind~="buyer" or items~=1 or not left or left<=0 or type(paid)~="number" or paid<=0 then return end
 local name,id,_,n=GetInboxItem(i,1)
 if not name or name=="" or name~=title or type(id)~="number" or type(n)~="number" or n<1 or (units and units>0 and units~=n) then return end
 return "buy",{id=id,name=name,n=n,total=paid,expires=floor(now+left*86400+.5)}
end
function F.importBuys(count,now)
 local d=desk()
 local seen=d.buySeen or {};d.buySeen=seen
 local used,stats={},{buy=0,expired=0,cancelled=0,returned=0}
 for j=#seen,1,-1 do if seen[j].expires<now-86400 then table.remove(seen,j) end end
 for i=1,count do
  local ok,k,r=pcall(mailItem,i,now)
  if ok and k=="buy" then
   local hit,dist=nil,121
   for _,v in ipairs(seen) do
    local dt=math.abs(v.expires-r.expires)
    if not used[v] and dt<dist and v.id==r.id and v.n==r.n and v.total==r.total then hit=v;dist=dt end
   end
   if hit then used[hit]=true
   elseif #seen<5000 and F.matchPurchase(r,now) then
    used[r]=true;seen[#seen+1]=r
   elseif #seen<5000 and F.bookTrade(r.id,r.name,"Buy",r.n,r.total) then
    used[r]=true;seen[#seen+1]=r;stats.buy=stats.buy+1;d.log[1].mail=true
   end
  elseif ok and k then stats[k]=stats[k]+1 end
 end
 F.mailStats=stats
 return stats.buy
end

-- Estimate cost only from a prior recorded purchase. Do not silently
-- reconcile old manual positions, ambiguous names or same-read purchases.
function F.matchNewSale(r)
 local id=F.matchReceipt(r)
 if not id then return end
 for _,entry in ipairs(desk().log) do
  if entry.id==id and entry.kind=="Buy" then
   if (entry.checkout or entry.mail) and entry.at<r.at and entry.name==r.name then F.postReceipt(r) end
   return
  end
 end
end
function F.matchReceipt(r)
 if not r or r.booked or not r.qty or r.qty<1 or not r.net or r.net<=0 then return end
 local match
 for id,p in pairs(desk().positions) do
  if p.name==r.name and p.qty>0 then
   if match then return end
   match=id
  end
 end
 local p=desk().positions[match]
 if p and p.qty>=r.qty then
  return match,r.net-floor(p.cost*r.qty/p.qty+.5)
 end
end
function F.postReceipt(r)
 local id=F.matchReceipt(r)
 if not id then return false end
 local d=desk()
 if not F.bookTrade(id,r.name,"Sell",r.qty,r.net) then return false end
 d.serial=(d.serial or 0)+1
 d.log[1].receipt=d.serial;r.booked=d.serial;r.gain=d.log[1].gain
 return true
end
function F.marketRecord(a)
 local p=desk().positions[a.id]
 local costs,qty=0,0
 if p then costs=p.cost;qty=p.qty end
 local fee=100-F.db.options.fee
 local minPrice=qty>0 and fee>0 and math.ceil(costs*100/(qty*fee))
 local summary={qty=qty,avg=qty>0 and floor(costs/qty+.5),minimum=minPrice,real=p and p.real or 0}
 if minPrice then
  summary.target=math.ceil(costs*(100+F.tradeDB().minROI)/(qty*fee))
  summary.atAsk=a.ask and floor(a.ask*qty*fee/100)-costs
 end
 return summary
end
-- Consecutive observed dates, not consecutive scans. Count a rebound
-- only after a prior drawdown and a return near its pre-dip high.
local dayCache={}
local function dayKey(t)
 local h=floor(t/3600)
 if not dayCache[h] then dayCache[h]=date("%Y%m%d",t) end
 return dayCache[h]
end
function F.recovery(series,now)
 local keys,groups={},{}
 for _,v in ipairs(series or {}) do
  if v[1]<=now and now-v[1]<=28*86400 and v[2]>0 then
   local k=dayKey(v[1])
   if not groups[k] then groups[k]={};keys[#keys+1]=k end
   local row=groups[k];row[#row+1]=v[2]
  end
 end
 table.sort(keys)
 local days,base={},{}
 local peak,dip,recovered=nil,false,0
 local today=date("%Y%m%d",now)
 for _,key in ipairs(keys) do
  if key~=today then
   local r=groups[key];table.sort(r)
   local p=floor((r[math.ceil(#r/2)]+r[floor(#r/2)+1])/2)
   days[#days+1]=p;base[#base+1]=p
   if not peak or p>peak then
    if dip then recovered=recovered+1 end
    peak=p;dip=false
   elseif p<=peak*.8 then dip=true
   elseif dip and p>=peak*.95 then recovered=recovered+1;peak=p;dip=false end
  end
 end
 local n=#days;table.sort(base)
 local falling=n>=3 and days[n]<days[n-1] and days[n-1]<days[n-2] and days[n]<=.9*days[n-2]
 return base,recovered,falling
end
