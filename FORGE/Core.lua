local _,F=...
function F.safe(fn,...)
 if type(fn)~="function" then return end
 local ok,x,y,z=pcall(fn,...)
 if ok and not (issecretvalue and issecretvalue(x)) then return x,y,z end
end
function F.money(v)
 if not v then return "--" end
 local n=math.abs(v)
 return (v<0 and "-" or "")..(n>=10000 and math.floor(n/10000).."g " or "")..
  (n>=100 and math.floor(n/100)%100 .."s " or "")..(n%100).."c"
end
function F.skill()
 local p=F.safe(C_TradeSkillUI and C_TradeSkillUI.GetProfessionInfoBySkillLineID,164)
 if p and p.skillLevel and p.skillLevel>0 then return p.skillLevel end
 if GetProfessions and GetProfessionInfo then
  for _,i in pairs({GetProfessions()}) do
   local name,_,rank,_,_,_,id=GetProfessionInfo(i)
   if id==164 or name=="Blacksmithing" then return rank end
  end
 end
end
function F.count(id)
 return F.safe(C_Item and C_Item.GetItemCount or GetItemCount,id,false)
end
function F.quote(id)
 local native=F.db and F.scoutSafeQuote and F.scoutSafeQuote(id)
 if native then return native end
 local a=Auctionator and Auctionator.API and Auctionator.API.v1
 local v=F.safe(a and a.GetAuctionPriceByItemID,"FORGE",id)
 if not v and a and a.GetAuctionPriceByItemLink then
  local _,link=F.safe(C_Item and C_Item.GetItemInfo or GetItemInfo,id)
  if link then v=F.safe(a.GetAuctionPriceByItemLink,"FORGE",link) end
 end
 if type(v)=="number" and v>0 then return math.floor(v) end
end
function F.stage(skill)
 for i,r in ipairs(F.route) do if skill and skill>=r[1] and skill<r[2] then return i end end
end
function F.batch(r,skill)
 if skill and skill>=r[1] and skill<r[2] then
  if r[4]==3478 or r[4]==3486 then
   return math.max(r[2]-skill,r[3]-(F.count(r[4]) or 0))
  end
  return math.ceil(r[3]*(r[2]-skill)/(r[2]-r[1]))
 end
 return r[3]
end
function F.reserve(r,n)
 local hold={}
 for id,k in pairs(r[6]) do hold[id]=k*n end
 return {label=r[5],n=n,id=r[4],hold=hold,rev=r.revision}
end
function F.rows(hold)
 local rows,total,shopping={},0,0
 for id,need in pairs(hold) do
  local have,price=F.count(id),F.quote(id)
  local miss=have and math.max(0,need-have)
  rows[#rows+1]={id=id,name=F.materials[id] or ("Item "..id),need=need,have=have,
   miss=miss,free=have and math.max(0,have-need),price=price}
  total=total and price and total+price*need
  if not miss or (miss>0 and not price) then shopping=nil
  elseif shopping and miss>0 then shopping=shopping+miss*price end
 end
 table.sort(rows,function(a,b) return a.name<b.name end)
 return rows,total,shopping
end
function F.margin(cost,out,n,fee)
 if cost and out then return math.floor(out*n*(100-fee)/100)-cost end
end
function F.visible(r,faction,class,level,done)
 if r[7] and r[7]~=faction then return false end
 if r[9] and level<r[9] or r[8] and done then return false end
 if r[3]=="Shield" and not ({WARRIOR=true,SHAMAN=true,PALADIN=true})[class] then return false end
 return true
end
function F.init(db,build)
 db.notes=db.notes or {}
 db.hidden=db.hidden or {}
 db.options=db.options or {fee=5,scale=100,opacity=96,humor=true}
 db.sessions=db.sessions or {}
 if db.revision~=F.pack.revision then
  db.revision,db.firstBuild=F.pack.revision,build
 end
 db.firstBuild=db.firstBuild or build
 if not db.v9 then
  db.legacySessions=db.sessions;db.sessions={}
  db.v9=true
 end
 db.prices=db.prices or {}
 F.db=db
end
function F.review(build,interface)
 return interface~=F.pack.interface or build~=F.db.firstBuild
end
function F.start()
 F.startTime=GetTime()
 F.cash=GetMoney()
 F.level=UnitLevel("player")
 F.xp=UnitXP("player")
 F.base=F.skill()
 F.skillStart={};F.skillGains=nil
 F.observeSkills(F.ranks())
end

