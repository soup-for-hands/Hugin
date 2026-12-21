-- Optional community database, not the similarly named ForeverDB.net Companion.
-- Source/API: https://github.com/foreverfraddons/forever-db/blob/main/API.md
-- Read only; never modify its globals or copy its tables into SavedVariables.
local _,F=...
local function valid()
 local a,d=ForeverDBAPI,ForeverDB
 return type(a)=="table" and a.VERSION==1 and a.SCHEMA==1 and
  type(d)=="table" and type(d.item)=="table" and type(d.npc)=="table" and type(d.quest)=="table"
end
function F.communityStatus(load)
 if valid() then
  return "Ready · "..tostring(F.safe(ForeverDBAPI.Build) or "unknown build"),true
 end
 if load and not InCombatLockdown() then
  F.safe(C_AddOns and C_AddOns.LoadAddOn or LoadAddOn,"ForeverDB")
  if valid() then return F.communityStatus(false) end
 end
 if ForeverDB or ForeverDBAPI then return "Incompatible ForeverDB (community API v1/schema 1 required)",false end
 return "Community ForeverDB not loaded. Install the separate community data addon.",false
end
local function access(load)
 if not F.db or not F.db.options.communityData then return end
 local _,ready=F.communityStatus(load)
 if ready then return ForeverDBAPI,ForeverDB end
end
function F.communityEnable()
 local message,ready=F.communityStatus(true)
 F.db.options.communityData=ready or nil
 return message,ready
end
local function name(api,id)
 local r=F.safe(api.GetItem,id)
 return r and r.name or ("Item #"..tostring(id))
end
local function clean(v)
 return type(v)=="string" and v:gsub("[%c|]",""):sub(1,140) or nil
end
local function source(api,key)
 if type(key)~="string" then return end
 local kind,id=key:match("^([coi])(%d+)$");id=tonumber(id)
 if not id then return end
 local r=kind=="c" and F.safe(api.GetNPC,id) or kind=="o" and F.safe(api.GetObject,id) or kind=="i" and F.safe(api.GetItem,id)
 if not r then return end
 -- Explicit hostile side: do not suggest as an accessible vendor/trainer.
 local own=UnitFactionGroup("player")
 return clean(r.name) or key,kind,id,r,own
