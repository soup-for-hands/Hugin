local _,F=...
local names={"Default","Leveling","Adventurer","Merchant","Minimal","Custom"}
local sizes={"Compact","Standard","Expanded"}
local heights={70,112,162}
-- Shared appearance roles for the main workspace and its dashboard.
local palettes={
 Classic={gold={0.72549,0.60784,0.38431},paper={0.87451,0.84706,0.77647},muted={0.70196,0.67059,0.59608},root={0.07059,0.06667,0.05882},body={0.0902,0.08627,0.07059},card={0.13725,0.12157,0.09804},side={0.09804,0.0902,0.07059},line={0.31765,0.27843,0.2},button={0.16078,0.1451,0.11765},active={0.25098,0.20784,0.12941}},
 Slate={gold={.89,.77,.53},paper={.92,.94,.96},muted={.70,.75,.80},root={.061,.075,.09},body={.082,.10,.12},card={.115,.137,.16},side={.071,.085,.103},line={.25,.32,.38},button={.13,.16,.19},active={.19,.25,.30}}
}
local themes={"Classic","Slate"}
function F.uiTheme()
 local o=F.db and F.db.options or {}
 local name=palettes[o.theme] and o.theme or "Classic"
 return palettes[name],name
end
function F.overviewDensity()
 local o=F.db and F.db.options or {}
 return o.density=="Compact" and "Compact" or o.density=="Expanded" and "Expanded" or "Standard"
end
function F.summarySpacing()
 return ({Compact=-5,Expanded=16})[F.overviewDensity()] or 0
