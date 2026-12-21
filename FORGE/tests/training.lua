local total,ids,classes=0,0,0
for key,rows in pairs(F.training) do
 classes=classes+1
 local level=0
 for _,r in ipairs(rows) do
  assert(r[7] and F.spellIcon(r,21):find("|T",1,true))
  assert(r[1]>=level and r[1]<=60 and r[2]~="")
  level=r[1];total=total+1
  if r[6] then ids=ids+1 end
 end
end
assert(total==1271 and ids==841 and classes==9)
local old=C_SpellBook
C_SpellBook={IsSpellKnown=function(id) return id~=6178 end}
assert(F.trainingTip()=="Check trainer  ·  Charge R2",F.trainingTip())
C_SpellBook.IsSpellKnown=function() return true end
assert(F.trainingTip():find("At 28"))
C_SpellBook.IsSpellKnown=function() error("unknown") end
assert(F.trainingTip():find("At 28"))
C_SpellBook=old
for _,query in ipairs({"Mage 20","Shield Wall","Rogue 10"}) do
 ForgeQuickSearch(query)
 for _,w in ipairs(widgets) do
  if w:visible() and w.scripts.OnArrowPressed then w.scripts.OnEnterPressed(w);break end
 end
 local found=false
 for _,w in ipairs(widgets) do if w:visible() and w.txt and w.txt:find("Class training") then found=true end end
 assert(found,query)
end
assert(SLASH_FORGE2=="/fg")
print("PASS: class data, ranks, unknown, search and alias")
local days=F.daily({{day="2026-12-20",net=35,mins=12,xp=50},{day="2026-12-20",net=-15,mins=2},{day="2026-12-19",net=3}})
assert(#days==2 and days[1].net==20 and days[1].mins==14 and days[1].xp==nil)
print("PASS: daily recap, partial XP and signed gold")
