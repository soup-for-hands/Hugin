local _,F=...
-- Recommendations are editable leveling preferences, not simulator scores.
local core={
 WARRIOR="Battle Shout|Charge|Shield Bash|Pummel|Execute|Battle Stance",
 PALADIN="Divine Shield|Flash of Light|Cleanse|Hammer of Justice|Redemption",
 ROGUE="Sinister Strike|Kick|Eviscerate|Stealth|Vanish|Evasion",
 MAGE="Blink|Counterspell|Polymorph|Frost Nova|Ice Block|Evocation",
 DRUID="Rejuvenation|Healing Touch|Rebirth|Barkskin|Mark of the Wild",
 SHAMAN="Earth Shock|Ghost Wolf|Purge|Healing Wave|Ancestral Spirit",
 HUNTER="Feign Death|Mend Pet|Revive Pet|Hunter's Mark|Disengage",
 PRIEST="Power Word: Fortitude|Power Word: Shield|Dispel Magic|Resurrection|Psychic Scream",
 WARLOCK="Life Tap|Corruption|Fear|Create Healthstone|Drain Life|Shadow Bolt"}
local roles={
 tank="Taunt|Shield Block|Revenge|Sunder Armor|Defensive Stance|Thunder Clap|Righteous Fury|Consecration|Holy Shield",
 bear="Growl|Maul|Swipe|Frenzied Regeneration|Demoralizing Roar",
 heal="Flash Heal|Renew|Greater Heal|Regrowth|Holy Light|Chain Heal|Lesser Healing Wave|Healing Touch",
 disc="Flash Heal|Renew|Heal|Inner Fire",
 bow="Arcane Shot|Multi-Shot|Serpent Sting|Aspect of the Hawk",
 combat="Stormstrike|Lightning Shield|Windfury Weapon|Slice and Dice|Blade Flurry",
 agi="Rake|Rip|Claw|Ferocious Bite|Backstab|Slice and Dice|Ambush|Raptor Strike",
 str="Overpower|Hamstring|Heroic Strike|Seal of Command|Judgement",
 fury="Bloodthirst|Heroic Strike|Whirlwind|Berserker Rage",
 demo="Health Funnel|Demon Armor|Immolate",
 arc="Arcane Missiles|Arcane Explosion|Arcane Intellect"}
local schools={
 Frost="Frostbolt|Cone of Cold|Blizzard",Fire="Fireball|Scorch|Fire Blast",
 Shadow="Mind Blast|Shadow Word: Pain|Mind Flay",Balance="Wrath|Moonfire|Starfire",
 Destruction="Immolate|Searing Pain",Affliction="Curse of Agony|Siphon Life",
 Elemental="Lightning Bolt|Chain Lightning|Flame Shock"}
local function contains(list,name) return ("|"..(list or "").."|"):find("|"..name.."|",1,true) end
function F.trainPriority(cls,r,profile)
 local key=cls.."/"..r[2]
 local manual=(F.db.trainChoices or {})[key]
 if manual then return manual,key end
 if contains(core[cls],r[2]) then return "Core",key end
 if profile and (contains(roles[profile[2]],r[2]) or contains(schools[profile[1]],r[2])) then return "Role",key end
 return "Review",key