end
function F.communityPoints(key,friendly)
 local api=access(false);if not api then return {} end
 local n,k,id,r,side=source(api,key)
 if not n then return {} end
 if friendly and k=="c" and ((r.friendTo=="A" and side=="Horde") or (r.friendTo=="H" and side=="Alliance")) then return {} end
 local s=F.safe(api.Spots,key)
 if type(s)~="table" or type(s.map)~="table" then return {} end
 local current=F.safe(C_Map and C_Map.GetBestMapForUnit,"player")
 local out={}
 for map,xy in pairs(s.map) do
  if type(map)=="number" and map>0 and type(xy)=="table" then
   local zone=F.safe(C_Map and C_Map.GetMapInfo,map)
   local label=clean(zone and zone.name) or F.worldZones[map] and F.worldZones[map][1] or ("Map #"..map)
   for i=1,math.min(#xy-1,12),2 do
    local x,y=xy[i],xy[i+1]
    if type(x)=="number" and type(y)=="number" and x>=0 and x<=1000 and y>=0 and y<=1000 and #out<64 then
     out[#out+1]={name=n,where=string.format("%s %.1f, %.1f",label,x/10,y/10),point={map,x/1000,y/1000,label},near=map==current,limited=false}
    end
   end
  end
 end
 table.sort(out,function(a,b) if a.near~=b.near then return a.near end return a.where<b.where end)
 return out
end
-- Bounded command results; names are kept in the provider and queried in place.
function F.communitySearch(q)
 local out={}
 if type(q)~="string" or #q<3 or #q>100 then return out end
 local api,d=access(true);if not api then return out end
 local own=UnitFactionGroup("player")
 local needle=q:lower()
 local function scan(kind,tbl)
  local matches={}
  for id,r in pairs(tbl or {}) do
   if type(id)=="number" and type(r)=="table" and type(r[1])=="string" then
    local n=r[1]:lower()
    if n:find(needle,1,true) or tostring(id)==needle then
     local eligible=true
     if kind=="DBQuest" then
      local flags=F.safe(api.QuestFlags,id) or {}
      eligible=not flags.unobtainable and not (own=="Horde" and flags.allianceOnly) and not (own=="Alliance" and flags.hordeOnly)
     end
     if eligible then
      local rank=(n==needle or tostring(id)==needle) and 0 or n:sub(1,#needle)==needle and 2 or 4
      matches[#matches+1]={title=clean(r[1]),desc=kind:sub(3).." · Community DB #"..id,kind=kind,key=id,rank=rank}
     end
    end
   end
  end
  table.sort(matches,function(a,b)
   if a.rank~=b.rank then return a.rank<b.rank end
   if a.title~=b.title then return a.title<b.title end
   return a.key<b.key
  end)
  for i=1,math.min(12,#matches) do out[#out+1]=matches[i] end
 end
 scan("DBItem",d.item);scan("DBNPC",d.npc);scan("DBQuest",d.quest)
 local recipes={}
 local skill,recipeNeedle=nil,needle
 for id,label in pairs(F.prof or {}) do
  local low=label:lower()
  if needle==low or needle:sub(1,#low+1)==low.." " then skill=id;recipeNeedle=needle:sub(#low+1):match("^%s*(.-)%s*$");break end
 end
 for id,r in pairs(d.recipe or {}) do
  if type(id)=="number" and type(r)=="table" and (not skill or r.s==skill) then
   local product=d.item[r.m]
   local label=product and clean(product[1])
   if label and (label:lower():find(recipeNeedle,1,true) or tostring(id)==recipeNeedle) then
    recipes[#recipes+1]={title=label,desc=(F.prof[r.s] or "Recipe").." · Community recipe #"..id,kind="DBRecipe",key=id,
     rank=(label:lower()==recipeNeedle or tostring(id)==recipeNeedle) and 1 or 5}
   end
  end
 end
 table.sort(recipes,function(a,b) if a.rank~=b.rank then return a.rank<b.rank end;if a.title~=b.title then return a.title<b.title end;return a.key<b.key end)
 for i=1,math.min(12,#recipes) do out[#out+1]=recipes[i] end
 return out
end
-- Reference only: community recipes omit reliable output batch size and some
-- acquisition restrictions, so never insert them into the profitable craft planner.
function F.communityDetail(a)
 local api=access(true)
 if not api then return "Community data unavailable","","",{} end
 local rows={}
 local function add(title,why,link,point)
  if #rows<100 then rows[#rows+1]={title=clean(title) or "Unknown",why=clean(why) or "",link=link,point=point} end
 end
 local function link(kind,id,title,why)
  add(title,why,{kind=kind,key=id,title=title})
 end
 local function spots(key,role,friendly)
  local n,k,id,r,side=source(api,key);if not n then return end
  if friendly and k=="c" and ((r.friendTo=="A" and side=="Horde") or (r.friendTo=="H" and side=="Alliance")) then return end
  local pts=F.communityPoints(key,friendly)
  for i=1,math.min(3,#pts) do local p=pts[i];add(role.." · "..n,p.where,nil,p.point) end
  if #pts==0 then add(role.." · "..n,"No accessible map point in this pack") end
 end
 local header,desc,detail=a.title,"Community data · check in game","Locations and drops may include Classic fallbacks."
 local id=a.key
 if a.kind=="DBItem" then
  local item=F.safe(api.GetItem,id);local s=F.safe(api.GetSources,id)
  if not item then return header,"Item not known","",rows end
  header=item.name;desc="ID "..id.." · Item level "..tostring(item.itemLevel or "?").." · Required "..tostring(item.reqLevel or "?")
  local price=F.quote(id)
  detail="AH estimate "..F.money(price).." · Not a confirmed sale. Source data may be incomplete."
  for _,v in ipairs(s and s.vendors or {}) do spots("c"..v,"Vendor",true) end
  for _,v in ipairs(s and s.recipes or {}) do link("DBRecipe",v,"Recipe #"..v,"Reagents, skill & trainers") end
  for _,v in ipairs(s and s.quests or {}) do
   local q=F.safe(api.GetQuest,v)
   local fl=q and q.flags or {};local side=UnitFactionGroup("player")
   if q and not fl.unobtainable and not (side=="Horde" and fl.allianceOnly) and not (side=="Alliance" and fl.hordeOnly) then
    link("DBQuest",v,q.title,"Quest reward")
   end
  end
  for i,d in ipairs(s and s.drops or {}) do
   if i>30 then break end
   local n,k,v=source(api,d.source)
   if n then
    local pct=type(d.chance)=="number" and string.format("%.2f%%",d.chance*100) or "Rate unknown"
    local sample=d.looted and (" · "..d.looted.." observations") or " · Reference rate"
    if k=="c" then link("DBNPC",v,n,pct..sample)
    elseif k=="i" then link("DBItem",v,n,pct..sample)
    else spots(d.source,pct..sample,false) end
   end
  end
 elseif a.kind=="DBNPC" then
  local r=F.safe(api.GetNPC,id)
  if r then
   header=r.name;desc="NPC #"..id.." · Levels "..tostring(r.minLevel or "?").."–"..tostring(r.maxLevel or "?")
   spots("c"..id,"Location",false)
  end
 elseif a.kind=="DBQuest" then
  local r=F.safe(api.GetQuest,id)
  if r then
   header=r.title;desc="Quest #"..id.." · Level "..tostring(r.level or "?").." · Minimum "..tostring(r.minLevel or "?")
   local fl=r.flags or {}
   if fl.eventOnly then detail="Event-dependent · verify availability." end
   for _,v in ipairs(r.givers or {}) do spots(v,"Start",true) end
   for _,v in ipairs(r.enders or {}) do spots(v,"Turn in",true) end
   if type(r.nextInChain)=="number" then local q=F.safe(api.GetQuest,r.nextInChain);if q then link("DBQuest",q.id,q.title,"Next quest") end end
  end
 elseif a.kind=="DBRecipe" then
  local r=F.safe(api.GetRecipe,id)
  if r then
   header=r.makes and name(api,r.makes) or ("Recipe #"..id)
   desc="Skill "..tostring(r.skill or "?").." · Learn "..tostring(r.learnAt or "?").." · Yellow "..tostring(r.yellow or "?").." · Grey "..tostring(r.grey or "?")
   detail="Reference recipe · Confirm output quantity, access and costs before crafting."
   local existing=F.bySpell[id]
   if existing then
    local different=(r.makes and existing[5]~=r.makes or r.yellow and existing[3]~=r.yellow or r.grey and existing[4]~=r.grey)
    for k,n in pairs(r.reagents or {}) do if existing[8][k]~=n then different=true end end
    for k,n in pairs(existing[8]) do if (r.reagents or {})[k]~=n then different=true end end
    if different then detail="Planner pack differs from community recipe. Verify the actual client before crafting." end
   end
   for _,v in ipairs(r.trainers or {}) do spots("c"..v,"Trainer",true) end
   for v,n in pairs(r.reagents or {}) do
    local p=F.quote(v)
    link("DBItem",v,tostring(n).." × "..name(api,v),"In bags "..tostring(F.count(v) or "?").." · "..F.money(p).." / unit")
   end
   for _,v in ipairs(r.recipeItems or {}) do link("DBItem",v,name(api,v),"Recipe item") end
  end
 end
 return clean(header) or "Unknown",desc,detail,rows
end
