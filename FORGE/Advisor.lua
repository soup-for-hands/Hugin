local _,F=...
F.byCode={};F.bySpell={};F.prof={};F.byProf={}
for _,s in ipairs(F.specs) do F.prof[s[1]]=s[2];F.byProf[s[1]]={} end
for _,r in ipairs(F.catalog) do
 F.bySpell[r[1]]=r
 table.insert(F.byProf[r[2]],r)
end
for _,d in ipairs(F.instances) do
 F.byCode[d[1]]=d;d.quests={};d.loot={}
end
for _,q in ipairs(F.quests) do table.insert(F.byCode[q[1]].quests,q) end
for _,r in ipairs(F.drops) do r.source=r[11];r.revision=F.pack.revision;table.insert(F.gear,r) end
F.visuals={}
for _,v in ipairs(F.gearVisuals) do F.visuals[v[1]]=v end
local function group(code,name)
 local d=F.byCode[code]
 d.bosses=d.bosses or {};d.byName=d.byName or {}
 if not d.byName[name] then
  local b={index=#d.bosses+1,name=name,items={}}
  d.byName[name]=b;d.bosses[b.index]=b
 end
 return d.byName[name]
end
for _,v in ipairs(F.encounters) do group(v[1],v[2]) end
F.questGear={}
for _,r in ipairs(F.gear) do
 if r[8] then F.questGear[r[1]]=r
 else
  local b=group(r[10],r[5]);b.items[#b.items+1]=r
  table.insert(F.byCode[r[10]].loot,r)
 end
end
local function matches(a,id)
 if not a or not id then return true end
 for _,v in ipairs(a) do if v==id then return true end end
 return false
end
function F.relevant(q)
 local _,_,class=UnitClass("player")
 local _,_,race=UnitRace("player")
 local side=UnitFactionGroup("player")
 return (not q[5] or not side or side:sub(1,1)==q[5]) and matches(q[6],class) and matches(q[7],race)
end
function F.fit(r)
 local crafts
 for id,n in pairs(r[8]) do
  local h=F.count(id)
  if not h then return end
  crafts=math.min(crafts or 99999,math.floor(h/n))
 end
 return crafts
end
function F.plan(r,n)
 local p={id=r[5],label=r[7],spell=r[1],n=n,hold={},rev=F.pack.revision}
 for id,k in pairs(r[8]) do p.hold[id]=k*n end
 return p
end
function F.estimate(r,n)
 local rows,cost,buy=F.rows(F.plan(r,n).hold)
 local price=F.quote(r[5])
 return rows,cost,buy,F.margin(cost,price,n*r[6],F.db.options.fee),price
end
function F.deltas(id,slot)
 local get=C_Item and C_Item.GetItemStats or GetItemStats
 local a=F.safe(get,"item:"..id)
 local link=GetInventoryItemLink("player",slot)
 if not link then return "Empty slot" end
 local b=F.safe(get,link)
 if not a or not b or not next(a) or not next(b) then return "Hover to compare in WoW" end
 local t={}
 for _,k in ipairs({"STAMINA","STRENGTH","AGILITY","INTELLECT","SPIRIT","DEFENSE_SKILL_RATING","ATTACK_POWER","CRIT_RATING","HIT_RATING","DODGE_RATING","PARRY_RATING","BLOCK_RATING","SPELL_POWER","ARMOR"}) do
  local key="ITEM_MOD_"..k.."_SHORT"
  local function value(stats)
   return stats[key] or stats["ITEM_MOD_"..k] or (k=="ARMOR" and (stats.RESISTANCE0_NAME or stats.ARMOR)) or 0
  end
  local diff=value(a)-value(b)
  if diff~=0 then t[#t+1]=string.format("%+d %s",diff,_G[key] or k:lower():gsub("_"," ")) end
 end
 return #t>0 and table.concat(t,", ") or "No change in tracked stats"
end
function F.homeArt()
 local _,race,id=UnitRace("player")
 if race=="Scourge" or race=="Undead" or id==5 then return "Undead" end
 if race=="Orc" or id==2 then return "Orc" end
end
local function entries()
 local n=UnitName("player") or "friend"
 local list={
 "Welcome back, "..n..". Shall we?",
 "Good to see you, "..n..".",
 "Standing by. Try to look surprised.",
 "I've taken the liberty of expecting the unexpected.",
 "Whenever you're ready, "..n..".",
 "I have every confidence in you. And a spare plan.",
 "Adventure first. Explanations later.",
 "The element of surprise is still available.",
 "Your timing is excellent. As usual.",
 "Shall we see what the day has in mind?",
 "I've left a little room for improvisation.",
 "I've pencilled in a productive afternoon. Pencil, mind you.",
 "Quiet so far. I apologise for mentioning it.",
 "I'll keep an eye on things. Both, if necessary.",
 "All set. Do try to make it interesting.",
 "The road is yours, "..n.."."
 }
 local r=F.ranks()
 if r.Mining then table.insert(list,"If it glitters, I'll let you know.") end
 if r.Fishing then table.insert(list,"I believe the fish are expecting you.") end
 if r.Engineering then table.insert(list,"A controlled explosion would be a welcome change.") end
 if r.Alchemy then table.insert(list,"Do read the label this time.") end
 if select(2,UnitClass("player"))=="WARRIOR" then table.insert(list,"I'll leave the diplomacy to your shield.") end
 local home=F.homeArt()
 if home=="Undead" then
  table.insert(list,"Looking remarkably well, all things considered.")
  table.insert(list,"Another beautiful day to be technically deceased.")
 elseif home=="Orc" then
  table.insert(list,"Lok'tar, "..n..". Shall we begin?")
  table.insert(list,"Strength and honour. A little patience may help, too.")
 end
 if UnitFactionGroup("player")=="Horde" and math.random(5)==1 then
  table.insert(list,"For the Horde. And, ideally, within budget.")
 end
 return list
end
function F.remark()
 if F.message then return F.message end
 local db=F.db
 local list=entries()
 local rec=db.recent or {}
 local available={}
 for _,s in ipairs(list) do
  local ok=true
  for _,prev in ipairs(rec) do if s==prev then ok=false end end
  if ok then table.insert(available,s) end
 end
 local s=available[math.random(#available)]
 if math.random(100)==1 and (db.logins or 0)-(db.rare or -100)>=50 then
  s="Wake up. Daddy's home.";db.rare=db.logins or 0
 end
 table.insert(rec,1,s);rec[6]=nil;db.recent=rec;db.greeting=s;F.message=s
 return s
end
function F.tips(ranks,skillsOnly)
 local t={}
 local a=ranks["First Aid"]
 if a and a[2]==150 and a[1]>=125 then t[#t+1]={"You can learn Expert First Aid from Under Wraps.","First Aid"} end
 if a and a[2]==225 and a[1]>=225 and UnitLevel("player")>=35 then t[#t+1]={"Check Triage for Artisan First Aid.","First Aid"} end
 local p=F.db.plan
 if p and not skillsOnly then
  local _,_,buy=F.rows(p.hold)
  if buy==0 and p.rev==F.pack.revision then t[#t+1]={"Your reserved batch has all its materials.","Supplies"} end
 end
 for _,s in ipairs(F.specs) do
  local name=s[2];local x=ranks[name]
  if x and x[2] and x[2]>0 and x[1]>=x[2] and x[1]<300 and name~="First Aid" then
   t[#t+1]={name.." has reached its current training cap.",name}
  end
 end
 local m=ranks.Mining
 if m then
  for _,a in ipairs({{65,"Tin"},{125,"Iron"},{175,"Mithril"},{245,"small Thorium veins"},{275,"rich Thorium veins"}}) do
   local n=a[1]-m[1]
   if n>0 and n<=15 and (not m[2] or m[2]>=a[1]) then t[#t+1]={n.." Mining point"..(n==1 and "" or "s").." to "..a[2]..".","Mining",a[1]} end
  end
 end
 return t
end