end
function F.trainingPlan(span)
 local _,cls=UnitClass("player")
 local i,list,ok=F.upSpec()
 local profile=ok and list[i]
 local level=UnitLevel("player")
 local t={profile=profile and profile[1] or "Class only",level=math.min(60,level+span),rows={},due=0,future=0,partial=0}
 t.source=profile and (F.db.gearProfile==i and "Manual" or "Auto") or "No spec"
 local states=F.spellStates(cls,level,1,t.level)
 local order={Core=1,Role=2,Review=3,Later=4}
 for _,r in ipairs(F.training[cls] or {}) do
  if r[4]=="trainer" and r[1]<=t.level and (r[1]>=level-4 or states[r]==false) then
   local known=states[r]
   if not known then
    local priority,key=F.trainPriority(cls,r,profile)
    local future=r[1]>level
    table.insert(t.rows,{r=r,future=future,unknown=known==nil,priority=priority,key=key})
    if priority=="Core" or priority=="Role" then
     if not r[5] or known==nil and not future then t.partial=t.partial+1
     elseif future then t.future=t.future+r[5] else t.due=t.due+r[5] end
    end
   end
  end
 end
 table.sort(t.rows,function(a,b)
  if a.priority~=b.priority then return order[a.priority]<order[b.priority] end
  if a.r[1]~=b.r[1] then return a.r[1]<b.r[1] end
  return F.spellLabel(a.r)<F.spellLabel(b.r)
 end)
 return t
end
function F.goalValue(g,ranks)
 if g.kind=="Gold" then return GetMoney()/10000 end
 if g.kind=="Level" then return UnitLevel("player") end
 local r=(ranks or F.ranks())[g.kind]
 return r and r[1]
end
function F.goalLabel(g,ranks)
 local v=F.goalValue(g,ranks)
 local gold=g.kind=="Gold"
 return g.kind.."   "..(v and (gold and F.money(math.floor(v*10000+.5)) or v) or "?").." / "..g.target..(gold and "g" or ""),v and v>=g.target
end
function F.spendable()
 return math.max(0,GetMoney()-((F.db.goals16 or {}).Gold or 0)*10000)
