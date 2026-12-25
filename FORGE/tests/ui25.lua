-- UI-002/003/004/005/006: contextual layout, navigation and actual edit preview.
event("PLAYER_LOGIN")
local cmd=SlashCmdList.FORGE
local function visibleText(s)
 for _,w in ipairs(widgets) do
  if w:visible() and w.txt==s then return w end
 end
end
local function noCharacterArt()
 for _,w in ipairs(widgets) do
  if w:visible() and type(w.texturePath)=="string" then
   assert(not w.texturePath:find("PortraitTrim.tga",1,true))
   assert(not w.texturePath:find("Dusk.tga",1,true))
   assert(not w.texturePath:find("Undead.tga",1,true))
  end
 end
end
local function noDungeonRail()
 assert(not visibleText("PINNED") and not visibleText("Readiness") and not visibleText("DUNGEON"))
end
cmd("settings")
local body=assert(find("Appearance")).parent
assert(body.drawWidth==842 and body.drawHeight==558 and body.drawScale==1)
for _,s in ipairs({"General","Notifications","Market settings","Desktop","Help"}) do assert(visibleText(s),s) end
noCharacterArt();noDungeonRail()
local old=F.db.options.humor
click("Notifications");click("Personal remarks");assert(F.db.options.humor~=old)
click("Market settings");assert(find("Auto scan") and not find("Card density"));noDungeonRail()
cmd("prof");noCharacterArt();noDungeonRail()
assert(not visibleText("PROFESSIONS") and not find("Plan skill") and not find("Recipes"));click("Tools");assert(find("Supplies"))
click("Supplies");assert(not find("Open guide") and not find("Craft queue") and find("Queue") and visibleText("PROFESSIONS"))
cmd("sfk");noCharacterArt();assert(visibleText("Readiness") and find("Pin here"))
cmd("settings");click("Help");click("Commands");noCharacterArt();noDungeonRail()
assert(body.drawWidth==611 and body.drawScale==1.30 and body.parent.drawWidth==842)
cmd("markets");assert(body.drawScale==1 and body.parent.drawWidth==611)
assert(visibleText("MARKETS") and find("My items"));noCharacterArt();noDungeonRail()
-- All reported skills must remain accessible and no wheel handler may leak to Settings.
F.ranks=function()
 local r={};for _,s in ipairs(F.specs) do r[s[2]]={94,150} end;return r
end
cmd("prof");assert(find("Blacksmithing") and not find("Engineering"))
assert(body.wheel and body.scripts.OnMouseWheel)
for i=1,2 do body.scripts.OnMouseWheel(body,-1) end;assert(find("Engineering") and not find("Blacksmithing"))
for i=1,2 do body.scripts.OnMouseWheel(body,1) end;assert(find("Blacksmithing") and not find("Engineering"))
cmd("settings");assert(not body.wheel and not body.scripts.OnMouseWheel)
click("Appearance");click("Edit layout");assert(visibleText("Live layout preview"))
local current=F.dashboard()
local function previewCard(name)
 for _,w in ipairs(widgets) do
  if w:visible() and w.kind=="text" and w.txt==name and w.anchor and w.anchor[4] and w.anchor[4]>=532 then return w end
 end
end
assert(previewCard("Wealth"))
click("Visible");assert(not previewCard("Wealth"))
click("Hidden");assert(previewCard("Wealth"))
click("Done");assert(not visibleText("Live layout preview"))
assert(F.dashboard()==current)
print("PASS: UI-002/003/004/005/006 workspace geometry, context rails, settings, profession wheel and live layout preview")
