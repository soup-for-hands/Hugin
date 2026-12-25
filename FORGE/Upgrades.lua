local _,F=...
local names={"Head","Neck","Shoulders",nil,"Chest","Waist","Legs","Feet","Wrists","Hands","Ring 1","Ring 2","Trinket 1","Trinket 2","Back","Main hand","Off hand","Ranged"}
F.slotNames=names
F.sources={{"All sources"},{"Dungeon loot",2},{"Quests",3},{"Crafted",4},{"Blacksmithing",4,164},{"Leatherworking",4,165},{"Tailoring",4,197},{"Engineering",4,202},{"Alchemy",4,171},{"Enchanting",4,333},{"Auction House",6},{"Vendors",7},{"World drops",8}}
local classIds={WARRIOR=1,PALADIN=2,HUNTER=3,ROGUE=4,PRIEST=5,SHAMAN=7,MAGE=8,WARLOCK=9,DRUID=11}
local armor={WARRIOR=4,PALADIN=4,HUNTER=3,SHAMAN=3,ROGUE=2,DRUID=2,PRIEST=1,MAGE=1,WARLOCK=1}
-- Conservative fallback for future levels where CanUseItem cannot decide proficiency.
local weapon={WARRIOR="12346789",PALADIN="14679",HUNTER="123689",ROGUE="12349",PRIEST="2458",SHAMAN="1234578",MAGE="2589",WARLOCK="2589",DRUID="234568"}
local ranged={WARRIOR="1234",HUNTER="1234",ROGUE="1234",MAGE="5",PRIEST="5",WARLOCK="5",DRUID="6",PALADIN="7",SHAMAN="8"}
local function permits(f,cls,side)
 if f[10]~=0 and f[10]~=side then return false end
 if f[9] then
  local ok=false
  for _,id in ipairs(f[9]) do if id==classIds[cls] then ok=true end end
  if not ok then return false end
 end
 if f[3]~=15 and f[5]>armor[cls] then return false end
 if f[6]>0 and not weapon[cls]:find(tostring(f[6]),1,true) then return false end
 if f[8]==4 and (cls=="ROGUE" or ((cls=="MAGE" or cls=="WARLOCK") and f[6]~=8)) then return false end
 if f[7]>0 and not ranged[cls]:find(tostring(f[7]),1,true) then return false end
 return true
end
function F.upSpec()
 local _,cls=UnitClass("player")
 local list=F.gearProfiles[cls]
 if not list then return end
 local choice=F.db.gearProfile
 if list[choice] then return choice,list,true end
 local primary=F.safe(GetPrimaryTalentTree)
 local highest,best=0,nil
 for i=1,3 do
  local _,_,p=F.safe(GetTalentTabInfo,i)
  if type(p)=="number" and p>highest then highest=p;best=i
  elseif p==highest then best=nil end
 end
 if primary==0 then primary=nil end
 if not best and not primary then
  local api=C_SpecializationInfo
  local active=F.safe(api and api.GetSpecialization or GetSpecialization)
  if type(active)=="number" and active>0 then
   local _,name=F.safe(api and api.GetSpecializationInfo or GetSpecializationInfo,active)
   for i,profile in ipairs(list) do
    if profile[1]==name then return i,list,true end
   end
  end
 end
 local tab=best or primary
 if cls=="DRUID" and tab==3 then tab=4 end
 if list[tab] and not (cls=="DRUID" and tab==2) then return tab,list,true end
 return 1,list,false
end
local function current(k,cls,spec)
 local id=GetInventoryItemID("player",k)
 local link=GetInventoryItemLink("player",k)
 local fact=id and F.gearFacts[id]
 local vals,raw
 if link then vals,raw=F.gearValues(link) end
 if not id and not link then vals={} end
 if not vals and fact then vals=fact[12] end
 local dps=fact and fact[13] or 0
 if link and (k==16 or k==17 or k==18) then
  local w=F.safe(F.weapon,link,raw)
  if w then dps=w.dps end
 end
 local hand=fact and fact[8]~=0 and fact[8] or nil
 if link and not hand and k==16 and C_Item and C_Item.GetItemInfoInstant then
  local _,_,_,loc=C_Item.GetItemInfoInstant(link)
  if loc then hand=loc=="INVTYPE_2HWEAPON" and 4 or 1 end
 end
 local score=vals and F.gearPoints(cls,spec,vals,k,dps)
 if id and (not score or score<=0) then score=nil end
 return {slot=k,title=names[k],link=link,id=id,score=score,values=vals,dps=dps,hand=hand,list={},best=0}
