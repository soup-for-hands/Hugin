local _,F=...
-- Never infer a market from realm text, current zone or a temporary PvP flag.
local regions={[1]="US",[2]="KR",[3]="EU",[4]="TW",[5]="CN"}
function F.marketIdentity()
 local a=F.safe(GetCurrentRegionName)
 a=type(a)=="string" and a:upper() or ""
 local b=regions[F.safe(GetCurrentRegion)]
 local conflict=a~="" and b and a~=b
 local region=b or ({EU="EU",US="US",KR="KR",TW="TW",CN="CN"})[a]
 local side=F.safe(UnitFactionGroup,"player")
 if side~="Horde" and side~="Alliance" then side=nil end
 local function flag(name)
  local v=Enum and Enum.GameRule and Enum.GameRule[name]
  if v~=nil then
   local r=F.safe(C_GameRules and C_GameRules.IsGameRuleActive,v)
   if type(r)=="boolean" then return r end
  end
 end
 local hc,rp,pvp=flag("HardcoreRuleset"),flag("RPRuleset"),flag("PvPRuleset")
 local mode=hc and "Hardcore" or nil
 if hc==false and rp~=nil and pvp~=nil then mode=rp and (pvp and "RPPvP" or "RP") or (pvp and "PvP" or "PvE") end
 local state=conflict and "Conflict" or not (region and mode and side) and "Unknown" or
  (region=="EU" and mode=="PvP" and side=="Horde") and "Match" or "Other"
 local label=(conflict and "!" or region or "?").." · "..(mode or "?").." · "..(side or "?")
 return label,state,region,mode,side
end
function F.marketJSON()
 local _,state,r,mode,side=F.marketIdentity()
 return string.format('{"region":"%s","rules":"%s","side":"%s","status":"%s","fee":%d,"reserve":%d}',r or "",mode or "",side or "",state,F.db.options.fee,((F.db.goals16 or {}).Gold or 0)*10000)
end
