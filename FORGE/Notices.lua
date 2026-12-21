local _,F=...
-- This is an edge detector. No polling, history feed or full dungeon/gear
-- ranking while playing. Only resample sources affected by the event.
local topics={
 BAG_UPDATE_DELAYED={"condition","inventory"},
 PLAYER_EQUIPMENT_CHANGED={"condition","inventory"},
 UPDATE_INVENTORY_DURABILITY={"condition"},
 SKILL_LINES_CHANGED={"skills","inventory"},
 PLAYER_LEVEL_UP={"training","skills","inventory"},
 PLAYER_MONEY={"budget"},PLAYER_TALENT_UPDATE={"training"},
 SPELLS_CHANGED={"training"},
 ZONE_CHANGED_NEW_AREA={"quests"},
 QUEST_LOG_UPDATE={"quests"},QUEST_WATCH_UPDATE={"quests"},
 QUEST_ACCEPTED={"quests"},QUEST_REMOVED={"quests"},QUEST_TURNED_IN={"quests"},
}
local labels={Vendor="Local vendor",Study="Training budget",Quest="Dungeon quests",Run="Dungeons",Step="Preparation",Training="Training",
 BagGear="Tracked gear",Drop="Tracked loot",Skill="Professions",Crate="Waylaid crates",
 Supplies="Supplies",Milestones="Goals",Deals="Price watch"}
function F.intelLabel(v)
 if v.kind=="Supplies" and not v.target then return "Readiness" end
 return labels[v.kind] or v.kind
end
function F.noticeMode()
 local mode=F.db.options.notices21
 return (mode=="Off" or mode=="Important") and mode or "All tips"
end
local sources={condition=F.conditionTips,inventory=F.inventoryTips}
function sources.skills(add) F.skillTips(F.ranks(),add) end
local threshold
local function priceTraining()
 local cost,t=F.trainingBudget()
 return cost and t.partial==0 and cost or nil
end
function sources.budget(add)
 if threshold and GetMoney()>=threshold then
  add(85,"Study","Core and role training fits your budget. Savings intact.",nil,nil,nil,"funded")
 end
end
function sources.training(add)
 local _,_,r,n=F.trainingTip(false)
 if r and r[1]<=UnitLevel("player") then
  add(91,"Training","Check trainer  ·  "..F.spellLabel(r)..(n>1 and "  +"..(n-1).." more" or ""),
   nil,r,nil,"training/"..r[1])
 end
end
function sources.quests(add)
 local run=F.insideRun()
 local function check(q)
  if F.qstate(q[2])=="Turn in" and F.relevant(q) then
   local _,point=F.turnIn(q[2])
   local here=point and point[4]==GetZoneText()
   add(here and 106 or q[2]==F.db.focus14 and 102 or 89,"Quest",
    (here and "Turn in here  ·  " or "Turn in  ·  ")..q[3],nil,q,nil,"quest/"..q[2],false,here)
  end
 end
 local d=run or F.byCode[F.db.pin12]
 if d then for _,q in ipairs(d.quests) do check(q) end end
 if not run and F.db.focus14 then
  local q=F.focusQuest()
  if q and (not d or d[1]~=q[1]) then check(q) end
 end
end
local prices={}
function sources.market(add)
 if F.desk().alert then return end -- existing opt-in bell takes precedence
 for id,limit in pairs(F.tradeDB().targets) do
  local p=prices[id]
  local name=(F.db.watch or {})[id]
  if name and p and p>0 and p<=limit then
   add(69,"Deals",name.."  ·  "..F.money(p).." at target. Verify at AH.",nil,nil,nil,"price/"..id)
  end
 end
end
local function read(topic)
 local rows={}
 sources[topic](function(priority,kind,title,reason,target,stage,token,urgent,here)
  if token and token~="space" and not (kind=="Skill" and stage) then
   rows[token]={topic=topic,token=token,kind=kind,title=title,priority=priority,
    target=target,stage=stage,urgent=urgent,here=here}
  end
 end)
 return rows
end

local world,combat,baseline,queued
local dirty,previous,cooldown={},{},{}
local last,lastImportant,goal
local function allowed(v)
 return world and not combat and not InCombatLockdown() and F.noticeMode()~="Off"
  and (v.urgent or F.noticeMode()=="All tips") and not F.noticeMuted(v.token)
  and (v.topic=="condition" or v.topic=="quests" or not F.insideRun())
