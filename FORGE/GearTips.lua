local _,F=...
-- Approximate leveling priorities. Not simulator output. See docs/GEAR.md.
local specs={
 WARRIOR={{"Arms","str"},{"Fury","fury"},{"Protection","tank"}},
 PALADIN={{"Holy","heal"},{"Protection","tank"},{"Retribution","str"}},
 HUNTER={{"Beast Mastery","bow"},{"Marksmanship","bow"},{"Survival","agi"}},
 ROGUE={{"Assassination","agi"},{"Combat","combat"},{"Subtlety","agi"}},
 PRIEST={{"Discipline","disc"},{"Holy","heal"},{"Shadow","spell"}},
 SHAMAN={{"Elemental","spell"},{"Enhancement","combat"},{"Restoration","heal"}},
 MAGE={{"Arcane","arc"},{"Fire","spell"},{"Frost","spell"}},
 WARLOCK={{"Affliction","spell"},{"Demonology","demo"},{"Destruction","spell"}},
 DRUID={{"Balance","spell"},{"Feral (Cat)","agi"},{"Feral (Bear)","bear"},{"Restoration","heal"}}
}
F.gearProfiles=specs
local slots={HEAD=1,NECK=2,SHOULDER=3,CLOAK=15,CHEST=5,ROBE=5,WRIST=9,HAND=10,WAIST=6,LEGS=7,FEET=8,FINGER=11,TRINKET=13,SHIELD=17,HOLDABLE=17,WEAPONOFFHAND=17,WEAPONMAINHAND=16,WEAPON=16,["2HWEAPON"]=16,RANGED=18,RANGEDRIGHT=18,THROWN=18,RELIC=18}
local names={"STRENGTH","AGILITY","STAMINA","INTELLECT","SPIRIT","ATTACK_POWER","SPELL_POWER","ARMOR","DEFENSE_SKILL_RATING","CRIT_RATING","HIT_RATING","DODGE_RATING","PARRY_RATING","BLOCK_RATING","SPELL_HEALING_DONE","SPELL_DAMAGE_DONE","RANGED_ATTACK_POWER"}
local short={"Str","Agi","Sta","Int","Spi","AP","SP","Armor","Def","Crit","Hit","Dodge","Parry","Block","Healing","Spell dmg","Ranged AP"}
local weights={
 str={1,.55,.3,0,0,.5,0,.005,0,.8,.9},
 fury={1,.7,.3,0,0,.5,0,.005,0,.9,1},
 tank={.5,.5,1,0,0,.2,0,.03,1,.25,.35,.8,.8,.6},
 bear={.5,.8,1,0,0,.2,0,.04,1,.25,.35,.8},
 agi={.55,1,.3,0,0,.5,0,.005,0,.8,.9},
 combat={.8,1,.3,0,0,.5,0,.005,0,.8,1},
 bow={0,1,.3,.2,0,.4,0,.005,0,.8,.9,0,0,0,0,0,.5},
 heal={0,0,.3,1,.8,0,.8,0,0,.35,0,0,0,0,1},
 disc={0,0,.4,1,.6,0,.8,0,0,.5,0,0,0,0,.9},
 spell={0,0,.3,.7,.2,0,1,0,0,.6,.8,0,0,0,0,1},
 arc={0,0,.3,1,.3,0,1,0,0,.6,.8,0,0,0,0,1},
 demo={0,0,.65,.7,.2,0,1,0,0,.6,.8,0,0,0,0,1}
}
local function stat(t,i)
 local k=names[i]
 return t["ITEM_MOD_"..k.."_SHORT"] or t["ITEM_MOD_"..k] or (i==8 and (t.RESISTANCE0_NAME or t.ARMOR)) or 0
end
local art={
 WARRIOR={"Ability_Warrior_SavageBlow","Ability_Warrior_InnerRage","Ability_Warrior_DefensiveStance"},
 PALADIN={"Spell_Holy_HolyBolt","Spell_Holy_DevotionAura","Spell_Holy_AuraOfLight"},
 HUNTER={"Ability_Hunter_BeastTaming","Ability_Marksmanship","Ability_Hunter_SwiftStrike"},
 ROGUE={"Ability_Rogue_Eviscerate","Ability_BackStab","Ability_Stealth"},
 PRIEST={"Spell_Holy_PowerWordShield","Spell_Holy_GuardianSpirit","Spell_Shadow_ShadowWordPain"},
 SHAMAN={"Spell_Nature_Lightning","Spell_Nature_LightningShield","Spell_Nature_MagicImmunity"},
 MAGE={"Spell_Holy_MagicalSentry","Spell_Fire_FireBolt02","Spell_Frost_FrostBolt02"},
 WARLOCK={"Spell_Shadow_DeathCoil","Spell_Shadow_Metamorphosis","Spell_Shadow_RainOfFire"},
 DRUID={"Spell_Nature_StarFall","Ability_Druid_CatForm","Ability_Racial_BearForm","Spell_Nature_HealingTouch"}
}
local melee={str=7,fury=7,tank=2.8,combat=7,agi=7}
local function weaponWeight(cls,key,w)
 if not w then return 0 end
 if w.slot==18 then return cls=="HUNTER" and 7 or 0 end
 if cls=="DRUID" or cls=="HUNTER" then return 0 end
 return (melee[key] or 0)*(w.slot==17 and .5 or 1)
