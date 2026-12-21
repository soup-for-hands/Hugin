local _,F=...
local function norm(s)
 return (s:lower():gsub("[?!.]",""):gsub("^%s+",""):gsub("%s+$",""):gsub("%s+"," "))
end
local prefixes={"how much is ","where can i buy ","where do i buy ","who sells ","where is ","where can i find ","where can i train ","what should i do before ","what to do before ","before ","price of ","price ","buy ","vendor ","train ","var kan jag köpa ","var köper jag ","vem säljer ","var finns ","pris på ","inför "}
local lookup={}
for id,r in pairs(F.worldItems) do lookup[id]=r[1] end
for id,name in pairs(F.materials) do lookup[id]=name end
for _,r in ipairs(F.catalog) do if r[5] and r[7] then lookup[r[5]]=r[7] end end
local index={}
for id,name in pairs(lookup) do index[id]=norm(name) end
local cities={["Stormwind City"]="Alliance",Stormwind="Alliance",Ironforge="Alliance",Darnassus="Alliance",Undercity="Horde",Orgrimmar="Horde",["Thunder Bluff"]="Horde"}
local function points(id,out,limited)
 local p=F.worldPeople[id]
 if not p then return end
 local current=F.safe(C_Map and C_Map.GetBestMapForUnit,"player")
 for i=3,#p,3 do
  local zone=F.worldZones[p[i]][1]
  if not cities[zone] or cities[zone]==UnitFactionGroup("player") then
   local near=current==p[i] or zone==GetZoneText()
   out[#out+1]={npc=id,near=near,limited=limited and limited>0,
    point={p[i],p[i+1]/1000,p[i+2]/1000,zone},name=p[1],
    where=string.format("%s  %.1f, %.1f",zone,p[i+1]/10,p[i+2]/10)}
  end
 end
end
local function ordered(out)
 table.sort(out,function(x,y)
  if x.near~=y.near then return x.near end
  if x.limited~=y.limited then return x.limited==false end
  return x.where..x.name<y.where..y.name
 end)
 return out
end
function F.vendors22(id)
 local r=F.worldItems[id]
 local out={}
 if r then for i=3,#r,3 do points(r[i],out,r[i+2]) end end
 return ordered(out)
end
function F.vendorStop()
 local p=F.db.plan
 if not p or not p.hold or p.rev~=F.pack.revision then return end
 local best
 for id,n in pairs(p.hold) do
  local r=F.worldItems[id]
  local have=F.count(id)
  if r and have and n>have then
   local v=F.vendors22(id)[1]
   if v and v.near and (not best or id<best.id) then
    best={id=id,name=r[1],v=v,miss=n-have}
   end
  end
 end
 return best