end
function F.focusUI(ui)
 local act,txt,go,refresh=ui.action,ui.tiny,ui.go,ui.refresh
 local gold,gray=ui.gold,ui.gray
 local span,editing=4
 ui.draw.Study=function()
  local t=F.trainingPlan(span)
  act(7,7,130,"All spells",function() SlashCmdList.FORGE("training") end)
  txt(144,13,310,t.profile.."  ·  "..t.source.."  ·  To "..t.level,gold)
  act(455,7,135,"Next "..span.." levels",function() span=({[2]=4,[4]=10,[10]=2})[span];ui.first();refresh() end)
  txt(7,52,585,"Core + role    /    Due "..F.money(t.due).."    /    Upcoming "..F.money(t.future),gold)
  local left=F.spendable()-t.due-t.future
  txt(7,78,585,"After savings and training   "..F.money(left).."    /    "..t.partial.." unconfirmed excluded",left<0 and ui.red or gray)
  local pos=ui.offset()
  if pos>#t.rows then ui.first();pos=1 end
  if #t.rows==0 then txt(7,149,580,"No outstanding trainer entries in this level range.") end
  for j=0,4 do
   local a=t.rows[pos+j]
   if a then
    local y=111+j*39;local r=a.r
    txt(7,y+6,53,"Lv "..r[1])
    txt(61,y+3,252,F.spellIcon(r,18)..F.spellLabel(r),ui.paper,nil,32)
    if editing==r then
     for i,v in ipairs({"Core","Later","Auto","Back"}) do
      local pick=v
      act(308+(i-1)*72,y,68,pick,function()
       if pick~="Back" then
        local db=F.db;db.trainChoices=db.trainChoices or {}
        if pick=="Auto" then db.trainChoices[a.key]=nil else db.trainChoices[a.key]=pick end
       end
       editing=nil;refresh()
      end)
     end
    else
     txt(315,y+6,133,(a.unknown and not a.future and "? " or "")..F.money(r[5]))
     act(451,y,138,a.priority.."  >",function() editing=r;refresh() end,a.priority=="Core" or a.priority=="Role")
    end
   end
  end
  txt(7,310,580,"Includes the last 4 levels. Choices apply to all ranks. Auto restores defaults. ? = unknown. Base prices only.",gray,nil,43)
  ui.pager(#t.rows,5,358)
 end
 local kind,err="Gold"
 ui.draw.Goals=function()
  local db=F.db;db.goals16=db.goals16 or {}
  local goals=db.goals16;local ranks=F.ranks();local types={"Gold","Level"}
  for _,s in ipairs(F.specs) do if ranks[s[2]] then types[#types+1]=s[2] end end
  local valid=false
  for _,x in ipairs(types) do if x==kind then valid=true end end
  if not valid then kind="Gold" end
  local function save(v)
   local n=tonumber(v)
   if not n or n<=0 or n~=math.floor(n) or n>(kind=="Gold" and 999999 or kind=="Level" and 60 or 300) then err="Use a positive whole number within the target range.";refresh();return end
   goals[kind]=n
   local p=db.progress12
   if p.goalState then p.goalState[kind]=nil end
   F.observeGoal(kind,F.goalValue({kind=kind},ranks))
   ui.clear();err=nil;ui.first();F.invalidateTrade();F.resetUpgrades();refresh()
  end
  txt(7,8,583,"Live goals    /    Gold is kept aside in Hugin trading budgets.",gold)
  act(7,48,201,kind.."  >",function()
   for i,x in ipairs(types) do if kind==x then kind=types[i%#types+1];break end end
   ui.clear();err=nil;refresh()
  end)
  ui.input(213,48,227,"",save)
  act(445,48,146,"Set target",function() save(ui.read()) end,true)
  txt(7,90,586,err or "Choose a goal, enter the target number and press Enter. Gold uses whole gold.",gray,nil,37)
  local rows={}
  for k,v in pairs(goals) do rows[#rows+1]={kind=k,target=v} end
  table.sort(rows,function(a,b) return a.kind<b.kind end)
  if ui.offset()>#rows then ui.first() end
  for j=0,4 do
   local g=rows[ui.offset()+j]
   if g then
    local s,done=F.goalLabel(g,ranks);local y=132+j*41
    txt(7,y+5,425,(done and "Reached    " or "")..s,done and ui.green or ui.paper)
    act(440,y,150,"Remove",function() goals[g.kind]=nil
     local p=db.progress12
     if p.goalState then p.goalState[g.kind]=nil end
     F.invalidateTrade();F.resetUpgrades();refresh() end)
   end
  end
  ui.pager(#rows,5,355)
  act(130,355,331,"Available for trades    "..F.money(F.spendable()),function() go("Profit") end)
 end
end

-- Compare one craft against liquidating what it consumes, after fees.
-- Restrict candidates to recipes that use the selected item directly.
function F.materialChoice(id)
 local ctx=F.tradeContext()
 local q=F.tradeQueue(ctx)
 local have=ctx.count(id)
 local hold=q.hold[id] or 0
 local free=have and math.max(0,have-hold)
 local price=ctx.price(id)
 local net=price and free and math.floor(free*price*(100-ctx.fee)/100)
 local result={have=have,hold=hold,free=free,net=net,count=0,unpriced=0}
 if not free or free==0 or not q.cash or q.unverified or q.unknownBags then return result end
 local budget=math.floor(F.spendable()*F.tradeDB().budget/100)-q.cash
 local receipts=F.sales(30)
 for _,r in ipairs(ctx.known) do
  if r[8][id] and not F.bound15[r[5]] and r[5]~=id then
   result.count=result.count+1
   local p=F.tradePlan(ctx,{{r=r,n=1}},q.hold,false,0)
   if not p.edge or not p.net or p.unknownBags then result.unpriced=result.unpriced+1
   elseif p.bags[id] and p.cash<=budget then
    local h=receipts[r[7]]
    local proven=h and #h.prices>=3 and h.week>0
    local adjustment=proven and math.max(0,p.revenue-h.median*r[6]) or 0
    local gain=p.edge-adjustment
    if gain>0 and p.net>adjustment and (not result.best or proven and not result.proven or (not not proven)==(not not result.proven) and gain>result.edge) then
     result.best=r;result.edge=gain;result.proven=proven;result.cash=p.cash;result.used=p.bags[id]
    end
   end
  end
 end
 return result
end