end
local function goalValid(v)
 if (F.db.goals16 or {})[v.key]~=v.value then return false end
 if v.key=="Gold" then return GetMoney()>=v.value*10000 end
 if v.key=="Level" then return UnitLevel("player")>=v.value end
 local r=F.ranks()[v.key]
 return r and r[1]>=v.value
end
function F.currentNotice(v)
 if not allowed(v) then return end
 if v.topic=="goal" then return goalValid(v) and v end
 if v.topic=="budget" and threshold~=priceTraining() then return end
 return read(v.topic)[v.token]
end
local function flush()
 queued=nil
 if not world or combat or InCombatLockdown() or F.noticeMode()=="Off" then return end
 local now=GetTime()
 local best
 local function consider(v)
  if baseline or not allowed(v) then return end
  if cooldown[v.token] and now-cooldown[v.token]<600 then return end
  if v.urgent then
   if lastImportant and now-lastImportant<10 then return end
  elseif last and now-last<90 then return end
  if not best or v.priority>best.priority or v.priority==best.priority and v.token<best.token then best=v end
 end
 -- A change to the training list or a savings target sets a new
 -- baseline. Only a balance increase across the same threshold alerts.
 if dirty.training or dirty.budget then
  local cost=priceTraining()
  if cost~=threshold or dirty.training then
   threshold=cost;previous.budget=read("budget");dirty.budget=nil
  end
 end
 for topic in pairs(dirty) do
  local rows=read(topic)
  local old=previous[topic] or {}
  for token,v in pairs(rows) do
   local prior=old[token]
   local arrived=prior and v.here and not prior.here
   if not prior or arrived then consider(v) end
  end
  previous[topic]=rows
 end
 if goal and goalValid(goal) then consider(goal) end
 dirty,goal,baseline={},nil,nil
 local active=F.activeNotice()
 if active then
  local current=F.currentNotice(active)
  if not current or active.title~=current.title then F.hideNotice() end
 end
 if best and F.showNotice(best) then
  cooldown[best.token]=now;last=now
  if best.urgent then lastImportant=now end
 end
end
local function schedule()
 if not world or combat or queued or F.noticeMode()=="Off" or not next(dirty) and not goal then return end
 local ticket={}
 queued=ticket
 C_Timer.After(baseline and 1.5 or .75,function() if queued==ticket then flush() end end)
end
local function mark(topic)
 if F.noticeMode()=="All tips" or topic=="condition" or topic=="skills" then dirty[topic]=true end
end
local function reset()
 F.hideNotice()
 queued,prices,goal,previous,dirty,baseline=nil,{},nil,{},{},true
 for topic in pairs(sources) do mark(topic) end
 schedule()
end
function F.setNotices(mode)
 F.db.options.notices21=mode
 reset()
end
function F.goalNotice(kind,target,title)
 if not world or baseline or F.noticeMode()~="All tips" then return end
 goal={kind="Milestones",title=title,priority=88,topic="goal",key=kind,value=target,token="goal/"..kind.."/"..target}
 schedule()
end
function F.scanNotices(values)
 if not world or F.noticeMode()~="All tips" or F.desk().alert then return end
 if not next(F.tradeDB().targets) and not next(prices) then return end
 prices={}
 for id in pairs(F.tradeDB().targets) do prices[id]=values[id] end
 dirty.market=true;schedule()
end
function F.noticeEvent(e)
 if e=="PLAYER_LEAVING_WORLD" or e=="PLAYER_LOGOUT" then
  world=false;queued=nil;F.hideNotice();return
 elseif e=="PLAYER_ENTERING_WORLD" then
  world=true;combat=InCombatLockdown();reset();return
 elseif e=="PLAYER_REGEN_DISABLED" then
  combat=true;F.hideNotice();return
 elseif e=="PLAYER_REGEN_ENABLED" then combat=false
 elseif not topics[e] then return end
 if not world or F.noticeMode()=="Off" then return end
 for _,topic in ipairs(topics[e] or {}) do mark(topic) end
 schedule()
end
