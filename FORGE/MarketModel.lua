local _,F=...
-- Native observations are separate from receipts, Auctionator prices and trade logs.
local floor,min,max=math.floor,math.min,math.max
local function clock() return F.safe(GetServerTime) or time() end
local function scope()
 local label=F.marketIdentity and F.marketIdentity() or "?"
 return label.." / "..(F.safe(GetRealmName) or "")
end
local live,previous={},{}
local lastScope,scopeAt,scopeValue
local function store()
 local t=F.tradeDB()
 local now=clock()
 if scopeAt~=now then scopeAt=now;scopeValue=scope() end
 local s=scopeValue
 if lastScope~=s then live={};previous={};lastScope=s end
 if not t.scout or t.scout.scope~=s then
  t.scout={scope=s,rounds={},daily={},demand={}}
 end
 return t.scout
end
F.scoutState=store
-- Initial candidate pool, not claims about current demand or prices.
local seedList={2770,2771,2772,2775,2776,3858,10620,2840,2841,3575,3859,3860,12359,
 2835,2836,2838,7912,12365,2589,2592,4306,4338,14047,2318,2319,4234,4304,8170,
 2447,765,2449,785,2450,2452,2453,3355,3356,3357,3818,3820,3821,8831,8838,8845,8846,
 13463,13464,13465,13466,13467,13468,10940,10978,11083,11137,11176,16204,10938,10939,
 17056,3824,2454,2455,2456,929,1710,3928,13446,13444,13452,13453,13454,13455}
local seeds={}
for _,id in ipairs(seedList) do seeds[id]=true end
F.scoutSeeds=seeds
function F.scoutSafeQuote(id)
 store()
 local r=live[id]
 if r and r.commodity and not r.own and clock()-r.at>=0 and clock()-r.at<=300 then return r.p end
end
function F.scoutInvalidatePrice(id,p,at)
 local r=live[id]
 if r and r.at<=at and r.p~=p then live[id]=nil end
end
function F.scoutExactQuote(id,b)
 if b.commodity and not b.partial and not b.unknown and b.levels[1] then
  live[id]={p=b.levels[1].p,at=b.at,commodity=true}
 else live[id]=nil end
end
function F.scoutObserve(rows,complete)
 local d=store()
 local now=clock()
 local prices={}
 if complete then live={} end
 for id,r in pairs(rows) do
  if type(r.p)=="number" and r.p>0 and not r.own and not r.ambiguous then
   live[id]={p=r.p,at=now,commodity=r.commodity}
   prices[id]=r.p
  else live[id]=nil end
 end
 if not complete or not next(prices) then return end
 -- Six recent captures at >=30 min intervals, plus seven distinct daily
 -- snapshots. A whole-market scan is stored once, not as thousands of series.
 if not d.rounds[1] or now-d.rounds[1].at>=1800 then
  table.insert(d.rounds,1,{at=now,prices=prices});d.rounds[7]=nil
 end
 local day=floor(now/86400)
 if not d.daily[1] or floor(d.daily[1].at/86400)~=day then
  table.insert(d.daily,1,{at=now,prices=prices});d.daily[8]=nil
 end