-- Keep the last confirmed gain through transient missing skill data.
-- A newly discovered profession starts at its first readable value.
function F.observeSkills(ranks)
 if not F.skillStart then return end
 for name,r in pairs(ranks) do
  local initial=F.skillStart[name] or r[1]
  F.skillStart[name]=initial
  F.skillGains=F.skillGains or {}
  F.skillGains[name]=math.max(F.skillGains[name] or 0,r[1]-initial)
 end
end
function F.skillSummary(s)
 if not s.skills then return s.rank and ("Smithing "..(s.rank>0 and "+" or "")..s.rank) or "—",s.rank end
 local parts,total={},0
 for _,spec in ipairs(F.specs) do
  local name=spec[2];local v=s.skills[name]
  if v and v>0 then parts[#parts+1]=name.." +"..v;total=total+v end
 end
 local line=#parts>0 and table.concat(parts,"   ·   ") or "No skill gains recorded"
 return line..(s.partialSkills and "  (partial)" or ""),total
end
function F.snapshot()
 local lvl=UnitLevel("player")
 local rank=F.skill()
 local xp=UnitXP("player")-F.xp
 if lvl~=F.level or xp<0 then xp=nil end
 return {valid=true,balance=GetMoney(),stamp=date("%m/%d %H:%M"),mins=math.floor((GetTime()-F.startTime)/60),
   net=GetMoney()-F.cash,xp=xp,skills=F.skillGains,rank=rank and F.base and rank-F.base}
end
-- Keep a good reading before the client tears down player data.
function F.captureSession()
 if InCombatLockdown() then return end
 local ok,s=pcall(F.snapshot)
 if ok and UnitLevel("player")>0 and not (s.balance==0 and F.cash>0 and UnitXP("player")==0 and F.xp>0 and UnitLevel("player")==F.level) then F.lastSession=s end
end
function F.save()
 if F.saved then return end
 F.saved=true
 local list=F.db.sessions
 local s=F.lastSession
 if not s then return end
 s.mins=math.floor((GetTime()-F.startTime)/60);s.stamp=date("%m/%d %H:%M");s.day=date("%Y-%m-%d")
 if s.skills then
  local copy={};for name,n in pairs(s.skills) do copy[name]=n end
  s.skills=copy
 end
 table.insert(list,1,s)
 if #list>100 then table.remove(list) end
end

-- Return one row per distinct output. Guide ranges are not unlock requirements.
function F.compare(fee)
 local list,seen={},{}
 for i,r in ipairs(F.route) do
  if not seen[r[4]] then
   seen[r[4]]=true
   local cost=0
   for id,n in pairs(r[6]) do
    local v=F.quote(id)
    if not v then cost=nil;break end
    cost=cost+n*v
   end
   local price=F.quote(r[4])
   list[#list+1]={i=i,label=r[5],input=cost,output=price,net=F.margin(cost,price,1,fee)}
  end
 end
 table.sort(list,function(a,b)
  if a.net==b.net then return a.i<b.i end
  if not a.net then return false end
  if not b.net then return true end
  return a.net>b.net
 end)
 return list
end

-- Manual snapshots of a selected auction quote. Timestamp is observation time only.
function F.record(id,observed)
 local v=observed or F.quote(id)
 if not v then return "No listing price to record." end
 local all=F.db.prices
 local history=all[id] or {}
 if not all[id] then
  local n=0;for _ in pairs(all) do n=n+1 end
  if n>=80 then return "History full. Clear another item first." end
 end
 if history[1] and history[1].value==v then return "Price unchanged since your last snapshot." end
 table.insert(history,1,{value=v,stamp=date("%m/%d %H:%M")})
 history[13]=nil;all[id]=history
 return "Price recorded."
end

-- Preserve individual snapshots for Wealth. Legacy stamps lack a year.
function F.daily(sessions)
 local days,index={},{}
 for _,s in ipairs(sessions) do
  local key=s.day or (s.stamp or "?"):match("^%S+")
  if not s.day and key==date("%m/%d") then key=date("%Y-%m-%d") end
  local d=index[key]
  if not d then
   d={stamp=key,mins=0,net=0,xp=0,rank=0}
   index[key]=d;days[#days+1]=d
  end
  if s.skills then
   d.skills=d.skills or {}
   for name,n in pairs(s.skills) do d.skills[name]=(d.skills[name] or 0)+n end
  else d.partialSkills=true end
  d.net=d.net+(s.net or 0);d.mins=d.mins+(s.mins or 0)
  for _,k in ipairs({"rank","xp"}) do
   if d[k] and s[k] then d[k]=d[k]+s[k] else d[k]=nil end
  end
 end
 return days
end