end
local function nextChoice(list,current)
 for i,v in ipairs(list) do if v==current then return list[i%#list+1] end end
 return list[1]
end
function F.cycleTheme()
 local _,name=F.uiTheme()
 F.db.options.theme=nextChoice(themes,name)
end
function F.cycleDensity()
 F.db.options.density=nextChoice(sizes,F.overviewDensity())
end

-- Each preset is copied on first use. Edits belong to the current character.
local defs={
 Default={"Wealth1","Training2","Professions3","Advice1","Pinned3","Readiness2"},
 Leveling={"Training3","Professions3","Advice2","Readiness2","Session2"},
 Adventurer={"Pinned3","Readiness3","Training2","Session2","Advice2"},
 Merchant={"Wealth2","Markets2","Supplies2","Professions3","Readiness2","Session1"},
 Minimal={"Training1","Advice1","Wealth1"},
 Custom={"Advice2","Training2","Readiness2","Pinned3","Professions3"}
}
local all={"Wealth","Training","Professions","Pinned","Readiness","Advice","Session","Markets","Supplies","Journal","Milestones"}
local function defaults(name)
 local rows,seen={},{}
 for _,v in ipairs(defs[name]) do
  local id=v:sub(1,-2);seen[id]=true
  rows[#rows+1]={id=id,size=tonumber(v:sub(-1)),on=true}
 end
 for _,id in ipairs(all) do if not seen[id] then rows[#rows+1]={id=id,size=2,on=false} end end
 return rows
end
function F.dashboard()
 local db=F.db
 db.layout12=db.layout12 or {profile="Default",profiles={}}
 local d=db.layout12
 if not defs[d.profile] then d.profile="Default" end
 -- Only move an untouched copy of the old default. Preserve all custom edits.
 if not d.intel21 then
  local prev=d.profiles.Default
  if prev and #prev==#all then
   local old={"Wealth1","Training2","Professions3","Pinned3","Readiness2","Advice1","Session2","Markets2","Supplies2","Journal2","Milestones2"}
   local same=true
   for i,r in ipairs(prev) do
    if r.id..r.size~=old[i] or r.on~=(i<=6) then same=false;break end
   end
   if same then table.insert(prev,4,table.remove(prev,6)) end
  end
  d.intel21=true
 end
 if not d.profiles[d.profile] then d.profiles[d.profile]=defaults(d.profile) end
 return d,d.profiles[d.profile]
end
function F.arrange(rows,hidden,density)
 density=density or F.overviewDensity()
 local shift=density=="Compact" and -1 or density=="Expanded" and 1 or 0
 -- Behåll ordningen inom varje kolumn. Välj den jämnaste fördelningen som ryms.
 local pages={}
 local function arrangePage(items)
  local best,delta
  local function visit(i,left,right,mask)
   if left>364 or right>364 then return end
   if i>#items then
    local diff=math.abs(left-right)
    if not delta or diff<delta then best,delta=mask,diff end
    return
   end
   local h=items[i].h+6
   if left<=right then visit(i+1,left+h,right,mask) end
   if i>1 then visit(i+1,left,right+h,mask+2^(i-1)) end
   if left>right then visit(i+1,left+h,right,mask) end
  end
  visit(1,0,0,0)
  if not best then return false end
  local y={0,0}
  for i,v in ipairs(items) do
   local col=1+math.floor(best/2^(i-1))%2
   v.x=(col-1)*426;v.y=y[col];y[col]=y[col]+v.h+6
  end
  return true
 end
 local items={}
 for _,r in ipairs(rows) do
  if r.on and not (hidden and r.id=="Journal") then
   local size=math.max(1,math.min(3,r.size+shift))
   items[#items+1]={r=r,size=size,h=heights[size]}
   if not arrangePage(items) then
    local overflow=table.remove(items)
    pages[#pages+1]=items;items={overflow};arrangePage(items)
   end
  end
 end
 pages[#pages+1]=items
 return pages
end
function F.readiness()
 local value,cap,broken,first=0,0,0
 for slot=1,18 do
  local n,m=F.safe(GetInventoryItemDurability,slot)
  if n and m and m>0 then
   value=value+n;cap=cap+m
   if n==0 then broken=broken+1;first=first or F.slotNames[slot] end
  end
 end
 local free,seen=0,false
 local c=C_Container
 for i=0,NUM_BAG_SLOTS or 4 do
  local n,family=F.safe(c and c.GetContainerNumFreeSlots or GetContainerNumFreeSlots,i)
  if n and (family or 0)==0 then free=free+n;seen=true end
 end
 local hearth="Unknown"
 local count=F.count(6948)
 if count==0 then hearth="Not in bags"
 elseif count then
  local start,duration,enabled=F.safe(c and c.GetItemCooldown or GetItemCooldown,6948)
  if start and duration and enabled~=0 and enabled~=false then
   local sec=start+duration-GetTime()
   hearth=sec>0 and math.ceil(sec/60).." min" or "Ready"
  end
 end
 return cap>0 and math.floor(100*value/cap+.5).."%" or "—",seen and tostring(free) or "—",hearth,broken,first
end
local function milestone(p,title)
 table.insert(p.log,1,{date("%Y-%m-%d"),title,GetZoneText() or ""})
 p.log[101]=nil
end

-- Arm a target only after a below-target observation. This makes the
-- first login and setting an already-met target silent.
function F.observeGoal(kind,value)
 local db=F.db
 local target=(db.goals16 or {})[kind]
 if not target or not value then return end
 local p=db.progress12
 p.goalState=p.goalState or {}
 p.achieved=p.achieved or {}
 local k=kind.."/"..target
 if p.achieved[k] then return end
 if value<target then p.goalState[kind]=target;return end
 if p.goalState[kind]~=target then return end
 p.goalState[kind]=nil
 p.achieved[k]=true
 local title="Goal  ·  "..(kind=="Gold" and target.."g saved" or kind.." "..target)
 milestone(p,title)
 F.sessionGoal=title
 if F.goalNotice then F.goalNotice(kind,target,title) end
 return target
end
-- Only a newly equipped item can finish a tracked upgrade. Bag and mail
-- events may represent resale inventory. Seed the baseline at login.
local worn={}
function F.observeEquipment(initial)
 local tracked=F.db.trackedGear
 local now={}
 for slot=1,18 do
  local id=F.safe(GetInventoryItemID,"player",slot)
  if id then now[id]=true end
 end
 if not initial and tracked then
  local p=F.db.progress12
  for id in pairs(now) do
   if tracked[id] and not worn[id] then
    tracked[id]=nil
    if F.db.gearHints then F.db.gearHints[id]=nil end
    p.equipped=p.equipped or {}
    if not p.equipped[id] then
     p.equipped[id]=true
     local fact=F.gearFacts[id]
     local title="Equipped  ·  "..(fact and fact[2] or "Item #"..id)
     milestone(p,title)
     F.sessionGoal=title
    end
   end
  end
 end
 worn=now
end
function F.observeProgress()
 local db=F.db
 db.progress12=db.progress12 or {best={},log={}}
 local lv=UnitLevel("player")
 if not lv or lv<1 then return end
 local p=db.progress12
 local function note(key,n,title,step)
  local prev=p.best[key]
  local target=F.observeGoal(title,n)
  if not n or n<1 or prev and n<=prev then return end
  p.best[key]=n
  local mark=math.floor(n/step)*step
  if prev and prev<mark and mark~=target then milestone(p,title.." "..mark) end
 end
 note("level",lv,"Level",1)
 local ranks=F.ranks()
 F.observeSkills(ranks)
 for name,r in pairs(ranks) do note(name,r[1],name,25) end
 if db.goals16 and db.goals16.Gold then F.observeGoal("Gold",GetMoney()/10000) end
 F.updateRoute(ranks)
end

local professionPages={Professions=true,Supplies=true,Smithing=true,Guide=true,Recipes=true,
 Catalogue=true,Craft=true,Planner=true,Forecast=true,Crates=true,Fill=true,Profit=true,
 CraftFilters=true,Shopping=true,Queue=true,Sourcing=true,Steps=true}
local dungeonPages={Dungeons=true,Picks=true,Route=true,Run=true,Tracker=true,Loot=true,
 Quests=true,Quest=true,Gear=true}
function F.workspaceContext(page)
 if professionPages[page] then return "Professions" end
 if dungeonPages[page] then return "Dungeons" end
 if page=="Settings" or page=="MarketSettings" then return nil end
 if F.tradePages[page] or page=="Sale" or page=="Worth" or page=="Exit" then return "Markets" end
end

function F.hasRail(page)
 if page=="Professions" or page=="Quests" or page=="Dungeons" or page=="Guide" or page=="Smithing" then return nil end
 return F.workspaceContext(page)
end

function F.createDashboard(root,ui)
 local theme=F.uiTheme()
 local gold,light,muted=theme.gold,theme.paper,theme.muted
 local frame=CreateFrame("Frame",nil,root)
 frame:SetPoint("TOPLEFT",root,"TOPLEFT",12,-52);frame:SetSize(842,558)
 local pools,counters={},{}
 local function take(kind,make,x,y,w,h)
  local pool=pools[kind] or {};pools[kind]=pool
  local i=(counters[kind] or 0)+1;counters[kind]=i
  local o=pool[i] or make();pool[i]=o
  o:ClearAllPoints();o:SetPoint("TOPLEFT",frame,"TOPLEFT",x,-y);o:SetSize(w,h);o:Show()
  return o
 end
 local function line(x,y,w,h,s,color,size,align)
  local t=take("text",function() return ui.text(frame,0,0,100,"") end,x,y,w,h)
  ui.font(t,size or 14);if t.SetWordWrap then t:SetWordWrap(true) end;t:SetTextColor(unpack(color or light));t:SetJustifyH(align or "LEFT");t:SetText(s)
  return t
 end
 local function rect(x,y,w,h,r,g,b,a)
  local t=take("rect",function() return frame:CreateTexture(nil,"BACKGROUND") end,x,y,w,h)
  if t.SetColorTexture then t:SetColorTexture(r,g,b,a or 1) end
 end
 local function surface(x,y,w,h,role,a)
  local c=theme[role];rect(x,y,w,h,c[1],c[2],c[3],a)
 end
 local function art(x,y,w,h,path)
  local t=take("art",function() return frame:CreateTexture(nil,"ARTWORK") end,x,y,w,h)
  t:SetTexture(path)
  -- Texturer återanvänds även för porträtt och andra bilder.
  if t.SetTexCoord then t:SetTexCoord(0,1,0,1) end
  return t
 end
 local function btn(x,y,w,h,s,fn,on,plain)
  local b=take("button",function() return ui.button(frame,0,0,100,26,"") end,x,y,w,h)
  if b.hoverFill and b.hoverFill.SetAlpha then b.hoverFill:SetAlpha(1) end
  if b.hoverFill and b.hoverFill.SetColorTexture then b.hoverFill:SetColorTexture(gold[1],gold[2],gold[3],.12) end
  ui.font(b.t,14);if b.t.SetWordWrap then b.t:SetWordWrap(h>=38) end;b.t:SetJustifyH("CENTER");b:RegisterForDrag();b.t:SetSize(w-14,h);b.t:SetText(s);b.t:SetTextColor(unpack(on and gold or light))
  local c=on and theme.active or theme.button
  b:SetBackdropColor(c[1],c[2],c[3],plain and 0 or on and .96 or .44)
  b:SetBackdropBorderColor(0,0,0,0)
  b:SetScript("OnEnter",function(self) self.t:SetTextColor(unpack(gold)) end)
  b:SetScript("OnLeave",function(self) self.t:SetTextColor(unpack(on and gold or light)) end)
  b:SetScript("OnClick",fn);b:SetScript("OnDragStart",nil);b:SetScript("OnDragStop",nil)
  return b
 end
 local folder="Interface\\AddOns\\FORGE\\Art\\"
 local editing,sheet,reset,drag=false,1,false,nil
 local previewSheet=1
 local function repaint() ui.refresh() end
 local function edit(v) editing=v;sheet=1;previewSheet=1;reset=false;drag=nil;repaint() end
 local function compact(preview)
  if editing and not preview then return false end
  local d,rows=F.dashboard()
  if d.profile~="Default" then return false end
  for i,r in ipairs(rows) do
   local key=defs.Default[i]
   if key and (not r.on or r.id..r.size~=key) or not key and r.on then return false end
  end
  return true
 end
 local function layout(d,rows)
  line(15,1,430,36,"Customize Overview",light,23)
  btn(453,3,232,31,"Density: "..F.overviewDensity(),function() F.cycleDensity();previewSheet=1;repaint() end,false,true)
  btn(696,3,140,31,"Done",function() edit(false) end,true)
  for i,name in ipairs(names) do
   local profile=name
   btn(10+(i-1)*139,47,133,30,name,function() d.profile=profile;previewSheet=1;reset=false;repaint() end,d.profile==name)
  end
  line(17,81,810,29,"Drag or use Up and Down to reorder. Density adjusts detail without changing saved module sizes.",muted,13)
  local handles={}
  local function move(i,j)
   if i==j or not rows[j] then return end
   table.insert(rows,j,table.remove(rows,i));reset=false;repaint()
  end
  for i,row in ipairs(rows) do
   local ix,r=i,row
   local y=115+(ix-1)*36
   local disabled=r.id=="Journal" and F.db.options.hideJournal
   local h=btn(10,y,183,31,"::     "..(r.id=="Advice" and "Intelligence" or r.id),function() end,false,true)
   h.t:SetJustifyH("LEFT");handles[ix]=h
   h:RegisterForDrag("LeftButton")
   h:SetScript("OnDragStart",function() drag=ix;h.t:SetTextColor(unpack(gold)) end)
   h:SetScript("OnDragStop",function()
    local from=drag;drag=nil
    if from then for j,v in ipairs(handles) do if j~=from and v.IsMouseOver and v:IsMouseOver() then move(from,j);return end end end;repaint()
   end)
   if ix>1 then btn(196,y,49,31,"Up",function() move(ix,ix-1) end) end
   if ix<#rows then btn(248,y,55,31,"Down",function() move(ix,ix+1) end) end
   btn(307,y,98,31,sizes[r.size],function() r.size=r.size%3+1;reset=false;repaint() end)
   if disabled then line(410,y,96,31,"Journal off",muted)
   else btn(410,y,96,31,r.on and "Visible" or "Hidden",function() r.on=not r.on;reset=false;repaint() end,r.on) end
  end
  local pages=F.arrange(rows,F.db.options.hideJournal)
  -- Standardprofilens sex rader ersätts av modulplaceringen vid första ändringen.
  local standard=compact(true)
  if standard then
   pages={{}}
   local pitch=70+F.summarySpacing()
   for i,id in ipairs({"Wealth","Training","Professions","Pinned","Intelligence / Quest","Readiness"}) do
    pages[1][i]={x=i<=3 and 0 or 426,y=((i-1)%3)*pitch,h=pitch-1,r={id=id}}
   end
  end
  previewSheet=math.min(previewSheet,#pages)
  surface(520,115,312,395,"root",.96)
  line(532,120,286,25,"Live layout preview",gold,15)
  surface(532,152,288,46,"active")
  line(537,157,278,36,"Character banner",muted,12,"CENTER")
  for _,pos in ipairs(pages[previewSheet]) do
   local x=532+pos.x*(142/426)
   local y=203+pos.y*.72
   surface(x,y,139,pos.h*.72-3,"card",.95)
   line(x+3,y+3,133,math.min(24,pos.h*.72-6),pos.r.id=="Advice" and "Intelligence" or pos.r.id,light,12,"CENTER")
  end
  if standard then
   local footer=358+F.summarySpacing()*3*.72
   surface(532,footer,281,28,"card",.95)
   line(535,footer,275,28,"Session recap",gold,12,"CENTER")
  end
  if #pages[previewSheet]==0 then line(538,237,276,24,"No visible modules",muted,12,"CENTER") end
  if #pages>1 then
   btn(533,470,72,28,"<",function() previewSheet=math.max(1,previewSheet-1);repaint() end)
   line(609,470,133,28,previewSheet.." / "..#pages,light,13,"CENTER")
   btn(747,470,72,28,">",function() previewSheet=math.min(#pages,previewSheet+1);repaint() end)
  end
  line(15,519,535,32,d.profile.."    /    "..#pages.." page"..(#pages==1 and "" or "s").."    ·    Saved for "..UnitName("player"),muted)
  btn(623,519,208,32,reset and "Confirm reset" or "Reset this profile",function()
   if reset then d.profiles[d.profile]=defaults(d.profile);reset=false else reset=true end;repaint()
  end)
 end
 local function header(h,db)
  local first,surname=UnitName("player")
  local name=F.safe(GetUnitName,"player") or first
  if name==first and type(surname)=="string" and surname~="" and surname~=F.safe(GetRealmName) then
   name=first.." "..surname
  end
  local scene=F.homeArt()
  surface(0,0,842,h,"root",1)
  if scene then
   local orc=scene=="Orc"
   local backdrop=take("scene",function() return frame:CreateTexture(nil,"BACKGROUND",nil,2) end,0,0,842,h)
   backdrop:SetTexture(folder..(orc and "Dusk" or scene)..".tga")
   -- Fill the header without stretching. The undead canvas has unused space below.
   local full=orc and 1 or 155/256
   local span=full*h*(orc and 768/210 or 512/155)/842
   if backdrop.SetTexCoord then backdrop:SetTexCoord(0,1,(full-span)/2,(full+span)/2) end
   local shade=take("shade",function() return frame:CreateTexture(nil,"BORDER") end,0,0,842,h)
   if shade.SetGradient and CreateColor then
    shade:SetColorTexture(.04,.035,.03,1)
    shade:SetGradient("HORIZONTAL",CreateColor(1,1,1,.91),CreateColor(1,1,1,.03))
   elseif shade.SetColorTexture then shade:SetColorTexture(.04,.035,.03,.35) end
  end
  local sz=88
  local portrait=art(16,26,sz,sz,nil);F.safe(SetPortraitTexture,portrait,"player")
  art(12,22,sz+8,sz+8,folder.."PortraitTrim.tga")
  local spec,profiles,known=F.upSpec()
  local cls=known and profiles[spec][1].." " or ""
  local x=sz+35
  local width=scene and 325 or 680
  line(x,18,width,37,name,light,24)
  line(x,53,scene and 322 or width,34,"Level "..UnitLevel("player").."   ·   "..UnitRace("player").." "..cls..UnitClass("player"),light,14)
  local guild=F.safe(GetGuildInfo,"player")
  line(x,88,scene and 320 or width,26,GetZoneText()..(guild and "   ·   "..guild or ""),muted,13)
  if h>130 then
   if db.options.humor then
    local msg=F.remark()
    if msg:find("budget") then
     local _,rows=F.dashboard()
     local economy=false
     for _,r in ipairs(rows) do if r.on and (r.id=="Markets" or r.id=="Wealth") then economy=true end end
     if not economy then msg="Whenever you're ready, "..UnitName("player").."." end
    end
    line(14,117,scene and 413 or 790,34,msg,muted,13)
   end
  end
  surface(0,h,842,1,"line")
 end
 local function showDungeon(d)
  if d then ui.dungeon(d[1],"Loot") else ui.go("Dungeons") end
 end
 local function module(pos,db,ranks,snap,visible)
  local x,y,h=pos.x,167+pos.y,pos.h
  local id,sz=pos.r.id,pos.size
  local big=sz==3
  local d=F.byCode[db.pin12]
  local dest=({Wealth="Recap",Session="Recap"})[id] or id
  local fn=function() ui.go(dest) end
  surface(x+9,y+h-1,398,1,"line",.68)
  local function info(dy,s,c,size,height) line(x+15,y+dy,386,height or 22,s,c,size) end
  local function marketTip(at,tip)
   local b=btn(x+8,y+at,400,24,tip.kind.." "..tip.name.." ×"..tip.n.." · "..F.money(tip.value)..(tip.kind=="Sell" and " net est." or " profit est."),
    function() ui.go(tip.page) end,false,true)
   b.t:SetJustifyH("LEFT");ui.font(b.t,13);b.t:SetTextColor(unpack(gold))
  end
  if id=="Pinned" then
   if big then art(x,y+1,416,112,folder.."Keep.tga") end
   fn=function() showDungeon(d) end
   info(big and 49 or 30,d and d[2] or "Choose a dungeon",light,big and 19 or 15,33)
   if sz>1 then
    local run=visible.run
    local v=visible.quest
    if v then
     -- Separate hit areas keep the dungeon title linked to boss loot.
     local top=big and 81 or 66
     btn(x,y,416,top,"",fn,false,true);fn=nil
     local b=btn(x+8,y+top,400,40,v.state.."  ·  "..v.q[3],function() ui.quest(v.q) end,false,true)
     b.t:SetJustifyH("LEFT");ui.font(b.t,13)
    end
    if big or not v then
     info(big and 126 or 72,run and (run.c.active.." in log   ·   "..run.c.ready.." ready   ·   "..run.slots.." upgrade slots") or "Select a dungeon and choose Pin here.",muted,13)
    end
   end
  elseif id=="Wealth" then
   local _,layout=F.dashboard()
   local hasMarket=false
   for _,r in ipairs(layout) do if r.id=="Markets" and r.on then hasMarket=true end end
   local tip=not hasMarket and F.marketNextAction()
   if tip then
    info(23,ui.coin(GetMoney()),light,sz==1 and 14 or 18,24)
    btn(x,y,416,46,"",fn,false,true);fn=nil
    marketTip(sz==1 and 46 or 49,tip)
   else info(31,ui.coin(GetMoney()),light,18,31) end
   if sz>1 and not tip and db.goals16 and db.goals16.Gold then info(72,"Savings   "..db.goals16.Gold.."g   /   Free   "..F.money(F.spendable()),muted)
   elseif sz>1 and not tip then info(72,"This session    "..(snap.net>0 and "+" or "")..F.money(snap.net),muted) end
   if big then
    local prev=db.sessions[1]
    info(112,prev and prev.balance and "Last logout    "..F.money(prev.balance) or "No prior balance recorded.",muted)
   end
  elseif id=="Training" then
   fn=ui.training
   local msg,key,row=F.trainingTip(sz>1)
   info(29,msg or "Browse class training",light,sz==1 and 13 or 14,sz==1 and 37 or 46)
   if sz>1 then info(77,"View spells and ranks",muted,13) end
   if big and row and row[5] then info(113,F.spellLabel(row).."    ·    "..F.money(row[5]).." reference",muted) end
  elseif id=="Readiness" then
   fn=nil
   local durability,space,hearth,broken=F.readiness()
   local damage=broken>0 and broken.." broken" or "Durability   "..durability
   info(32,damage.."       ·       Free slots   "..space,broken>0 and {1,.59,.42} or light)
   if sz>1 then info(69,"Hearthstone    "..hearth,muted) end
   if big then info(110,"General bags only. Durability is the equipped total.",muted,13,38) end
  elseif id=="Professions" then
   local i=0
   for _,skill in ipairs(F.specs) do
    local name=skill[2];local a=ranks[name]
    if a and i<(big and 6 or sz==2 and 4 or 2) then
     local bx=x+15+i%2*199;local by=y+26+math.floor(i/2)*40
     local b=btn(bx-7,by,198,24,name.."   "..a[1].." / "..(a[2] or "?"),function() ui.skill(name) end,false,true)
     b.t:SetJustifyH("LEFT");ui.font(b.t,13)
     if a[2] and a[2]>0 then
      surface(bx,by+24,178,3,"line")
      local w=math.floor(178*math.min(1,a[1]/a[2])+.5)
      if w>0 then surface(bx,by+24,w,3,"gold") end
     end
     i=i+1
    end
   end
   if i==0 then info(31,"Open a profession in WoW to read your skills.",muted) end
  elseif id=="Advice" then
   local tips=F.advice(ranks,visible)
   if #tips==0 then info(32,"All quiet for now.",muted)
   else
    local first=tips[1]
    line(x+209,y+5,158,20,F.intelLabel(first),first.urgent and {1,.59,.42} or muted,13,"RIGHT")
   end
   for j=1,math.min(sz,#tips) do
    local t=tips[j];local b=btn(x+8,y+28+39*(j-1),400,38,t.title,function() ui.follow(t) end,false,true)
    b.t:SetJustifyH("LEFT");ui.font(b.t,13)
    b:SetScript("OnEnter",function(self)
     self.t:SetTextColor(unpack(gold))
     if GameTooltip and GameTooltip.AddLine then
      GameTooltip:SetOwner(self,"ANCHOR_RIGHT");GameTooltip:ClearLines()
      GameTooltip:AddLine(t.title,1,.8,.42,true)
      GameTooltip:AddLine(t.reason,.91,.9,.86,true)
      GameTooltip:Show()
     end
    end)
    b:SetScript("OnLeave",function(self)
     self.t:SetTextColor(unpack(light));if GameTooltip then GameTooltip:Hide() end
    end)
   end
  elseif id=="Session" then
   info(32,snap.mins.." min    ·    "..(snap.xp and snap.xp.." XP" or "XP unavailable"))
   if sz>1 then info(69,snap.xp and snap.mins>0 and math.floor(snap.xp*60/snap.mins).." XP / hour" or "Since login or reload",muted) end
   if big then info(113,"Zone    "..GetZoneText(),muted) end
  elseif id=="Markets" then
   local tip=F.marketNextAction()
   if tip then
    btn(x,y,416,28,"",fn,false,true);fn=nil;marketTip(31,tip)
   else
    local deals=F.watchSignals()
    if #deals==0 then info(33,"No supported trade yet. Open Markets.",muted) end
    for i=1,math.min(sz,#deals) do
     local v=deals[i];info(31+38*(i-1),v.name.."    ·    "..F.money(v.price)..(v.hit and "    ·    At target" or ""),v.hit and {.46,.92,.59} or light,14,32)
    end
   end
  elseif id=="Supplies" then
   local p=db.plan
   info(30,p and p.route and p.label or p and p.n and p.label and p.n.." x "..p.label or "No materials reserved.",light,14,35)
   if p and p.hold and sz>1 then local _,_,cost=F.rows(p.hold);info(74,"Missing supplies    "..F.money(cost),muted) end
   if big and p then info(112,p.steps and "Reserve adjusts through skill "..p.stop or "Check the batch before buying.",muted) end
  else
   local n=0
   if id=="Journal" then
    local keys={};for k in pairs(db.goals16 or {}) do keys[#keys+1]=k end;table.sort(keys)
    for _,k in ipairs(keys) do
     local s,done=F.goalLabel({kind=k,target=db.goals16[k]},ranks)
     if not done and n<sz then info(28+n*40,s,light,14,38);n=n+1 end
    end
   end
   for _,v in ipairs(id=="Journal" and db.notes or db.progress12.log) do
    if not v.done and n<sz then
     info(28+n*40,v.text or v[2].."    ·    "..v[1],light,14,38);n=n+1
    end
   end
   if n==0 then info(32,id=="Journal" and "Add a note or goal." or "Your next level or skill milestone will appear here.",muted,13) end
   if id=="Milestones" then fn=function() ui.go("Milestones") end end
  end
  info(5,id=="Advice" and "Hugin Intelligence" or id,gold,15)
  if fn then
   local reach=(id=="Professions" or id=="Advice") and 28 or h
   local b=btn(x,y,416,reach,"",fn,false,true)
   if b.hoverFill and b.hoverFill.SetAlpha then b.hoverFill:SetAlpha(.44) end
   b:SetScript("OnEnter",function(self) self:SetBackdropBorderColor(gold[1],gold[2],gold[3],.8) end)
   b:SetScript("OnLeave",function(self) self:SetBackdropBorderColor(0,0,0,0) end)

  end
 end
 local function rail(page,code)
  local x=627
  -- Align the 416px contextual column with the centered workspace.
  local line=function(x,y,...) return line(x,y-56,...) end
  local rect=function(x,y,...) return rect(x,y-56,...) end
  local art=function(x,y,...) return art(x,y-56,...) end
  local btn=function(x,y,...) return btn(x,y-56,...) end
  local db=F.db
  local c=theme.card;rect(x,126,215,416,c[1],c[2],c[3],.94)
  local context=F.workspaceContext(page)
  if context=="Professions" then
   line(x+15,145,185,23,"PROFESSIONS",gold,14)
   local queued=0;for _,n in pairs(F.tradeDB().queue) do queued=queued+n end
   local p=db.plan
   local y=181
   if p and p.label then line(x+15,y,185,47,p.label,light,14);y=y+51 end
   if queued>0 then line(x+15,y,185,25,queued.." crafts queued",muted,14);y=y+38 end
   local function link(target,title)
    if target==page then return end
    btn(x+12,y,191,35,title,function() ui.go(target) end,false,true)
    y=y+44
   end
   link("Professions","Professions")
   link("Supplies","Supplies")
   link("Queue","Queue")
   link("Profit","Craft profit")
   return
  end
  if context=="Markets" then
   line(x+15,145,185,23,"MARKETS",gold,14)
   line(x+15,177,185,28,ui.coin(GetMoney()),light,16)
   local group=({Depth="Markets",Radar="Markets",History="Inventory",Ledger="Portfolio",Sales="Portfolio",Scanner="Markets",Deals="Inventory",Target="Inventory",Accumulate="Markets",Raids="Markets"})[page] or page
   for i,v in ipairs({{"Markets","Opportunities"},{"Inventory","My items"},{"Portfolio","Portfolio"}}) do
    local dst=v[1]
    btn(x+12,214+(i-1)*43,191,36,v[2],function() ui.go(dst) end,group==dst,group~=dst)
   end
   local c=theme.line;rect(x+15,356,185,1,c[1],c[2],c[3])
   local d=F.desk()
   line(x+15,367,185,23,"Min. gain  "..ui.coin(F.minFlip()),muted,13)
   line(x+15,391,185,23,d.last and "Last scan  "..date("%H:%M",d.last) or "No scan yet",muted,13)
   line(x+15,415,185,24,(F.screenCount or d.priced or 0).." items priced",light,14)
   btn(x+12,477,191,31,"Market settings",function() ui.go("MarketSettings") end,false,true)
   return
  end
  local d=F.byCode[code]
  local here=d and ({Route=true,Run=true,Loot=true,Quests=true,Quest=true,Gear=true})[page]
  local pin=here and d or F.byCode[db.pin12]
  art(x,126,215,80,folder.."Keep.tga")
  line(x+13,137,190,20,here and "DUNGEON" or "PINNED",gold,12)
  line(x+13,159,186,44,pin and pin[2] or "Choose a dungeon",light,15)
  if here then
   btn(x+12,218,191,30,db.pin12==code and "Unpin" or "Pin here",function()
    if db.pin12==code then db.pin12=nil else db.pin12=code end
    repaint()
   end,true)
  else btn(x+12,218,191,30,pin and "Bosses & loot" or "Browse dungeons",function() showDungeon(pin) end,true) end
  local durability,space,hearth,broken=F.readiness()
  if broken>0 then durability=broken.." broken" end
  line(x+15,271,180,22,"Readiness",gold,16)
  for i,t in ipairs({{"Durability",durability},{"Free slots",space},{"Hearthstone",hearth}}) do
   line(x+15,277+27*i,101,22,t[1],muted,13);line(x+104,277+27*i,95,22,t[2],light,13,"RIGHT")
  end
  local c=theme.line;rect(x+15,400,185,1,c[1],c[2],c[3])
  if here then
   local r=F.runInfo(d)
   line(x+15,412,187,24,r.c.active.." in log   ·   "..r.c.ready.." ready",gold,14)
   line(x+15,439,187,40,r.slots.." upgrade slots   ·   "..r.tracked.." tracked",muted,13)
   btn(x+12,495,191,31,page=="Run" and "Dungeon quest log" or "Run planner",function()
    if page=="Run" then ui.go("Tracker") else ui.dungeon(code,"Run") end
   end,true)
   return
  end
  if pin then
   line(x+15,416,186,46,"Your pinned dungeon",muted,14)
   btn(x+12,495,191,31,"Open dungeon",function() showDungeon(pin) end)
  end
 end
 -- Den orörda standardprofilen får en sammanhållen översikt. Egna val använder layoutmotorn.
 local function recap(y,snap,full)
  surface(0,y,842,1,"line")
  local b=btn(2,y+3,141,full and 34 or 29,"Session recap",function() ui.go("Recap") end,false,true)
  b.t:SetJustifyH("LEFT");b.t:SetTextColor(unpack(gold))
  local delta=snap.net or 0
  local text=snap.mins.." min     ·     "..(snap.xp and snap.xp.." XP" or "XP unavailable").."     ·     "..(delta>0 and "+" or "")..F.money(delta)
  if not full then text=snap.mins.." min    ·    "..F.money(delta) end
  line(151,y+3,full and 502 or 246,full and 34 or 29,text,light,13)
 end
 local function summary(db,ranks,snap,visible)
  local gap=F.summarySpacing()
  local function rule(x,y) surface(x,y,398,1,"line",.70) end
  surface(421,176,1,184+2*gap,"line")
  for _,x in ipairs({10,435}) do rule(x,230+gap*.5);rule(x,300+gap*1.5) end
  local function heading(x,y,title,icon,fn)
   art(x+2,y+20,23,23,"Interface\\Icons\\"..icon)
   line(x+34,y,121,64,title,gold,#title>14 and 13 or 15)
   if fn then btn(x,y,154,64,"",fn,false,true) end
  end
  local function value(x,y,msg,fn)
   if fn then
    local b=btn(x-7,y+6,250,52,msg,fn,false,true)
    b.t:SetJustifyH("LEFT");if b.t.SetWordWrap then b.t:SetWordWrap(true) end
   else line(x,y,239,64,msg,light,15) end
  end
  heading(10,163,"Wealth","INV_Misc_Coin_01",function() ui.go("Recap") end)
  local market=F.marketNextAction()
  if market then
   line(172,165,240,26,ui.coin(GetMoney()),light,15)
   local b=btn(165,190,250,39,market.kind.." "..market.name.." ×"..market.n.." · "..F.money(market.value)..(market.kind=="Sell" and " net est." or " profit est."),function() ui.go(market.page) end,false,true)
   b.t:SetJustifyH("LEFT");ui.font(b.t,12)
  else value(172,163,ui.coin(GetMoney())) end
  heading(10,233+gap,"Next trainer","INV_Misc_Book_11",ui.training)
  value(172,233+gap,F.trainingTip(false) or "Class training",ui.training)
  heading(10,303+2*gap,"Professions","Trade_BlackSmithing",function() ui.go("Professions") end)
  local n=0
  for _,skill in ipairs(F.specs) do
   local name=skill[2];local rank=ranks[name]
   if rank and n<2 then
    local y=306+2*gap+n*30
    local b=btn(165,y,250,24,name.."    "..rank[1].." / "..(rank[2] or "?"),function() ui.skill(name) end,false,true)
    b.t:SetJustifyH("LEFT");ui.font(b.t,13)
    if rank[2] and rank[2]>0 then surface(172,y+24,222,2,"line");if rank[1]>0 then surface(172,y+24,222*math.min(1,rank[1]/rank[2]),2,"gold") end end
    n=n+1
   end
  end
  if n==0 then value(172,303+2*gap,"Open a profession in WoW") end
  local pin=F.byCode[db.pin12]
  local function dungeon() showDungeon(pin) end
  heading(435,163,"Dungeon","INV_Shield_04",dungeon)
  local tip=F.advice(ranks,visible)[1]
  local quest=visible.quest
  local function advice() ui.go("Advice") end
  if quest and tip and tip.urgent then
   local run=btn(590,164,250,27,pin[2],dungeon,false,true)
   run.t:SetJustifyH("LEFT")
   local q=btn(590,192,250,37,quest.q[3],function() ui.quest(quest.q) end,false,true)
   q.t:SetJustifyH("LEFT");ui.font(q.t,12)
   if q.t.SetWordWrap then q.t:SetWordWrap(true) end
  else value(597,163,pin and pin[2] or "Choose a dungeon",dungeon) end
  if tip and (tip.urgent or not quest) then
   heading(435,233+gap,"Hugin Intelligence","INV_Misc_Feather_03",advice)
   value(597,233+gap,tip.title,function() ui.follow(tip) end)
  elseif quest then
   local function visit() ui.quest(quest.q) end
   heading(435,233+gap,"Quests","INV_Scroll_03",visit)
   value(597,233+gap,quest.state.."  ·  "..quest.q[3],visit)
  else
   heading(435,233+gap,"Quests","INV_Scroll_03",function() ui.go("Tracker") end)
   value(597,233+gap,"Dungeon quest log",function() ui.go("Tracker") end)
  end
  local durability,space=F.readiness()
  heading(435,303+2*gap,"Durability","INV_Chest_Chain_05")
  line(573,303+2*gap,57,64,durability,light,14)
  line(639,303+2*gap,129,64,"Free bag slots",gold,14)
  line(770,303+2*gap,54,64,space,light,14,"RIGHT")
  recap(374+3*gap,snap,true)
  btn(672,379+3*gap,159,34,"All tips",advice,false,true)
 end
 local function resize(height)
  frame:ClearAllPoints()
  frame:SetPoint("TOPLEFT",root,"TOPLEFT",12,height==662 and -92 or -52)
  frame:SetSize(842,height<622 and height-64 or 558)
 end
 local function render(page,code)
  theme=F.uiTheme();gold,light,muted=theme.gold,theme.paper,theme.muted
  if drag and page=="Overview" then return end
  for _,pool in pairs(pools) do for _,o in ipairs(pool) do o:Hide() end end
  counters={}
  local db=F.db
  local d,rows=F.dashboard()
  if page~="Overview" then editing=false;drag=nil;if F.hasRail(page) then rail(page,code) end;return end
  if editing then layout(d,rows);return end
  local pages=F.arrange(rows,db.options.hideJournal)
  sheet=math.min(sheet,#pages)
  header(155,db)
  local ranks=F.ranks();local snap=F.snapshot()
  local visible={}
  for _,pos in ipairs(pages[sheet]) do visible[pos.r.id]=pos.size end
  if (compact() or (visible.Pinned or 0)>1) and F.byCode[db.pin12] then
   visible.run=F.runInfo(F.byCode[db.pin12])
   visible.quest=F.runAction(visible.run)
  end
  if compact() then summary(db,ranks,snap,visible);return end
  for _,pos in ipairs(pages[sheet]) do module(pos,db,ranks,snap,visible) end
  if #pages[sheet]==0 then line(20,215,800,48,"Choose Edit layout in Settings to show a module.",muted,16) end
  if not visible.Session then recap(525,snap,false) end
  if not visible.Advice then
   btn(403,529,206,26,"Intelligence  >",function() ui.go("Advice") end,false,true)
  end
  if #pages>1 then
   btn(627,529,63,26,"Prev",function() sheet=math.max(1,sheet-1);repaint() end)
   line(694,530,76,25,sheet.." / "..#pages,light,13,"CENTER")
   btn(775,529,63,26,"Next",function() sheet=math.min(#pages,sheet+1);repaint() end)
  end
 end
 return {render=render,edit=edit,compact=compact,resize=resize,close=function() drag=nil;editing=false;reset=false end}
end
