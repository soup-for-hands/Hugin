-- Visit all sources through the actual list controls, including every loot page.
local function activeButton(txt)
 for _,w in ipairs(widgets) do
  if w:visible() and w.txt==txt and w.parent and w.parent.kind=="Button" and w.parent.scripts.OnClick then return w.parent end
 end
end
local function press(txt)
 local w=assert(activeButton(txt),txt);w.scripts.OnClick(w)
end
local function quick(query)
 ForgeQuickSearch("# "..query)
 for _,w in ipairs(widgets) do
  if w:visible() and w.scripts.OnArrowPressed then w.scripts.OnEnterPressed(w);return end
 end
 error(query)
end
local sources,links,empty,distinct=0,0,0,{}
for _,d in ipairs(F.instances) do
 quick(d[1])
 assert(#d.bosses>0 and #d.loot>0,d[2])
 local total=0
 for i,b in ipairs(d.bosses) do
  assert(b.index==i)
  if i>8 then local w=assert(activeButton(d.bosses[i-1].name));w.scripts.OnMouseWheel(w,-1) end
  assert(activeButton(b.name).bossArt:visible())
  press(b.name);sources=sources+1
  if #b.items==0 then empty=empty+1 end
  local seen={}
  for j,r in ipairs(b.items) do
   if j>4 then local w=assert(activeButton(b.items[j-1][2])).parent;w.scripts.OnMouseWheel(w,-1) end
   assert(not seen[r[1]] and not r[8] and r[5]==b.name and r[10]==d[1] and r[4]>0 and r[4]<=18)
   assert(activeButton(r[2]),d[1].." "..b.name.." "..r[2])
   assert(F.visuals[r[1]])
   seen[r[1]]=true;distinct[r[1]]=true
   links=links+1;total=total+1
   if j==5 then
    press(r[2]);assert(activeButton("Dungeon loot"))
    press("< Back");assert(activeButton(r[2]),r[2])
   end
  end
 end
 assert(total==#d.loot)
end
local n=0 for _ in pairs(distinct) do n=n+1 end
assert(sources==276 and empty==3 and links==1366 and n==1174)
quick("Faldrim Anvilmar");assert(activeButton("Ephemeral Choker"))
press("Magmatus");assert(activeButton("Flamefist Grips") and not activeButton("Ephemeral Choker"))
press("Plunder");assert(activeButton("Golemheart Stave"))
press("Durgen Dirgehammer");assert(activeButton("Direhammer Leggings"))
quick("General Drakkisath");press("All levels")
assert(activeButton("Level & shield filter") and not activeButton("Level & shield filter").parent.wheel)
press("Level & shield filter");assert(activeButton("All levels").parent.wheel)
print("PASS: 29 instances, 276 sources, 3 missing gear lists, 1366 links, 1174 unique items, return, paging, filters and boss lookup")