end
local function sortGain(a,b)
 if a.levelOK~=b.levelOK then return a.levelOK end
 if a.tankTradeoff~=b.tankTradeoff then return not a.tankTradeoff end
 if a.score~=b.score then return a.score>b.score end
 return a.id<b.id
end
local function addSource(item,src)
 local key=src.kind..":"..(src.code or "")..":"..src.title
 if not item.keys[key] then
  item.keys[key]=true;item.sources[#item.sources+1]=src
 end
end
local extraIds,boe={},{}
for id,f in pairs(F.gearFacts) do
 if f[15] then extraIds[#extraIds+1]=id end
 if f[14] and f[4]>0 then boe[#boe+1]=id end
end
function F.gearIndex(source,dungeonOnly)
 local db=F.db
 db.trackedGear=db.trackedGear or {}
 local _,cls=UnitClass("player")
 local spec,profiles,detected=F.upSpec()
 if not profiles then return {unsupported=true} end
 local level=UnitLevel("player")
 local side=UnitFactionGroup("player")=="Horde" and 2 or 1
 local horizon=level+(db.lookAhead or 0)
 local filter=F.sources[source] or F.sources[1]
 local slots,rows,used,items,quests,missing={},{},{},{},{},0
 for _,q in ipairs(F.quests) do quests[q[2]]=q end
 for k in pairs(names) do
  local a=current(k,cls,spec);slots[k]=a
  if a.id then used[a.id]=true end
 end
 local ctx=F.slotContext(slots,cls,spec)
 ctx.dual=F.canDual(slots[17])
 local function consider(id,src,min)
  local f=F.gearFacts[id]
  if not f or used[id] or F.isTool(id) then return end
  local required=math.max(f[4],min or 0)
  if f[3]~=15 and ((f[5]==4) or (f[5]==3 and (cls=="SHAMAN" or cls=="HUNTER"))) then required=math.max(40,required) end
  if required==0 or required>horizon or not permits(f,cls,side) then return end
  local k=f[3]
  if src.qid then
   if quests[src.qid] and not F.relevant(quests[src.qid]) then return end
   if F.qstate(src.qid)=="Complete" then return end
  end
  local item=items[id]
  if not item then
   local can=F.safe(C_PlayerInfo and C_PlayerInfo.CanUseItem,id)
   if can==false and required<=level then return end
   local score=F.gearPoints(cls,spec,f[12],k,f[13])
   if score<=0 then return end
   item={f=f,score=score,id=id,can=can,sources={},keys={}}
   items[id]=item
  end
  src.level=required
  addSource(item,src)
 end
 for _,r in ipairs(F.gear) do
  local d=F.byCode[r[10]]
  if d and (not r[7] or r[7]==UnitFactionGroup("player")) then
   local q=r[8] and quests[r[8]]
   consider(r[1],{kind=q and 3 or 2,title=q and q[3] or r[5],code=r[10],area=d[2],point=not q and F.entrances[d[2]] or nil,qid=r[8],quest=q,gear=r},q and q[4] or r[9])
  end
 end
 for _,q in ipairs(F.quests) do
  if q[4] and F.relevant(q) then
   for _,reward in ipairs(q[10] or {}) do
    consider(reward[1],{kind=3,title=q[3],code=q[1],area=F.byCode[q[1]][2],qid=q[2],quest=q,choice=reward[4]=="ch"},q[4])
   end
  end
 end
 if not dungeonOnly then
 for _,r in ipairs(F.catalog) do
  if F.gearFacts[r[5]] then consider(r[5],{kind=4,title=F.prof[r[2]],recipe=r}) end
 end
 for _,id in ipairs(extraIds) do
  for _,v in ipairs(F.gearFacts[id][15]) do
   if (v[4]==0 or v[4]==side) and not (v[7] and quests[v[7]]) then
    consider(id,{kind=v[1],title=v[2],area=v[3],point=v[6],qid=v[7],questLevel=v[8],npc=v[9],prior=v[10]},v[5])
   end
  end
 end
 end
 -- Avoid thousands of Auctionator calls on each ordinary panel open.
 if filter[2]==6 then
  for _,id in ipairs(boe) do
   local f=F.gearFacts[id]
   if f[4]<=horizon and permits(f,cls,side) then
    local price=F.quote(id)
    if price then consider(id,{kind=6,title="Auctionator",price=price}) end
   end
  end
 end
 for id,it in pairs(items) do
  local srcs,now={},false
  for _,s in ipairs(it.sources) do
   if s.level<=level and s.kind~=6 then now=true end
   if (not filter[2] or filter[2]==s.kind) and (not filter[3] or s.recipe[2]==filter[3]) and
     (not db.gearBudget or not s.price or s.price<=F.spendable()) then srcs[#srcs+1]=s end
  end
  table.sort(srcs,function(a,b) if a.level~=b.level then return a.level<b.level end;return a.kind<b.kind end)
  local k=it.f[3]
  local slot=slots[k]
  if k==11 or k==13 then
   local other=slots[k+1]
   if not slot.score or other.score and other.score<slot.score then slot=other end
  end
  -- A generic one-hander can improve a weaker off hand. Use the best
  -- absolute stat change once, never list the same item as two gains.
  if k==16 and it.f[8]==2 and ctx.dual and ctx.role~="tank" and slots[16].id
     and slots[16].hand and slots[16].hand~=4 and slots[17].score and slot.score then
   local secondary=F.gearPoints(cls,spec,it.f[12],17,it.f[13])
   if secondary-slots[17].score>it.score-slot.score then
    slot=slots[17];it.score=secondary
   end
  end
  local base,removed,values,dps=F.swapBase(ctx,it.f,slot)
  if not base then missing=missing+1
  else
   if now and not removed then
    slot.best=math.max(slot.best,it.score)
    if k==11 or k==13 then
     for j=k,k+1 do slots[j].best=math.max(slots[j].best,it.score) end
    end
   end
   local gain=base>0 and math.floor(100*(it.score/base-1)+.5) or nil
   if #srcs>0 and (not gain or gain>0) and not db.hidden[id] then
    local _,loss=F.setChanges(id,slot.id,removed,ctx.sets)
    local alone=k==16 and it.f[8]~=4 and slots[16].hand==4
    local trade=(ctx.role=="tank" or ctx.role=="bear") and (it.f[12][8] or 0)<(values[8] or 0)
    local review=trade or loss or (slot.slot==17 and it.f[13]>0 and slot.id and slot.dps==0) or F.effectInfo[slot.id] or F.effectInfo[removed] or F.effectInfo[id] or F.setFor[slot.id] or F.setFor[removed] or F.setFor[id]
    slot.list[#slot.list+1]={id=id,f=it.f,score=it.score,sources=srcs,levelOK=srcs[1].level<=level,gain=gain,slot=slot.slot,can=it.can,
     base=base,tankTradeoff=trade,old=slot.id,off=removed,values=values,dps=dps,breaks=loss,alone=alone,review=not not review}
   end
  end
 end
 local runs,byCode,tracked={}, {},{}
 local sum,n=0,0
 for _,a in pairs(slots) do
  if a.score and a.best>0 then
   a.index=math.min(100,100*a.score/a.best);sum=sum+a.index;n=n+1
  end
  if #a.list>0 or a.index and not filter[2] then
   rows[#rows+1]=a
   if filter[2]==6 and db.gearSort16 then
    table.sort(a.list,function(x,y)
     if x.levelOK~=y.levelOK then return x.levelOK end
     local u,v=(x.gain or x.score)/x.sources[1].price,(y.gain or y.score)/y.sources[1].price
     if u~=v then return u>v end
     return sortGain(x,y)
    end)
   else table.sort(a.list,sortGain) end
   for _,opt in ipairs(a.list) do
    if db.trackedGear[opt.id] then tracked[#tracked+1]=opt end
    for _,src in ipairs(opt.sources) do
     if src.code then
      local d=byCode[src.code]
      if not d then d={code=src.code,list={},ids={},slots={},count=0,tracked=0};byCode[src.code]=d;runs[#runs+1]=d end
      if not d.ids[opt.id] then
       d.ids[opt.id]=true;d.list[#d.list+1]=opt
       if not d.slots[a.slot] then d.count=d.count+1;d.slots[a.slot]=true end
       if db.trackedGear[opt.id] then d.tracked=d.tracked+1 end
      end
     end
    end
   end
  end
 end
 table.sort(rows,function(a,b)
  if (#a.list>0)~=(#b.list>0) then return #a.list>0 end
  if (a.index or 101)~=(b.index or 101) then return (a.index or 101)<(b.index or 101) end
  return a.slot<b.slot
 end)
 for _,run in ipairs(runs) do table.sort(run.list,sortGain) end
 table.sort(runs,function(a,b) if a.count~=b.count then return a.count>b.count end;return a.code<b.code end)
 table.sort(tracked,sortGain)
 return {rows=rows,slots=slots,index=n>0 and math.floor(sum/n+.5) or nil,missing=missing,count=n,runs=runs,tracked=tracked,spec=spec,profiles=profiles,detected=detected}
end