end
function F.scoutHistory(id)
 local d=store()
 local seen,out={},{}
 local now=clock()
 for _,group in ipairs({d.rounds,d.daily}) do
  for _,snap in ipairs(group) do
   local p=snap.prices[id]
   if p and not seen[snap.at] and now>=snap.at and now-snap.at<=14*86400 then
    out[#out+1]={snap.at,p,false};seen[snap.at]=true
   end
  end
 end
 table.sort(out,function(a,b) return a[1]>b[1] end)
 return out
end
function F.scoutReference(id)
 local prices,days,old,new={},{},nil,nil
 local now=clock()
 for _,v in ipairs(F.scoutHistory(id)) do
  if now-v[1]>=1800 then
   prices[#prices+1]=v[2];days[floor(v[1]/86400)]=true
   old=min(old or v[1],v[1]);new=max(new or v[1],v[1])
  end
 end
 table.sort(prices)
 local count=0;for _ in pairs(days) do count=count+1 end
 local n=#prices
 return n>0 and floor((prices[math.ceil(n/2)]+prices[floor(n/2)+1])/2) or nil,n,count,
  old and new-old or 0,n>0 and prices[math.ceil(n*.25)] or nil
end
-- Market demand has no authoritative sales tape. Only compare complete
-- commodity books, using stable, unique auction IDs with known expiry.
-- Disappearance can be a cancel. Flow is descriptive and never creates receipts.
function F.scoutDepth(id,b)
 local d=store()
 if not b.commodity or b.partial or b.unknown or (b.ownSupply or 0)>0 or b.lotIncomplete or not b.lots then previous[id]=nil;return end
 -- Reject duplicate or malformed lots rather than interpreting missing IDs as flow.
 for _,v in pairs(b.lots) do if not v then previous[id]=nil;return end end
 local now=b.at
 local before=previous[id];previous[id]={at=now,lots=b.lots,lowest=b.levels[1] and b.levels[1].p}
 if not before then return end
 local elapsed=now-before.at
 if elapsed<0 then return end
 if elapsed<120 then previous[id]=before;return end
 if elapsed>3*3600 then return end
 local total,events,weightedPrice,partialUnits,partialPoints,partialValue=0,0,0,0,0,0
 local reductions,added,vanished,nearAdded=0,0,0,0
 for key,v in pairs(before.lots) do
  local cur=b.lots[key]
  -- A malformed/duplicate ID is removed from the lot map with a false sentinel.
  if v and cur~=false and v.left>elapsed+120 then
   local n,w=0,0
   if cur and cur.p==v.p and cur.n<v.n and math.abs(cur.left-(v.left-elapsed))<=120 then n=v.n-cur.n;w=.75
   elseif not cur and before.lowest and v.p<=before.lowest*1.05 and
      (not b.levels[1] or b.levels[1].p>=v.p) then n=v.n;w=.20 end
   if not cur then vanished=vanished+v.n end
   if n>0 then
    local qty=n*w;total=total+qty;weightedPrice=weightedPrice+qty*v.p;events=events+1
    if w==.75 then
     reductions=reductions+n
     partialUnits=partialUnits+qty;partialPoints=partialPoints+1;partialValue=partialValue+qty*v.p
    end
   end
  end
 end
 -- New visible supply at or near the previous floor. It can include relists.
 for key,v in pairs(b.lots) do
  local old=before.lots[key]
  local n=not old and v.n or old.p==v.p and v.n>old.n and math.abs(v.left-(old.left-elapsed))<=120 and v.n-old.n or 0
  added=added+n
  if before.lowest and v.p<=before.lowest*1.05 then nearAdded=nearAdded+n end
 end
 local m=d.demand[id] or {units=0,hours=0,points=0,weight=0,value=0,intervals=0}
 local decay=m.at and .5^(max(0,now-m.at)/(2*86400)) or 1
 m.units=m.units*decay+total;m.hours=m.hours*decay+elapsed/3600
 m.points=m.points*decay+events;m.weight=m.weight*decay+total;m.value=m.value*decay+weightedPrice
 m.intervals=m.intervals*decay+1;m.at=now
 -- Legacy or disappearance-only evidence cannot certify a trial. Keep old
 -- observations, but require repeated partial consumption of stable lots.
 m.partialUnits=(m.partialUnits or 0)*decay+partialUnits
 m.partialPoints=(m.partialPoints or 0)*decay+partialPoints
 m.partialValue=(m.partialValue or 0)*decay+partialValue
 -- Start this evidence separately from pre-upgrade demand counters.
 local f=m.flow or {hours=0,intervals=0,reduced=0,added=0,near=0,vanished=0}
 f.hours=f.hours*decay+elapsed/3600;f.intervals=f.intervals*decay+1
 f.reduced=f.reduced*decay+reductions;f.added=f.added*decay+added
 f.near=f.near*decay+nearAdded;f.vanished=f.vanished*decay+vanished
 f.nearPoints=(f.nearPoints or 0)*decay+(nearAdded>0 and 1 or 0)
 m.flow=f
 d.demand[id]=m
 -- Bounded and aged. Only do the sweep when adding a new item.
 if not m.checked then
  m.checked=true
  local n,oldest,at=0,nil,nil
  for k,v in pairs(d.demand) do
   if now-v.at>14*86400 then d.demand[k]=nil
   else n=n+1;if k~=id and (not at or v.at<at) then oldest,at=k,v.at end end
  end
  if n>800 and oldest then d.demand[oldest]=nil;previous[oldest]=nil end
 end
end
function F.scoutDemand(id)
 local m=store().demand[id]
 if not m or clock()<m.at or clock()-m.at>2*86400 then return end
 local units=m.partialUnits or 0
 local points=m.partialPoints or 0
 local daily=24*units/(m.hours+8)
 local adequate=m.intervals>=2.7 and m.hours>=2 and points>=1.8 and daily>=1
 return daily,adequate,units>0 and floor((m.partialValue or 0)/units) or nil,m.hours,points
end
-- Rates summarize sampled intervals, not a market-wide sales tape.
function F.scoutFlow(id)
 local m=store().demand[id]
 if not m or not m.flow then return end
 local age=clock()-m.at
 if age<0 or age>2*86400 then return end
 local f=m.flow
 local ready=f.intervals>=2.7 and f.hours>=2
 local rate,adequate=F.scoutDemand(id)
 local pressure=ready and (f.nearPoints or 0)>=1.8 and f.near>=3 and f.near>=f.reduced*1.5
 return {hours=f.hours,intervals=f.intervals,age=age,ready=ready,rate=rate,adequate=adequate,
  reduced=f.reduced,added=f.added,near=f.near,vanished=f.vanished,pressure=not not pressure}
end
function F.scoutForgetLive()
 live={};previous={}
end
