local cmd=SlashCmdList.FORGE
cmd("home")
local d,rows=F.dashboard()
assert(d.profile=="Default" and #rows==11)
local current=F.db
F.db={};local other=F.dashboard();assert(other~=d and other.profile=="Default");F.db=current
local function checkPage()
 local pages=F.arrange(rows,false)
 local seen={}
 for _,p in ipairs(pages) do
  local last={}
  for _,v in ipairs(p) do
   assert(not seen[v.r.id] and v.y+v.h<=358 and v.y>=(last[v.x] or 0))
   seen[v.r.id]=true;last[v.x]=v.y+v.h
  end
 end
 for _,r in ipairs(rows) do assert(r.on==(seen[r.id] or false)) end
 return #pages
end
cmd("settings");if not find("Edit layout") then click("Appearance") end;click("Edit layout")
for _,name in ipairs({"Leveling","Merchant","Minimal","Adventurer","Custom","Default"}) do
 click(name);d,rows=F.dashboard();assert(d.profile==name and checkPage()==1)
 click("Done");assert(not find("Edit layout"));cmd("settings");if not find("Edit layout") then click("Appearance") end;click("Edit layout")
end
click("Down");assert(rows[1].id=="Training")
local a,b=find("::     Training"),find("::     Wealth")
b.IsMouseOver=function() return true end
a.scripts.OnDragStart();a.scripts.OnDragStop()
assert(rows[1].id=="Wealth")
click("Compact");assert(rows[1].size==2)
click("Visible");assert(not rows[1].on)
click("Minimal");click("Default");assert(not rows[1].on and rows[1].size==2)
for _,r in ipairs(rows) do r.on=true;r.size=3 end
assert(checkPage()==3)
click("Done");click("Next");click("Next");click("Prev")
cmd("layout");click("Reset this profile");click("Confirm reset");click("Done")
cmd("note");enter("SFK after dinner");cmd("settings");click("General");click("Show journal")
assert(not find("Journal") and F.db.notes[1].text=="SFK after dinner")
cmd("home");assert(not find("< Back") and not find("Journal"))
ForgeQuickSearch("+ secret");assert(not find("+ Note"))
for _,w in ipairs(widgets) do if w:visible() and w.scripts.OnArrowPressed then w.scripts.OnEscapePressed(w) end end
cmd("settings");click("Show journal");click("Journal");assert(find("[  ]   SFK after dinner"))
cmd("sfk");click("Pin here");assert(F.db.pin12=="SFK");cmd("home");cmd("sfk");click("Unpin");assert(not F.db.pin12)
local lv=UnitLevel("player")
F.observeProgress();local before=#F.db.progress12.log;assert(F.db.progress12.best.level==lv)
function UnitLevel() return lv+1 end
F.observeProgress();F.observeProgress();assert(#F.db.progress12.log==before+1)
cmd("home");click("Milestones");assert(find("Level "..(lv+1)))
function GetInventoryItemDurability(i) if i==1 then return 7,10 end end
NUM_BAG_SLOTS=4
C_Container={GetContainerNumFreeSlots=function(i) return 4,i==1 and 32 or 0 end,GetItemCooldown=function() return GetTime(),120,1 end}
C_Item.GetItemCount=function(id) return 1 end
local dur,space,stone=F.readiness();assert(dur=="70%" and space=="16" and stone=="2 min")
cmd("layout");click("Done")
local count=#widgets
for i=1,20 do cmd("layout");click("Done") end
assert(count==#widgets)
print("PASS: layout, profiles, reordering, size, pagination, Journal privacy, pinning, milestones, readiness, bounded widget pool")
