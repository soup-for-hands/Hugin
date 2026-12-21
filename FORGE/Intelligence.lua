local _,F=...
local safe=F.safe
local byId={}
for _,q in ipairs(F.quests) do byId[q[2]]=q end
-- Keep completed history distinct from a finished objective still in the log.
local function indexOf(id)
 local c=C_QuestLog or {}
 local n=safe(c.GetLogIndexForQuestID or GetQuestLogIndexByID,id)
 if n and n>0 then return n end
end
local function readState(id)
 local c=C_QuestLog or {}
 if safe(c.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted,id) then return "Complete" end
 local active=safe(c.IsOnQuest,id)
 if active or active==nil and indexOf(id) then
  if safe(c.IsFailed,id) then return "Failed" end
  if safe(c.IsComplete,id) or safe(ReadyForTurnIn,id) then return "Turn in" end
  return "In log"
 end
end
-- Per-draw quest reads. The sorted lists can be reused briefly between
-- unrelated redraws, e.g. XP, money or durability updates.
local memo
function F.dropContext() memo=nil end
function F.beginView()
 local t=GetTime()
 local zone,level=GetZoneText(),UnitLevel("player")
 local db=F.db
 if not memo or memo.db~=db or t-memo.t>=3 or memo.zone~=zone or memo.level~=level or
    memo.pin~=db.pin12 or memo.focus~=db.focus14 or memo.spec~=db.gearProfile then
  memo={db=db,t=t,zone=zone,level=level,pin=db.pin12,focus=db.focus14,spec=db.gearProfile,picks={}}
 end
 F.view20={states={},runs={},memo=memo}
end
function F.qstate(id)
 local view=F.view20
 if not view then return readState(id) end
 if view.states[id]==nil then view.states[id]=readState(id) or false end
 return view.states[id] or nil
end
function F.status(q)
 local state=F.qstate(q[2])
 if state then return state end
 if q[4] and UnitLevel("player")<q[4] then return "Level "..q[4] end
 if #F.missingSteps(q[2])>0 then return "Check chain" end
 return "Check pickup"
