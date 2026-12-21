-- Virtualized list navigation and compact filters; independent fixture.
event("PLAYER_LOGIN")
local cmd=SlashCmdList.FORGE
local function visible(s)
 for _,w in ipairs(widgets) do if w:visible() and w.txt==s then return w end end
end
local function slider()
 for _,w in ipairs(widgets) do if w.kind=="Slider" and w:visible() then return w end end
end
cmd("dungeons")
local bar=assert(slider())
local body=bar.parent
assert(bar.min==1 and bar.max==#F.instances-6 and bar.value==1)
assert(visible("1–7 / "..#F.instances))
body.scripts.OnMouseWheel(body,-1)
assert(bar.value==2 and visible("2–8 / "..#F.instances))
bar:SetValue(bar.max)
assert(visible(bar.max.."–"..#F.instances.." / "..#F.instances))
bar.scripts.OnMouseWheel(bar,-1);assert(bar.value==bar.max)
bar:SetValue(1);assert(bar.value==1)
local allocated=#widgets
for i=1,20 do bar:SetValue(bar.max);bar:SetValue(1) end
assert(#widgets==allocated,"scroll allocated additional widgets")
cmd("settings")
assert(not slider() and not body.wheel and not body.scripts.OnMouseWheel and not bar.scripts.OnValueChanged)
cmd("dungeons");assert(slider()==bar)
cmd("sfk");click("Quests")
assert(find("Filters") and not find("Chains") and slider()==bar)
click("Filters");click("Chains");assert(find("Filters · Chains"))
click("All");click("Filters");click("Hide completed");click("Done")
assert(find("Filters · Open"))
click("Arugal Must Die");click("< Back")
assert(find("Filters · Open"))
-- Market leads must not look like realized or sales-backed gain.
F.radar=function()
 local rows={}
 for i=1,8 do rows[i]={id=2770+i,name="Audit item "..i,ask=1000,researchRef=1500,researchGap=500,signal="Higher ask",rawGap=500,edge=500,n=4,flag="Check"} end
 return rows,8,10000
end
cmd("markets");assert(not find("Price browser") and not find("All ideas"));click("Research")
assert(slider()==bar and bar.max==4 and bar.value==1)
assert(visible(F.money(500).."  /  Higher ask"))
assert(find("Check") and find("Price browser"))
bar:SetValue(4);assert(visible("4–8 / 8"))
click("Price browser");assert(slider()==bar and bar.value==1 and visible("Ask gap"))
body.scripts.OnMouseWheel(body,-1);assert(bar.value==2 and visible("2–6 / 8"))
click("My items");click("Prices & watch");enter("Bronze Bar");click("Bronze Bar");click("< Back")
assert(find("Bronze Bar"))
local editor
for _,w in ipairs(widgets) do if w:visible() and w.kind=="EditBox" then editor=w end end
assert(editor and editor:GetText()=="bronze bar")
print("PASS: row scroll, thumb bounds, pool reuse, handler cleanup, quest filter restoration, market leads and inventory return")
