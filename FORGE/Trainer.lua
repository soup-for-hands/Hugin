local _,F=...
function F.spellLabel(r)
 return r[2]..(r[3]>0 and " R"..r[3] or "")
end
function F.trained(r)
 if not r[6] then return end
 local seen=F.safe(C_SpellBook and C_SpellBook.IsSpellKnown or IsPlayerSpell or IsSpellKnown,r[6])
 if type(seen)=="boolean" then return seen end
end
-- One local snapshot per view. A higher learned numeric rank covers an
-- earlier rank of the same class ability. Never infer from future levels.
function F.spellStates(cls,level,first,last)
 local state,highest={},{}
 local rows=F.training[cls] or {}
 for _,r in ipairs(rows) do
  if r[1]>=first and r[1]<=last then
   state[r]=F.trained(r)
   if state[r] and r[1]<=level and r[3]>0 then
    highest[r[2]]=math.max(r[3],highest[r[2]] or 0)
   end
  end
 end
 for _,r in ipairs(rows) do
  if r[1]>=first and r[1]<=level and r[3]>0 and (highest[r[2]] or 0)>r[3] then state[r]=true end
 end
 return state
end

function F.trainingTip(icons)
 local _,key=UnitClass("player")
 local level=UnitLevel("player")
 if not level or level<1 then return end
 local i,list,ok=F.upSpec()
 local profile=ok and list[i]
 local state=F.spellStates(key,level,level-4,level)
 local now,later,upcoming={},{}
 local weights={Core=1,Role=2,Review=3}
 local priority={}
 for _,r in ipairs(F.training[key] or {}) do
  if r[1]>=level-4 and r[4]=="trainer" then
   local p=F.trainPriority(key,r,profile)
   priority[r]=weights[p]
   if weights[p] then
    if r[1]<=level then
     if state[r]==false and (r[1]==level or p~="Review") then now[#now+1]=r end
    elseif not upcoming or upcoming==r[1] then
     upcoming=r[1];later[#later+1]=r
    else break end
   end
  end
 end
 local rows=#now>0 and now or later
 if #rows==0 then return end
 table.sort(rows,function(a,b)
  if priority[a]~=priority[b] then return priority[a]<priority[b] end
  if a[1]~=b[1] then return a[1]<b[1] end
  return a[2]<b[2]
 end)
 local names={}
 for j=1,math.min(3,#rows) do names[j]=(icons and F.spellIcon(rows[j],15) or "")..F.spellLabel(rows[j]) end
 return (#now>0 and "Check trainer" or "At "..upcoming).."  ·  "..table.concat(names,", ")..(#rows>3 and "  +"..(#rows-3) or ""),key,rows[1],#rows
end

function F.spellIcon(r,size)
 local id=r[7]
 if type(id)=="string" then id="Interface\\Icons\\"..id end
 return "|T"..(id or 134400)..":"..size..":"..size..":0:0:64:64:4:60:4:60:207:201:190|t  "
end
function F.personalTraining()
 local _,key,row=F.trainingTip()
 if row then return key,row end
 local _,cls=UnitClass("player")
 local rows=F.training[cls] or {}
 return cls,rows[#rows]
end