end
function F.objectives(id)
 local result={}
 local function add(text,done)
  if type(text)=="string" and text~="" then result[#result+1]={text=text,done=done==true or done==1} end
 end
 local c=C_QuestLog or {}
 local rows=safe(c.GetQuestObjectives,id)
 if type(rows)=="table" then
  for _,o in ipairs(rows) do add(o.text,o.finished) end
 end
 if #result==0 then
  local i=indexOf(id)
  if i then
   for j=1,(safe(GetNumQuestLeaderBoards,i) or 0) do
    local text,_,done=safe(GetQuestLogLeaderBoard,j,i);add(text,done)
   end
  end
 end
 return result
end
local rank={["Turn in"]=1,Failed=2,["In log"]=3,["Check pickup"]=4,["Check chain"]=5,Complete=7}
function F.turnIn(id)
 local n=F.routes[id]
 local dest=n and n[9][1]
 if not dest then return "Check your quest log for the turn-in location." end
 local p=dest[2]
 local where=p and string.format("  ·  %s  %.1f, %.1f",p[4],100*p[2],100*p[3]) or ""
 return dest[1]..where..(#n[9]>1 and "  + "..(#n[9]-1).." more" or ""),p
end
function F.questHint(q,state)
 if state=="Turn in" then return F.turnIn(q[2]) end
 if state=="Failed" then return "Failed. Check the quest log before retrying." end
 if state=="Complete" then return "Already handed in." end
 if state=="In log" then
  for _,v in ipairs(F.objectives(q[2])) do if not v.done then return v.text end end
  return "Check the quest log for remaining objectives."
 end
 if state=="Check chain" then
  local id=F.firstStep(q[2])
  if id==q[2] then return "Check requirements and alternative paths" end
  local n=F.routes[id]
  if F.stepState(id)=="Turn in" then return "Turn in  ·  "..n[1].."  ·  "..F.turnIn(id) end
  if F.stepState(id)=="In log" then return "Continue  ·  "..n[1] end
  return "First: "..n[1].."  ·  "..n[3].."  ·  "..n[4],byId[id],id
 end
 local n=F.routes[q[2]];return n[3].."  "..n[4]
end
function F.questList(d,mode,hide)
 local m=F.view20 and not d and mode=="Log" and F.view20.memo
 if m and m.log then return m.log,m.counts end
 local list={}
 local counts={active=0,ready=0,pickup=0,chain=0,failed=0}
 for _,q in ipairs(d and d.quests or F.quests) do
  if (d or byId[q[2]]==q) and F.relevant(q) then
   local st=F.status(q)
   local r=rank[st] or 6
   if r<=3 then counts.active=counts.active+1 end
   if r==1 then counts.ready=counts.ready+1 elseif r==2 then counts.failed=counts.failed+1
   elseif r==4 then counts.pickup=counts.pickup+1 elseif r==5 then counts.chain=counts.chain+1 end
   if (not hide or r~=7) and (mode=="Log" and r<=3 or mode=="Pickup" and r==4 or mode=="Chains" and r==5 or not mode or mode=="All") then
    list[#list+1]={q=q,state=st,rank=r,focus=F.db.focus14==q[2] and r~=7}
   end
  end
 end
 table.sort(list,function(a,b)
  if a.focus~=b.focus then return a.focus end
  if a.rank~=b.rank then return a.rank<b.rank end
  if a.q[1]~=b.q[1] then return a.q[1]<b.q[1] end
  return a.q[2]<b.q[2]
 end)
 if m then m.log,m.counts=list,counts end
 return list,counts
end

-- Cache the equipment comparison only. Re-evaluate log, bags and pins on display.
local cache
function F.invalidateRuns() cache=nil;F.dropContext() end
local function runIndex()
 local spec=F.upSpec()
 local level=UnitLevel("player")
 if not cache or cache.db~=F.db or cache.level~=level or cache.spec~=spec then
  local data=F.gearIndex(1,true)
  cache={db=F.db,level=level,spec=spec,runs={}}
  for _,run in ipairs(data.runs or {}) do cache.runs[run.code]=run.list end
 end
 return cache.runs
end
-- Match distinct slots to drops and mutually exclusive quest choices.
-- A reward already ready for pickup does not justify another trip.
function F.runSlots(rows)
 local edges,assigned={},{}
 for _,v in ipairs(rows) do
  local s=v.src
  local key=s.choice and "q"..s.qid or "i"..v.item.id
  edges[key]=edges[key] or {}
  edges[key][v.item.slot]=true
 end
 local function take(key,visited)
  for slot in pairs(edges[key]) do
   if not visited[slot] then
    visited[slot]=true
    if not assigned[slot] or take(assigned[slot],visited) then
     assigned[slot]=key;return true
    end
   end
  end
 end
 local count=0
 for key in pairs(edges) do if take(key,{}) then count=count+1 end end
 return count
end
function F.runInfo(d)
 if F.view20 and F.view20.runs[d] then return F.view20.runs[d] end
 local list,c=F.questList(d,nil,true)
 local out={d=d,quests=list,c=c,items={},ids={},loot={},rewards={},tracked=0,review=0}
 local states={}
 for _,v in ipairs(list) do states[v.q[2]]=v.state end
 for _,it in ipairs(runIndex()[d[1]] or {}) do
  if not F.db.hidden[it.id] and (F.count(it.id) or 0)==0 then
   local best
   for _,s in ipairs(it.sources) do
    if s.code==d[1] and s.level<=UnitLevel("player") then
     local state=states[s.qid]
     if s.quest then
      if state then out.rewards[s.qid]=out.rewards[s.qid] or {};out.rewards[s.qid][it.id]=it end
      if not best and (state=="In log" or state=="Check pickup") then best=s end
     elseif s.gear then
      out.loot[it.id]=it;best=best or s
      if best.quest then best=s end
     end
    end
   end
   if best then
    out.ids[it.id]=true
    if F.db.trackedGear[it.id] then out.tracked=out.tracked+1 end
    if it.review then out.review=out.review+1 end
    out.items[#out.items+1]={item=it,src=best}
   end
  end
 end
 if F.view20 then F.view20.runs[d]=out end
 out.slots=F.runSlots(out.items)
 table.sort(out.items,function(x,y)
  local a,b=x.item,y.item
  local at,bt=not not F.db.trackedGear[a.id],not not F.db.trackedGear[b.id]
  if at~=bt then return at end
  if a.breaks~=b.breaks then return not a.breaks end
  if (a.gain or 0)~=(b.gain or 0) then return (a.gain or 0)>(b.gain or 0) end
  return a.id<b.id
 end)
 return out
end

function F.preparation(run)
 local rows,seen={},{}
 local zone=GetZoneText()
 for _,v in ipairs(run.quests) do
  if v.rank==4 or v.rank==5 or v.rank==1 or v.rank==2 then
   local q=v.q
   local id=v.rank==5 and F.firstStep(q[2]) or q[2]
   local state=F.stepState(id)
   local n=F.routes[id]
   if n and not seen[id] and (state=="Check pickup" or state=="Turn in" or state=="In log" or state=="Failed") then
    seen[id]=true
    local point=n[5]
    local where=n[3].."  ·  "..n[4]
    if state=="Turn in" then where,point=F.turnIn(id)
    elseif state=="In log" or state=="Failed" then
     where=state=="Failed" and "Check the quest log before retrying." or "Continue the prerequisite in your log."
     point=nil
     if state=="In log" then
      for _,o in ipairs(F.objectives(id)) do if not o.done then where=o.text;break end end
     end
    end
    local here=point and point[4]==zone or false
    local order=({["Turn in"]=1,Failed=2,["Check pickup"]=3,["In log"]=4})[state]
    local label=state=="Check pickup" and (id~=q[2] and "Start chain" or "Check pickup") or state
    rows[#rows+1]={id=id,q=q,here=here,state=state,where=where,point=point,order=order,focus=v.focus,
     title=label.."  ·  "..n[1]}
   end
  end
 end
 table.sort(rows,function(a,b)
  if a.focus~=b.focus then return a.focus end
  if a.here~=b.here then return a.here end
  if a.order~=b.order then return a.order<b.order end
  return a.id<b.id
 end)
 return rows
end
function F.focusQuest()
 local q=byId[F.db.focus14]
 if q and F.relevant(q) then
  local state=F.status(q)
  if state~="Complete" then return q,state end
 end
end
-- Keep a chosen quest first. Otherwise show a useful hand-in, objective,
-- recoverable failure, pickup or eligible prerequisite, in that order.
function F.runAction(run)
 local best,score
 for _,v in ipairs(run.quests) do
  local s=v.focus and 0 or ({1,3,2,4,5})[v.rank]
  if s==5 then
   local id=F.firstStep(v.q[2])
   local st=F.stepState(id)
   if id==v.q[2] or st=="Restricted" or st:find("^Level") then s=nil end
  end
  if s and (not score or s<score) then best=v;score=s end
 end
 return best
end

-- Shared decision order. Compare runs, the dashboard and quick actions use
-- the same facts. Level ranges gate automatic suggestions, never browsing.
function F.runCandidate(d,r,level)
 local active=math.max(0,r.c.active-r.c.ready-r.c.failed)
 local pin=F.db.pin12==d[1]
 local focus=false
 for _,v in ipairs(r.quests) do
  if v.focus and v.rank>=3 and v.rank<=5 then focus=true end
 end
 local nearby=false
 for _,point in ipairs(F.entryPoints(d)) do
  if point[4]==GetZoneText() then nearby=true end
 end
 local inRange=level>=d[3] and level<=d[4]
 local reliable={}
 for _,v in ipairs(r.items) do
  if not v.item.review then reliable[#reliable+1]=v end
 end
 local certain=F.runSlots(reliable)
 local useful=inRange and (active>0 or r.tracked>0 or certain>0 or r.c.pickup>0 or r.slots>0)
 local why={}
 if focus then why[#why+1]="Focused quest" elseif pin then why[#why+1]="Pinned" end
 if nearby then why[#why+1]="Entrance in this zone" end
 if r.tracked>0 then why[#why+1]=r.tracked.." tracked" end
 if active>0 then why[#why+1]=active.." active" end
 if r.slots>0 then why[#why+1]=r.slots.." possible slots" end
 if r.c.pickup>0 then why[#why+1]=r.c.pickup.." to check" end
 if r.review>0 then why[#why+1]="Check effects" end
 if #why==0 then why[1]="No current objectives or known upgrades" end
 return {d=d,run=r,slots=r.slots,tracked=r.tracked,active=active,pickup=r.c.pickup,
  focus=focus and 1 or 0,pin=pin and 1 or 0,nearby=nearby and 1 or 0,plain=certain,
  fit=useful and 1 or 0,reason=table.concat(why,"  ·  "),inRange=inRange}
end
function F.runPicks(sort)
 local m=F.view20 and F.view20.memo
 if m and m.picks[sort or "fit"] then return m.picks[sort or "fit"] end
 local level=UnitLevel("player")
 local list={}
 local runs=runIndex()
 local tracked=next(F.db.trackedGear or {})
 for _,d in ipairs(F.instances) do
  local consider=level>=d[3] and level<=d[4] or F.db.pin12==d[1]
  if not consider and tracked then
   for _,it in ipairs(runs[d[1]] or {}) do
    if F.db.trackedGear[it.id] then consider=true;break end
   end
  end
  if not consider then
   for _,q in ipairs(d.quests) do
    local st=F.qstate(q[2])
    if st and st~="Complete" then consider=true;break end
   end
  end
  if consider then
   local r=F.runInfo(d)
   if level>=d[3] and level<=d[4] or r.tracked>0 or r.c.active>0 or F.db.pin12==d[1] then
    list[#list+1]=F.runCandidate(d,r,level)
   end
  end
 end
 local order={"fit","focus","pin","tracked","active","nearby","plain","slots","pickup"}
 if sort and sort~="fit" then table.insert(order,1,sort) end
 table.sort(list,function(a,b)
  for _,k in ipairs(order) do if a[k]~=b[k] then return a[k]>b[k] end end
  return a.d[2]<b.d[2]
 end)
 if m then m.picks[sort or "fit"]=list end
 return list
end

-- Local mapping from the same Ayk quest snapshot as Pack.lua. Spire
-- shares one map across both wings and requires an explicit selection.
local maps={[389]="RFC",[3065]="HOT",[2999]="ROL",[43]="WC",[36]="DM",[33]="SFK",
 [48]="BFD",[34]="STOCKS",[2998]="EXC",[2959]="DAL",[90]="GNOMER",[47]="RFK",
 [189]="SM",[2970]="DROWNED",[129]="RFD",[3039]="KROLDOK",[70]="ULDA",[209]="ZF",
 [349]="MARA",[2994]="ALCAZ",[109]="ST",[230]="BRD",[429]="DIREM",[2974]="BLACKMAW",
 [289]="SCHOLO",[329]="STRAT",[3001]="SHAPER"}
function F.insideRun()
 local inside,kind=F.safe(IsInInstance)
 if not inside or kind~="party" or not GetInstanceInfo then return end
 local ok,name,instanceType,_,_,_,_,_,id=pcall(GetInstanceInfo)
 if not ok or instanceType~="party" then return end
 if maps[id] then return F.byCode[maps[id]] end
 for _,d in ipairs(F.instances) do if d[2]==name then return d end end
 if id==229 and (F.db.pin12=="LBRS" or F.db.pin12=="UBRS") then return F.byCode[F.db.pin12] end
end
function F.insideAdvice(d,add)
 local run=F.runInfo(d)
 for _,v in ipairs(run.quests) do
  if v.rank<=3 then
   local hint=F.questHint(v.q,v.state)
   local summary=v.state=="In log" and string.len(hint)<45 and hint or v.state
   add(v.focus and 128 or v.rank==3 and 120 or v.rank==2 and 113 or 97,"Quest",summary.."  ·  "..v.q[3],d[2].."  ·  "..hint,v.q)
  end
 end
 for _,entry in ipairs(run.items) do
  local it,s=entry.item,entry.src
  if s.gear and F.db.trackedGear[it.id] then
   add(111,"Drop",it.f[2].."  ·  "..s.title,"Tracked drop in "..d[2]..". Open its comparison. Drop chance unknown.",s.gear)
  end
 end
 add(60,"Run",d[2].."  ·  Run planner",run.c.active.." in log  ·  "..run.slots.." possible upgrade slots.",d[1],1)
end

-- Dismissing a row is local to this session and this specific state.
local skipped,muted={},{}
function F.skipTip(v)
 skipped[v.signature]=true
 if v.token then muted[v.token]=true end
end
function F.noticeMuted(token) return muted[token] end
function F.hasSkipped() return next(skipped)~=nil end
function F.restoreTips() skipped={};muted={} end

-- Shared character checks. A token identifies a change worth interrupting
-- for, while a signature identifies the exact text skipped on the panel.
function F.conditionTips(add)
 local dur,free,_,broken,slot=F.readiness()
 local percent=tonumber(dur:match("%d+"))
 if broken>0 then
  add(150,"Supplies",broken==1 and (slot and "Repair needed  ·  "..slot.." broken" or "One equipped item is broken") or broken.." equipped items are broken",
   "Visit a repair vendor. Overall durability is "..dur..", but broken gear needs attention.",nil,nil,"broken",true)
 elseif percent and percent<35 then
  add(110,"Supplies","Repair before leaving  ·  "..dur,"Visit a repair vendor before your next run.",nil,nil,"repair",true)
 end
 if tonumber(free) and tonumber(free)<=2 then
  local urgent=tonumber(free)<=1
  add(urgent and 132 or 96,"Supplies","Make bag space  ·  "..free.." free","General bags only. Check reservations before clearing materials.",nil,nil,urgent and "bags" or "space",urgent)
 end
end
function F.inventoryTips(add)
 local level=UnitLevel("player")
 local crate=F.readyCrate()
 if crate then
  add(77,"Crate","Ready to fill  ·  "..crate[1],"You have a full bundle after reservations. Check its value before using it.",crate,nil,"crate/"..crate[4])
 end
 local tracked={}
 for id,on in pairs(F.db.trackedGear or {}) do
  local f=F.gearFacts[id]
  if on and f and f[4]<=level and (F.count(id) or 0)>0 and F.safe(C_PlayerInfo and C_PlayerInfo.CanUseItem,id)~=false then
   tracked[#tracked+1]=id
  end
 end
 if #tracked>0 then
  local worn={}
  for slot=1,18 do local i=F.safe(GetInventoryItemID,"player",slot);if i then worn[i]=true end end
  table.sort(tracked)
  for _,id in ipairs(tracked) do
   if not worn[id] then
    add(93,"BagGear","In bags  ·  "..F.gearFacts[id][2],"You tracked this item. Compare it with your current equipment.",id,nil,"gear/"..id)
    break
   end
  end
 end
 local p=F.db.plan
 if p and p.rev==F.pack.revision and p.hold and next(p.hold) then
  for id,n in pairs(p.hold) do if (F.count(id) or -1)<n then return end end
  add(83,"Supplies","Ready  ·  "..(p.label or "Reserved materials"),"All reserved materials are in your bags. Check the planned quantity.","Supplies",nil,"batch/"..tostring(p.spell or p.label))
 end
end
function F.skillTips(ranks,add)
 for _,t in ipairs(F.tips(ranks,true)) do
  if t[2]~="Supplies" then
   local skill=ranks[t[2]]
   local why=skill and t[2].."  "..skill[1].." / "..(skill[2] or "?") or t[2]
   local capped=skill and skill[2] and skill[2]>0 and skill[1]>=skill[2]
   add(capped and 95 or t[3] and 52 or 73,"Skill",t[1],why.."  ·  Open the guide for this step.",t[2],t[3],
    "skill/"..t[2].."/"..tostring(t[3] or (capped and skill[2]) or "rank"),capped)
  end
 end
end
-- Only price current, confirmed Core and Role rows. A partial estimate
-- may explain a shortfall but cannot establish affordability.
function F.trainingBudget()
 local saved=(F.db.goals16 or {}).Gold
 if not saved or saved<=0 then return end
 local plan=F.trainingPlan(0)
 if plan.due<=0 then return end
 return plan.due+saved*10000,plan
end
function F.advice(ranks,visible)
 ranks=ranks or F.ranks()
 local rows={}
 local function add(priority,kind,title,reason,target,stage,token,urgent)
  local id=type(target)=="table" and (target.id or target[2]) or target
  local key=kind.."/"..title.."/"..tostring(id).."/"..reason
  if kind=="Quest" then token="quest/"..target[2] end
  if not skipped[key] then
   rows[#rows+1]={priority=priority,kind=kind,title=title,reason=reason,target=target,stage=stage,signature=key,token=token,urgent=urgent}
  end
 end
 F.conditionTips(add)
 local level=UnitLevel("player")
 local inside=F.insideRun()
 if inside then
  F.insideAdvice(inside,add)
  table.sort(rows,function(a,b)
   if a.priority~=b.priority then return a.priority>b.priority end
   return a.title<b.title
  end)
  local list={}
  for _,v in ipairs(rows) do
   local same=visible and visible.quest and v.kind=="Quest" and visible.quest.q==v.target
   if not same and not (v.kind=="Run" and visible and visible.Pinned and F.db.pin12==inside[1]) then
    list[#list+1]=v
   end
   if #list==3 then break end
  end
  return list
 end
 F.inventoryTips(add)
 local stop=F.vendorStop()
 if stop then
  add(90,"Vendor",stop.miss.." × "..stop.name.."  ·  "..stop.v.name,
   stop.v.where.."  ·  For your reserved batch. Check stock before visiting the AH.",stop.id)
 end
 local threshold,now=F.trainingBudget()
 if threshold then
  local balance=GetMoney()-threshold
  local reason="Core + role due now  ·  Est. "..F.money(now.due).."  ·  Keep "..F.db.goals16.Gold.."g saved."
  if balance<0 then
   add(86,"Study","Training and savings  ·  Short "..F.money(-balance),reason.." Check priorities before spending.",nil,nil,"funded")
  elseif now.partial==0 then
   add(71,"Study","Training fits your budget  ·  "..F.money(now.due),reason,nil,nil,"funded")
  end
 end
 local study
 if not (visible and visible.Training) then
  local msg,key,row=F.trainingTip(false)
  if row and row[1]<=level+1 then
   study=F.trainingPlan(2)
   local budget=study.due>F.spendable() and "  ·  Short "..F.money(study.due-F.spendable()).." after savings" or ""
   add(row[1]<=level and 91 or 55,"Training",msg,study.profile.."  ·  Core + role due estimate "..F.money(study.due)..budget,row,nil,"training/"..row[1])
  end
 end
 local plan=F.db.plan
 if plan and plan.rev==F.pack.revision and plan.hold then
  local materials,_,cost=F.rows(plan.hold)
  local missing={}
  for _,m in ipairs(materials) do if m.miss and m.miss>0 then missing[#missing+1]=m end end
  local name=plan.label or "Reserved materials"
  if #missing>0 then
   local m=missing[1]
   local msg=m.miss.." × "..m.name..(#missing>1 and "  +"..(#missing-1).." more" or "")
   local reason=name.."  ·  "..(cost and "Est. "..F.money(cost) or "Incomplete prices")
   if cost then
    study=study or F.trainingPlan(2)
    if cost>F.spendable() then reason=reason.."  ·  Exceeds free gold"
    elseif cost+study.due>F.spendable() then reason=reason.."  ·  Leaves too little for training" end
   end
   add(78,"Supplies","Missing  ·  "..msg,reason,"Supplies")
  end
 end
 if next(F.db.watch or {}) and not (visible and visible.Markets) then
  local signal=F.watchSignals()[1]
  if signal and signal.hit then
   add(67,"Deals",signal.name.."   ·   "..F.money(signal.price)..(signal.target and " at target" or " below median"),"Auctionator listing. Verify the live price and available quantity.",nil,nil,"price/"..signal.id)
  end
 end
 F.skillTips(ranks,add)
 for k,n in pairs(F.db.goals16 or {}) do
  local skill=ranks[k]
  if skill and n>skill[1] and n-skill[1]<=10 then
   local cap=skill[2] and skill[2]>0 and n>skill[2]
   add(75,"Skill",k.."  ·  "..(n-skill[1]).." to your goal of "..n,cap and "Your target exceeds the current cap. Check the next rank first." or "Your saved skill target is close. Open the current guide step.",k)
  end
 end
 local log=F.questList(nil,"Log")
 local done={}
 local focus,state=F.focusQuest()
 if focus then
  add(115,"Quest",state.."  ·  "..focus[3],F.byCode[focus[1]][2].."  ·  "..F.questHint(focus,state),focus)
  done[focus[1]]=true
 end
 for _,v in ipairs(log) do
  local q=v.q
  if v.rank<=2 and not v.focus then
   add(v.rank==1 and 104 or 94,"Quest",v.state.."  ·  "..q[3],F.byCode[q[1]][2].."  ·  "..F.questHint(q,v.state),q)
   done[q[1]]=true
  end
 end
 local picks=F.runPicks()
 for index,a in ipairs(picks) do
  local d=a.d
  local pin=a.pin==1
  if pin or a.focus==1 or (a.fit==1 and index==1) then
   local prep=F.preparation(a.run)[1]
   if prep and (prep.here or pin and prep.id~=prep.q[2]) and not done[d[1]] and (a.inRange or prep.state=="Turn in") then
    if not (visible and visible.quest and visible.quest.q==prep.q and prep.id==prep.q[2]) then
     add(prep.here and 92 or 80,"Step",prep.title,d[2].."  ·  "..prep.where,prep)
    end
   end
  end
  if a.fit==1 and not (pin and visible and visible.Pinned) and not done[d[1]] then
   local reason=a.reason
   local title=d[2].."  ·  "..(a.tracked>0 and a.tracked.." tracked" or a.active>0 and a.active.." active" or a.slots>0 and a.slots.." possible slots" or a.pickup.." pickups to check")
   add((pin or a.tracked>0 or a.active>0) and 81 or 62,"Run",title,reason,d[1],index)
  end
 end
 table.sort(rows,function(a,b)
  if a.priority~=b.priority then return a.priority>b.priority end
  if a.kind=="Run" and b.kind=="Run" then return a.stage<b.stage end
  return a.title<b.title
 end)
 local top,seen={},{}
 for _,v in ipairs(rows) do
  local k=v.kind=="Vendor" and "Supplies" or v.kind=="Study" and "Training" or v.urgent and v.token or (v.kind=="Quest" or v.kind=="Step") and "Run" or v.kind=="Skill" and v.target or v.kind
  local shown=visible and visible.quest and v.kind=="Quest" and visible.quest.q[2]==v.target[2]
  if not shown and not seen[k] then top[#top+1]=v;seen[k]=true end
  if #top==3 then break end
 end
 return top
end
