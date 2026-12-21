local _,F=...
local function num(s)
 if s then return tonumber((s:gsub(",","."))) end
end
function F.weapon(link,stats)
 local data=F.safe(C_TooltipInfo and C_TooltipInfo.GetHyperlink,link)
 local dps=stats and stats.ITEM_MOD_DAMAGE_PER_SECOND_SHORT
 local speed,lo,hi
 for _,line in ipairs(data and data.lines or {}) do
  local t=((line.leftText or "").." "..(line.rightText or "")):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
  local l,h=t:match("^%s*(%d+)%s*%-%s*(%d+)%s+Damage")
  if l then lo,hi=tonumber(l),tonumber(h) end
  speed=speed or num(t:match("Speed%s+([%d.,]+)"))
  dps=dps or num(t:match("%(([%d.,]+)%s+damage per second"))
 end
 if lo and speed and speed>0 then dps=(lo+hi)/(2*speed) end
 if dps and dps>0 then return {dps=dps,lo=lo,hi=hi,speed=speed} end
end
local function location(link)
 local _,_,_,loc=C_Item.GetItemInfoInstant(link)
 return loc
end
function F.weaponPair(link,old,slot,a,b)
 if not old or not a or not b then return end
 local current,prior=location(link),location(old)
 if not current or not prior then return end
 local x,y=F.weapon(link,a),F.weapon(old,b)
 if not x or not y then return end
 local pair={x=x,y=y,slot=slot}
 if slot==16 and (current=="INVTYPE_2HWEAPON")~=(prior=="INVTYPE_2HWEAPON") then
  if prior=="INVTYPE_2HWEAPON" then return end
  local off=GetInventoryItemLink("player",17)
  if off then
   local loc=location(off)
   if loc~="INVTYPE_SHIELD" and loc~="INVTYPE_HOLDABLE" then return end
   pair.off=F.safe(C_Item.GetItemStats or GetItemStats,off)
   if not pair.off or not next(pair.off) then return end
  end
 end
 return pair
end
function F.weaponText(w)
 local x=w.x
 local s=string.format("%.1f DPS (%+.1f)",x.dps,x.dps-w.y.dps)
 if x.lo and x.speed then s=s..string.format("  ·  %d–%d / %.2fs",x.lo,x.hi,x.speed) end
 return s
end
