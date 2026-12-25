-- UI-001/003/006/007: appearance, density and non-destructive branding.
local portrait
function SetPortraitTexture(t,unit) if unit=="player" then portrait=t end end
event("PLAYER_LOGIN")
function UnitRace() return "Orc","Orc",2 end
local cmd=SlashCmdList.FORGE
local function visible(s)
 for _,w in ipairs(widgets) do if w:visible() and w.txt==s then return w end end
end
local function same(c,d)
 return c and d and c[1]==d[1] and c[2]==d[2] and c[3]==d[3]
end
cmd("settings")
local root=assert(FORGE_MainPanel)
local body=assert(find("Classic")).parent
local d,rows=F.dashboard()
local function signature()
 local parts={}
 for _,r in ipairs(rows) do parts[#parts+1]=r.id..":"..r.size..":"..tostring(r.on) end
 return table.concat(parts,",")
end
local saved=signature()
local theme,name=F.uiTheme();assert(name=="Classic" and same(root.bg,theme.root))
assert(visible("H U G I N") and visible("H U G I N").fontSize==17)
click("Classic");theme,name=F.uiTheme()
assert(name=="Slate" and F.db.options.theme=="Slate" and same(root.bg,theme.root) and same(body.bg,theme.body))
assert(same(visible("H U G I N").color,theme.gold))
click("Slate");theme,name=F.uiTheme();assert(name=="Classic" and F.db.options.theme=="Classic" and same(root.bg,theme.root))
assert(not find("Theme: Undercity"))
F.db.options.theme="invalid";F.db.options.density="invalid"
cmd("settings");assert(find("Classic") and find("Standard"))
local function checkDensity(expected)
 local pages=F.arrange(rows,false)
 local seen={}
 for _,p in ipairs(pages) do
  local last={}
  for _,v in ipairs(p) do
   local delta=expected=="Compact" and -1 or expected=="Expanded" and 1 or 0
   assert(v.size==math.max(1,math.min(3,v.r.size+delta)))
   assert(v.y+v.h<=358 and v.y>=(last[v.x] or 0) and not seen[v.r.id])
   last[v.x]=v.y+v.h;seen[v.r.id]=true
  end
 end
 for _,r in ipairs(rows) do assert(r.on==(seen[r.id] or false)) end
 assert(signature()==saved)
 return pages
end
checkDensity("Standard")
click("Expanded");assert(F.overviewDensity()=="Expanded");checkDensity("Expanded")
click("Compact");assert(F.overviewDensity()=="Compact");checkDensity("Compact")
click("Edit layout");assert(find("Density: Compact") and visible("Live layout preview"))
local function preview()
 local pages=F.arrange(rows,false)
 for _,v in ipairs(pages[1]) do
  local found
  for _,w in ipairs(widgets) do
   if w:visible() and w.kind=="tex" and w.drawWidth==139 and w.anchor and
      math.abs(w.anchor[4]-(532+v.x*(142/426)))<.001 and
      math.abs(w.anchor[5]+203+v.y*.72)<.001 and
      math.abs(w.drawHeight-(v.h*.72-3))<.001 then found=true;break end
  end
  assert(found,"preview does not match layout for "..v.r.id)
 end
end
assert(visible("Session recap") and visible("Intelligence / Quest"))
local old=rows[1].size
rows[1].size=2
cmd("settings");click("Edit layout");preview()
rows[1].size=old
click("Density: Compact");assert(F.overviewDensity()=="Standard");checkDensity("Standard")
assert(visible("Session recap") and visible("Intelligence / Quest"))
assert(root.drawHeight==622)
click("Done")
local function scene()
 for _,w in ipairs(widgets) do
  if w:visible() and type(w.texturePath)=="string" and w.texturePath:find("Dusk.tga",1,true) then return w end
 end
end
assert(F.raven and F.raven:find("Hugin.tga",1,true))
assert(F.mark and F.mark~=F.raven and F.mark:find("Mark.tga",1,true))
local branded=false
for _,w in ipairs(widgets) do
 if w:visible() and w.texturePath==F.mark and w.drawWidth==28 then branded=true end
end
assert(branded and not find("< Back"))
assert(root.drawWidth==866 and root.drawHeight==486)
assert(portrait and portrait:visible() and portrait.drawWidth==88 and portrait.drawHeight==88)
assert(find("Session recap") and find("All tips"))
local art=assert(scene())
assert(art.drawHeight==155 and art.drawWidth==842)
assert(math.abs(art.anchor[4]+art.drawWidth-842)<.01 and art.uv[3]>0 and art.uv[4]<1)
local name=assert(visible(UnitName("player")))
assert(name.anchor[4]+name.drawWidth<=450)
cmd("markets");assert(not scene() and root.drawHeight==662 and not portrait:visible())
cmd("settings");click("Classic");local slate=F.uiTheme()
cmd("markets");assert(same(root.bg,slate.root) and same(body.bg,slate.body))
cmd("home");assert(scene() and signature()==saved and F.dashboard()==d)
function UnitRace() return "Undead","Scourge",5 end
cmd("home");assert(not scene())
local undead
for _,w in ipairs(widgets) do
 if w:visible() and type(w.texturePath)=="string" and w.texturePath:find("Undead.tga",1,true) then undead=w end
end
assert(undead and F.db.options.theme=="Slate")
print("PASS: theme persistence and fallback, chrome recolor, non-destructive Overview density and preview, banner bounds and Hugin header")
