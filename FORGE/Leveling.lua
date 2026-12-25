local _,F=...
-- Use the same step for the guide and the HUD. Only the smithing route
-- specifies batch sizes. Other routes assume one craft per remaining point.
local catalog={}
for _,s in ipairs(F.specs) do
 local map={}
 for _,r in ipairs(F.byProf[s[1]] or {}) do map[r[7]:lower()]=r end
 catalog[s[2]]=map
end
function F.levelStep(name,rank,cap)
 if not rank then return end
 if name=="Blacksmithing" then
  local index=F.stage(rank)
  local r=index and F.route[index]
  if not r then return end
  local n=F.batch(r,rank)
  return {title=r[5],target=r[2],n=n,hold=F.reserve(r,n).hold,index=index}
 end
 local guide=F.guides[name]
 if not guide or rank>=300 then return end
 local i=F.step(name,rank)
 local r=guide[i]
 if not r then return end
 local target=guide[i+1] and guide[i+1][1] or 300
 local t={title=r[2],target=target,index=i}
 local recipe=r.recipe or (catalog[name] or {})[r[2]:lower()]
 local stop=math.min(target,cap and cap>0 and cap or target)
 t.target=stop>rank and stop or target
 local inputs=recipe and recipe[8] or r.reagents
 if inputs and next(inputs) and stop>rank then
  t.n=stop-rank;t.recipe=recipe;t.hold={}
  for id,n in pairs(inputs) do t.hold[id]=n*t.n end
 end
 return t
end

-- Use the current cooking step, never infer a fishing location or a learned recipe.
function F.catchPlan(ranks)
 local cook=ranks.Cooking
 if not cook or not ranks.Fishing then return end
 local step=F.levelStep("Cooking",cook[1],cook[2])
 if not step or not step.recipe then return end
 for id,n in pairs(step.hold) do
  local fish=F.materials[id]
  if fish and fish:find("^Raw ") then
   return {id=id,fish=fish,dish=step.title,have=F.count(id),need=n,known=F.learned(step.recipe)}
  end
 end
end

-- Keep only guide names, never a frozen copy of quantities or the bags.
function F.following(name)
 return F.db.followSkills and F.db.followSkills[name]
end
function F.toggleSkill(name)
 local db=F.db
 db.followSkills=db.followSkills or {}
 db.followSkills[name]=not db.followSkills[name] or nil
 F.updateTracker()
