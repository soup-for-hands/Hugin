local _,F=...
local ceil,floor=math.ceil,math.floor
local function sorted(t)
 local a={};for k in pairs(t) do a[#a+1]=k end;table.sort(a);return a
end
local function inc(t,k,n) t[k]=(t[k] or 0)+n end
local function copy(t)
 local a={}
 for k,v in pairs(t) do
  if type(v)=="table" then local b={};for j,n in pairs(v) do b[j]=n end;a[k]=b
  else a[k]=v end
 end
 return a
end
function F.tradeDB()
 local d=F.db
 d.trade15=d.trade15 or {queue={},targets={},budget=100,minROI=0}
 return d.trade15
end
-- Stabil identitet för lokal Desktop-historik. Äldre rader får ID vid första synk.
local migrated
function F.ensureLedger()
 local d=F.tradeDB()
 d.archive=d.archive or {epoch=tostring(F.safe(GetServerTime) or time()).."-"..math.random(100000,999999),serial=0,undone={}}
 local a=d.archive
 if migrated~=a then
  local function assign(r)
   if not r.uid then a.serial=a.serial+1;r.uid=a.serial end
  end
  local log=d.desk and d.desk.log or {}
  for _,rows in ipairs({log,d.receipts or {}}) do for _,r in ipairs(rows) do if type(r.uid)=="number" then a.serial=math.max(a.serial,r.uid) end end end
  for i=#log,1,-1 do assign(log[i]) end
  for _,r in ipairs(d.receipts or {}) do assign(r) end
  migrated=a
 end
 return a
end
function F.ledgerID()
 local a=F.ensureLedger();a.serial=a.serial+1;return a.serial
end
function F.queueCraft(r,n)
 if n>0 and F.learned(r)~=true then return end
 local q=F.tradeDB().queue
 local k=r[1]
 local v=math.min(999,(q[k] or 0)+n)
 q[k]=v>0 and v or nil
 return true
end
function F.tradeContext()
 local recipes,known,prices,counts={},{},{},{}
 for _,id in ipairs(F.myBooks()) do
  for _,r in ipairs(F.byProf[id]) do
   if F.learned(r)==true and r[6]>0 and next(r[8]) then
    known[#known+1]=r
    local bucket=recipes[r[5]] or {};recipes[r[5]]=bucket;bucket[#bucket+1]=r
   end
  end
 end
 local function price(id)
  if prices[id]==nil then prices[id]=F.quote(id) or false end
  return prices[id] or nil
 end
 local function count(id)
  if counts[id]==nil then counts[id]=F.count(id) or false end
  return counts[id] or nil
 end
 return {recipes=recipes,known=known,price=price,count=count,fee=F.db.options.fee}
end
-- Spend inventory once. Compare whole lots and carry surplus into later jobs.
-- A fork only mutates its own counters. No AH requests or actions are issued.
function F.tradePlan(ctx,jobs,hold,direct,drop)
 local s={bags={},spare={},ah={},vendor={},made={},steps={},cost=0,cash=0,raw=0,revenue=0,missing={}}
 local fee=100-ctx.fee
 local function net(v) return floor(v*fee/100) end
 local function consume(t,id,n)
  local take=math.min(t[id] or 0,n);t[id]=(t[id] or 0)-take;return n-take
 end
 local function better(a,b)
  if a.cost==nil then return false end
  if b.cost==nil then return true end
  return a.cost<b.cost or a.cost==b.cost and (a.cash or math.huge)<(b.cash or math.huge)
 end
 local function need(t,id,n,path,depth)
  n=consume(t.spare,id,n)
  if n==0 then return t end
  local have=ctx.count(id)
  local take=math.min(n,math.max(0,(have or 0)-(hold[id] or 0)-(t.bags[id] or 0)))
  local p=ctx.price(id)
  local vendor=not direct and F.vendor15[id]
  if not have then t.cash=nil;t.unknownBags=true end
  if take>0 then
   inc(t.bags,id,take);n=n-take
   local unit=p
   if vendor then unit=math.min(unit or math.huge,vendor[1]/vendor[2]) end
   t.cost=t.cost and unit and t.cost+ceil(unit*take)
   t.raw=t.raw and p and t.raw+net(p*take)
   if not unit then t.missing[id]=true end
  end
  if n==0 then return t end
  local best=copy(t)
  inc(best.ah,id,n)
  if not p then best.missing[id]=true end
  best.cash=best.cash and p and best.cash+n*p
  best.cost=best.cost and p and best.cost+n*p
  if vendor then
   local lots=ceil(n/vendor[2]);local cost=lots*vendor[1]
   local extra=n%vendor[2]
   local single=0
   if extra>0 and p and p*extra<vendor[1] then
    lots=lots-1;single=extra;cost=lots*vendor[1]+p*extra
   end
   if lots>0 and (not p or cost<=n*p) then
    best=copy(t);inc(best.vendor,id,lots*vendor[2]);inc(best.spare,id,lots*vendor[2]+single-n)
    if single>0 then inc(best.ah,id,single) end
    best.cash=best.cash and best.cash+cost;best.cost=best.cost and best.cost+cost
   end
  end
  if not direct and depth<5 and not path[id] and ctx.recipes[id] then
   path[id]=true
   for _,r in ipairs(ctx.recipes[id]) do
    local k=ceil(n/r[6]);local a=copy(t)
    for _,m in ipairs(sorted(r[8])) do
     if path[m] then a.cost=nil;break end
     a=need(a,m,k*r[8][m],path,depth+1)
    end
    if better(a,best) then
     inc(a.spare,id,k*r[6]-n);inc(a.made,r[1],k)
     a.steps[#a.steps+1]={r=r,n=k};best=a
    end
   end
   path[id]=nil
  end
  return best
 end
 for _,job in ipairs(jobs) do
  local r,n=job.r,job.n
  for _,m in ipairs(sorted(r[8])) do s=need(s,m,n*r[8][m],{[r[5]]=true},1) end
  local p=ctx.price(r[5])
  if F.bound15[r[5]] then p=nil;s.bound=true end
  if p and drop then p=floor(p*(100-drop)/100) end
  s.revenue=s.revenue and p and net(p*r[6]*n)
  s.steps[#s.steps+1]={r=r,n=n,final=true}
 end
 s.net=s.revenue and s.cost and s.revenue-s.cost
 s.roi=s.net and s.cost>0 and floor(100*s.net/s.cost) or nil
 s.edge=s.revenue and s.cash and s.raw and s.revenue-s.cash-s.raw
 if #jobs==1 and s.cost then s.floor=ceil(s.cost*100/(fee*jobs[1].n*jobs[1].r[6])) end
 return s
end
function F.tradeQueue(ctx)
 local q=F.tradeDB().queue
 local jobs,hold={},{}
 for id,n in pairs(F.db.plan and F.db.plan.hold or {}) do hold[id]=n end
 local unknown=false
 for _,k in ipairs(sorted(q)) do
  local r=F.bySpell[k]
  if r then
   jobs[#jobs+1]={r=r,n=q[k]}
   if F.learned(r)~=true then unknown=true end
  else unknown=true end
 end
 local s=F.tradePlan(ctx,jobs,hold)
 s.jobs=jobs;s.unverified=unknown
 for id,n in pairs(s.bags) do inc(hold,id,n) end
 s.hold=hold
 return s
end
function F.tradeBoard(ctx,prof,n,mode,order,drop)
 local d=F.tradeDB()
 local queue=F.tradeQueue(ctx)
 local budget=math.max(0,floor(F.spendable()*d.budget/100)-(queue.cash or 0))
 local rows={}
 local history=mode=="Proven" and F.sales(30)
 for _,r in ipairs(ctx.known) do
  if (not prof or prof==r[2]) and not F.bound15[r[5]] then
   local s=F.tradePlan(ctx,{{r=r,n=n}},queue.hold,false,drop)
   s.r=r;s.n=n
   if history then
    local a=history[r[7]]
    if not a then
     local name=F.safe(C_Item and C_Item.GetItemInfo or GetItemInfo,r[5])
     a=history[name]
    end
    if a and #a.prices>=3 and a.week>0 and s.net then
     local diff=math.max(0,s.revenue-a.median*r[6]*n)
     s.sold=a.week;s.revenue=s.revenue-diff;s.net=s.net-diff
     s.edge=s.edge and s.edge-diff
     s.roi=s.cost>0 and math.floor(100*s.net/s.cost) or nil
    end
   end
   local good=not s.unknownBags and s.net and s.net>0 and s.roi and s.roi>=d.minROI and (not s.edge or s.edge>0)
   if mode=="All learned" or good and (mode=="Profit" or mode=="Proven" and s.sold or mode=="In bags" and s.cash==0 or mode=="Budget" and queue.cash and not queue.unverified and s.cash and s.cash<=budget) then rows[#rows+1]=s end
  end
 end
 table.sort(rows,function(a,b)
  local x,y=a[order] or -math.huge,b[order] or -math.huge
  if x==y then return a.r[1]<b.r[1] end
  return x>y
 end)
 return rows,budget
end
function F.watchSignals()
 local rows={}
 local d=F.tradeDB()
 for id,name in pairs(F.db.watch or {}) do
  local p=F.quote(id)
  local samples={}
  for _,v in ipairs(F.db.prices[id] or {}) do samples[#samples+1]=v.value end
  table.sort(samples)
  local n=#samples
  local median=n>=3 and floor((samples[ceil(n/2)]+samples[floor(n/2)+1])/2) or nil
  local target=d.targets[id]
  local ref=target or median
  local hit=p and ref and p<=(target or .8*median) or false
  rows[#rows+1]={id=id,name=name,price=p,target=target,median=median,hit=hit,ratio=p and ref and p/ref or math.huge}
 end
 table.sort(rows,function(a,b) if a.hit~=b.hit then return a.hit end;if a.ratio~=b.ratio then return a.ratio<b.ratio end;return a.id<b.id end)
 return rows
end
-- Change one input price at a time. Other quotes and output quantities stay fixed.
function F.buyLimit(plan,row,roi)
 if row.source~="AH" or not row.cost or not plan.net or plan.unverified or plan.unknownBags then return end
 local room=floor(plan.revenue*100/(100+roi))-plan.cost
 if plan.edge then room=math.min(room,plan.edge) end
 return math.max(0,floor((row.cost+room)/row.n))
end
function F.orders(ctx,s,tab)
 local a={}
 local function add(id,n,source,v)
  a[#a+1]={id=id,n=n,name=F.materials[id] or F.safe(C_Item and C_Item.GetItemInfo or GetItemInfo,id) or ("Item "..id),source=source,cost=v}
 end
 if tab=="Steps" then
  for _,v in ipairs(s.steps) do a[#a+1]={id=v.r[5],r=v.r,n=v.n,name=v.r[7],source=F.prof[v.r[2]],qty=v.n*v.r[6],final=v.final} end
 else
  for _,id in ipairs(sorted(s.ah)) do local p=ctx.price(id);add(id,s.ah[id],"AH",p and s.ah[id]*p) end
  for _,id in ipairs(sorted(s.vendor)) do local v=F.vendor15[id];add(id,s.vendor[id],"Vendor",v[1]*s.vendor[id]/v[2]) end
  if tab=="Inputs" then
   for _,id in ipairs(sorted(s.bags)) do local p=ctx.price(id);add(id,s.bags[id],"Bags",p and p*s.bags[id]) end
  end
 end
 return a
end
function F.searchAuction(rows)
 if F.nativeAvailable and F.nativeAvailable() then
  return F.nativeCheck(rows) or "Open the auction house first."
 end
 local api=Auctionator and Auctionator.API and Auctionator.API.v1
 if not api or type(api.MultiSearch)~="function" then return "Auctionator search unavailable. Use the list manually." end
 if InCombatLockdown() then return "Wait until combat ends." end
 local f=AuctionHouseFrame or AuctionFrame
 if not f or not F.safe(f.IsShown,f) then return "Open the auction house first." end
 local terms={}
 for _,v in ipairs(rows) do
  if v.source=="AH" then
   local name=F.safe(C_Item and C_Item.GetItemInfo or GetItemInfo,v.id) or v.name
   if name and not name:match("^Item %d+$") then terms[#terms+1]=name end
  end
 end
 if #terms==0 then return "No items available to check yet." end
 local ok,result=pcall(api.MultiSearch,"FORGE",terms)
 if ok and result~=false then return "Search sent. Check quantities and prices in the AH." end
 return "Search unavailable. Try the Auctionator Shopping tab."
end
F.tradePages={Inventory=true,Radar=true,Markets=true,CraftFilters=true,Portfolio=true,Ledger=true,Scanner=true,Accumulate=true,Raids=true,Terminal=true,Depth=true,Timing=true,Restock=true,Hourly=true,Sales=true,Target=true,Profit=true,Shopping=true,Queue=true,Steps=true,Deals=true,Sourcing=true,History=true}
function F.parseTarget(raw)
 local s=raw:lower():gsub("%s+","")
 local total=tonumber(s:match("^%d+$"))
 if not total then
  total=0
  for _,u in ipairs({{"g",10000},{"s",100},{"c",1}}) do
   local n,rest=s:match("^(%d+)"..u[1].."(.*)$")
   if n then total=total+tonumber(n)*u[2];s=rest end
  end
  if s~="" then return end
 end
 if total>0 and total<2147483648 then return total end
end
