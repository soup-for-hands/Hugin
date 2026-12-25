local _,F=...
-- Compare equal-sized batches of learned recipes. Replan at yellow.
function F.levelPlan(prof,skill,target,cap)
 local p={skill=skill,target=math.min(target,cap or target),unpriced=0}
 if p.target<=skill then p.capped=true;return p end
 local orange,yellow={},{}
 local limit=p.target
 for _,r in ipairs(F.byProf[prof] or {}) do
  if r[4] and r[4]>skill and r[3] and r[3]<r[4] and F.learned(r) then
   if r[3]>skill then
    orange[#orange+1]=r
    limit=math.min(limit,r[3])
   else yellow[#yellow+1]=r end
  end
 end
 p.uncertain=#orange==0
 p.n=p.uncertain and 1 or math.min(limit,p.target)-skill
 p.stop=skill+p.n
 local prices,counts={},{}
 local function price(id)
  if prices[id]==nil then prices[id]=F.quote(id) or false end
  return prices[id] or nil
 end
 local function better(a,b,key)
  if a[key]==nil then return false end
  if not b or a[key]~=b[key] then return not b or a[key]<b[key] end
  return (a.cost or math.huge)<(b.cost or math.huge)
 end
 local options={}
 for _,r in ipairs(p.uncertain and yellow or orange) do
  if p.uncertain or r[3]>=p.stop then
   local a={r=r,cost=0,buy=0,keep={}}
   for id,k in pairs(r[8]) do
    if counts[id]==nil then counts[id]=F.count(id) or false end
    local have=counts[id]
    local need=k*p.n
    local v=price(id)
    if have and have>0 then a.keep[#a.keep+1]=math.min(have,need).." "..(F.materials[id] or id) end
    if not v then a.cost=nil elseif a.cost then a.cost=a.cost+need*v end
    if not have or (have<need and not v) then a.buy=nil
    elseif a.buy and need>have then a.buy=a.buy+(need-have)*v end
   end
   table.sort(a.keep)
   if not F.bound15[r[5]] then a.net=F.margin(a.cost,price(r[5]),r[6]*p.n,F.db.options.fee) end
   if not a.cost then p.unpriced=p.unpriced+1 end
   if better(a,p.value,"cost") then p.value=a end
   if better(a,p.cash,"buy") then p.cash=a end
   if a.net and (not p.sale or a.net>p.sale.net) then p.sale=a end
   options[#options+1]=a
  end
 end
 p.first=p.cash or p.value or options[1]
 return p
end

-- Project only through orange thresholds. Re-evaluate the marginal cost
-- of each point against the remaining bag stock; earlier outputs can feed
-- later steps. No artificial success probabilities for yellow/green crafts.
function F.skillRoute(prof,skill,target,mode)
 local t={start=skill,stop=skill,target=target,steps={},hold={},cost=0,cash=0,skip=0}
 local candidates,values,stock={},{},{}
 for _,r in ipairs(F.byProf[prof] or {}) do
  if r[3] and r[3]>skill and r[4] and r[4]>r[3] and r[6]>0 and next(r[8]) and F.learned(r)==true then
   local cost,readable=0,true
   for id,n in pairs(r[8]) do
    if values[id]==nil then values[id]=F.quote(id) or false;stock[id]=F.count(id) or false end
    if not stock[id] then readable=false;break end
    cost=cost and values[id] and cost+n*values[id] or nil
   end
   local sell=not F.bound15[r[5]] and F.quote(r[5])
   if readable and (cost or mode=="cash") and (mode~="sale" or sell) then
    candidates[#candidates+1]={r=r,cost=cost,net=F.margin(cost,sell,r[6],F.db.options.fee)}
   else t.skip=t.skip+1 end
  end
 end
 local function project(mode,stock)
 local t={start=skill,stop=skill,target=target,steps={},hold={},cost=0,cash=0,skip=t.skip}
 local produced={}
 for point=skill+1,math.min(300,target) do
  local win,best,cash
  for _,a in ipairs(candidates) do
   local r=a.r
   if r[3]>=point and (mode=="cash" or a.cost) then
    local buy=0
    for id,n in pairs(r[8]) do
     local missing=n-stock[id]-(produced[id] or 0)
     if missing>0 then
      if not values[id] then buy=nil;break end
      buy=buy+missing*values[id]
     end
    end
    local key=mode=="sale" and -a.net or mode=="value" and a.cost or buy
    local cost=a.cost or math.huge
    local other=win and (win.cost or math.huge)
    if key and (not win or key<best or key==best and (cost<other or cost==other and r[1]<win.r[1])) then
     win,best,cash=a,key,buy
    end
   end
  end
  if not win then break end
  local r=win.r
  local step=t.steps[#t.steps]
  if not step or step.r~=r then step={r=r,n=0,from=point-1,cash=0};t.steps[#t.steps+1]=step end
  step.n=step.n+1;step.cash=step.cash+cash;t.cash=t.cash+cash;t.stop=point
  for id,n in pairs(r[8]) do
   local used=math.min(n,produced[id] or 0)
   produced[id]=(produced[id] or 0)-used
   local need=n-used
   if need>0 then
    t.hold[id]=(t.hold[id] or 0)+need
    t.cost=t.cost and values[id] and t.cost+need*values[id] or nil
    stock[id]=math.max(0,stock[id]-need)
   end
  end
  produced[r[5]]=(produced[r[5]] or 0)+r[6]
 end
 return t
 end
 local function clone()
  local s={};for id,n in pairs(stock) do s[id]=n end
  return s
 end
 local a=project(mode,clone())
 if mode=="sale" then return a end
 local b=project(mode=="value" and "cash" or "value",stock)
 local key=mode=="value" and "cost" or "cash"
 if b.stop>a.stop or b.stop==a.stop and (b[key]<a[key] or b[key]==a[key] and #b.steps<#a.steps) then return b end
 return a
end

-- Save the chosen sequence. Later price changes must not silently switch
-- recipes. A partial route ends at stop, sometimes short of the goal.
function F.reserveRoute(t,book,goal,mode)
 local p={id=t.steps[1].r[5],hold=t.hold,rev=F.pack.revision,route=book,goal=goal,mode=mode,
  label=F.prof[book].."   "..t.start.." to "..t.stop,at=t.start,stop=t.stop,steps={}}
 for _,step in ipairs(t.steps) do
  p.steps[#p.steps+1]={spell=step.r[1],from=step.from,n=step.n}
 end
 F.finishedRoute=nil
 return p
end
function F.updateRoute(ranks)
 local p=F.db.plan
 if not p or not p.route or p.rev~=F.pack.revision then return end
 local name=F.prof[p.route]
 local rank=ranks[name] and ranks[name][1]
 local stop=p.stop or p.goal
 if not rank or not stop or rank<1 or rank>300 or rank<=(p.at or 0) then return end
 if rank>=stop then
  F.finishedRoute={name=name,stop=stop,book=p.route,goal=p.goal,mode=p.mode}
  F.db.plan=nil
 elseif p.steps and p.at then
  local hold,output,first,points={},{},nil,0
  for _,step in ipairs(p.steps) do
   local r=F.bySpell[step.spell]
   if not r or r[2]~=p.route then return end
   local n=step.from+step.n-math.max(rank,step.from)
   if n>0 then
    first=first or r[5];points=points+n
    for id,amount in pairs(r[8]) do
     local need=n*amount
     local used=math.min(need,output[id] or 0)
     output[id]=(output[id] or 0)-used
     if need>used then hold[id]=(hold[id] or 0)+need-used end
    end
    output[r[5]]=(output[r[5]] or 0)+r[6]*n
   end
  end
  if not first or points~=stop-rank then return end
  p.hold=hold;p.id=first;p.at=rank;p.label=name.."   "..rank.." to "..stop
 else return end
 F.invalidateTrade(true)
end