end
function F.assess(cls,a,b,w)
 if not specs[cls] or not a or not b or (not w and (not next(a) or not next(b))) then return end
 local diffs,points={},{}
 if w and w.off then
  local merged={}
  for i,key in ipairs(names) do merged["ITEM_MOD_"..key.."_SHORT"]=stat(b,i)+stat(w.off,i) end
  b=merged
 end
 for i in ipairs(names) do
  local d=stat(a,i)-stat(b,i)
  if d~=0 then
   diffs[#diffs+1]=string.format("%+d %s",d,short[i])
   for j,s in ipairs(specs[cls]) do points[j]=(points[j] or 0)+d*(weights[s[2]][i] or 0) end
  end
 end
 if #diffs==0 and not w then return end
 local parts={}
 for j,s in ipairs(specs[cls]) do
  local weight=weaponWeight(cls,s[2],w)
  local base=w and w.y.dps*weight or 0
  points[j]=(points[j] or 0)+(w and (w.x.dps-w.y.dps)*weight or 0)
  for i,w in ipairs(weights[s[2]]) do base=base+stat(b,i)*w end
  if base>0 and points[j]>0 and not (w and w.off and s[1]=="Protection") then
   local pct=math.floor(100*points[j]/base+.5)
   if pct>0 then
    local loss=stat(b,8)-stat(a,8)
    local trade=(s[2]=="tank" or s[2]=="bear") and loss>0
    local verdict=trade and ("-"..loss.." Armor  ·  Trade-off") or ("+"..pct.."%  Upgrade")
    parts[#parts+1]={"|TInterface\\Icons\\"..art[cls][j]..":15:15:0:0:64:64:4:60:4:60:210:205:194|t  "..s[1],verdict,trade and {1,.79,.34} or {.25,1,.34}}
   end
  end
 end
 if #parts>0 then return parts,table.concat(diffs,"  ") end
end
local tools={[5956]=true,[2901]=true,[6219]=true,[7005]=true,[1893]=true}
function F.isTool(id) return tools[id] end
local armorCap={WARRIOR=4,PALADIN=4,HUNTER=3,SHAMAN=3,ROGUE=2,DRUID=2,PRIEST=1,MAGE=1,WARLOCK=1}
local function item(tip)
 if tip~=GameTooltip or not F.db or F.db.options.noGearTips or InCombatLockdown() then return end
 local _,link=tip:GetItem()
 if not link then return end
 local id,_,_,loc,_,kind,sub=(C_Item.GetItemInfoInstant or GetItemInfoInstant)(link)
 local slot=loc and slots[loc:gsub("^INVTYPE_","")]
 if not slot or not id or tools[id] or (kind==2 and sub==20) then return end
 local _,cls=UnitClass("player")
 if not specs[cls] then return end
 local level=UnitLevel("player")
 local info=C_Item.GetItemInfo or GetItemInfo
 local required=info and select(5,info(link))
 local future=type(required)=="number" and level and required>level
 if future then
  if kind==4 and sub and sub>=1 and sub<=4 and slot~=15 and sub>armorCap[cls] then return end
  if loc=="INVTYPE_SHIELD" and cls~="WARRIOR" and cls~="PALADIN" and cls~="SHAMAN" then return end
 elseif C_PlayerInfo and F.safe(C_PlayerInfo.CanUseItem,id)==false then return end
 local get=C_Item.GetItemStats or GetItemStats
 local a=F.safe(get,link)
 local last=(slot==11 or slot==13) and slot+1 or slot
 for k=slot,last do if GetInventoryItemLink("player",k)==link then return end end
 local old=GetInventoryItemID("player",slot)
 local off=loc=="INVTYPE_2HWEAPON" and GetInventoryItemID("player",17) or nil
 local notes=F.itemNotes(id,slot==last and old or nil,off)
 if slot~=last then
  for k=slot,last do
   local prior=GetInventoryItemID("player",k)
   if F.setFor[prior] or F.effectInfo[prior] then
    local changes=F.itemNotes(id,prior)
    for _,line in ipairs(changes) do
     if line:find("lose ",1,true) or line:find("Replaces",1,true) then
      notes[#notes+1]=(slot==11 and "Ring " or "Trinket ")..(k-slot+1).."  ·  "..line
     end
    end
   end
  end
 end
 if #notes>0 and tip.AddLine then
  for _,s in ipairs(notes) do tip:AddLine("Hugin  ·  "..s,.94,.79,.51,true) end
  if F.effectInfo[id] or F.setFor[id] or F.effectInfo[old] or F.setFor[old] then
   tip:AddLine("Stat scores exclude effects and set bonuses.",.78,.76,.71,true)
  end
 end
 for k=slot,last do
  local old=GetInventoryItemLink("player",k)
  local title="Hugin  ·  "..(slot==11 and ("Ring "..(k-10)) or slot==13 and ("Trinket "..(k-12)) or "Equipped")
  if future then title=title.."  ·  Lv "..required end
  if not old then
   -- No percentage without a baseline.
  else
   local b=F.safe(get,old)
   local weapon=kind==2 and slot>=16
   local pair=weapon and F.weaponPair(link,old,slot,a,b)
   if weapon and not pair then return end
   if slot==17 and not weapon then
    local _,_,_,_,_,oldKind=C_Item.GetItemInfoInstant(old)
    if oldKind==2 then return end
   end
   local score,delta=F.assess(cls,a,b,pair)
   if score then
    tip:AddLine(" ")
    tip:AddLine(title..(pair and pair.off and " + off hand" or "").."  ·  Est. score",1,.79,.34)
    for _,row in ipairs(score) do
     local c=row[3]
     tip:AddDoubleLine(row[1],row[2],.96,.91,.8,c[1],c[2],c[3])
    end
    if pair then tip:AddLine(F.weaponText(pair),.91,.84,.69,true) end
    if delta~="" and F.safe(IsShiftKeyDown) then tip:AddLine(delta,.8,.76,.67,true) end

   end
  end
 end
end
local function hook(tip,data) F.safe(F.crateTip,tip,data);F.safe(item,tip) end
function F.enableGearTips()
 if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
  TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item,hook)
 elseif GameTooltip and GameTooltip.HookScript then
  F.safe(GameTooltip.HookScript,GameTooltip,"OnTooltipSetItem",hook)
 end
end


-- Compact gear records use the same stat order and coefficients as tooltips.
function F.gearValues(link)
 local t=F.safe(C_Item and C_Item.GetItemStats or GetItemStats,link)
 if not t or not next(t) then return end
 local v={}
 for i in ipairs(names) do local n=stat(t,i);if n~=0 then v[i]=n end end
 return v,t
end
function F.gearPoints(cls,spec,values,slot,dps)
 local key=specs[cls][spec][2]
 local score=0
 for i,n in pairs(values) do score=score+n*(weights[key][i] or 0) end
 if dps and dps>0 then score=score+weaponWeight(cls,key,{slot=slot})*dps end
 return score
end
-- Show which terms in the current profile actually change the estimate.
function F.gearReasons(cls,spec,opt)
 local rows={}
 local key=specs[cls][spec][2]
 local function add(label,n)
  if math.abs(n)>.04 then rows[#rows+1]={label,n} end
 end
 for i,label in ipairs(short) do
  add(label,((opt.f[12][i] or 0)-(opt.values[i] or 0))*(weights[key][i] or 0))
 end
 add("Weapon DPS",(opt.f[13]-opt.dps)*weaponWeight(cls,key,{slot=opt.slot}))
 table.sort(rows,function(a,b)
  if math.abs(a[2])~=math.abs(b[2]) then return math.abs(a[2])>math.abs(b[2]) end
  return a[1]<b[1]
 end)
 local out={}
 for i=1,math.min(3,#rows) do out[i]=string.format("%s %+.1f",rows[i][1],rows[i][2]) end
 return "Top score changes   "..table.concat(out,"   ·   ")
end
function F.gearChange(x,y,dx,dy)
 local parts={}
 if dx and dy and math.abs(dx-dy)>.05 then parts[1]=string.format("%+.1f DPS",dx-dy) end
 for i,k in ipairs(short) do
  local n=(x[i] or 0)-(y[i] or 0)
  if n~=0 then parts[#parts+1]=string.format("%+g %s",n,k) end
 end
 return table.concat(parts,"   ")
end
