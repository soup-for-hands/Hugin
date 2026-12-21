local _,F=...
-- Each node carries the direct alternatives (pre) or required set (all).
function F.missingSteps(id)
 local node=F.routes[id]
 local missing={}
 if not node then return missing end
 for _,req in ipairs(node[6]) do
  if F.qstate(req)=="Complete" then
   if not node[7] then return {} end
  else missing[#missing+1]=req end
 end
 return missing
end
function F.routeEligible(id)
 local n=F.routes[id]
 return F.relevant({[5]=n[10],[6]=n[11],[7]=n[12]})
end
function F.stepState(id)
 local st=F.qstate(id)
 if st then return st end
 local n=F.routes[id]
 if not F.routeEligible(id) then return "Restricted" end
 if n[2] and UnitLevel("player")<n[2] then return "Level "..n[2] end
 return #F.missingSteps(id)>0 and "Check chain" or "Check pickup"
end
-- Explore each eligible branch. Prefer an actionable live objective over a
-- fresh pickup, then prefer starts in the current zone and shorter chains.
function F.firstStep(id)
 local seen={}
 local function walk(k,depth)
  if seen[k] or depth>40 or not F.routes[k] then return end
  seen[k]=true
  local state=F.stepState(k)
  local n=F.routes[k]
  local score=({["Turn in"]=0,["In log"]=1,["Check pickup"]=2,Failed=3})[state]
  if score then
   local here=n[5] and n[5][4]==GetZoneText()
   return k,100*score+(here and 0 or 45)+depth
  end
  if state~="Check chain" then return end
  local best,cost
  for _,v in ipairs(F.missingSteps(k)) do
   local nextID,priority=walk(v,depth+1)
   if priority and (not cost or priority<cost) then best,cost=nextID,priority end
  end
  return best,cost
 end
 local best=walk(id,0)
 return best or id
end
local function coords(p)
 return p[4]..string.format("  %.1f, %.1f",100*p[2],100*p[3])
end
function F.entryPoints(d)
 return F.doors[d[2]] or (d[1]=="LBRS" or d[1]=="UBRS") and F.doors["Blackrock Spire"] or {}
end
function F.routePoints(id,q)
 local t={}
 local n=F.routes[id]
 local function add(title,p)
  t[#t+1]={title..(p and "  ·  "..coords(p) or ""),p}
 end
 if n[14] then add("Objective  ·  "..n[14][1],n[14][2])
 else
  for _,v in ipairs(n[8]) do add("Objective "..v[1].."  (approx.)",v[2]) end
 end
 if id==q[2] then
  local d=F.byCode[q[1]]
  local doors=F.entryPoints(d)
  for _,p in ipairs(doors) do add("Entrance",p) end
  if #doors==0 then add("Dungeon  ·  "..d[2].."  ·  Entrance unknown") end
 end
 for _,v in ipairs(n[9]) do add("Turn in  ·  "..v[1],v[2]) end
 if #t==0 then add("No objective or turn-in position recorded.") end
 return t
end
function F.mapPoint(p)
 if not p or not C_Map then return "Use the coordinates above." end
 local m=F.safe(UiMapPoint and UiMapPoint.CreateFromCoordinates,p[1],p[2],p[3])
 if m and C_Map.SetUserWaypoint and F.safe(C_Map.CanSetUserWaypointOnMap,p[1]) then
  local ok,result=pcall(C_Map.SetUserWaypoint,m)
  if ok and result~=false then
   F.safe(C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint,true)
   if WorldMapFrame and WorldMapFrame.SetMapID then
    F.safe(ShowUIPanel,WorldMapFrame);F.safe(WorldMapFrame.SetMapID,WorldMapFrame,p[1])
   end
   return "Waypoint placed."
  end
 end
 return "No map pin here. Use the coordinates above."
end