end
local function sortedKeys(t)
 local list={}
 for key in pairs(t or {}) do list[#list+1]=key end
 table.sort(list)
 return list
end
-- Persist the source selected by the player. A different drop for the same
-- item must not silently replace the boss, quest or recipe that was pinned.
function F.toggleGear(id,source)
 local db=F.db
 db.trackedGear=db.trackedGear or {}
 db.gearHints=db.gearHints or {}
 local on=not db.trackedGear[id]
 db.trackedGear[id]=on or nil
 db.gearHints[id]=on and source or nil
 F.invalidateRuns()
 F.updateTracker()
 return on
end
local quests={}
for _,q in ipairs(F.quests) do quests[q[2]]=q end
function F.toggleQuest(id)
 local db=F.db
 db.watchQuests=db.watchQuests or {}
 db.watchQuests[id]=not db.watchQuests[id] or nil
 F.updateTracker()
end
-- Some drops have a name and a boss but no comparison stats.
local drops={}
for _,r in ipairs(F.gear) do drops[r[1]]=drops[r[1]] or r end
function F.trackerLines()
 local lines,db={},F.db
 local used={}
 local function add(title,value,kind,remove,hint)
  lines[#lines+1]={title=title,value=value,kind=kind,remove=remove,hint=hint}
 end
 if db.followSkills and next(db.followSkills) then
  local ranks=F.ranks()
  for _,s in ipairs(F.specs) do
   local name=s[2]
   if F.following(name) then
    local p=ranks[name]
    local t=p and F.levelStep(name,p[1],p[2])
    add(name,p and (p[1].." / "..(t and t.target or p[2] or "?")) or "", "heading",function() F.toggleSkill(name) end)
    if not p then add("Open profession to update")
    elseif not t then add("End of available guide")
    else
     if p[2] and p[1]>=p[2] then add("Train the next rank") end
     add(t.title,t.n and ("× "..t.n) or nil,"step")
     for _,id in ipairs(sortedKeys(t.hold)) do
      local n=F.count(id)
      local prior=used[id] or 0
      local free=n and math.max(0,n-prior)
      used[id]=prior+t.hold[id]
      local title=(F.materials[id] or ("Item "..id))..(prior>0 and " left" or "")
      add(title,(free or "?").." / "..t.hold[id],free and free>=t.hold[id] and "done",nil,
       free and (math.max(0,t.hold[id]-free).." missing") or "Bag count unknown")
     end
    end
   end
  end
 end
 local function questLine(id)
  local q=quests[id]
  if not q then return end
  local state=F.status(q)
  if state=="Complete" then db.watchQuests[id]=nil;return end
  add(q[3],nil,"heading",function() F.toggleQuest(id) end)
  local objectives=state=="In log" and F.objectives(id) or {}
  if #objectives>0 then
   for _,o in ipairs(objectives) do add(o.text,nil,o.done and "done") end
  else add(F.questHint(q,state),nil,state=="Turn in" and "done") end
 end
 for _,id in ipairs(sortedKeys(db.watchQuests)) do questLine(id) end
 for _,key in ipairs(sortedKeys(db.trackedGear)) do
  local id=key
  local item=F.gearFacts[id] or drops[id]
  if item then
   add(item[2],nil,"heading",function()
    F.toggleGear(id);F.resetUpgrades()
   end)
   local hint=db.gearHints and db.gearHints[id]
   if hint then add(hint)
   elseif drops[id] then
    local r=drops[id]
    add((r[10] and r[10].." · " or "")..r[5])
   end
  end
 end
 return lines
end

-- A bounded number of widgets lives outside the main window. No OnUpdate.
local panel,first,rows,lines=nil,1,{},{}
local limit=9
local function font(parent,x,width,size)
 local t=parent:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
 t:SetPoint("LEFT",parent,"LEFT",x,0);t:SetSize(width,30);t:SetJustifyH("LEFT")
 if STANDARD_TEXT_FONT then F.safe(t.SetFont,t,STANDARD_TEXT_FONT,size,"") end
 if t.SetWordWrap then t:SetWordWrap(true) end
 return t
end
local function paint()
 local mini=F.db.trackerMini
 first=math.min(math.max(1,#lines-limit+1),math.max(1,first))
 panel.toggle:SetText(mini and "+" or "−")
 panel.title:SetText("Hugin"..(#lines>limit and ("     "..first.."–"..math.min(#lines,first+limit-1).." / "..#lines) or ""))
 local y=29
 for i,b in ipairs(rows) do
  local r=not mini and lines[first+i-1]
  if r then
   local header=r.kind=="heading"
   local w=r.value and r.value~="" and 164 or 232
   local h=header and 32 or 30
   b:ClearAllPoints();b:SetPoint("TOPLEFT",panel,"TOPLEFT",5,-y)
   b.label:SetSize(w,h);b.label:SetText((header and "" or "  ")..r.title)
   b.value:SetText(r.value or "")
   local c=header and {1,.82,.52} or r.kind=="done" and {.48,.88,.57} or {.92,.89,.81}
   b.label:SetTextColor(unpack(c));b.value:SetTextColor(unpack(c))
   local height=F.safe(b.label.GetStringHeight,b.label) or 16
   h=height>17 and 32 or header and 26 or 20
   b:SetSize(250,h);b.label:SetSize(w,h);b.value:SetSize(74,h)
   b.remove=r.remove;b.hint=r.hint;b:Show()
   y=y+h
  else b.remove=nil;b:Hide() end
 end
 panel:SetSize(260,mini and 28 or y+6)
 panel:EnableMouseWheel(not mini and #lines>limit)
 panel:Show()
end
local function create()
 panel=CreateFrame("Frame","HuginFieldTracker",UIParent,"BackdropTemplate")
 F.fieldTracker=panel
 panel:SetClampedToScreen(true);panel:SetMovable(true);panel:EnableMouse(true)
 panel:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 panel:SetBackdropColor(.045,.037,.029,.78);panel:SetBackdropBorderColor(.5,.4,.24,.68)
 local pos=F.db.trackerPos
 if pos then panel:SetPoint("TOPLEFT",UIParent,"TOPLEFT",pos.x,pos.y)
 else panel:SetPoint("TOPRIGHT",UIParent,"TOPRIGHT",-24,-225) end
 local top=CreateFrame("Button",nil,panel)
 top:SetPoint("TOPLEFT",panel,"TOPLEFT",1,-1);top:SetSize(258,26)
 top:RegisterForDrag("LeftButton")
 top:SetScript("OnDragStart",function() panel:StartMoving() end)
 top:SetScript("OnDragStop",function()
  panel:StopMovingOrSizing()
  F.db.trackerPos={x=panel:GetLeft(),y=panel:GetTop()-UIParent:GetHeight()}
 end)
 top:SetScript("OnClick",function() F.db.trackerMini=not F.db.trackerMini;paint() end)
 panel.title=font(top,10,208,14);panel.title:SetTextColor(.94,.8,.55)
 panel.toggle=font(top,234,20,16);panel.toggle:SetTextColor(.94,.8,.55)
 local rule=top:CreateTexture(nil,"BACKGROUND")
 rule:SetPoint("BOTTOMLEFT",top,"BOTTOMLEFT",7,0);rule:SetSize(244,1);rule:SetColorTexture(.63,.5,.31,.52)
 for i=1,limit do
  local b=CreateFrame("Button",nil,panel)
  rows[i]=b
  b.label=font(b,5,170,13);b.value=font(b,170,74,13);b.value:SetJustifyH("RIGHT")
  F.safe(b.RegisterForClicks,b,"RightButtonUp")
  b:SetScript("OnClick",function(self,key)
   if key=="RightButton" and self.remove then
    self.remove();GameTooltip:Hide()
    if F.refreshPins then F.refreshPins() end
   end
  end)
  b:SetScript("OnEnter",function(self)
   GameTooltip:SetOwner(self,"ANCHOR_LEFT");GameTooltip:AddLine(self.label:GetText(),1,.9,.7,true)
   if self.hint then GameTooltip:AddLine(self.hint,.9,.85,.7,true) end
   if self.remove then GameTooltip:AddLine("Right-click to untrack",.8,.8,.8) end
   GameTooltip:Show()
  end)
  b:SetScript("OnLeave",function() GameTooltip:Hide() end)
 end
 panel:SetScript("OnMouseWheel",function(_,d)
  if d~=0 and not F.db.trackerMini then first=first+(d>0 and -1 or 1);paint() end
 end)
end
function F.updateTracker()
 lines=F.trackerLines()
 if #lines==0 or F.db.trackerHidden then
  if panel then panel:Hide() end
  if #lines==0 then first=1 end
  return
 end
 if not panel then create() end
 paint()
end
local queued
function F.queueTracker(event)
 local db=F.db
 if not db or queued or db.trackerHidden then return end
 if (event=="BAG_UPDATE_DELAYED" or event=="SKILL_LINES_CHANGED") and not next(db.followSkills or {}) then return end
 if event:find("^QUEST_") and not next(db.watchQuests or {}) then return end
 if not (panel and panel:IsShown() or db.followSkills and next(db.followSkills) or db.watchQuests and next(db.watchQuests) or db.trackedGear and next(db.trackedGear)) then return end
 queued=true
 C_Timer.After(.15,function() queued=nil;F.updateTracker() end)
end

-- Read-only capture. Retain the last good build during loading screens.
local function activeBuild()
 local ranks,parts={},{}
 if GetTalentTabInfo and GetTalentInfo and GetNumTalents then
  for i=1,3 do
   local name=GetTalentTabInfo(i)
   local count=GetNumTalents(i)
   if not name or not count or count<1 then return end
   local total=0
   for j=1,count do
    local _,_,_,_,rank=GetTalentInfo(i,j)
    if type(rank)~="number" then return end
    total=total+rank
    if rank>0 then ranks[i..":"..j]=rank end
   end
   parts[i]=name.." "..total
  end
 elseif C_ClassTalents and C_Traits then
  local id=C_ClassTalents.GetActiveConfigID()
  local total=0
  for _,tree in ipairs(C_Traits.GetConfigInfo(id).treeIDs) do
   for _,node in ipairs(C_Traits.GetTreeNodes(tree)) do
    local n=C_Traits.GetNodeInfo(id,node)
    if not n or type(n.currentRank)~="number" then return end
    if n.currentRank>0 then ranks[node]=n.currentRank;total=total+n.currentRank end
   end
  end
  if total==0 then return end
  parts[1]=total.." active ranks"
 else return end
 return {ranks=ranks,summary=table.concat(parts,"   ·   ")}
end
function F.captureBuild()
 local build=F.safe(activeBuild)
 if build then F.db.lastBuild=build end
 F.currentBuild=build
end

-- Some Forever instances are missing from the journal. Prefer its art when available.
local displays={
 ["Ghamoo-ra"]=37143,["Lady Sarevess"]=4979,["Gelihast"]=1773,["Lorgus Jett"]=12822,
 ["Old Serra'kis"]=1816,["Twilight Lord Kelris"]=4939,["Aku'mai"]=2837,["Baron Aquanis"]=110,
 ["Rethilgore"]=524,["Razorclaw the Butcher"]=524,["Commander Springvale"]=37287,
 ["Odo the Blindwatcher"]=522,["Fenrus the Devourer"]=20180,["Wolf Master Nandos"]=11179,
 ["Archmage Arugal"]=2353,["Edwin VanCleef"]=2029,["Mr. Smite"]=2026
}
local journal,encounters={},{}
local function lookup(name)
 if not (EJ_GetInstanceByIndex and EJ_GetEncounterInfoByIndex and EJ_GetCreatureInfo) then return end
 if not next(journal) then
  for i=1,100 do
   local id,title=EJ_GetInstanceByIndex(i,false)
   if not id or not title then break end
   journal[title]=id
  end
 end
 local instance=journal[name]
 if not instance then return end
 for i=1,60 do
  local boss,_,id=EJ_GetEncounterInfoByIndex(i,instance)
  if not boss or not id then break end
  local _,_,_,display,icon=EJ_GetCreatureInfo(1,id)
  encounters[name][boss]={display=display,icon=icon}
 end
end
function F.bossPortrait(texture,d,a)
 local name=d[2]
 if not encounters[name] then encounters[name]={};F.safe(lookup,name) end
 local art=encounters[name][a.name] or {}
 local display=art.display or displays[a.name]
 texture:SetTexture("Interface\\Icons\\INV_Misc_Head_Dragon_01")
 if art.icon and art.icon~=0 and texture:SetTexture(art.icon) then return end
 if display and display~=0 and SetPortraitTextureFromCreatureDisplayID then
  local ok,result=pcall(SetPortraitTextureFromCreatureDisplayID,texture,display)
  if ok and result~=false then return end
 end
 -- Distinguish encounter sources by a representative drop if portrait data is absent.
 local item=a.items[1] and F.visuals[a.items[1][1]]
 if item and item[3] then texture:SetTexture(item[3]) end
end
function F.swapSummary(opt)
 if not opt.values then return "Empty slot" end
 local before,after=opt.values,opt.f[12]
 local parts={}
 if opt.dps and opt.f[13] and math.abs(opt.f[13]-opt.dps)>.05 then
  parts[1]=string.format("%+.1f DPS",opt.f[13]-opt.dps)
 end
 for _,v in ipairs({{8,"Armor"},{3,"Sta"},{1,"Str"},{2,"Agi"},{4,"Int"},{5,"Spi"},{9,"Def"}}) do
  local n=(after[v[1]] or 0)-(before[v[1]] or 0)
  if n~=0 then parts[#parts+1]=string.format("%+g %s",n,v[2]) end
  if #parts>=4 then break end
 end
 if #parts>0 then return table.concat(parts,"   ") end
 local change=F.gearChange(after,before,opt.f[13],opt.dps)
 return change~="" and change or "Check effects"
end

-- Record observed prices per character and trainer, never calculate a reputation discount.
local function quoteKey(r) return r[2].."/"..r[3] end
function F.rememberTrainer()
 local count=F.safe(GetNumTrainerServices)
 local who=F.safe(UnitName,"npc")
 if type(count)~="number" or not who or not GetTrainerServiceCost or not GetTrainerServiceInfo then return end
 local _,cls=UnitClass("player")
 local name=who.." · "..(F.safe(GetZoneText) or "?")
 for i=1,count do
  local spell,rank,status=F.safe(GetTrainerServiceInfo,i)
  if spell and not (issecretvalue and (issecretvalue(rank) or issecretvalue(status))) and status=="available" then
   local cost=F.safe(GetTrainerServiceCost,i)
   local number=tonumber(tostring(rank):match("%d+") or "0")
   for _,r in ipairs(F.training[cls] or {}) do
    if r[4]=="trainer" and spell==r[2] and number==r[3] and type(cost)=="number" and cost>=0 then
     F.db.trainerQuotes=F.db.trainerQuotes or {}
     local all,key=F.db.trainerQuotes,quoteKey(r)
     all[key]=all[key] or {}
     all[key][name]=cost
    end
   end
  end
 end
end
function F.trainerQuote(r)
 local prices=F.db.trainerQuotes and F.db.trainerQuotes[quoteKey(r)]
 local best
 for name,cost in pairs(prices or {}) do
  if not best or cost<best.cost then best={name=name,cost=cost} end
 end
 return best
end
function F.trainerTooltip(owner,r)
 GameTooltip:SetOwner(owner,"ANCHOR_RIGHT")
 GameTooltip:AddLine("Last observed · "..F.spellLabel(r),1,.82,.52)
 local prices=F.db.trainerQuotes[quoteKey(r)]
 for _,name in ipairs(sortedKeys(prices)) do
  GameTooltip:AddLine(name.."   "..F.money(prices[name]),.95,.93,.87,true)
 end
 if r[5] then GameTooltip:AddLine("Base price   "..F.money(r[5]),.74,.7,.62) end
 GameTooltip:Show()
end