end
local prompts={"Where can I buy Coal?","What should I do before SFK?","What can I train?","What should I do here?","Price of Copper Ore","What can I flip?"}
function F.isAsk(s)
 if s:sub(1,1)=="?" then return true end
 local q=norm(s).." "
 for _,p in ipairs(prefixes) do if q:sub(1,#p)==p then return true end end
 return q=="what can i train " or q=="what should i do here " or q=="what can i do here " or q=="what can i flip "
end
function F.askList(s)
 local q=norm(s)
 local train=false
 for _,p in ipairs(prefixes) do
  if q:sub(1,#p)==p then train=p:find("train")~=nil;q=q:sub(#p+1);break end
 end
 local out={}
 local function add(title,desc,kind,key,rank)
  out[#out+1]={title=title,desc=desc,kind=kind,key=key,rank=rank or 1}
 end
 if q=="" then
  for _,ex in ipairs(prompts) do add(ex,"Try this question","Example",ex) end
  return out
 end
 if q=="here" or q=="what should i do here" or q=="what can i do here" or q=="här" then
  add(GetZoneText(),"Errands & local knowledge","Here")
 elseif q=="realm" or q=="market" or q=="server" then
  add(F.marketIdentity(),"Market detection","Realm")
 elseif q=="what can i flip" or q=="flips" then
  add("Market opportunities",F.marketIdentity(),"Markets")
 elseif q=="what can i train" or q=="training" or q=="träning" then
  local msg,cls,row=F.trainingTip(false)
  if row then add(F.spellLabel(row),"Level "..row[1].."  ·  "..cls,"Spell",row) end
  add("Training priorities","Known costs and savings","Study")
 elseif #q>=2 then
  for _,d in ipairs(F.instances) do
   if q==d[1]:lower() or norm(d[2]):find(q,1,true) then add(d[2],"Before you go","Dungeon",d,0) end
  end
  local _,cls=UnitClass("player")
  for _,r in ipairs(F.training[cls] or {}) do
   if r[4]=="trainer" and norm(F.spellLabel(r)):find(q,1,true) then
    add(F.spellLabel(r),"Training  ·  Level "..r[1],"Spell",r,train and 0 or 2)
   end
  end
  if not train then
   for id,k in pairs(index) do
    if k:find(q,1,true) or tostring(id)==q then
     add(lookup[id],F.worldItems[id] and "Vendors & price" or "Auction price","Item",id,(k==q or tostring(id)==q) and 0 or 2)
    end
   end
   for id,p in pairs(F.worldPeople) do
    if norm(p[1]):find(q,1,true) then add(p[1],"NPC  ·  "..p[2],"NPC",id,norm(p[1])==q and 0 or 3) end
   end
  end
 end
 if #q>=3 then
  for _,v in ipairs(F.communitySearch(q)) do out[#out+1]=v end
 end
 table.sort(out,function(a,b)
  if a.rank~=b.rank then return a.rank<b.rank end
  if a.title~=b.title then return a.title<b.title end
  return a.kind<b.kind
 end)
 if #out==0 then add("Search the FORGE catalogue",q,"Search",q) end
 return out
end
function F.askUI(ui)
 local act,txt,go=ui.action,ui.tiny,ui.go
 local current,note
 function F.answer(a)
  if a.kind=="Example" then ForgeQuickSearch("? "..a.key);return end
  if a.kind=="Search" then ForgeQuickSearch("> "..a.key);return end
  if a.kind=="Study" or a.kind=="Markets" then go(a.kind);return end
  if a.kind=="Dungeon" then ui.prep(a.key[1]);return end
  note=nil;current=a;ui.first();go("Ask")
 end
 ui.draw.Ask=function()
  local a=current
  local rows={}
  local header,desc,detail=a.title,"",""
  local function line(title,why,fn) rows[#rows+1]={title,why,fn} end
  local function locations(list)
   for _,v in ipairs(ordered(list)) do
    local x=v
    line(x.name..(x.limited and "  ·  Limited stock" or ""),x.where,function() note=F.mapPoint(x.point);ui.refresh() end)
   end
  end
  if a.kind=="Item" then
   local id=a.key
   local item=F.worldItems[id]
   local p,live=F.deskAsk(id)
   local t=F.safe(TSM_API and TSM_API.GetCustomPriceValue,"DBMarket","i:"..id)
   local base=item and item[2]>0 and item[2]
   local pack=false
   if item then for i=4,#item,3 do if item[i]>1 then pack=true;break end end end
   desc=(live and "AH search  " or "AH cache  ")..F.money(p).."   /   Vendor base  "..F.money(base)
   if type(t)=="number" and t>0 then desc=desc.."   /   TSM market  "..F.money(math.floor(t)) end
   local count=F.count(id)
   detail="In bags  "..(count or "?").."   ·   Check stock, access and vendor pack size."
   if pack then detail="Vendor packs vary. Check the pack size and total cost before comparing."
   elseif p and base and p>base then detail="AH is "..F.money(p-base).." above vendor base. Verify stock and pack size." end
   locations(F.vendors22(id))
   if F.db.options.communityData then line("Community sources","Drops · quests · recipes",function() F.answer({kind="DBItem",title=a.title,key=id}) end) end
   act(389,353,201,"Price history",function() ui.price(id,a.title) end)
  elseif a.kind:sub(1,2)=="DB" then
   local dbRows
   header,desc,detail,dbRows=F.communityDetail(a)
   for _,v in ipairs(dbRows) do
    local x=v
    line(x.title,x.why,x.link and function() F.answer(x.link) end or x.point and function() note=F.mapPoint(x.point);ui.refresh() end or function() end)
   end
  elseif a.kind=="NPC" then
   local pts={};points(a.key,pts);locations(pts)
   desc="Observed locations  ·  Check faction access."
  elseif a.kind=="Spell" then
   local r=a.key
   desc="Level "..r[1].."   /   Reference cost  "..F.money(r[5])
   local t=F.worldTeachers[r[6]] or {}
   local pts={};for i=1,#t,3 do points(t[i],pts) end;locations(pts)
   detail="Only trainers observed for this exact spell rank are listed."
   act(389,353,201,"Training",function() local _,cls=UnitClass("player");ui.training(cls,r) end)
  elseif a.kind=="Realm" then
   local name,status=F.marketIdentity()
   header=name;desc="Expected  ·  EU PvP Horde    /    "..status
   detail="Region, game rules and faction. Neutral AH prices are separate."
   line("Open Markets","Local prices",function() go("Markets") end)
  elseif a.kind=="Here" then
   header=GetZoneText()
   desc="Local stops  ·  Click a location to place a waypoint."
   local v=F.vendorStop()
   if v then line(v.miss.." × "..v.name,v.v.name,function() F.answer({kind="Item",key=v.id,title=v.name}) end) end
   local d=F.byCode[F.db.pin12]
   if d then
    for _,step in ipairs(F.preparation(F.runInfo(d))) do
     local x=step
     if x.here then line(x.title,d[2],function() ui.step(x) end) end
    end
   end
   local pts={}
   for id,r in pairs(F.worldPeople) do
    if r[2]:find("rare") or r[2]=="flight_master" or r[2]=="worldboss" then
     local t={};points(id,t)
     for _,v in ipairs(t) do if v.near then v.name=v.name.."  ·  "..r[2]:gsub("_"," ");pts[#pts+1]=v end end
    end
   end
   locations(pts);detail="Recorded sightings only. No live spawn or stock information."
  end
  txt(7,8,583,header,ui.gold,nil,28)
  txt(7,40,583,desc,ui.paper,nil,35)
  txt(7,76,583,note or detail,ui.gray,nil,35)
  if #rows==0 then txt(7,145,580,"No verified location in this pack.",ui.gray) end
  local pos=ui.offset();if pos>#rows then ui.first();pos=1 end
  for i=0,4 do
   local r=rows[pos+i]
   if r then
    act(7,116+i*44,309,r[1],r[3],i==0)
    txt(325,116+i*44,270,r[2],ui.gray,nil,33)
   end
  end
  act(7,353,130,"Ask again",function() ForgeQuickSearch("? ") end)
  if #rows>5 then act(148,353,228,"More  ·  "..pos.." / "..#rows,function() ui.cycle(pos+5>#rows and 1 or pos+5) end) end
 end
 return {get=function() return current end,set=function(v) current=v;note=nil end}
end
