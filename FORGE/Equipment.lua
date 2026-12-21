local _,F=...
-- All numeric scores are for static attributes only. A proc line describes
-- the source, not a prediction of uptime or effective DPS.
function F.effectText(id)
 local e=F.effectInfo[id]
 if not e then return end
 local name=e[1]~="" and e[1] or "Item effect"
 if e[7]>1 then name=name.." +"..(e[7]-1) end
 local s=name
 if e[2] and e[3] and e[3]>0 and (e[4]==1 or e[4]==2) and (e[2]==1 or e[2]==2) then
  s=s.."  ·  "..e[3]..(e[2]==1 and " PPM" or "% chance")
  if e[5] and e[5]>0 then s=s.."  ·  "..e[5]/1000 .."s ICD" end
  if e[6] then s=s.."  ·  situational" end
 elseif e[2] then s=s.."  ·  rate uncertain" end
 return s
end
local known={[14056]="+50 AP",[13198]="+15 Str",[9331]="+20 AP",[1314795]="+1% crit"}
function F.setChanges(id,old,off,counts)
 if not F.setFor[id] and not F.setFor[old] and not F.setFor[off] then return {},false end
 local delta,rows={},{}
 local function shift(item,n)
  local k=F.setFor[item]
  if k then delta[k]=(delta[k] or 0)+n end
 end
 shift(id,1);shift(old,-1);shift(off,-1)
 if not next(delta) then return rows,false end
 if not counts then
  counts={}
  for i=1,18 do
   local item=F.safe(GetInventoryItemID,"player",i)
   local k=F.setFor[item]
   if k then counts[k]=(counts[k] or 0)+1 end
  end
 end
 local lost=false
 for k,n in pairs(delta) do
  local info=F.setInfo[k]
  local before=counts[k] or 0
  local after=math.max(0,before+n)
  local msg=info[1].."  "..before.." → "..after
  for _,step in ipairs(info[2]) do
   local pieces,spell=step[1],step[2]
   if (before>=pieces)~=(after>=pieces) then
    local bonus=known[spell] or (spell>0 and F.safe(C_Spell and C_Spell.GetSpellName or GetSpellInfo,spell))
    msg=msg..(n<0 and "  ·  lose " or "  ·  gain ")..pieces.."pc"..(bonus and "  "..bonus or "")
    if n<0 then lost=true end
   end
  end
  if #info[2]==0 then msg=msg.."  ·  check set bonus" end
  rows[#rows+1]=msg
 end
 table.sort(rows)
 return rows,lost
end
function F.weaponLine(id,old)
 local w=F.weaponInfo[id]
 if not w then return end
 local a=F.weaponInfo[old]
 return string.format("%g–%g damage  ·  %.2fs",w[2],w[3],w[1])..(a and string.format(" (%+.2fs)",w[1]-a[1]) or "")
end
function F.itemNotes(id,old,off)
 local rows=F.setChanges(id,old,off)
 local function add(s) if s then rows[#rows+1]=s end end
 if off then table.insert(rows,1,"Replaces both hands") end
 add(F.weaponLine(id,old))
 add(F.effectText(id))
 for _,v in ipairs({old or false,off or false}) do
  local e=F.effectText(v)
  if e and v~=id then add("Replaces  ·  "..e) end
 end
 return rows
end
function F.slotContext(slots,cls,spec)
 local t={sets={},slots=slots,role=F.gearProfiles[cls][spec][2],class=cls,spec=spec}
 for _,a in pairs(slots) do
  local k=F.setFor[a.id]
  if k then t.sets[k]=(t.sets[k] or 0)+1 end
 end
 return t
end
-- Treat the off-hand stats and damage as a real opportunity cost.
-- A standalone one-hand weapon gets no credit for a hypothetical partner.
function F.swapBase(ctx,f,slot)
 local main,off=ctx.slots[16],ctx.slots[17]
 local total,values,dps=slot.score,slot.values,slot.dps
 local removed
 if not total then return end
 if f[3]==16 and slot.slot==17 then
  if not ctx.dual or ctx.role=="tank" or f[8]~=2 or main.hand==4 then return end
 elseif f[3]==16 then
  if main.id and not main.hand then return end
  if f[8]==4 then
   if ctx.role=="tank" then return end
   if off.id or off.link then
    if not off.id or not off.score or not off.values then return end
    total=total+off.score;removed=off.id
    local sum={}
    for i=1,17 do sum[i]=(values[i] or 0)+(off.values[i] or 0) end
    values=sum
    dps=dps+.5*off.dps
   end
  end
 elseif f[3]==17 then
  if main.hand==4 or main.id and not main.hand then return end
  if f[6]~=7 and f[6]~=5 then
   if ctx.role=="tank" or not ctx.dual then return end
  elseif f[6]==5 and ctx.class=="WARRIOR" then return end
 end
 return total,removed,values,dps
end
function F.canDual(slot)
 local live=F.safe(CanDualWield)
 if type(live)=="boolean" then return live end
 if slot.id and slot.dps>0 then return true end
 local fn=C_SpellBook and C_SpellBook.IsSpellKnown or IsPlayerSpell or IsSpellKnown
 return F.safe(fn,674)==true
end
function F.describeSwap(opt)
 local notes=F.itemNotes(opt.id,opt.old,opt.off)
 if opt.alone then table.insert(notes,1,"One hand only  ·  off hand empty") end
 if #notes==0 then return "Base stats only" end
 return table.concat(notes,"   /   ")
end
