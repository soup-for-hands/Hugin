local _,F=...
local gold={.96,.77,.44}
local paper={.94,.91,.83}
local gray={.80,.77,.71}
local green={.46,.92,.59}
local red={1,.53,.42}
local ink={.15,.135,.116}
local active={.241,.171,.089}
local border={.36,.27,.15}
local path="Interface\\Buttons\\WHITE8X8"
local root,body,workspace,editor,db,version,build,interface
local currentTheme,sidebar,logo,searchButton,chromeTitles,chromeEdges=nil,nil,nil,nil,{},{}
local bodyWidth=611
local scrollBar,scrollUsed,scrollSync,scrollTop,scrollHeight
local page="Overview"
local pool,index,nav={},0,{}
local draw={}
local pick,qty,query,offset,showHidden,entry=1,1,"",1,false,nil
local refresh,go,back
local function addonVersion() return F.safe(C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata,"FORGE","Version") or "Unknown version" end

local fonts={}
local function applyFont(t,size)
 if not t.SetFont then return end
 local native=db and db.options.native
 local face=native and STANDARD_TEXT_FONT or "Interface\\AddOns\\FORGE\\Fonts\\IBMPlexSans-Medium.ttf"
 local ok=F.safe(t.SetFont,t,face,size,"")
 if not ok and STANDARD_TEXT_FONT then F.safe(t.SetFont,t,STANDARD_TEXT_FONT,size,"") end
 if t.SetShadowOffset then t:SetShadowOffset(0,0) end
end
local function registerFont(t,size)
 fonts[t]=size;applyFont(t,size)
end
local function fitScale(width,height)
 local _,physical=F.safe(GetPhysicalScreenSize)
 local unit=physical and physical>0 and UIParent:GetHeight()/physical or 1
 return math.min(unit*(db and db.options.scale or 100)/100,UIParent:GetWidth()/width,UIParent:GetHeight()/height)
end
local function fill(parent,layer,r,g,b,a)
 local t=parent:CreateTexture(nil,layer)
 if t.SetColorTexture then
  t:SetColorTexture(r,g,b,a or 1)
  if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(true);t:SetTexelSnappingBias(0) end
 end
 return t
end
local function edge(parent,x,y,w,h,r,g,b)
 local t=fill(parent,"BORDER",r,g,b)
 t:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y);t:SetSize(w,h)
 return t
end

local history={}
local function applyTheme()
 local theme=F.uiTheme()
 if theme==currentTheme then return theme end
 currentTheme=theme
 for _,v in ipairs({{gold,theme.gold},{paper,theme.paper},{gray,theme.muted},{ink,theme.button},{active,theme.active},{border,theme.line}}) do
  for i=1,3 do v[1][i]=v[2][i] end
 end
 if logo then logo:SetTextColor(unpack(gold)) end
 if root and root.head then root.head:SetTextColor(unpack(paper));root.key:SetTextColor(unpack(gold)) end
 if searchButton then searchButton.t:SetTextColor(unpack(gray)) end
 for _,t in ipairs(chromeTitles) do t:SetTextColor(unpack(gold)) end
 for _,e in ipairs(chromeEdges) do if e.SetColorTexture then local c=theme[e.role];e:SetColorTexture(c[1],c[2],c[3],1) end end
 return theme
end
local function style(w,c)
 w:SetBackdropColor(c[1],c[2],c[3],1)
 w:SetBackdropBorderColor(unpack(border))
end
local function panel(parent,x,y,w,h,kind)
 local f=CreateFrame(kind or "Frame",nil,parent,"BackdropTemplate")
 f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y)
 f:SetSize(w,h)
 f:SetBackdrop({bgFile=path,edgeFile=path,edgeSize=1})
 if kind=="Button" and f.SetHighlightTexture then
  local htex=fill(f,"HIGHLIGHT",.89,.66,.29,.12);f.hoverFill=htex;htex:SetPoint("TOPLEFT",f,"TOPLEFT",2,-2);htex:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-2,2)
 end
 style(f,ink)
 return f
end
local function text(parent,x,y,w,s,c,big,h)
 local t=parent:CreateFontString(nil,"OVERLAY",big and "GameFontNormalLarge" or "GameFontHighlight")
 t:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y)
 t:SetSize(w,h or 20)
 t:SetJustifyH("LEFT")
 t:SetJustifyV("MIDDLE")
 if not big then registerFont(t,14) end
 t:SetText(s)
 t:SetTextColor(unpack(c or paper))
 return t
end
local function button(parent,x,y,w,h,s,fn)
 local b=panel(parent,x,y,w,h,"Button")
 b:SetBackdropBorderColor(0,0,0,0)
 b.t=text(b,8,0,w-16,s,paper,false,h)
 b.t:SetJustifyH("CENTER")
 b:SetScript("OnEnter",function(self) self:SetBackdropBorderColor(unpack(gold)) end)
 b:SetScript("OnLeave",function(self) self:SetBackdropBorderColor(0,0,0,0) end)
 b:SetScript("OnClick",fn)
 return b
end
-- Recycle a bounded pool of labels and buttons across navigation and bag events.
local function slot(x,y,w,h,click)
 index=index+1
 local b=pool[index]
 if not b then
  b=button(body,0,0,100,24,"")
  pool[index]=b
 end
 b:ClearAllPoints()
 b:SetPoint("TOPLEFT",body,"TOPLEFT",math.max(7,x),-math.max(6,y))
 local width=math.max(1,math.min(w,bodyWidth-7-math.max(7,x)))
 b:SetSize(width,h)
 if b.t.SetWordWrap then b.t:SetWordWrap(h>=36) end
 if b.bossArt then b.bossArt:Hide() end
 if b.trackClick then b:RegisterForClicks("LeftButtonUp");b.trackClick=nil end
 if b.wheelList then b:EnableMouseWheel(false);b:SetScript("OnMouseWheel",nil);b.wheelList=nil end
 if b.meta then b.meta:Hide();b.lootArt:Hide() end
 b.t:ClearAllPoints();b.t:SetPoint("TOPLEFT",b,"TOPLEFT",8,0)
 b.t:SetSize(math.max(1,width-16),h)
 b.t:SetJustifyH(click and "CENTER" or "LEFT")
 if b.hoverFill then
  if b.hoverFill.SetColorTexture then b.hoverFill:SetColorTexture(gold[1],gold[2],gold[3],.12) end
  if click then b.hoverFill:Show() else b.hoverFill:Hide() end
 end
 b:EnableMouse(click~=nil)
 b.t:SetFontObject(GameFontHighlight);applyFont(b.t,14)
 b:SetScript("OnClick",click)
 b:SetScript("OnEnter",nil)
 b:SetScript("OnLeave",function() GameTooltip:Hide() end)
 b:SetBackdropColor(0,0,0,0)
 b:SetBackdropBorderColor(0,0,0,0)
 if not click then
  b:SetScript("OnEnter",nil);b:SetScript("OnLeave",nil)
 end
 b:Show()
 return b
end
local function label(x,y,w,s,c,h)
 local b=slot(x,y,w,h or 24)
 b.t:SetText(tostring(s))
 b.t:SetTextColor(unpack(c or paper))
 return b
end
local function action(x,y,w,s,fn,on)
 local b=slot(x,y,w,30,fn)
 b.t:SetText(s)
 b.t:SetTextColor(unpack(on and gold or paper))
 style(b,on and active or ink)
 b:SetBackdropBorderColor(0,0,0,0)
 b:SetScript("OnEnter",function(self) self.t:SetTextColor(unpack(gold)) end)
 b:SetScript("OnLeave",function(self) self.t:SetTextColor(unpack(on and gold or paper));GameTooltip:Hide() end)
 if not on then
  b:SetBackdropColor(ink[1],ink[2],ink[3],.13)
  b:SetBackdropBorderColor(0,0,0,0)
 end
 return b
end
-- A list row is a navigation target, not a filled command button.
local function rowAction(x,y,w,h,s,fn,on)
 local b=slot(x,y,w,h,fn)
 b.t:SetText(s);b.t:SetJustifyH("LEFT")
 b.t:SetTextColor(unpack(on and gold or paper))
 b:SetBackdropColor(active[1],active[2],active[3],on and .65 or 0)
 b:SetBackdropBorderColor(0,0,0,0)
 b:SetScript("OnLeave",function(self) self:SetBackdropBorderColor(0,0,0,0);GameTooltip:Hide() end)
 return b
end
local function modified(id)
 local ctrl=IsControlKeyDown and IsControlKeyDown()
 local shift=IsShiftKeyDown and IsShiftKeyDown()
 if not ctrl and not shift then return false end
 local _,link=F.safe(C_Item and C_Item.GetItemInfo or GetItemInfo,id)
 if ctrl and DressUpItemLink then DressUpItemLink(link or ("item:"..id))
 elseif link and ChatEdit_InsertLink then ChatEdit_InsertLink(link) end
 return true
end
local function tooltip(b,id)
 local normal=b:GetScript("OnClick")
 -- Text rows remain distinct from filled commands; highlight only on hover.
 if b.t.SetWordWrap then b.t:SetWordWrap(false) end
 b:SetBackdropColor(0,0,0,0)
 b:SetBackdropBorderColor(0,0,0,0)
 b:SetScript("OnLeave",function(self) self:SetBackdropBorderColor(0,0,0,0);GameTooltip:Hide() end)
 b:SetScript("OnClick",function(self) if not modified(id) then normal(self) end end)
 b:SetScript("OnEnter",function(self)
  GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
  GameTooltip:SetHyperlink("item:"..id)
 end)
end
local function input(x,y,w,hint,fn)
 editor:ClearAllPoints()
 editor:SetPoint("TOPLEFT",body,"TOPLEFT",x+8,-math.max(6,y))
 editor:SetWidth(w-16)
 if entry~=page then editor:SetText("");entry=page end
 editor:SetScript("OnEnterPressed",function(self) fn(self:GetText()) end)
 editor:Show()
 if hint~="" then label(x,y+30,w,hint,gray) end
end
local function setStage(i)
 if root then root.followSmith=false end
 pick=math.min(#F.route,math.max(1,i))
 qty=F.batch(F.route[pick],F.skill())
end
local function current()
 local rank=F.skill()
 setStage(F.stage(rank) or (rank and rank>=300 and #F.route or 1))
 if root then root.followSmith=true end
end
local function heading(y,s,c)
 local b=label(0,y,595,s,c or gold,32)
 b.t:SetFontObject(GameFontNormalLarge)
 b.t:SetTextColor(unpack(c or gold))
end
local function icon(id)
 local file=F.safe(C_Item and C_Item.GetItemIconByID or GetItemIcon,id)
 return file and ("|T"..file..":19:19|t  ") or ""
end
local function delta(v) return v and (v>0 and "+" or "")..v or "--" end
local function safeInput(s)
 return (s:gsub("|",""):gsub("^%s+",""):gsub("%s+$",""))
end
local openBook,openRecipe,openPrice,copy,openDungeon,openQuest,openGear
local profession,step="Mining",1
local guide
local dungeon,selectedQuest,selectedGear="SFK"
local planGoal,planMode,planCache
local book,recipe,batch,mode=164,nil,1,1
local priceItem,notice,linkText,filter,hideDone=nil,nil,nil,"",false
local function tiny(x,y,w,s,c,fn,h)
 local b=slot(x,y,w,h or 22,fn)
 b.t:SetJustifyH("LEFT");applyFont(b.t,13)
 b.t:SetTextColor(unpack(c or gray));b.t:SetText(s)
 if fn then
  b:SetScript("OnEnter",function(self) self.t:SetTextColor(unpack(gold)) end)
  b:SetScript("OnLeave",function(self) self.t:SetTextColor(unpack(c or gray)) end)
 end
 return b
end
local function openSkill(name,target)
 if name=="Supplies" then go("Supplies");return end
 for _,s in ipairs(F.specs) do if name==s[2] then guide(s,target and F.step(name,target));return end end
end
local function coin(amount)
 return F.safe(C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString or GetCoinTextureString,amount,14) or F.money(amount)
end
local trainingClass,focusSpell
local scrollList
local function training(key,r)
 offset=1
 trainingClass,focusSpell=key,r
 local cls,tip=F.personalTraining()
 root.autoTraining=key==cls and r==tip
 go("Training")
end
draw.Training=function()
 local rows=F.training[trainingClass]
 if not rows then label(8,10,570,"Class information unavailable.",gray);return end
 local _,mine=UnitClass("player")
 if mine==trainingClass and root.autoTraining then
  local plan=F.trainingPlan(4)
  local list={}
  for _,a in ipairs(plan.rows) do
   if a.priority~="Later" then list[#list+1]=a end
  end
  local function group(a) return a.future and 2 or a.unknown and 3 or 1 end
  local priority={Core=1,Role=2,Review=3}
  table.sort(list,function(a,b)
   if group(a)~=group(b) then return group(a)<group(b) end
   if a.future and a.r[1]~=b.r[1] then return a.r[1]<b.r[1] end
   if a.priority~=b.priority then return priority[a.priority]<priority[b.priority] end
   return a.r[1]<b.r[1]
  end)
  label(7,6,412,"Class training    /    "..plan.profile.."    ·    Lv "..UnitLevel("player"),gold,32)
  tiny(451,10,140,"Priorities",gold,function() go("Study") end)
  local build=F.currentBuild
  local points=F.safe(GetUnspentTalentPoints) or F.safe(UnitCharacterPoints,"player")
  local summary=build and build.summary or plan.source.."   ·   "..plan.profile
  if type(points)=="number" and points>0 then summary=summary.."   ·   "..points.." unspent" end
  tiny(7,44,586,summary,gray)
  tiny(7,81,254,"ABILITY",gray);tiny(272,81,160,"AVAILABILITY",gray);tiny(447,81,145,"PRICE",gray)
  scrollList(#list,6,108,222)
  for j=0,5 do
   local a=list[offset+j]
   if a then
    local r,y=a.r,108+37*j
    label(7,y,260,F.spellIcon(r,21)..F.spellLabel(r),paper,36)
    label(272,y,165,a.future and "At level "..r[1] or a.unknown and "Check spellbook" or "Check trainer",group(a)==1 and gold or gray,36)
    local seen=F.trainerQuote(r)
    local price=seen and F.money(seen.cost) or r[5] and F.money(r[5]).." base" or "Unknown"
    local b=label(447,y,145,price,seen and gold or gray,36)
    if seen then
     b:EnableMouse(true)
     b:SetScript("OnEnter",function(self) F.trainerTooltip(self,r) end)
     b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    end
   end
  end
  if #list==0 then label(7,117,578,"No outstanding training found in this level range.",paper,40) end
  tiny(7,342,578,"Core and role skills due now    "..(plan.partial>0 and plan.due==0 and "Unknown" or F.money(plan.due)..(plan.partial>0 and "  (partial)" or "")).."    ·    Base prices",gold,nil,28)
  if db.trainerQuotes then tiny(7,373,578,"Gold prices are the lowest seen. Hover for trainer and location.",gray) end
  return
 end
 local pos=1
 for i,r in ipairs(rows) do if r==focusSpell then pos=i end end
 local start=1+math.floor((pos-1)/7)*7
 local level=UnitLevel("player")
 local states=mine==trainingClass and F.spellStates(mine,level,rows[start][1],math.max(level,rows[math.min(#rows,start+6)][1])) or {}
 label(8,7,276,trainingClass:sub(1,1)..trainingClass:sub(2):lower().."    /    Class training",gold)
 action(286,7,133,"Priorities",function() go("Study") end,true)
 local _,recommended=F.personalTraining()
 if mine~=trainingClass or focusSpell~=recommended then
  rowAction(425,7,160,30,mine==trainingClass and "My level" or "My class",function() training(F.personalTraining()) end)
 end
 tiny(8,45,58,"LEVEL",gray);tiny(74,45,260,"ABILITY",gray)
 tiny(350,45,110,"STATUS",gray);tiny(464,45,134,"BASE COST",gray)
 for i=start,math.min(#rows,start+6) do
  local r=rows[i];local y=71+37*(i-start)
  local known=states[r]
  local status=({trainer="Trainer",quest="Quest",book="Book",start="Starting"})[r[4]]
  if known then status="Learned"
  elseif r[4]=="trainer" and r[1]<=level and mine==trainingClass then status=known==false and "Check trainer" or "Unknown" end
  label(8,y,58,"Lv "..r[1],gray,29)
  label(68,y,280,F.spellIcon(r,21)..F.spellLabel(r),r==focusSpell and gold or paper,29)
  label(350,y,110,status,known and green or status=="Check trainer" and gold or gray,29)
  label(464,y,130,not known and r[5] and F.money(r[5]) or "—",known and gray or paper,29)
 end
 tiny(8,330,585,"Prices may vary. Check prerequisites and faction restrictions with your trainer.")
 if start>1 then action(8,355,90,"Prev",function() focusSpell=rows[start-7];refresh() end) end
 if #rows>7 then
  F.safe(body.EnableMouseWheel,body,true)
  body:SetScript("OnMouseWheel",function(_,delta)
   local r=rows[start+(delta>0 and -7 or 7)]
   if r then focusSpell=r;refresh() end
  end)
 end
 if rows[start+7] then action(495,355,90,"Next",function() focusSpell=rows[start+7];refresh() end) end
end
draw.Overview=function() end
draw.Milestones=function()
 label(7,5,378,"Milestones",gold)
 action(402,5,183,"Live goals",function() go("Goals") end)
 tiny(9,43,580,"Levels, professions, goals and tracked upgrades you equipped.")
 local log=db.progress12.log
 if #log==0 then label(10,110,572,"Your next level or 25-point skill milestone will appear here.",gray,54) end
 for i=0,5 do
  local m=log[offset+i]
  if m then
   label(8,80+i*44,125,m[1],gray);label(135,80+i*44,299,m[2],gold,41);label(436,80+i*44,157,m[3],paper,41)
  end
 end
 if #log>6 then
  action(9,362,105,"Prev",function() offset=math.max(1,offset-6);refresh() end)
  action(475,362,105,"Next",function() if offset+6<=#log then offset=offset+6;refresh() end end)
 end
end
function F.prompt()
 if F.ask then F.ask:Show();return end
 local p=panel(UIParent,0,0,398,150)
 F.ask=p
 p:SetScale(fitScale(430,170));p:ClearAllPoints();p:SetPoint("CENTER");p:SetFrameStrata("FULLSCREEN_DIALOG");p:EnableMouse(true)
 text(p,20,12,348,"Welcome to Hugin",gold,true,28)
 text(p,20,43,360,"Open Overview when you log in on this character? You can change this in Settings.",paper,false,46)
 local function set(v)
  db.options.login=v;p:Hide()
  if v then SlashCmdList.FORGE("home") end
 end
 button(p,20,100,170,32,"Enable",function() set(true) end)
 button(p,204,100,170,32,"No thanks",function() set(false) end)
end

local function shopping(hold,y,reserved)
 local rows,_,buy=F.rows(hold)
 for i,row in ipairs(rows) do
  local yy=y+(i-1)*27
  label(0,yy,268,icon(row.id)..row.need.." x "..row.name)
  label(266,yy,139,row.have and (row.have.." in bags") or "Bags unknown",gray)
  local enough=row.miss==0
  local status=not row.miss and "Unknown" or enough and (reserved and row.free.." spare" or "Ready") or (row.miss.." missing")
  label(407,yy,176,status,enough and green or gold)
 end
 if buy==0 then label(0,y+math.max(3,#rows)*27,590,"You have all the materials for this batch.",green)
 else label(0,y+math.max(3,#rows)*27,590,buy and "Buying the rest would cost about "..F.money(buy) or "No complete auction estimate for the missing materials.",gold) end
end
draw.Smithing=function()
 if root.followSmith and not root.batchTools then
  current()
  if (F.skill() or 0)>=F.route[#F.route][2] then heading(7,"Blacksmithing   /   Route complete");return end
 end
 local r=F.route[pick]
 local rank=F.skill()
 local live=F.stage(rank)==pick
 label(0,0,375,live and ("Blacksmithing "..rank.."    /    Next target "..r[2]) or ("Guide preview    /    Skill "..r[1].." to "..r[2]),gold)
 if root.batchTools then
 action(376,0,52,"<",function() setStage(pick-1);refresh() end)
 action(433,0,93,"My skill",function() current();refresh() end)
 action(531,0,52,">",function() setStage(pick+1);refresh() end)
 else rowAction(448,6,137,30,"Edit batch",function() root.batchTools=true;refresh() end) end
 heading(41,icon(r[4]).."Craft "..qty.." x "..r[5],paper)
 label(0,76,595,r[7],gray,37)
 local function adjust(n) root.followSmith=false;qty=math.max(1,math.min(999,qty+n));refresh() end
 local fit=999
 for id,n in pairs(r[6]) do fit=math.min(fit,math.floor((F.count(id) or 0)/n)) end
 if root.batchTools then
 if fit>0 then
  action(0,119,283,"Use bags    /    "..math.min(fit,qty).." of "..qty.." crafts",function() adjust(math.min(fit,qty)-qty) end)
 else tiny(0,123,296,"Adjust estimate   /   Skill gains vary") end
 for i,n in ipairs({-10,-1,1,10}) do
  action(300+(i-1)*71,119,65,(n>0 and "+" or "")..n,function() adjust(n) end)
 end
 else
  tiny(7,122,578,"Ready to craft    "..math.min(fit,qty).." / "..qty,fit>=qty and green or gold)
 end
 local h=F.reserve(r,qty).hold
 shopping(h,155,false)
 if live and not root.batchTools and root.followSmith then
  local id,n=next(r[6])
  if id and not next(r[6],id) then
   tiny(7,308,575,qty.." crafts × "..n.." "..(F.materials[id] or "per craft").." = "..qty*n.." needed",gray)
  end
 end
 if root.batchTools then
 action(0,351,192,db.plan and "Replace reservation" or "Reserve materials",function() db.plan=F.reserve(r,qty);go("Supplies") end,true)
 action(200,351,195,"Check sale price",function() go("Sale") end)
 action(403,351,180,"Browse recipes",function() go("Recipes") end)
 elseif live and root.followSmith then
  rowAction(7,353,220,30,F.following("Blacksmithing") and "Untrack materials" or "Track materials",function() F.toggleSkill("Blacksmithing");refresh() end)
 else rowAction(7,353,245,30,"Check sale price",function() go("Sale") end) end
end
draw.Supplies=function()
 local p=db.plan
 if p then
  label(0,5,590,"Materials set aside for",gold)
  if p.route then heading(36,p.label,paper) else heading(36,icon(p.id)..(p.n or 1).." x "..(p.label or "Reserved materials"),paper) end
  local rr=F.bySpell[p.spell]
  if rr or p.route then
   local rows,_,buy=F.rows(p.hold)
   for i=0,3 do
    local a=rows[offset+i]
    if a then
     local y=90+36*i
     tooltip(action(0,y,266,a.name,function() openPrice(a.id,a.name) end),a.id)
     label(270,y,305,(a.have or "?").." / "..a.need.."    ·    Missing "..(a.miss or "?"),a.miss==0 and green or gold)
    end
   end
   tiny(0,235,355,"Missing materials: "..F.money(buy))
   if #rows>4 then action(369,228,210,"Cycle materials",function() offset=offset+4<=#rows and offset+4 or 1;refresh() end) end
  else shopping(p.hold,80,true) end
  label(0,265,588,p.rev~=F.pack.revision and "The data pack changed. Check the recipe before buying." or p.steps and "Updates as your skill rises. Materials are released at "..p.stop..". Open guide to compare routes." or "Spare items are yours to use. This list is a reminder. Release it after crafting.",p.rev~=F.pack.revision and red or gray,51)
  action(0,345,180,"Release batch",function() db.plan=nil;F.finishedRoute=nil;F.invalidateTrade(true);refresh() end)
 else
  local last=F.finishedRoute
  heading(25,last and last.name.."   ·   "..last.stop.." reached" or "No materials reserved")
  label(0,83,540,last and "Route complete. Materials released. Your craft queue is unchanged." or "Select a profession, then choose a recipe or skill route to track its materials here.",paper,70)
  if last then action(0,173,212,"Plan next steps",function()
   book=last.book;planGoal=last.goal and last.goal>last.stop and last.goal or nil;planMode=last.mode or "cash";planCache=nil;go("Planner")
  end,true) end
 end
 local alerts={}
 F.conditionTips(function(_,_,title,why) alerts[#alerts+1]=title end)
 if #alerts>0 then
  tiny(7,p and 316 or 245,580,table.concat(alerts,"    /    "),gold)
  if not p then tiny(7,275,580,"Visit a repair vendor for damage. Only general bag slots count here.",gray) end
 end
 if not p then return end
 action(195,345,180,"Open guide",function()
  if p and p.route then book=p.route;planGoal=p.goal;planMode=p.mode;go("Forecast");return end
  if p and p.spell and F.bySpell[p.spell] then openRecipe(F.bySpell[p.spell],p.n);return end
  if p then
   local stage=F.stage(F.skill())
   for i,r in ipairs(F.route) do
    if r[4]==p.id then root.followSmith=false;pick=i;qty=p.n;if i==stage then break end end
   end
  end
  go("Smithing")
 end,true)
end
draw.Sale=function()
 local r=F.route[pick]
 local _,cost,buy=F.rows(F.reserve(r,qty).hold)
 local price=F.quote(r[4])
 local gross=price and price*qty
 local margin=F.margin(cost,price,qty,db.options.fee)
 label(0,0,594,icon(r[4])..r[5].."   x "..qty,paper,30)
 local title="Missing auction prices"
 if margin then
  title=(margin<0 and "Estimated loss" or "Estimated profit").." if sold    "..F.money(math.abs(margin))
  if cost>0 then title=title..string.format("    (%+.1f%%)",100*margin/cost) end
 end
 heading(40,title,margin and (margin>=0 and green or red) or gold)
 local function line(y,l,v)
  label(0,y,345,l,gray)
  label(385,y,198,F.money(v))
 end
 line(92,"Materials at auction prices",cost)
 line(123,"Sale price for "..qty,gross)
 line(154,"Auction fee  ("..db.options.fee.."%)",gross and math.ceil(gross*db.options.fee/100))
 line(202,"To buy missing materials",buy)
 label(0,229,585,margin and "Includes materials you own. Assumes everything sells at the listed price. Lost deposits are extra." or "Run an Auctionator scan, then refresh. Missing prices are never counted as zero.",gray,48)
 action(0,280,283,"Price history",function() openPrice(r[4],r[5]) end)
 action(293,280,291,"Recipe catalogue",function() openBook(164) end)
 action(8,321,276,"Edit batch",function() go("Smithing");root.batchTools=true;refresh() end)
 action(293,321,291,"Refresh",refresh)

 label(0,365,589,"Auctionator   /   Listing prices only. Scan age unknown.",gray)
end
-- UI-003: one bounded scrollbar for the active virtualized list. Only
-- visible rows are allocated; the thumb and wheel move by individual rows.
scrollList=function(count,limit,top,height,footer)
 local lastOffset=math.max(1,count-limit+1)
 offset=math.max(1,math.min(lastOffset,offset))
 if count==0 then return offset end
 if footer and count>limit then tiny(7,footer,150,offset.."–"..math.min(count,offset+limit-1).." / "..count,gray) end
 if count<=limit then return offset end
 if not scrollBar then
  scrollBar=CreateFrame("Slider",nil,body,"BackdropTemplate")
  scrollBar:SetOrientation("VERTICAL")
  scrollBar:SetBackdrop({bgFile=path,edgeFile=path,edgeSize=1})
  scrollBar:SetBackdropColor(.055,.05,.045,.95)
  scrollBar:SetBackdropBorderColor(.26,.205,.135,.8)
  local thumb=fill(scrollBar,"ARTWORK",.62,.49,.28,.96)
  thumb:SetSize(8,24);scrollBar:SetThumbTexture(thumb);scrollBar.thumbArt=thumb
  scrollBar:SetValueStep(1)
  F.safe(scrollBar.SetObeyStepOnDrag,scrollBar,true)
  scrollBar:EnableMouse(true)
 end
 scrollUsed=true
 scrollBar:SetBackdropColor(ink[1],ink[2],ink[3],.6)
 scrollBar:SetBackdropBorderColor(border[1],border[2],border[3],.8)
 if scrollBar.thumbArt.SetColorTexture then scrollBar.thumbArt:SetColorTexture(gold[1],gold[2],gold[3],.86) end
 if top~=scrollTop or height~=scrollHeight then
  scrollBar:ClearAllPoints();scrollBar:SetPoint("TOPLEFT",body,"TOPLEFT",598,-top)
  scrollBar:SetSize(10,height);scrollTop,scrollHeight=top,height
 end
 local function change(n)
  local v=math.max(1,math.min(lastOffset,math.floor(n+.5)))
  if offset~=v then offset=v;refresh() end
 end
 scrollSync=true
 scrollBar:SetScript("OnValueChanged",function(_,v) if not scrollSync then change(v) end end)
 scrollBar:SetMinMaxValues(1,lastOffset)
 scrollBar:SetValue(offset)
 scrollSync=false
 local function wheel(_,delta) if delta~=0 then change(offset+(delta>0 and -1 or 1)) end end
 F.safe(body.EnableMouseWheel,body,true);body:SetScript("OnMouseWheel",wheel)
 F.safe(scrollBar.EnableMouseWheel,scrollBar,true);scrollBar:SetScript("OnMouseWheel",wheel)
 scrollBar:Show()
 return offset
end

local function pager(count,limit,y)
 local function shift(delta)
  local nextOffset=math.max(1,math.min(1+math.floor(math.max(0,count-1)/limit)*limit,offset+delta*limit))
  if nextOffset~=offset then offset=nextOffset;refresh() end
 end
 if count>limit then
  F.safe(body.EnableMouseWheel,body,true)
  body:SetScript("OnMouseWheel",function(_,delta) if delta~=0 then shift(delta>0 and -1 or 1) end end)
 end
 if offset>1 then action(0,y,86,"Prev",function() shift(-1) end) end
 if offset+limit<=count then action(495,y,88,"Next",function() shift(1) end) end
end

local function allowed(r)
 local _,class=UnitClass("player")
 return F.visible(r,UnitFactionGroup("player"),class,UnitLevel("player"),
  r[8] and F.safe(C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted,r[8]))
end

local function pic(name,size)
 if not C_Item or not C_Item.GetItemIconByID then return "" end
 return "|TInterface\\Icons\\"..name..":"..(size or 19).."|t  "
end
guide=function(s,stage)
 local name=s[2]
 if name=="Blacksmithing" then current();go("Smithing");return end
 local p=F.ranks()[name]
 root.followGuide=not stage;profession=name;step=stage or F.step(name,p and p[1] or 1)
 go("Guide")
end

local function planFor(id)
 book=id;planGoal=nil;planMode="cash";planCache=nil;go("Planner")
end
draw.Planner=function()
 local name=F.prof[book]
 local rank=F.ranks()[name]
 if not rank then label(10,55,575,"Open "..name.." in WoW, then return to Professions.");return end
 local skill,cap=rank[1],rank[2]
 if cap and cap<=0 then cap=nil end
 local goal=math.min(cap or 999,planGoal or (math.floor(skill/10)+1)*10)
 label(9,8,355,name.."   /   "..skill.." to "..goal,gold,30)
 local function change(n) planGoal=math.max(skill+1,math.min(cap or 999,goal+n));planCache=nil;refresh() end
 action(382,8,61,"-5",function() change(-5) end)
 action(448,8,61,"+5",function() change(5) end)
 action(514,8,79,"+25",function() change(25) end)
 if not planCache or planCache.skill~=skill or planCache.target~=goal then planCache=F.levelPlan(book,skill,goal,cap) end
 local p=planCache
 local a=p[planMode] or p.first
 local function choose(key) planMode=key;refresh() end
 if not a then
  label(10,75,570,p.capped and "Skill cap reached. Check the next rank with your trainer." or "No learned skill-up recipe found. Open "..name.." in your spellbook, then click Refresh. Check the guide for non-crafting steps.",paper,82)
 else
  action(9,53,188,"Spend less now",function() choose("cash") end,planMode=="cash")
  action(204,53,188,"Lowest input cost",function() choose("value") end,planMode=="value")
  action(399,53,193,"Best resale margin",function() choose("sale") end,planMode=="sale")
  local reason=not p[planMode] and "Missing prices. Showing a fallback recipe. Skill gains may vary." or
   p.uncertain and "Skill gains vary. Try one craft and check your skill." or
   p.stop<goal and ("First step to "..p.stop..". Recheck before spending more.") or "Estimated batch to target, assuming one skill point per craft."
  tiny(9,90,580,reason,gray,nil,32)
  action(9,127,582,icon(a.r[5])..p.n.." x "..a.r[7].."    /    View materials",function() openRecipe(a.r,p.n) end,true)
  label(9,167,285,"Buy missing materials",paper)
  label(305,167,285,F.money(a.buy),a.buy and a.buy>GetMoney() and red or gold)
  label(9,194,285,"All materials at AH prices",paper)
  label(305,194,285,F.money(a.cost),paper)
  label(9,221,285,"Margin if all sell after fee",paper)
  label(305,221,285,F.money(a.net),a.net and (a.net>=0 and green or red) or gray)
  tiny(9,249,580,#a.keep>0 and "Keep for this batch: "..table.concat(a.keep,", ") or "Open materials to see what you need.",gold,nil,39)
  tiny(9,290,580,(db.plan and "Uses all bags, including reserved stock. " or "").."Listed prices only. Check sale restrictions. Excludes lost deposits and training."..(p.unpriced>0 and " Some prices missing." or ""),gray,nil,53)
 end
 action(9,355,103,"Refresh",function() F.scanKnown();planCache=nil;refresh() end)
 action(117,355,100,"Recipes",function() openBook(book) end)
 if a then action(223,355,120,"Full route",function() go("Forecast") end);action(347,355,244,db.plan and "Replace reservation" or "Reserve this batch",function() db.plan=F.plan(a.r,p.n);go("Supplies") end,true) end
end
draw.Forecast=function()
 local name=F.prof[book]
 local rank=F.ranks()[name]
 if not rank then heading(7,"Reopen your profession to refresh your skill.");return end
 local goal=math.min(300,rank[2] or 300,planGoal or (math.floor(rank[1]/10)+1)*10)
 local t=F.skillRoute(book,rank[1],goal,planMode)
 heading(6,name.."   /   "..rank[1].." to "..goal)
 tiny(7,44,586,({cash="Spend less now",value="Lowest input cost",sale="Best listed margin"})[planMode].."   ·   Learned orange recipes   ·   One point per craft")
 if #t.steps==0 then
  label(7,102,580,"No priced orange recipe for this target. Open your profession and scan prices. For yellow recipes, craft one and check your skill.",paper,74)
  return
 end
 label(7,71,280,"Buy now   "..F.money(t.cash),t.cash>GetMoney() and red or gold)
 label(290,71,300,t.cost and "Total inputs   "..F.money(t.cost) or "Input value unknown")
 if offset>#t.steps then offset=1 end
 for j=0,3 do
  local s=t.steps[offset+j]
  if s then
   local y=111+j*39
   tiny(7,y+6,91,s.from.." - "..(s.from+s.n),gray)
   action(100,y,347,icon(s.r[5])..s.n.." x "..s.r[7],function() openRecipe(s.r,s.n) end)
   tiny(450,y+6,145,F.money(s.cash))
  end
 end
 tiny(7,273,587,t.stop<goal and ("Stops at "..t.stop..". Check recipes, skill colours and missing prices.") or ("Target covered. "..t.skip.." recipes omitted for missing data."),gold)
 tiny(7,304,585,"Uses bags and earlier outputs once. Your reserve follows skill gains until "..t.stop..". Prices exclude training. Replaces the previous reserve.",gray,nil,43)
 pager(#t.steps,4,356)
 action(127,356,338,db.plan and "Replace reserve with route" or "Reserve route",function()
  db.plan=F.reserveRoute(t,book,goal,planMode)
  go("Supplies")
 end,true)
end
draw.Professions=function()
 local ranks=F.ranks()
 local _,bags=F.crateInventory()
 local tools=root.profTools
 label(7,8,207,"Your professions",gold,30)
 if bags.total>0 then
  tiny(218,12,105,bags.total.." in bags",green)
  rowAction(325,8,151,30,"Waylaid crates",function() go("Crates") end)
 end
 rowAction(484,8,109,30,tools and "Done" or "Tools",function() root.profTools=not tools;refresh() end)
 local available={}
 for _,s in ipairs(F.specs) do if ranks[s[2]] then available[#available+1]=s end end
 scrollList(#available,6,74,258,335)
 tiny(9,48,210,"Profession",gray)
 tiny(221,48,104,"Skill",gray)
 if not tools then tiny(327,48,263,"Next step",gray) end
 for i=0,5 do
  local row=available[offset+i]
  if row then
   local id,name=row[1],row[2]
   local p=ranks[name]
   local y=74+i*43
   local open=function() guide(row) end
   rowAction(9,y,212,39,pic(row[3])..name,open)
   tiny(221,y,104,p[1].." / "..(p[2] or "?"),gold,open,39)
   local list=F.guides[name]
   local r=id==164 and F.route[F.stage(p[1])]
   local step=list and list[F.step(name,p[1])]
   local title=id==164 and (r and r[5] or "End of starter guide") or step and (p[1]>=300 and "Complete" or step[2]) or "View guide"
   if tools and #(F.byProf[id] or {})>0 then
    rowAction(327,y,120,39,"Recipes",function() openBook(id) end)
    if id~=182 and id~=356 and id~=393 then rowAction(450,y,143,39,"Plan skill",function() planFor(id) end) end
   else rowAction(327,y,266,39,title,open) end
  end
 end
 if #available==0 then label(7,96,580,"Open your profession in WoW to read your skills.",gray,48) end
 if tools then
  for i,t in ipairs({{"Supplies","Supplies"},{"Profit board","Profit"},{"Craft queue","Queue"},{"Waylaid crates","Crates"}}) do
   local dst=t[2]
   if dst~="Crates" or bags.total==0 then rowAction(9+(i-1)*147,374,146,30,t[1],function() go(dst) end) end
  end
 end
end
draw.Guide=function()
 local ranks=F.ranks()
 local p=ranks[profession]
 local list=F.guides[profession]
 heading(4,profession.."     "..(p and (p[1].." / "..(p[2] or "?")) or "Preview"))
 if not list then
  label(0,68,580,"No leveling path for this profession in the current pack.")
  for _,s in ipairs(F.specs) do if s[2]==profession and #F.byProf[s[1]]>0 then
   local id=s[1];action(0,128,240,"Browse recipes",function() openBook(id) end,true)
  end end
  return
 end
 local live=F.step(profession,p and p[1] or 1)
 if root.followGuide and p then step=live end
 local r=list[step]
 local finish=list[step+1] and list[step+1][1] or 300
 local active=p and step==live and root.followGuide
 if active and p[1]>=300 then heading(55,"Route complete");return end
 local t=active and F.levelStep(profession,p[1],p[2])
 local recipe=r.recipe or t and t.recipe
 label(7,43,371,r[2],gold,37)
 tiny(381,48,210,(active and "Target " or "Preview  ·  ")..(t and t.target or finish),gray)
 label(7,80,572,r[3],paper,53)
 if t and t.hold then
  tiny(7,139,560,"Estimate for "..t.n.." crafts   ·   One skill point per craft, actual gains vary.",gray)
  local mats=F.rows(t.hold)
  scrollList(#mats,4,172,123)
  for j=0,3 do
   local m=mats[offset+j]
   if m then
    local y=171+31*j
    label(7,y,277,icon(m.id)..m.name)
    label(286,y,145,(m.have or "?").." / "..m.need,gray)
    label(436,y,151,m.miss==0 and "Ready" or m.miss and m.miss.." missing" or "Unknown",m.miss==0 and green or gold)
   end
  end
 elseif active and p[2] and p[1]>=p[2] then label(7,150,570,"Train the next profession rank.",gold)
 elseif list[step+1] then label(7,150,566,"Next at "..finish.."    /    "..list[step+1][2],gray,48) end
 if active and profession=="Fishing" then
  local catch=F.catchPlan(ranks)
  if catch then
   tiny(7,203,566,"COOKING    ·    "..ranks.Cooking[1].."    /    "..(catch.known and "Learned" or catch.known==false and "Recipe not learned" or "Check recipe"),gold)
   rowAction(7,230,573,38,icon(catch.id)..catch.fish.."   "..(catch.have or "?").." / "..catch.need.."    →    "..catch.dish,function() openSkill("Cooking") end)
  end
 end
 if recipe then
  local known=F.learned(recipe)
  rowAction(7,302,284,30,known and "Learned   /   View materials" or known==false and "Not learned   /   Preview" or "Check recipe   /   Preview",function() openRecipe(recipe,1) end)
 end
 if active then
  rowAction(300,302,274,30,F.following(profession) and "Untrack guide" or "Track guide",function() F.toggleSkill(profession);refresh() end)
 elseif p then rowAction(300,302,274,30,"My skill",function() root.followGuide=true;step=live;offset=1;refresh() end) end
 tiny(7,357,316,"WoW-professions   /   Forever",gray)
 if step>1 and not active then tiny(326,357,116,"Previous",gold,function() root.followGuide=false;step=step-1;offset=1;refresh() end) end
 if list[step+1] then tiny(451,357,129,"Next step",gold,function() root.followGuide=false;step=step+1;offset=1;refresh() end) end
end
draw.Recipes=function()
 heading(0,"Blacksmithing   /   Guide stages")
 for j=0,7 do
  local i=offset+j
  local r=F.route[i]
  if r then
   local b=action(0,46+j*38,580,icon(r[4])..r[1].." - "..r[2].."      "..r[5],function() setStage(i);go("Smithing") end,i==pick)
   b.t:SetJustifyH("LEFT");tooltip(b,r[4])
  end
 end
 pager(#F.route,8,364)
end
local chosen
draw.Item=function()
 local id=chosen.id
 heading(8,icon(id)..chosen.name)
 label(0,59,590,"In bags    "..(F.count(id) or "?").."        Auctionator / unit    "..F.money(F.quote(id)),paper)
 label(0,98,590,"Reserved    "..(db.plan and db.plan.hold[id] or 0).."        Item ID    "..id,gray)
 tooltip(action(0,143,212,"Price history",function() openPrice(id,chosen.name) end),id)
 if db.options.communityData then action(226,143,203,"Sources",function() F.answer({kind="DBItem",title=chosen.name,key=id}) end)
 else action(226,143,203,"Wowhead item",function() copy("item",id) end) end
 action(434,143,154,"Worth it?",function() priceItem={id,chosen.name};go("Worth") end,true)
 local list={}
 for _,prof in ipairs(F.myBooks()) do
  for _,r in ipairs(F.byProf[prof]) do
   if r[8][id] then list[#list+1]={r=r,known=F.learned(r)==true} end
  end
 end
 table.sort(list,function(a,b)
  if a.known~=b.known then return a.known end
  if a.r[7]==b.r[7] then return a.r[1]<b.r[1] end
  return a.r[7]<b.r[7]
 end)
 label(0,187,582,#list.." recipes in your professions   /   Learned first",gold)
 if #list==0 then tiny(8,230,570,"No direct use found. Check your profession window for missing recipes.") end
 if offset>#list then offset=1 end
 for j=0,3 do
  local a=list[offset+j]
  if a then
   local r=a.r;local y=215+j*34
   action(7,y,311,icon(r[5])..r[7],function() openRecipe(r,1) end)
   tiny(321,y+4,274,r[8][id].." per craft    /    "..F.prof[r[2]]..(a.known and "  •  Learned" or ""),a.known and green or gray)
  end
 end
 pager(#list,4,356)
end
openBook=function(id)
 book=id;mode=1;filter="";go("Catalogue");offset=1;refresh()
end
openRecipe=function(r,n)
 recipe=r;batch=n or 1;go("Craft");offset=1;refresh()
end
openPrice=function(id,title)
 priceItem={id,title};notice=nil;go("History")
end
copy=function(kind,id)
 linkText="https://www.wowhead.com/forever/"..kind.."="..id
 go("Wowhead")
end
draw.Wowhead=function()
 heading(15,"Wowhead Forever")
 label(0,62,580,"Press Ctrl+C to copy. Paste the address into your browser.",paper)
 input(4,112,560,"The addon never opens a browser or sends any data.",function() back() end)
 editor:SetText(linkText);editor:SetFocus()
 if editor.HighlightText then editor:HighlightText() end
 action(0,200,160,"Done",back)
end
local function changeFilter(s)
 editor:ClearFocus();filter=safeInput(s):lower();offset=1;refresh()
end
local function filterBox(hint)
 input(0,0,424,"",changeFilter)
 tiny(0,32,590,hint)
 if not editor.HasFocus or not editor:HasFocus() then editor:SetText(filter) end
 action(430,0,84,"Find",function() changeFilter(editor:GetText()) end)
 action(520,0,66,"Clear",function() changeFilter("") end)
end
local function catalogList()
 local list={}
 local skill=F.ranks()[F.prof[book]]
 for _,r in ipairs(F.byProf[book]) do
  if filter=="" or r[7]:lower():find(filter,1,true) or tostring(r[5])==filter then
   if mode==1 or mode==2 and F.learned(r) and (F.fit(r) or 0)>0 or mode==3 and F.learned(r) or mode==4 and skill and r[4] and skill[1]<r[4] and F.learned(r) then
    list[#list+1]=r
   end
  end
 end
 return list
end
local econ={tab=1,query="",showAll=false}
local marketSort={{key="priority"},{key="watched"},{key="name",asc=true}}
local marketItems,marketNote,saleSearchNote
local function resetMarket()
 marketItems=nil;offset=1;saleSearchNote=nil
end
draw.Inventory=function()
 local sell=econ.tab==1
 root.head:SetText(sell and "My items" or "Prices & watch")
 for i,n in ipairs({"In bags","Prices & watch"}) do
  action(9+(i-1)*147,8,139,n,function()
   econ.tab=i;econ.query="";econ.showAll=false;editor:SetText("");editor:ClearFocus();resetMarket();refresh()
  end,i==econ.tab)
 end
 action(450,8,144,"Refresh",function() resetMarket();refresh() end)
 local function search(s) econ.query=safeInput(s):lower();offset=1;editor:ClearFocus();refresh() end
 input(10,52,401,"",search)
 if not editor.HasFocus or not editor:HasFocus() then editor:SetText(econ.query) end
 action(425,52,81,"Find",function() search(editor:GetText()) end)
 action(513,52,81,"Clear",function() search("") end)
 if not marketItems then marketItems,marketNote=F.marketItems(econ.tab,true) end
 local list={}
 local actionable=0
 if sell then for _,r in ipairs(marketItems) do if r.decision=="Sell" or r.decision=="Vendor" then actionable=actionable+1 end end end
 local actionsOnly=sell and econ.query=="" and actionable>0 and not econ.showAll
 if sell and econ.query=="" and actionable>0 and actionable<#marketItems then
  action(304,8,139,econ.showAll and "Actions only" or "All items",function()
   econ.showAll=not econ.showAll;offset=1;refresh()
  end,econ.showAll)
 end
 local relevant={}
 if econ.tab==2 and econ.query=="" then
  for _,prof in ipairs(F.myBooks()) do
   for _,r in ipairs(F.byProf[prof]) do
    for id in pairs(r[8]) do relevant[id]=true end
   end
  end
 end
 for _,it in ipairs(marketItems) do
  if econ.tab==2 and econ.query=="" and next(relevant) and not relevant[it.id] and not (db.watch or {})[it.id] then
  elseif actionsOnly and it.decision~="Sell" and it.decision~="Vendor" then
  elseif econ.query=="" or it.name:lower():find(econ.query,1,true) or tostring(it.id)==econ.query then list[#list+1]=it end
 end
 scrollList(#list,5,121,194,365)
 local order=marketSort[econ.tab]
 F.sortMarket(list,order.key,order.asc,sell)
 local function column(x,w,title,key)
  local active=key==order.key
  local suffix=active and (order.asc and " ^" or " v") or ""
  tiny(x,91,w,title..suffix,active and gold or paper,function()
   if active then order.asc=not order.asc else order.key=key;order.asc=key=="name" end
   offset=1;refresh()
  end)
 end
 column(9,sell and 211 or 266,sell and "Item" or "Item / watched","name")
 column(sell and 221 or 277,54,sell and "Free" or "Bags","n")
 column(sell and 275 or 334,sell and 85 or 126,sell and "List est." or "AH each","price")
 if sell then column(360,125,"Next action","priority");column(485,108,"Net est.","net")
 else column(460,133,"Stack value","stack") end
 if #list==0 then
  local msg=econ.query~="" and "No matches in this list." or "No matching materials or watched items."
  if sell and econ.query=="" then msg=marketNote or "No eligible auctionable stacks in bags." end
  label(10,140,568,msg,gray,64)
 end
 for i=0,4 do
  local it=list[offset+i]
  if it then
   local y=122+i*39
   local n,v=it.n,it.price
   if not sell then
    if n==nil then n=F.count(it.id) end
    if not it.quoted then v=F.quote(it.id) end
   end
   local b=rowAction(9,y,sell and 211 or 266,38,icon(it.id)..it.name,function() openPrice(it.id,it.name) end)
   b.t:SetJustifyH("LEFT");tooltip(b,it.id)
   if not sell and (db.watch or {})[it.id] then b.t:SetTextColor(unpack(gold)) end
   tiny(sell and 221 or 277,y+8,54,sell and (n..(it.reserved>0 and "/"..it.owned or "")) or n or "?",paper)
   tiny(sell and 275 or 334,y+8,sell and 85 or 126,F.money(v)..(sell and v and not it.exact and " *" or ""),paper)
   if sell then
    local actionText=it.decision..(it.listQty and (" "..it.listQty) or "").." · "..it.reason
    local check
    if it.decision=="Sell" then
     actionText="Sell "..it.listQty.." · Check AH\n"..it.reason
     check=function()
      saleSearchNote="Sale idea changed. Refresh and review the current batch."
      for _,r in ipairs(F.saleCandidates(true)) do
       if r.id==it.id and r.decision=="Sell" then
        saleSearchNote=F.searchAuction({{source="AH",id=r.id,name=r.name}});break
       end
      end
      marketItems=nil;refresh()
     end
    end
    tiny(360,y,125,actionText,it.decision=="Sell" and green or it.decision=="Vendor" and gold or gray,check,38)
    tiny(485,y,108,F.money(it.net)..(it.basisDelta and ("\n+"..F.money(it.basisDelta).." vs cost") or ""),it.net and green or gray,nil,38)
   else tiny(460,y+8,133,F.money(v and n and n>0 and n*v or nil),paper) end
  end
 end
 if sell then
  local sellCount,units,net,vendorCount=0,0,0,0
  for _,v in ipairs(list) do
   if v.decision=="Sell" then sellCount=sellCount+1;units=units+v.listQty;net=net+v.net
   elseif v.decision=="Vendor" then vendorCount=vendorCount+1 end
  end
  tiny(9,316,585,"Next batch: "..units.." units / "..sellCount.." items   ·   Net est. "..F.money(net).."   ·   Vendor "..vendorCount)
  tiny(9,337,585,saleSearchNote or (actionable==0 and "No supported sales; held items shown. " or actionsOnly and "Showing actions only. " or "").."Net includes one lost deposit; cost is recorded avg. * Cached.",gray,nil,43)
 else tiny(9,326,585,"Gold names = watched. Catalog may include unowned items; prices are listings, not sales.",gray,nil,38) end

end

draw.Catalogue=function()
 filterBox(F.prof[book].."    /    Name or ID. *Learned and below grey skill.")
 for i,n in ipairs({"All","In stock","Learned","Not grey*"}) do
  action(8+(i-1)*146,60,140,n,function() mode=i;offset=1;refresh() end,mode==i)
 end

 local list=catalogList()
 if offset>#list then offset=1 end
 tiny(0,95,307,"Recipe");tiny(310,95,96,"Bag crafts");tiny(409,95,87,"Grey at");tiny(495,95,100,"Learned")
 for i=0,5 do
  local r=list[offset+i]
  if r then
   local y=121+38*i
   local b=action(0,y,304,icon(r[5])..r[7],function() openRecipe(r) end)
   b.t:SetJustifyH("LEFT");tooltip(b,r[5])
   label(312,y,95,F.fit(r) or "?");label(411,y,80,r[4] or "?")
   local known=F.learned(r)
   tiny(495,y,100,known and "Yes" or known==false and "No" or "Unknown",known and green or gray)
  end
 end
 if #list==0 then label(0,148,575,"No matching records. Try All or open your profession in WoW.",gray,48) end
 pager(#list,6,365)
end
draw.Craft=function()
 local r=recipe;local id=r[5]
 heading(0,icon(id)..r[7])
 local known=F.learned(r)
 tiny(0,32,590,F.prof[r[2]].."    /    "..(known and "Learned" or known==false and "Not learned" or "Check recipe access").."    /    "..r[6].." per craft    /    Grey at "..(r[4] or "?"))
 label(0,58,217,batch.." crafts  ·  "..batch*r[6].." items",gold)
 for i,n in ipairs({-10,-1,1,10}) do action(222+(i-1)*55,54,51,n>0 and "+"..n or tostring(n),function() batch=math.min(999,math.max(1,batch+n));refresh() end) end
 local fit=F.fit(r)
 action(447,54,137,"Bags: "..(fit or "?"),function() if fit and fit>0 then batch=math.min(999,fit);refresh() end end)
 local rows,cost,buy,net,unit=F.estimate(r,batch)
 if F.bound15[id] then net=nil;unit=nil end
 tiny(0,91,254,"Material");tiny(260,91,110,"Have / need");tiny(371,91,79,"Buy");tiny(458,91,137,"AH each")
 for i=0,3 do
  local a=rows[offset+i]
  if a then
   local y=115+33*i
   tooltip(action(0,y,249,icon(a.id)..a.name,function() openPrice(a.id,a.name) end),a.id)
   label(259,y+3,115,(a.have or "?").." / "..a.need)
   label(372,y+3,78,a.miss or "?",a.miss==0 and green or gold)
   label(458,y+3,142,F.money(a.price))
  end
 end
 if #rows>4 then action(440,248,144,offset+4<=#rows and "More materials" or "First materials",function() offset=offset+4<=#rows and offset+4 or 1;refresh() end) end
 tiny(0,246,438,"Total input "..F.money(cost).."    /    Missing "..F.money(buy),buy and buy>GetMoney() and red or gray)
 tiny(0,272,593,F.bound15[id] and "Binds on pickup. No resale assumed." or "List each "..F.money(unit).."    /    Batch after costs & "..db.options.fee.."% fee: "..F.money(net),net and (net>=0 and green or red) or gray)
 action(0,306,191,"Buy or craft",function() go("Sourcing") end,true)
 if known then action(202,306,184,"Queue batch",function() F.queueCraft(r,batch);go("Queue") end) end
 action(395,306,190,"Profit board",function() go("Profit") end)
 action(0,350,195,db.plan and "Replace reservation" or "Reserve materials",function() db.plan=F.plan(r,batch);go("Supplies") end,true)
 action(203,350,184,"Price history",function() openPrice(id,r[7]) end)
 if db.options.communityData then action(395,350,190,"Recipe sources",function() F.answer({kind="DBRecipe",title=r[7],key=r[1]}) end)
 else action(395,350,190,"Wowhead recipe",function() copy("spell",r[1]) end) end
end
draw.Sourcing=function()
 local r=recipe;local c=F.tradeContext()
 local q=F.tradeQueue(c)
 local jobs={{r=r,n=batch}}
 local plan=F.tradePlan(c,jobs,q.hold)
 local direct=F.tradePlan(c,jobs,q.hold,true)
 local rows=F.orders(c,plan,"Inputs")
 for _,v in ipairs(F.orders(c,plan,"Steps")) do if not v.final then v.source="Make";rows[#rows+1]=v end end
 heading(0,batch.." x "..r[7])
 tiny(0,35,590,"New batch after reservations   ·   "..batch*r[6].." output   ·   "..db.options.fee.."% auction fee"..(F.learned(r) and "" or "  ·  Preview only"))
 tiny(0,62,296,"Direct AH cost   "..F.money(direct.cost))
 tiny(300,62,294,"Planned cost   "..F.money(plan.cost),gold)
 tiny(0,88,296,"Spend now   "..F.money(plan.cash),plan.cash and plan.cash>GetMoney() and red or paper)
 tiny(300,88,294,"Break-even each   "..F.money(plan.floor),paper)
 tiny(0,114,296,"Profit   "..F.money(plan.net),plan.net and (plan.net>0 and green or red) or gray)
 tiny(300,114,294,"vs selling raw   "..F.money(plan.edge),paper)
 if offset>#rows then offset=1 end
 for i=0,3 do
  local v=rows[offset+i]
  if v then
   local y=147+i*39
   local b=action(0,y,310,icon(v.id)..v.name,function() openPrice(v.id,v.name) end)
   b.t:SetJustifyH("LEFT");tooltip(b,v.id)
   tiny(316,y+4,79,v.source,gold)
   tiny(396,y+4,75,"x "..v.n)
   tiny(475,y+4,122,v.qty and "Makes "..v.qty or F.money(v.cost))
  end
 end
 tiny(0,309,592,plan.bound and "Bound output. No sale assumed." or "Bags show AH value. Planned cost uses cheaper vendor replacements where known. Make rows show intermediate crafts. No deposits.",gray,nil,45)
 pager(#rows,4,363)
 if F.learned(r) then action(108,363,174,"Queue batch",function() F.queueCraft(r,batch);go("Queue") end,true) end
 action(290,363,185,"Price history",function() openPrice(r[5],r[7]) end)
end
draw.Target=function()
 local id=priceItem[1];local t=F.tradeDB().targets
 heading(5,priceItem[2])
 label(0,56,585,"Current price   "..F.money(F.quote(id)).."     ·     Target   "..F.money(t[id]),gold)
 local function set(raw)
  local v=F.parseTarget(raw)
  if not v then notice="Enter a price like 2g 35s 10c or a copper amount.";refresh();return end
  db.watch=db.watch or {};db.watch[id]=priceItem[2];t[id]=v;marketItems=nil;notice=nil;go("Deals")
 end
 input(0,111,388,"",set)
 action(396,111,188,"Save target",function() set(editor:GetText()) end,true)
 tiny(0,161,590,notice or "Example  2g 35s 10c. A plain number means copper. Press Enter to save.")
 tiny(0,208,585,"A watchlist item is highlighted when the latest Auctionator price is at or below your target.",gray,nil,54)
 action(0,300,234,"Use median rule",function() t[id]=nil;db.watch=db.watch or {};db.watch[id]=priceItem[2];marketItems=nil;go("Deals") end)
end
draw.Worth=function()
 local id=priceItem[1];local a=F.materialChoice(id)
 heading(6,icon(id)..priceItem[2].."    /    Keep, craft or sell")
 label(8,49,585,"In bags   "..(a.have or "?").."     /     Reserved   "..a.hold.."     /     Free   "..(a.free or "?"),paper)
 local tip=not a.free and "Bag count unavailable" or a.free==0 and (a.hold>0 and "Keep for your current plans" or "None free in your bags") or
  a.best and (a.proven and "Consider crafting first" or "Possible craft margin. Check demand.") or
  not a.net and "Get a price before deciding" or "No verified craft advantage found"
 label(8,91,585,tip,gold,37)
 label(8,132,585,"Selling all free units at the listed price after fees   "..F.money(a.net))
 if a.best then
  action(8,180,585,icon(a.best[5]).."1 x "..a.best[7].."    /    Open recipe",function() openRecipe(a.best,1) end,true)
  tiny(8,221,585,"Uses "..a.used.." free   ·   Buy "..F.money(a.cash).."   ·   Extra vs selling inputs   "..F.money(a.edge),green)
  tiny(8,253,585,a.proven and "Capped at your 30d median net. At least three priced receipts and a recent sale." or "Listing estimate only. No reliable sales history for this craft.",gray,nil,45)
 else
  label(8,183,570,"Only affordable, learned recipes using this material directly are compared. Open your profession and refresh AH prices first.",gray,82)
 end
 tiny(8,300,585,a.count.." recipes checked   ·   "..a.unpriced.." missing data   ·   Excludes deposits and sale restrictions.",gray,nil,42)
 action(8,355,177,"Supplies",function() go("Supplies") end)
 action(196,355,196,"Check resale",function() F.selectTicker(id) end)
 action(403,355,190,"Refresh",function() F.scanKnown();refresh() end)
end
draw.History=function()
 local id=priceItem[1];heading(2,icon(id)..priceItem[2])
 db.watch=db.watch or {}
 action(177,312,143,db.watch[id] and "Unwatch" or "Watch item",function()
  if db.watch[id] then db.watch[id]=nil;F.tradeDB().targets[id]=nil else db.watch[id]=priceItem[2] end
  marketItems=nil;refresh()
 end)
 action(246,40,120,"Set target",function() notice=nil;go("Target") end)
 label(0,44,242,"Listing per item    "..F.money(F.quote(id)),gold)
 action(370,40,208,"Record price",function() notice=F.record(id);priceItem.manual=true;offset=1;refresh() end,true)
 local samples=F.marketSamples(id)
 local auto=#samples>0 and not priceItem.manual
 if #samples>0 then
  action(419,77,165,auto and "Manual notes" or "Scan history",function() priceItem.manual=auto;offset=1;refresh() end)
 end
 tiny(0,82,410,notice or (auto and "Price observations    /    AH asks and cache" or "Manual observations. Scan age unknown."))
 local list=db.prices[id] or {}
 if auto then
  local n=math.min(24,#samples)
  local low,high=samples[1][2],samples[1][2]
  for j=1,n do local p=samples[j][2];low=math.min(low,p);high=math.max(high,p) end
  tiny(8,114,580,"Low   "..F.money(low).."     /     High   "..F.money(high).."     /     Latest   "..F.money(samples[1][2]),gold)
  for j=1,n do
   local v=samples[n+1-j]
   local h=high==low and 56 or 9+math.floor(107*(v[2]-low)/(high-low))
   local b=slot(10+(j-1)*24,265-h,19,h,function() end)
   b.t:SetText("");b:SetBackdropColor(.82,.64,.31,.8);b:SetBackdropBorderColor(0,0,0,0)
   b:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_TOP");GameTooltip:ClearLines()
    GameTooltip:AddLine(date("%d %b %H:%M",v[1]).."   "..F.money(v[2]))
    GameTooltip:AddLine(v[3] and "AH exact search" or "Browse or cached ask");GameTooltip:Show()
   end)
   b:SetScript("OnLeave",function() GameTooltip:Hide() end)
  end
  tiny(7,272,585,date("%d %b %H:%M",samples[n][1]).."    /    "..n.." observations, uneven intervals    /    "..date("%d %b %H:%M",samples[1][1]))
 else
 for i=0,5 do
  local a=list[offset+i];local prev=list[offset+i+1]
  if a then
   local y=115+i*31
   label(0,y,155,a.stamp);label(160,y,190,F.money(a.value))
   if prev then label(350,y,240,F.money(a.value-prev.value).." vs prior",a.value>=prev.value and green or red) end
  end
 end
 end
 action(0,312,166,"Wowhead item",function() copy("item",id) end)
 if #list>0 and not auto then action(329,312,252,notice=="Confirm clear?" and "Confirm clear" or "Clear this history",function()
  if notice=="Confirm clear?" then db.prices[id]=nil;offset=1;notice=nil else notice="Confirm clear?" end;refresh()
 end) end
 if #list>6 and not auto then pager(#list,6,364) end
 action(98,364,115,"Search AH",function() notice=F.searchAuction({{source="AH",id=id,name=priceItem[2]}});refresh() end)
 action(217,364,132,"Worth it?",function() go("Worth") end,true)
 action(355,364,135,"Check resale",function() F.selectTicker(id) end)
end
local marketUI={input=input,read=function() return editor:GetText() end,clear=function() editor:SetText("");editor:ClearFocus() end,draw=draw,action=action,row=rowAction,scroll=scrollList,tiny=tiny,label=label,icon=icon,tooltip=tooltip,
 go=function(k) go(k) end,refresh=function() refresh() end,open=openRecipe,price=openPrice,
 gray=gray,gold=gold,paper=paper,green=green,red=red,offset=function() return offset end,first=function() offset=1 end,pager=pager}
F.tradeUI(marketUI);F.terminalUI(marketUI);F.deskUI(marketUI);F.focusUI(marketUI);F.crateUI(marketUI)
local questMode,objectivePage="All",1

local doorChoice,doorNotice={},nil
local prepOpen,prepNote,showRoute
openDungeon=function(code,tab)
 doorNotice=nil;prepOpen=false;prepNote=nil
 if not tab or tab=="Quests" then questMode="All" end
 dungeon=code;go(tab or "Loot");offset=1;refresh()
end
local handInNotice
openQuest=function(q) handInNotice=nil;objectivePage=1;selectedQuest=q;dungeon=q[1];go("Quest") end
openGear=function(r) selectedGear=r;dungeon=r[10];go("Gear") end
local function tabs()
 local d=F.byCode[dungeon]
 label(7,6,314,d[2],gold,30)
 if page=="Quests" then rowAction(325,6,149,30,"Run planner",function() openDungeon(dungeon,"Run") end) end
 if page~="Quests" then rowAction(325,6,125,30,"Quests",function() openDungeon(dungeon,"Quests") end) end
 if #d.loot>0 and page~="Loot" then rowAction(479,6,111,30,"Loot",function() openDungeon(dungeon,"Loot") end) end
end
local function openStep(v)
 if v.id==v.q[2] then openQuest(v.q)
 else selectedQuest=v.q;dungeon=v.q[1];objectivePage=1;handInNotice=nil;showRoute(v.id) end
end
local answers22=F.askUI({go=function(k) go(k) end,draw=draw,action=action,tiny=tiny,step=openStep,
  gray=gray,paper=paper,gold=gold,training=training,price=openPrice,refresh=function() refresh() end,
  offset=function() return offset end,first=function() offset=1 end,cycle=function(n) offset=n;refresh() end,
  prep=function(code) openDungeon(code,"Run");prepOpen=true;offset=1;refresh() end})
local function follow(v)
 if v.kind=="Vendor" then F.answer({kind="Item",title=F.worldItems[v.target][1],key=v.target});return end
 if v.kind=="Crate" then F.openCrate(v.target,1,false)
 elseif v.kind=="Drop" then openGear(v.target)
 elseif v.kind=="BagGear" then F.inspectOwned(v.target)
 elseif v.kind=="Step" then openStep(v.target)
 elseif v.kind=="Quest" then
  openQuest(v.target)
  if F.insideRun() then
   for i,o in ipairs(F.objectives(v.target[2])) do
    if not o.done then objectivePage=i;refresh();break end
   end
  end
 elseif v.kind=="Run" then openDungeon(v.target,"Run")
 elseif v.kind=="Skill" then openSkill(v.target,v.stage)
 elseif v.kind=="Training" then local _,cls=UnitClass("player");training(cls,v.target)
 else go(v.kind) end
end
draw.Advice=function()
 label(7,8,157,"Notifications",gold,28)
 for i,name in ipairs({"Off","Important","All tips"}) do
  local mode=name
  action(161+(i-1)*110,6,104,mode,function() F.setNotices(mode);refresh() end,F.noticeMode()==mode)
 end
 action(495,6,95,"Test",function() F.showNotice(nil,true) end)
 local rows=F.advice()
 if #rows==0 then label(0,64,585,"All quiet for now.",gray) end
 for i,v in ipairs(rows) do
  local t=v
  local y=47+(i-1)*96
  action(7,y,490,t.title,function() follow(t) end,i==1)
  action(505,y,87,"Skip",function() F.skipTip(t);refresh() end)
  tiny(0,y+33,585,t.reason,gray,nil,47)
 end
 local mode=F.noticeMode()
 tiny(7,326,584,mode=="Off" and "Only show advice here and on Overview." or mode=="Important" and "Only gear damage, nearly full bags and profession caps." or "Important alerts and occasional tips. Quiet in combat.",gray)
 action(7,357,192,"Dungeon quest log",function() go("Tracker") end)
 if F.hasSkipped() then
  action(206,357,193,"Restore skipped",function() F.restoreTips();refresh() end)
 else tiny(206,361,204,"Skip until change or reload",gray) end
 action(411,357,180,"Compare runs",function() go("Picks") end)
end
draw.Run=function()
 tabs()
 local d=F.byCode[dungeon]
 local r=F.runInfo(d)
 local c=r.c
 local _,_,known=F.upSpec()
 tiny(0,37,588,"Levels "..d[3].."–"..d[4].."   ·   "..c.active.." in log   ·   "..c.ready.." ready   ·   "..c.pickup.." pickups to check   ·   "..c.chain.." chains",gold)
 for i,m in ipairs({"Log","Pickup","Chains"}) do
  local k=m
  action((i-1)*198,64,189,k,function() questMode=k;go("Quests");offset=1;refresh() end)
 end
 local prep=F.preparation(r)
 if prepOpen and #prep>0 then
  action(104,365,376,"Back to upgrades",function() prepOpen=false;offset=1;refresh() end)
  tiny(7,101,585,prepNote or "Focused quests and local stops first. Check pickups with the listed NPC.",gold)
  if offset>#prep then offset=1 end
  for i=0,3 do
   local v=prep[offset+i]
   if v then
    local y=130+i*58
    local b=action(7,y,470,v.title,function() openStep(v) end,v.focus)
    b.t:SetJustifyH("LEFT")
    if v.point then action(483,y,108,"Map",function() prepNote=F.mapPoint(v.point);refresh() end) end
    tiny(7,y+30,586,v.where,v.here and green or gray,nil,26)
   end
  end
  pager(#prep,4,365)
  return
 end
 if #prep>0 then
  action(103,365,377,"Before you go  ·  "..#prep.." stops",function() prepOpen=true;prepNote=nil;offset=1;refresh() end,true)
 end
 local doors=F.entryPoints(d)
 local ix=doorChoice[dungeon] or 1
 local p=doors[ix]
 if p then
  tiny(0,99,364,doorNotice or string.format("Entrance  ·  %s  %.1f, %.1f",p[4],p[2]*100,p[3]*100))
  if #doors>1 then tiny(367,99,107,ix.." / "..#doors.."  >",gold,function() doorChoice[dungeon]=ix%#doors+1;doorNotice=nil;refresh() end) end
  tiny(474,99,115,"Map entry",gold,function() doorNotice=F.mapPoint(p);refresh() end)
 end
 tiny(0,124,590,r.slots.." possible upgrade slots   ·   "..r.tracked.." tracked   ·   "..(known and "Current level and spec" or "Estimated spec — check Upgrades"),gold)
 if #r.items==0 then label(0,184,580,"No upgrades confirmed from known equipment and sources.",gray,50) end
 if offset>#r.items then offset=1 end
 for i=0,3 do
  local v=r.items[offset+i]
  if v then
   local it,src=v.item,v.src
   local y=152+i*52
   local b=action(0,y,465,icon(it.id)..it.f[2].."   "..(it.tankTradeoff and "Armor trade-off" or it.gain and "+"..it.gain.."%" or "Empty slot"),function()
    if src.quest then openQuest(src.quest) else openGear(src.gear) end
   end)
   b.t:SetJustifyH("LEFT");tooltip(b,it.id)
   action(472,y,113,db.trackedGear[it.id] and "Untrack" or "Track",function()
    F.toggleGear(it.id,dungeon.."  ·  "..src.title);F.resetUpgrades();refresh()
   end)
   local tag=it.breaks and "Set loss  ·  " or it.tankTradeoff and "" or it.review and "Review effects  ·  " or ""
   tiny(0,y+30,580,tag..(src.quest and (src.choice and "Choice" or "Quest").."  ·  "..F.status(src.quest) or "Drop").."  ·  "..(src.gear and src.gear[12] or src.title),it.breaks and gold or gray)
  end
 end
 pager(#r.items,4,365)
end
do
 local sort="fit"
 draw.Picks=function()
  label(7,6,260,"Which dungeon next?",gold,30)
  action(266,6,148,"Best fit",function() sort="fit";offset=1;refresh() end,sort=="fit")
  action(422,6,169,"All dungeons",function() go("Dungeons") end)
  tiny(8,46,581,"Best fit considers level range, focus, pin, tracked gear, quests and zone.")
  tiny(8,84,255,"Dungeon",gray)
  for i,t in ipairs({{"slots","Slots"},{"tracked","Tracked"},{"active","Active"},{"pickup","Pickup"}}) do
   local k=t[1];action(260+83*(i-1),77,80,t[2],function() sort=k;offset=1;refresh() end,sort==k)
  end
  local list=F.runPicks(sort)
  if #list==0 then label(7,155,580,"No matching dungeons. Pin a run or visit All dungeons.",gray,51) end
  if offset>#list then offset=1 end
  for i=0,4 do
   local a=list[offset+i]
   if a then
    local y=119+i*38
    action(7,y,249,a.d[2],function() openDungeon(a.d[1],"Run") end)
    for j,k in ipairs({"slots","tracked","active","pickup"}) do
     label(277+83*(j-1),y+3,60,a[k],a[k]>0 and (sort==k and gold or paper) or gray)
    end
   end
  end
  local lead=list[1]
  local reason=sort=="fit" and lead and lead.fit==1 and lead.d[2].."  ·  "..lead.reason
  tiny(7,313,586,reason or "Slots account for reward choices. Active excludes turn-ins and failures. Check pickup requirements in game.",reason and gold or gray,nil,40)
  pager(#list,5,357)
 end
end
draw.Dungeons=function()
 local list={}
 for _,d in ipairs(F.instances) do list[#list+1]=d end
 local level=UnitLevel("player")
 local function distance(a) return math.max(0,a[3]-level,level-a[4]) end
 table.sort(list,function(a,b)
  if distance(a)==distance(b) then return a[3]==b[3] and a[2]<b[2] or a[3]>b[3] end
  return distance(a)<distance(b)
 end)
 action(7,0,180,"Compare runs",function() go("Picks") end,true)
 tiny(193,4,195,"Closest to your level")
 action(393,0,193,"Dungeon quest log",function() go("Tracker") end)
 scrollList(#list,7,40,315,365)
 for i=0,6 do
  local d=list[offset+i]
  if d then
   local y=40+i*45
   local count=0
   for _,q in ipairs(d.quests) do if F.relevant(q) and F.qstate(q[2])~="Complete" then count=count+1 end end
   local b=rowAction(7,y,349,38,d[2],function() openDungeon(d[1]) end)
   b.t:SetJustifyH("LEFT")
   label(357,y+3,83,d[3].." - "..d[4],distance(d)==0 and gold or gray)
   tiny(448,y+6,132,count..(count==1 and " quest" or " quests"),gold,function() openDungeon(d[1],"Quests") end)
  end
 end
end

-- Pool reuse resets click registration in slot(). Preserve left-click and item modifiers.
local function rightClick(b,fn,hint)
 if not b.RegisterForClicks then return end
 local click,enter=b:GetScript("OnClick"),b:GetScript("OnEnter")
 b:RegisterForClicks("LeftButtonUp","RightButtonUp");b.trackClick=true
 b:SetScript("OnClick",function(self,key)
  if key=="RightButton" then GameTooltip:Hide();fn();refresh() else click(self,key) end
 end)
 b:SetScript("OnEnter",function(self)
  if enter then enter(self) end
  if not enter then GameTooltip:SetOwner(self,"ANCHOR_RIGHT") end
  GameTooltip:AddLine("Right-click to "..hint);GameTooltip:Show()
 end)
end
local function questRows(list,global)
 local top=global and 77 or (questMode~="All" or hideDone) and 77 or 45
 if not global then for _,v in ipairs(list) do if v.rank==7 then top=77;break end end end
 scrollList(#list,5,top,280,365)
 for i=0,4 do
  local v=list[offset+i]
  if v then
   local q=v.q
   local y=top+i*56
   local tracked=db.watchQuests and db.watchQuests[q[2]]
   local b=rowAction(7,y,411,32,q[3],function() openQuest(q) end,v.focus or tracked)
   if v.state~="Complete" then
    rightClick(b,function() F.toggleQuest(q[2]) end,tracked and "stop tracking" or "track quest")
   end
   label(420,y+2,172,(tracked and "✓ " or v.focus and "* " or "")..v.state,v.rank==1 and green or v.rank==7 and gray or gold)
   tiny(7,y+32,585,(global and q[1].."  ·  " or "")..F.questHint(q,v.state),gray,nil,23)
  end
 end
 if #list==0 then label(0,105,574,"No matching quests for this character and filter.",gray) end
end
draw.Tracker=function()
 heading(0,"Dungeon quest log")
 local list,c=F.questList(nil,"Log")
 tiny(0,42,589,c.active.." in log    ·    "..c.ready.." ready to turn in    ·    "..c.failed.." failed    ·    Open a quest to focus it.")
 questRows(list,true)
end
draw.Quests=function()
 tabs()
 local list=F.questList(F.byCode[dungeon],questMode,hideDone)
 if questMode~="All" then
  rowAction(7,41,300,30,questMode.."   ·   Show all",function() questMode="All";offset=1;refresh() end)
 end
 local completed=hideDone
 for _,v in ipairs(list) do if v.rank==7 then completed=true;break end end
 if completed then
  rowAction(393,41,197,30,hideDone and "Show completed" or "Hide completed",function() hideDone=not hideDone;offset=1;refresh() end)
 end
 questRows(list,false)
end
local route
showRoute=function(id)
 route={id=id,point=1,start=1}
 go("Route")
end
draw.Route=function()
 local q=selectedQuest
 local id=route.id
 local n=F.routes[id]
 local state=F.stepState(id)
 local function jump(target)
  route={id=target,parent=route,point=1,start=1}
  refresh()
 end
 local function place(p) route.note=F.mapPoint(p);refresh() end
 label(0,0,422,n[1],gold,34)
 action(425,0,161,"Quest #"..id,function() copy("quest",id) end)
 local zone=id==q[2] and F.byCode[q[1]][2] or "Prerequisite"
 tiny(0,36,588,zone..(n[13] and "  ·  "..n[13] or "").."   /   "..state..(n[2] and "   /   Min. "..n[2] or ""),gold)
 label(0,61,445,"Start  ·  "..n[3],paper,32)
 tiny(0,93,445,n[4],gray)
 if n[5] then action(451,73,135,"Map start",function() place(n[5]) end) end
 local points=F.routePoints(id,q)
 if state=="Turn in" and not route.turnShown then
  for i,p in ipairs(points) do if p[1]:find("^Turn in") then route.point=i;route.turnShown=true;break end end
 end
 local v=points[route.point]
 tiny(0,121,357,v[1],paper,nil,43)
 if #points>1 then
  action(360,127,116,route.point.." / "..#points.."  >",function()
   route.point=route.point%#points+1;route.note=nil;refresh()
  end)
 end
 if v[2] then action(482,127,104,"Map",function() place(v[2]) end) end
 local text=#n[6]==0 and "No prerequisites recorded" or n[7] and "Prerequisites  ·  All required" or #n[6]>1 and "Prerequisites  ·  Alternative paths" or "Prerequisite"
 tiny(0,171,395,text,gold)
 if #n[6]>3 then action(409,166,177,"More steps  >",function()
  route.start=route.start+3<=#n[6] and route.start+3 or 1;refresh()
 end) end
 for i=0,2 do
  local req=n[6][route.start+i]
  if req then
   local y=201+i*36
   local st=F.stepState(req)
   action(0,y,397,"#"..req.."   "..F.routes[req][1],function() jump(req) end)
   label(403,y+2,180,st,st=="Complete" and green or gold)
  end
 end
 local note=route.note
 if not note and state=="In log" then
  for _,o in ipairs(F.objectives(id)) do if not o.done then note=o.text;break end end
 end
 tiny(0,311,585,note or (n[14] and not n[14][2] and "Objective area only. Use the arrows to see other locations." or #n[8]==0 and not n[14] and "No precise objective recorded. Check the quest log." or "Objective positions are approximate."),gray,nil,39)
 action(0,357,190,"Quest details",function() go("Quest") end)
 if route.parent then action(197,357,180,"Back one step",function() route=route.parent;refresh() end) end
 local first=F.firstStep(id)
 if first~=id then action(385,357,201,"First pending step",function() jump(first) end,true) end
end
draw.Quest=function()
 local q=selectedQuest
 local st=F.status(q)
 label(0,0,305,q[3],gold,37)
 if st~="Complete" then
  rowAction(315,6,109,30,db.watchQuests and db.watchQuests[q[2]] and "Untrack" or "Track",function() F.toggleQuest(q[2]);refresh() end)
  action(430,0,155,db.focus14==q[2] and "Unfocus" or "Focus quest",function()
   if db.focus14==q[2] then db.focus14=nil else db.focus14=q[2] end
   refresh()
  end,db.focus14==q[2])
 end
 tiny(0,36,591,F.byCode[q[1]][2]..(q[12] and " · "..q[12] or "").."    /    "..st.."    /    "..(q[4] and "Min. level "..q[4] or "Level unknown"),gold)
 local goals=(st=="In log" or st=="Turn in") and F.objectives(q[2]) or {}
 if st=="Turn in" then
  local dest,p=F.turnIn(q[2])
  label(0,64,585,dest,green,44)
  if p then action(0,111,163,"Map turn-in",function() handInNotice=F.mapPoint(p);refresh() end,true) end
  tiny(168,115,412,handInNotice or "Ready to hand in.",gray)
 elseif #goals>0 then
  if objectivePage>#goals then objectivePage=1 end
  local v=goals[objectivePage]
  label(0,64,585,(v.done and "Done  ·  " or "")..v.text,v.done and green or paper,45)
  if #goals>1 then action(0,113,215,"Objective "..objectivePage.." / "..#goals.."  >",function() objectivePage=objectivePage%#goals+1;refresh() end) end
  tiny(222,115,365,"Live quest log",gray)
 else
  local n=F.routes[q[2]];label(0,64,585,"Start  ·  "..n[3].."    "..n[4],paper,39)
  local hint=F.questHint(q,st)
  if st=="Check chain" then action(0,110,585,hint,function() showRoute(F.firstStep(q[2])) end,true)
  else
   local msg=st=="Check pickup" and (#n[6]>0 and "Prerequisites met. Confirm pickup in game." or "No prerequisites recorded. Confirm pickup in game.") or st:find("^Level") and "Minimum level not reached." or hint
   tiny(0,107,585,msg,gray,nil,39)
  end
 end
 local rewards=F.runInfo(F.byCode[q[1]]).rewards[q[2]] or {}
 label(0,152,585,#q[10]>0 and "Recorded rewards" or "No item rewards recorded",gold)
 for i=0,3 do
  local item=q[10][offset+i]
  if item then
   local y=180+36*i
   local b=action(0,y,363,icon(item[1])..item[2]..(item[3]>1 and " x "..item[3] or ""),function()
    local g=F.questGear[item[1]]
    if g and g[8]==q[2] then openGear(g) else copy("item",item[1]) end
   end)
   b.t:SetJustifyH("LEFT");tooltip(b,item[1])
   local opt=rewards[item[1]]
   local tag=opt and (opt.breaks and "Set loss" or opt.review and "Review" or opt.gain and "+"..opt.gain.."% score" or "Empty") or nil
   tiny(370,y+3,219,(item[4]=="ch" and "Choose one" or "Included")..(tag and "  ·  "..tag or ""),opt and (opt.review and gold or green) or gray)
  end
 end
 action(0,357,170,"Route & prereqs",function() showRoute(q[2]) end,true)
 action(178,357,191,"Dungeon quests",function() openDungeon(q[1],"Quests") end)
 if #q[10]>4 then action(378,357,207,"Cycle rewards",function() offset=offset+4<=#q[10] and offset+4 or 1;refresh() end) end
end
local function gearTip(b,r)
 tooltip(b,r[1]);local show=b:GetScript("OnEnter")
 b:SetScript("OnEnter",function(self)
  show(self)
  if GameTooltip.AddLine then GameTooltip:AddLine("Click: Preview    Alt-click: Details / Dismiss");GameTooltip:Show() end
  if GameTooltip_ShowCompareItem then F.safe(GameTooltip_ShowCompareItem,GameTooltip) end
 end)
end
local function owned(r)
 local slot=r[4]
 return GetInventoryItemID("player",slot)==r[1] or ((slot==11 or slot==13) and GetInventoryItemID("player",slot+1)==r[1]) or (F.count(r[1]) or 0)>0
end
local bossChoice,bossTop,levelOnly={},{},false
local function listWheel(b,fn)
 b.wheelList=true;b:EnableMouseWheel(true);b:SetScript("OnMouseWheel",fn)
end
local qualityTint={[2]={.38,.95,.32},[3]={.32,.68,1},[4]={.78,.52,1}}
local function openBoss(code,boss)
 bossChoice[code]=boss;bossTop[code]=math.max(1,(boss and boss.index or 1)-7)
 openDungeon(code,"Loot")
end
local function lootRow(r,y,opt)
 local id=r[1];local v=F.visuals[id] or {}
 local b=slot(239,y,351,53,function()
  if IsAltKeyDown and IsAltKeyDown() then openGear(r)
  elseif DressUpItemLink then DressUpItemLink("item:"..id) else openGear(r) end
 end)
 b.t:SetJustifyH("LEFT");b.t:SetTextColor(unpack(qualityTint[v[2]] or paper))
 b.t:SetText(r[2])
 b.t:ClearAllPoints();b.t:SetPoint("TOPLEFT",b,"TOPLEFT",53,-2);b.t:SetSize(293,25)
 b:SetBackdropColor(.15,.135,.115,.85)
 b:SetScript("OnLeave",function(self) self:SetBackdropBorderColor(0,0,0,0);GameTooltip:Hide() end)
 if not b.lootArt then
  b.lootArt=b:CreateTexture(nil,"ARTWORK");b.lootArt:SetSize(37,37);b.lootArt:SetPoint("LEFT",b,"LEFT",8,0)
  if b.lootArt.SetTexCoord then b.lootArt:SetTexCoord(.065,.935,.065,.935) end
  b.meta=text(b,53,26,293,"",gray,false,21);registerFont(b.meta,13)
 end
 b.lootArt:SetTexture(F.safe(C_Item and C_Item.GetItemIconByID or GetItemIcon,id) or v[3] or 134400)
 b.lootArt:Show();b.meta:Show()
 local have=owned(r)
 local parts={r[3]}
 if opt then parts[#parts+1]=opt.tankTradeoff and "Armor trade-off" or opt.breaks and "Set loss" or opt.review and "Review" or opt.gain and "+"..opt.gain.."% score" or "Empty slot" end
 if r[12] and r[12]~=r[5] then parts[#parts+1]=r[12]
 elseif not opt and v[4] and v[4]~=r[3] then parts[#parts+1]=v[4] end
 if r[9] then parts[#parts+1]="Lv "..r[9] end
 if db.trackedGear and db.trackedGear[id] then parts[#parts+1]="Tracked" end
 if have then parts[#parts+1]="Owned" end
 if db.hidden[id] then parts[#parts+1]="Dismissed" end
 b.meta:SetText(table.concat(parts,"  ·  "))
 b.meta:SetTextColor(unpack(opt and opt.review and gold or (have or opt) and green or gray))
 gearTip(b,r)
 if db.trackedGear[id] or not (have or db.hidden[id]) then
  rightClick(b,function()
   F.toggleGear(id,dungeon.."  ·  "..(r[12] or r[5]));F.resetUpgrades()
  end,db.trackedGear[id] and "stop tracking" or "track drop")
 end
end
draw.Loot=function()
 tabs()
 local d=F.byCode[dungeon]
 local upgrades=F.runInfo(d).loot
 local door=F.entryPoints(d)[doorChoice[dungeon] or 1]
 if door then tiny(460,10,136,"Map entrance",gold,function() doorNotice=F.mapPoint(door);refresh() end) end
 local boss=bossChoice[dungeon] or d.bosses[1]
 if not boss then label(8,68,580,"No encounters recorded.");return end
 local first=bossTop[dungeon] or 1
 tiny(7,43,207,"BOSSES & SOURCES",gold)
 local function wheel(_,delta)
  if delta==0 then return end
  bossTop[dungeon]=math.max(1,math.min(#d.bosses-7,first+(delta>0 and -1 or 1)))
  refresh()
 end
 for j=0,7 do
  local a=d.bosses[first+j]
  if a then
   local b=rowAction(7,75+j*35,221,34,a.name,function() bossChoice[dungeon]=a;offset=1;refresh() end,a==boss)
   b.t:ClearAllPoints();b.t:SetPoint("LEFT",b,"LEFT",39,0);b.t:SetSize(177,34)
   b.t:SetJustifyH("LEFT");applyFont(b.t,#a.name>22 and 12 or 13)
   if b.t.SetWordWrap then b.t:SetWordWrap(true) end
   if not b.bossArt then
    b.bossArt=b:CreateTexture(nil,"ARTWORK")
    b.bossArt:SetPoint("LEFT",b,"LEFT",5,0);b.bossArt:SetSize(27,27)
   end
   F.bossPortrait(b.bossArt,d,a);b.bossArt:Show()
   if #d.bosses>8 then listWheel(b,wheel) end
   for _,r in ipairs(a.items) do
    if upgrades[r[1]] then
     if a~=boss then b.t:SetTextColor(unpack(green)) end
     break
    end
   end
  end
 end
 local list={}
 for _,r in ipairs(boss.items) do
  if (not levelOnly or allowed(r)) and (not db.hidden[r[1]] or showHidden) then list[#list+1]=r end
 end
 scrollList(#list,4,77,232)
 label(239,41,354,boss.name,gold,28)
 if #list==0 then
  label(239,81,352,doorNotice or (#boss.items==0 and "No confirmed equipment listed for this encounter." or "No matches. Check the level filter or show dismissed items."),gray,70)
 else
  for i=0,3 do
   local r=list[offset+i];if r then lootRow(r,77+i*59,upgrades[r[1]]) end
  end
  tiny(239,317,352,doorNotice or (#list>4 and offset.."–"..math.min(offset+3,#list).." / "..#list.."    ·    " or "").."Right-click to track  ·  Alt-click for details",gray,nil,37)
 end
 tiny(1,364,228,#d.bosses>8 and (first.." - "..math.min(first+7,#d.bosses).." of "..#d.bosses.." sources") or ("Levels "..d[3].." - "..d[4].."   ·   "..#d.bosses.." sources"))
 action(239,360,158,levelOnly and "Level & shield filter" or "All levels",function() levelOnly=not levelOnly;offset=1;refresh() end,levelOnly)
 local dismissed=false
 for _,r in ipairs(boss.items) do if db.hidden[r[1]] then dismissed=true;break end end
 if dismissed or showHidden then action(405,360,185,showHidden and "Hide dismissed" or "Show dismissed",function() showHidden=not showHidden;offset=1;refresh() end) end
end
draw.Gear=function()
 local r=selectedGear
 gearTip(action(0,0,350,icon(r[1])..r[2],function() modified(r[1]) end,true),r)
 label(356,4,236,owned(r) and "Owned" or r[3],gold)
 label(0,43,590,F.byCode[dungeon][2].."   /   "..(r[12] or r[5]),paper)
 tiny(0,72,590,"Selected stat changes vs equipped. Check effects, armor type and weapon damage in WoW.")
 for i=0,((r[4]==11 or r[4]==13) and 1 or 0) do
  local slot=r[4]+i;local link=GetInventoryItemLink("player",slot)
  label(0,115+i*93,584,link or "Empty slot",gold)
  tiny(0,140+i*93,582,link and F.deltas(r[1],slot) or "No equipped item to compare.",paper,nil,52)
 end
 local opt=F.runInfo(F.byCode[dungeon]).loot[r[1]]
 local old=GetInventoryItemID("player",r[4])
 local off=F.gearFacts[r[1]] and F.gearFacts[r[1]][8]==4 and GetInventoryItemID("player",17) or nil
 local notes=opt and F.describeSwap(opt) or table.concat(F.itemNotes(r[1],old,off),"  /  ")
 tiny(0,296,580,notes~="" and notes or "Ctrl-click to preview. Shift-click to link. Effects are excluded from scores.",gold,nil,51)
 if db.options.communityData then action(0,352,180,"Item sources",function() F.answer({kind="DBItem",title=r[2],key=r[1]}) end)
 else action(0,352,180,"Wowhead item",function() copy("item",r[1]) end) end
 action(190,352,179,"Dungeon loot",function() openBoss(dungeon,F.byCode[dungeon].byName[r[5]]) end)
 if not r[8] then action(380,352,200,db.hidden[r[1]] and "Restore" or "Dismiss",function()
  db.hidden[r[1]]=not db.hidden[r[1]] or nil
  if db.hidden[r[1]] and db.trackedGear[r[1]] then F.toggleGear(r[1]) end
  F.resetUpgrades();F.invalidateRuns();openBoss(dungeon,F.byCode[dungeon].byName[r[5]])
 end) end
 if r[8] then action(380,352,200,"Quest source",function() for _,q in ipairs(F.byCode[dungeon].quests) do if q[2]==r[8] then openQuest(q);return end end end) end
end

local quick,box,rows,results,selected,catalog,caption
local chips={}
local fixed,fixedItems,shortcuts
local function quickActions()
 local t,seen={},{}
 local function add(name,desc,fn,group)
  seen[group]=true;t[#t+1]={title=name,desc=desc,run=fn,art=""}
 end
 local currentRun=F.insideRun()
 local pin=currentRun or F.byCode[db.pin12]
 local q,state=F.focusQuest()
 if currentRun and (not q or q[1]~=currentRun[1]) then
  q=nil
  for _,v in ipairs(F.questList(currentRun,"Log")) do
   if not q or v.rank==3 then q,state=v.q,v.state end
   if v.rank==3 then break end
  end
 end
 if not q and pin and not currentRun then
  local v=F.runAction({quests=F.questList(pin,nil,true)})
  if v then q,state=v.q,v.state end
 end
 if not q and not currentRun then
  local v=F.questList(nil,"Log")[1]
  if v then q,state=v.q,v.state end
 end
 if q then add(q[3],q[1].."  ·  "..state,function() openQuest(q) end,"Quest") end
 local _,cls,r=F.trainingTip(false)
 if r then
  add(F.spellLabel(r),r[1]<=UnitLevel("player") and "Check trainer" or "Training  ·  Lv "..r[1],function() training(cls,r) end,"Training")
 end
 if pin then add(pin[2],"Run planner",function() openDungeon(pin[1],"Run") end,"Dungeons") end
 if db.plan then add(db.plan.label or "Materials","Reserved supplies",function() go("Supplies") end,"Supplies") end
 if not pin then
  local nextRun=F.runPicks()[1]
  if nextRun and nextRun.fit==1 then
   add(nextRun.d[2],"Suggested run",function() openDungeon(nextRun.d[1],"Run") end,"Dungeons")
  end
 end
 if db.options.communityData then add("Knowledge","Search community items, NPCs and quests",function() ForgeQuickSearch("? ") end,"Knowledge") end
 add("Intelligence","Why now?",function() go("Advice") end,"Advice")
 for _,dest in ipairs({"Professions","Dungeons","Upgrades","Training","Recap","Overview"}) do
  local name=dest
  if #t>=6 then break end
  if not seen[name] then
   add(name,"Open panel",function() if name=="Training" then training(F.personalTraining()) else go(name) end end,name)
  end
 end
 return t
end
local function buildIndex()
 local list={}
 local function add(title,desc,key,group,fn,art)
  list[#list+1]={title=title,desc=desc,key=key,group=group,run=fn,art=art or ""}
 end
 for _,name in ipairs({"Professions","Dungeons","Journal","Supplies","Markets","Settings","Recap","Overview","Training","Upgrades","Commands"}) do
  local dest=name
  if dest~="Journal" or not db.options.hideJournal then add(name,"Open panel",dest=="Training" and "trainer spells" or dest=="Markets" and "terminal flips find opportunities" or "",">",function() if dest=="Training" then training(F.personalTraining()) else go(dest) end end) end
 end
 add("Waylaid crates","Professions","crates fill",">",function() go("Crates") end)
 for _,r in ipairs(F.crates) do local a=r;add("Crate: "..a[1],"Fill cost","waylaid "..a[1],">",function() F.openCrate(a,1) end) end
 add("Milestones","Character","progress achievements",">",function() go("Milestones") end)
 add("Dungeon quest log","Dungeons","tracker active turn in",">",function() go("Tracker") end)
 add("Hugin Intelligence","Overview","advice priorities next step notifications",">",function() go("Advice") end)
 local pin=F.byCode[db.pin12]
 if pin then add("Pinned run",pin[2],"planner "..pin[1],">",function() openDungeon(pin[1],"Run") end) end
 add("Compare runs","Dungeons","upgrades slots quests",">",function() go("Picks") end)
 add("Training priorities","Character","spells budget trainer",">",function() go("Study") end)
 add("Live goals","Character","mount savings profession",">",function() go("Goals") end)
 for _,v in ipairs({{"Trades","Ledger","purchases sales"},{"Gold per hour","Hourly","gph farming"},{"Portfolio","Portfolio","positions sales receipts"},{"Accumulation","Accumulate","cheap"},{"Scanner","Scanner","alerts bell autoscan"},{"Price browser","Radar","radar watch"},{"Worth selling","Inventory","materials bags"},{"Raid watch","Raids","raids potions elixirs flasks"},{"Profit board","Profit","gold"},{"Market settings","MarketSettings","budget auto scan"}}) do
  local dst=v[2];add(v[1],"Markets",v[3],">",function() go(dst) end)
 end
 local ranks=F.ranks()
 for _,s in ipairs(F.specs) do
  local row=s
  local name=s[2]
  if ranks[name] or F.guides[name] or s[1]==164 then
   add(name,ranks[name] and ("Skill "..ranks[name][1]) or "Preview",s[4] or "",">",function() guide(row) end,pic(s[3]))
   for i,r in ipairs(F.guides[name] or {}) do
    local ix=i
    add(r[2],name.."  /  "..r[1],name.." "..r[3],">",function() guide(row,ix) end,pic(s[3]))
   end
  end
 end
 if not fixed then
  local currentList=list
  list={}
  local items={[2770]="Copper Ore",[2840]="Copper Bar",[2771]="Tin Ore",[3576]="Tin Bar",[2772]="Iron Ore"}
  for id,name in pairs(F.materials) do items[id]=name end
  local ids={}
  for id in pairs(items) do ids[#ids+1]=id end
  table.sort(ids,function(a,b) return items[a]<items[b] end)
  for _,id in ipairs(ids) do
   local it={id=id,name=items[id]}
   add(it.name,"Item   /   Auction price",tostring(id),"@",function() chosen=it;go("Item") end,id)
  end
  local seen={}
  for i,r in ipairs(F.route) do
   local ix=i
   local names={}
   for id in pairs(r[6]) do names[#names+1]=F.materials[id] end
   local keys="bs blacksmithing "..table.concat(names," ").." "..r[4]
   add(r[5],"Smithing  /  "..r[1].." - "..r[2],keys,">",function() setStage(ix);go("Smithing") end,r[4])
   if not seen[r[4]] then seen[r[4]]=true
    add(r[5],"Sale estimate",keys,"@",function() setStage(ix);qty=1;go("Sale") end,r[4])
   end
  end
  for _,d in ipairs(F.instances) do
   local code=d[1]
   add(d[2],"Bosses & loot",code,"#",function() openDungeon(code) end)
   for _,boss in ipairs(d.bosses) do
    local source=boss
    add(source.name,d[2].."  /  Loot",code.." boss "..d[2],"#",function() openBoss(code,source) end)
   end
  end
  for _,r in ipairs(F.catalog) do
   local row=r
   add(r[7],F.prof[r[2]].."  /  Recipe",F.prof[r[2]].." "..(r[2]==186 and "smelt " or "")..r[1].." "..r[5],">",function() openRecipe(row) end)
  end
  for _,key in ipairs({"WARRIOR","PALADIN","HUNTER","ROGUE","PRIEST","SHAMAN","MAGE","WARLOCK","DRUID"}) do
   local cls=key
   for _,r in ipairs(F.training[key]) do
    local row=r
    add(F.spellLabel(r),cls.."  /  Lv "..r[1].."  /  "..r[4],cls.." "..r[1].." training "..(r[6] or ""),">",function() training(cls,row) end,F.spellIcon(row,19))
   end
  end
  fixed=list;fixedItems=items;list=currentList
 end
 for i,r in ipairs(fixed) do list[#list+1]=r end
 local items={}
 local c=C_Container
 if c and c.GetContainerNumSlots and c.GetContainerItemID and not InCombatLockdown() then
  for bag=0,NUM_BAG_SLOTS or 4 do
   for slot=1,F.safe(c.GetContainerNumSlots,bag) or 0 do
    local id=F.safe(c.GetContainerItemID,bag,slot)
    if id and not fixedItems[id] then items[id]=items[id] or F.safe(C_Item and C_Item.GetItemInfo or GetItemInfo,id) or ("Item #"..id) end
   end
  end
 end
 local ids={}
 for id in pairs(items) do ids[#ids+1]=id end
 table.sort(ids,function(a,b) return items[a]<items[b] end)
 for _,id in ipairs(ids) do
  local it={id=id,name=items[id]}
  add(it.name,"Item   /   Auction price",tostring(id),"@",function() chosen=it;go("Item") end,icon(id))
 end
 for _,q in ipairs(F.quests) do
  if F.relevant(q) then local row=q
   add(q[3],F.byCode[q[1]][2],q[1].." "..q[8].." "..q[2],"#",function() openQuest(row) end)
  end
 end
 for _,r in ipairs(F.gear) do
  if allowed(r) and not db.hidden[r[1]] then local row=r
   add(r[2],r[5],r[10].." "..r[3].." "..r[5],"#",function() openGear(row) end,r[1])
  end
 end
 for i,n in ipairs(db.notes) do
  local ix=i
  if not db.options.hideJournal and not n.done then add(n.text,"Journal","note",">",function() go("Journal");offset=1+6*math.floor((ix-1)/6);refresh() end) end
 end
 return list
end
local function display()
 local first=math.max(1,selected-5)
 for i,b in ipairs(rows) do
  local j=first+i-1
  local r=results[j]
  if r then
   b.idx=j;b.t:SetText((type(r.art)=="number" and icon(r.art) or r.art)..r.title);b.detail:SetText(r.desc)
   style(b,j==selected and active or ink)
   if j~=selected then b:SetBackdropBorderColor(0,0,0,0) end
   b:Show()
  else b:Hide() end
 end
 caption:SetText(#results>0 and (selected.." / "..#results..(results.more and "+   Narrow search" or "").."      Up / Down    •    Enter to open    •    Esc to close") or "No matches in this local pack. Try > mining or # sfk.")
end
local function update()
 if not catalog then return end
 local q=safeInput(box:GetText())
 for key,b in pairs(chips) do
  local on=key==q:sub(1,1)
  style(b,on and active or ink)
  b.t:SetTextColor(unpack(on and gold or paper))
  if not on then b:SetBackdropBorderColor(0,0,0,0) end
 end
 if F.isAsk(q) then
  results=F.askList(q)
  for _,row in ipairs(results) do
   local r=row;r.art="";r.run=function() F.answer(r) end
  end
 elseif q:sub(1,1)=="+" then
  local n=safeInput(q:sub(2))
  results={}
  if not db.options.hideJournal and n~="" then results[1]={art="",title="Add to journal",desc=n,run=function()
   table.insert(db.notes,1,{text=n,done=false});go("Journal");offset=1;refresh()
  end} end
 elseif q=="" then shortcuts=shortcuts or quickActions();results=shortcuts
 else
  results=F.match(catalog,q)
  if db.options.communityData and #q>=3 and not q:match("^[@#>+]") then
   for _,v in ipairs(F.communitySearch(q:lower())) do
    local r=v;r.art="";r.run=function() F.answer(r) end
    results[#results+1]=r
   end
  end
  local id=tonumber(q:match("^@%s*(%d+)$"))
  if id and id>0 and id<100000000 and not fixedItems[id] then
   local name=F.safe(C_Item and C_Item.GetItemInfo or GetItemInfo,id) or ("Item #"..id)
   table.insert(results,1,{art=id,title=name,desc="Direct price lookup",run=function() chosen={id=id,name=name};go("Item") end})
  end
  if #results>40 then
   for i=#results,41,-1 do results[i]=nil end
   results.more=true
  end
 end
 selected=1;display()
end
local function choose(i)
 local r=results[i]
 if r then box:ClearFocus();quick:Hide();r.run() end
end
local function openQuick(initial)
 F.hideNotice()
 if InCombatLockdown() then return end
 if not quick then
  quick=panel(UIParent,0,0,580,372)
  quick:ClearAllPoints();quick:SetPoint("CENTER",UIParent,"CENTER",0,70)
  quick:SetFrameStrata("FULLSCREEN_DIALOG");quick:EnableMouse(true)
  text(quick,20,10,530,"H U G I N     /     Quick Search",gold)
  button(quick,534,7,34,26,"X",function() quick:Hide() end)
  box=CreateFrame("EditBox",nil,quick,"InputBoxTemplate")
  box:SetSize(524,32);box:SetPoint("TOPLEFT",quick,"TOPLEFT",25,-38)
  box:SetFontObject(GameFontNormalLarge);box:SetMaxLetters(80);box:SetAutoFocus(false)
  for i,title in ipairs({"? Ask Hugin","> Guides","@ Prices","# Dungeons","+ Note"}) do
   local key=title:sub(1,1)
   chips[key]=button(quick,12+(i-1)*112,71,108,27,title,function()
    local q=safeInput(box:GetText())
    local content=q:gsub("^[?>@#+]%s*","")
    local nextText=(q:sub(1,1)==key and "" or key.." ")..content
    box:SetText(nextText);box:SetFocus()
    if box.SetCursorPosition then box:SetCursorPosition(#nextText) end
    update()
   end)
  end
  box:SetScript("OnKeyDown",function(self,key)
   local mod=(IsAltKeyDown() and "ALT-" or "")..(IsControlKeyDown() and "CTRL-" or "")..(IsShiftKeyDown() and "SHIFT-" or "")
   if mod..key==F.key() then quick:Hide() end
  end)
  local outside=CreateFrame("Frame")
  F.safe(outside.RegisterEvent,outside,"GLOBAL_MOUSE_DOWN")
  F.safe(outside.RegisterEvent,outside,"PLAYER_STARTED_MOVING")
  outside:SetScript("OnEvent",function(_,event)
   if quick:IsShown() and (event=="PLAYER_STARTED_MOVING" or F.safe(quick.IsMouseOver,quick)==false) then
    box:ClearFocus()
   end
  end)
  rows={}
  for i=1,6 do
   local b=button(quick,12,101+39*(i-1),556,36,"",function(self) choose(self.idx) end)
   b.t:SetWidth(323);b.t:SetJustifyH("LEFT")
   b.detail=text(b,339,0,209,"",gray,false,36)
   b.detail:SetJustifyH("RIGHT")
   b:SetScript("OnLeave",function(self) self:SetBackdropBorderColor(0,0,0,0) end)
   rows[i]=b
  end
  caption=text(quick,20,340,540,"",gray)
  box:SetScript("OnTextChanged",update)
  box:SetScript("OnArrowPressed",function(_,key)
   if key=="UP" or key=="DOWN" then
    selected=math.max(1,math.min(#results,selected+(key=="UP" and -1 or 1)));display()
   end
  end)
  box:SetScript("OnEnterPressed",function() choose(selected) end)
  box:SetScript("OnEscapePressed",function() quick:Hide() end)
  quick:SetScript("OnHide",function() box:ClearFocus();catalog=nil;results=nil;shortcuts=nil end)
 elseif quick:IsShown() and initial=="" then quick:Hide();return end
 if db.options.hideJournal then chips["+"]:Hide() else chips["+"]:Show() end
 shortcuts=nil;catalog=buildIndex();quick:SetScale(fitScale(600,520))
 quick:Show();box:SetText(initial);update();box:SetFocus()
end

do
 local data,mode,left,right,choice,detail,srcPage,filters,note,currentSlot,restoreSlot,restoreRow
 local function reset()
  left,right,choice,detail,srcPage,note=1,1,nil,nil,1,nil
 end
 function F.resetUpgrades()
  data=nil;mode="Slots";filters=false;currentSlot=nil;restoreSlot=nil;reset()
 end
 F.resetUpgrades()
 function F.inspectOwned(id)
  go("Upgrades");filters=id;refresh()
 end
 function F.upBack(check)
  if not detail and not filters then return false end
  if not check then
   if filters=="hidden" then filters=true;right=1
   elseif filters then filters=false
   else detail=nil;note=nil end
   refresh()
  end
  return true
 end
 local function update()
  if mode=="Tracked" and not next(db.trackedGear) then mode="Slots" end
  restoreSlot=currentSlot;restoreRow=math.max(0,math.min(6,(choice or left)-left))
  F.dropContext();F.updateTracker();data=nil;filters=false;reset();refresh()
 end
 local function linkButton(x,y,w,name,id,fn,color)
  local b=action(x,y,w,icon(id)..name,fn)
  b.t:SetJustifyH("LEFT");b.t:SetTextColor(unpack(color or paper))
  if b.t.SetWordWrap then b.t:SetWordWrap(false) end
  tooltip(b,id)
  return b
 end
 local function pin(p)
  note=F.mapPoint(p);refresh()
 end
 local function srcText(s)
  if s.kind==6 then return "AH estimate   "..F.money(s.price) end
  if s.kind==4 then return "Craft  ·  "..s.title end
  if s.qid then return "Quest  ·  "..s.title end
  if s.code then return s.code.."  ·  "..s.title end
  return (s.kind==7 and "Vendor  ·  " or "Drop  ·  ")..s.title
 end
 local function rightPanel(opt)
  local f=opt.f
  local a=data.slots[opt.slot]
  local s=opt.sources[srcPage]
  linkButton(205,86,394,f[2],opt.id,function() F.safe(DressUpItemLink,"item:"..opt.id) end,qualityTint[f[11]])
  tiny(205,120,392,a.title.."    "..(opt.tankTradeoff and "Armor trade-off" or opt.gain and "+"..opt.gain.."% score" or "Empty slot").."   /   "..(a.link or "Nothing equipped"),gold,nil,27)
  tiny(205,149,392,F.gearChange(f[12],opt.values,f[13],opt.dps),paper,nil,37)
  local info=s.area or ""
  local more=""
  local target,fn="Item link",function() copy("item",opt.id) end
  if s.recipe then
   local learned=F.learned(s.recipe)
   local _,cost,buy=F.estimate(s.recipe,1)
   info=(learned and "Learned" or learned==false and "Not learned" or "Recipe access unknown").."  ·  Materials "..F.money(cost)
   more="To buy: "..F.money(buy)
   target,fn="Recipe",function() openRecipe(s.recipe) end
  elseif s.qid then
   info=(s.npc or (s.quest and s.quest[8]~="" and s.quest[8]) or s.area or "Quest").."  ·  Min "..s.level..(s.questLevel and "  /  Quest "..s.questLevel or "")
   more=s.quest and (F.status(s.quest).."  ·  "..(s.quest[9] or "")) or s.area or ""
   if s.prior then more=more.."  ·  "..(F.qstate(s.prior)=="Complete" and "Previous step done" or "Check quest #"..s.prior) end
   target,fn=s.quest and "Quest" or "Quest link",function() if s.quest then openQuest(s.quest) else copy("quest",s.qid) end end
  elseif s.code then
   info=s.area.."   ·   Lv "..s.level
   more="Boss loot. Drop chance unknown."
   target,fn="Loot",function() openBoss(s.code,F.byCode[s.code].byName[s.title]) end
  elseif s.kind==6 then
   info="Auctionator estimate. Check live listings."
   if opt.gain and s.price and s.price>0 then more=string.format("%.1f slot percentage points per gold",opt.gain*10000/s.price) end
   target,fn="Price",function() openPrice(opt.id,f[2]) end
  else more=s.kind==7 and "Check stock and reputation." or "Observed drop. Chance unknown." end
  tiny(205,188,#opt.sources>1 and 286 or 390,srcText(s),gold,nil,33)
  if #opt.sources>1 then action(491,188,109,srcPage.."/"..#opt.sources.."   >",function() srcPage=srcPage%#opt.sources+1;note=nil;refresh() end) end
  tiny(205,222,393,info,paper,nil,31)
  tiny(205,253,393,more,gray,nil,31)
  local p=s.point
  if p then tiny(205,285,393,(s.code and "Entrance: " or "")..p[4]..string.format("  %.1f, %.1f",100*p[2],100*p[3]),paper) end
  local price=f[14] and F.quote(opt.id)
  if f[16] then price=nil end
  tiny(205,309,393,note or (price and "AH estimate: "..F.money(price) or opt.breaks and "Set bonus lost" or opt.off and "Replaces both hands" or opt.review and "Check effect / set below" or "Estimated from base stats"),gray)
  action(205,338,126,target,fn,true)
  if p then action(337,338,116,"Map",function() pin(p) end) end
  action(459,338,140,db.trackedGear[opt.id] and "Untrack" or "Track",function()
   F.toggleGear(opt.id,s.kind==6 and "Auction House" or srcText(s))
   if mode=="Tracked" then update() else
    data=F.gearIndex(db.gearSource or 1);note=db.trackedGear[opt.id] and "Tracked until equipped." or "Removed from Tracked.";refresh()
   end
  end)
  action(205,373,126,"Dismiss",function() db.hidden[opt.id]=true;if db.trackedGear[opt.id] then F.toggleGear(opt.id) end;update() end)
  action(337,373,262,opt.breaks and "Review lost set bonus" or "Why this item?",function() F.compareLine=1;filters="compare";refresh() end,opt.breaks)
 end
 local function choices(source)
  if filters=="spec" then
   local function choose(i)
    db.gearProfile=i;F.invalidateRuns();update()
   end
   rowAction(205,86,390,34,"Auto spec",function() choose(nil) end,not db.gearProfile)
   for i,profile in ipairs(data.profiles) do
    local ix=i
    rowAction(205,86+i*37,390,34,profile[1],function() choose(ix) end,db.gearProfile==ix)
   end
   tiny(205,284,390,"Applies to gear, dungeon comparisons and training.",gray,nil,46)
   return
  end
  for i,s in ipairs(F.sources) do
   local ix=i
   rowAction(205+((i-1)%2)*196,86+math.floor((i-1)/2)*35,193,33,s[1],function() db.gearSource=ix;update() end,source==ix)
  end
  if next(db.hidden) then rowAction(401,296,193,33,"Dismissed items",function() filters="hidden";right=1;refresh() end) end
  if source==11 then rowAction(205,334,390,33,db.gearBudget and "AH: within budget" or "AH: any price",function() db.gearBudget=not db.gearBudget;update() end) end
 end
 local function dismissed()
  heading(6,"Dismissed items")
  local ids={}
  for id,hidden in pairs(db.hidden) do if hidden then ids[#ids+1]=id end end
  table.sort(ids)
  if right>#ids then right=1 end
  for i=0,6 do
   local id=ids[right+i]
   if id then
    local f=F.gearFacts[id]
    label(10,54+i*39,422,f and f[2] or "Item #"..id)
    action(440,54+i*39,150,"Restore",function() db.hidden[id]=nil;F.invalidateRuns();data=nil;refresh() end)
   end
  end
  if #ids==0 then label(10,70,440,"No dismissed items.",gray) end
  if #ids>7 then action(10,350,181,"More",function() right=right+7;refresh() end) end
 end
 draw.Upgrades=function()
  if filters=="hidden" then dismissed();return end
  if type(filters)=="number" then
   local id=filters
   local f=F.gearFacts[id]
   local b=action(6,5,584,icon(id)..f[2],function() F.safe(DressUpItemLink,"item:"..id) end,true)
   tooltip(b,id)
   local _,cls=UnitClass("player")
   local spec,profiles,known=F.upSpec()
   tiny(6,46,584,profiles[spec][1]..(known and "" or " (estimated)").."   /   "..((F.count(id) or 0)>0 and "In bags" or "Inventory changed").."   /   Check the tooltip before equipping.",gold)
   local slots=F.gearIndex(2,true).slots
   local context=F.slotContext(slots,cls,spec)
   context.dual=F.canDual(slots[17])
   local k=f[3]
   local both=k==11 or k==13 or k==16 and f[8]==2 and context.dual
   for slot=k,both and k+1 or k do
    local a=slots[slot]
    local y=83+127*(slot-k)
    local base,off,vals,dps=F.swapBase(context,f,a)
    local delta=base and F.gearPoints(cls,spec,f[12],slot,f[13])-base
    tiny(6,y,585,a.title.."    /    "..(delta and string.format("%+.1f stat points",delta) or "No reliable comparison for this setup"),gold)
    if delta then
     tiny(6,y+24,585,F.gearChange(f[12],vals,f[13],dps),paper,nil,43)
     tiny(6,y+67,585,table.concat(F.itemNotes(id,a.id,off),"  /  "),gray,nil,58)
    end
   end
   action(402,355,185,"Untrack",function() if db.trackedGear[id] then F.toggleGear(id) end;update() end)
   return
  end
  if filters=="compare" and detail then
   local a=data.slots[detail.slot]
   local opt=detail
   local profile=data.profiles[data.spec][1]
   local b=action(6,5,584,icon(opt.id)..opt.f[2],function() modified(opt.id) end,true);tooltip(b,opt.id)
   tiny(6,44,586,profile..(data.detected and "" or " (estimated)").."   /   "..a.title.."   /   "..string.format("Stat score   %.1f  →  %.1f",opt.base,opt.score),paper)
   local _,cls=UnitClass("player")
   tiny(6,73,584,F.gearReasons(cls,data.spec,opt),paper,nil,42)
   local notes=F.itemNotes(opt.id,opt.old,opt.off)
   if opt.alone then table.insert(notes,1,"Replacing a two-hander. No off-hand item included.") end
   if opt.slot==17 and opt.f[13]>0 then table.insert(notes,1,"Off-hand weapon  ·  DPS weighted at half the main-hand rate.") end
   if #notes==0 then notes[1]="No extra effects recorded for this comparison." end
   local start=F.compareLine or 1
   for i=0,3 do
    local s=notes[start+i]
    if s then tiny(6,122+i*43,585,s,opt.breaks and s:find("lose ") and red or gold,nil,42) end
   end
   tiny(6,299,586,"Base stats and weighted weapon DPS only. Effects and set bonuses are separate. PPM = procs per minute. ICD = internal cooldown.",gray,nil,48)
   if #notes>4 then action(6,355,180,"More effects",function() F.compareLine=start==1 and 5 or 1;refresh() end) end
   return
  end
  local source=db.gearSource or 1
  data=data or F.gearIndex(source)
  if data.unsupported then label(10,30,580,"Class unavailable. Reopen Upgrades after login.",gray);return end
  label(7,6,171,"Equipment",gold,30)
  action(182,6,144,(data.detected and "" or "? ")..data.profiles[data.spec][1].."  >",function() filters=filters~="spec" and "spec" or false;refresh() end,filters=="spec")
  action(331,6,164,F.sources[source][1].."  >",function() filters=filters~=true;refresh() end,filters==true)
  local ahead=db.lookAhead or 0
  action(500,6,100,ahead==0 and "Now" or "+"..ahead.." lvls",function() db.lookAhead=({[0]=5,[5]=15,[15]=0})[ahead] or 0;update() end)
  if mode=="Tracked" or next(db.trackedGear) then
   tiny(8,47,181,mode=="Tracked" and "All slots" or "Tracked",gold,function() mode=mode=="Slots" and "Tracked" or "Slots";reset();refresh() end)
  else tiny(8,47,181,"SLOT    /    OPTIONS",gray) end
  if source==11 and not filters then action(378,44,217,db.gearSort16 and "Sort: gain / gold" or "Sort: score",function() db.gearSort16=not db.gearSort16;update() end) else tiny(378,48,222,data.detected and data.count.." slots  ·  Est. stats" or "Select spec above",gray) end
  local rows=data.rows
  if mode=="Tracked" then
   rows={}
   for _,a in ipairs(data.rows) do
    local r={title=a.title,id=a.id,slot=a.slot,list={}}
    for _,v in ipairs(a.list) do if db.trackedGear[v.id] then r.list[#r.list+1]=v end end
    if #r.list>0 then rows[#rows+1]=r end
   end
  end
  if restoreSlot then
   for ix,r in ipairs(rows) do
    if r.slot==restoreSlot then choice=ix;left=math.max(1,math.min(#rows-6,ix-restoreRow));break end
   end
   restoreSlot=nil
  end
  if left>#rows or (choice and choice>#rows) then reset() end
  local row=rows[choice or left]
  currentSlot=row and row.slot
  if not row then
   if filters then choices(source);return end
   label(10,113,585,mode=="Tracked" and "No tracked upgrades match these filters. Open a gain and choose Track." or "No upgrades match. Try All sources, another spec or a higher level.",gray,70)
   action(10,216,197,"All sources",function() db.gearSource=1;mode="Slots";update() end)
   return
  end
  for n=0,6 do
   local ix=left+n
   local a=rows[ix]
   if a then
    local title=a.code and a.code.."   ·   "..a.count.." slots" or a.title.."    "..#a.list
    local b=action(9,86+n*39,187,title,function() choice=ix;right=1;detail=nil;note=nil;filters=false;refresh() end,row==a)
    b.t:SetJustifyH("LEFT")
    if a.id then tooltip(b,a.id) end
    if #rows>7 then listWheel(b,function(_,delta)
     choice=choice or left;left=math.max(1,math.min(#rows-6,left+(delta>0 and -1 or 1)));refresh()
    end) end
   end
  end
  if #rows>7 then tiny(9,363,187,left.."–"..math.min(#rows,left+6).." / "..#rows.." slots",gray) end
  if filters then choices(source);return end
  if detail then rightPanel(detail);return end
  right=math.max(1,math.min(right,#row.list-2))
  local title=row.title
  label(205,84,396,title.."   ·   "..#row.list..(#row.list==1 and " option" or " options"),gold,27)
  tiny(205,110,396,row.code and (row.count.." slots   ·   "..row.tracked.." tracked") or data.slots[row.slot].link or "Empty slot",gray,nil,31)
  if #row.list==0 then
   label(205,152,385,"No higher score for this slot through level "..math.min(60,UnitLevel("player")+ahead).." with these filters.",gray,55)
   local function widen(all)
    if all then db.gearSource=1 else db.lookAhead=ahead==0 and 5 or 15 end
    update()
   end
   if source~=1 then action(205,222,184,"All sources",function() widen(true) end) end
   if ahead<15 and UnitLevel("player")+ahead<60 then
    action(397,222,196,"Through level "..math.min(60,UnitLevel("player")+(ahead==0 and 5 or 15)),function() widen(false) end)
   end
  end
  for n=0,2 do
   local opt=row.list[right+n]
   if opt then
    local y=144+n*78
    local pos=1
    if row.code then for j,s in ipairs(opt.sources) do if s.code==row.code then pos=j;break end end end
    local s=opt.sources[pos]
    local b=linkButton(205,y,394,opt.f[2],opt.id,function() detail=opt;srcPage=pos;note=nil;refresh() end,qualityTint[opt.f[11]])
    rightClick(b,function()
     local added=F.toggleGear(opt.id,s.kind==6 and "Auction House" or srcText(s))
     if not added and mode=="Tracked" and not next(db.trackedGear) then mode="Slots";reset() end
     F.dropContext();data=nil
    end,db.trackedGear[opt.id] and "stop tracking" or "track item")
    tiny(205,y+29,390,F.swapSummary(opt),opt.tankTradeoff and gold or paper,nil,23)
    local tag=(opt.tankTradeoff and "Armor trade-off  " or opt.breaks and "Set loss  " or opt.review and "Review  " or "")..(db.trackedGear[opt.id] and "* " or "")..(s.level>UnitLevel("player") and ("Lv "..s.level.."  ") or "")
    if s.questLevel and s.questLevel>UnitLevel("player") then tag=tag.."Q"..s.questLevel.."  " end
    tiny(205,y+51,390,tag..srcText(s),gray,nil,24)
   end
  end
  if #row.list>3 then
   body:EnableMouseWheel(true)
   body:SetScript("OnMouseWheel",function(_,delta)
    right=math.max(1,math.min(#row.list-2,right+(delta>0 and -1 or 1)));refresh()
   end)
   tiny(205,383,390,right.."–"..math.min(right+2,#row.list).." / "..#row.list.."    ·    Scroll for more",gray)
  end
 end
end
draw.Journal=function()
 local function add(s)
  s=safeInput(s)
  if #s==0 then return end
  table.insert(db.notes,1,{text=s,done=false});offset=1
  editor:SetText("");editor:ClearFocus();refresh()
 end
 input(9,10,461,"Add a note or goal. Click an entry to mark it done.",add)
 action(483,10,99,"Add",function() add(editor:GetText()) end,true)
 if offset>#db.notes then offset=math.max(1,offset-6) end
 for j=0,5 do
  local i=offset+j
  local n=db.notes[i]
  if n then
   local b=action(0,70+j*45,483,(n.done and "[x]   " or "[  ]   ")..n.text,function() n.done=not n.done;refresh() end,not n.done)
   b.t:SetJustifyH("LEFT")
   b:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_TOP");GameTooltip:ClearLines();GameTooltip:AddLine(n.text,1,.95,.8,true);GameTooltip:Show()
   end)
   if n.done then action(490,70+j*45,92,"Delete",function() table.remove(db.notes,i);refresh() end) end
  end
 end
 pager(#db.notes,6,355)
 action(130,355,329,"Live goals",function() go("Goals") end,true)
end
draw.Recap=function()
 local s=F.snapshot()
 local summary=F.skillSummary(s)
 label(0,0,391,"This session    /    "..s.mins.." min",gold)
 action(395,0,193,"Milestones",function() go("Milestones") end)
 tiny(0,38,294,"Gold change    "..F.money(s.net),s.net>=0 and green or red)
 tiny(298,38,292,"XP gained    "..(s.xp and delta(s.xp) or "Level changed or unavailable"),paper)
 tiny(0,63,593,summary,paper,nil,42)
 tiny(0,107,593,F.sessionGoal or "Since login or reload. Transfers count toward gold change.",F.sessionGoal and gold or gray)
 local days=F.daily(db.sessions)
 if #days==0 then label(0,185,550,"Your previous sessions will appear here after logout or reload.",gray);return end
 tiny(0,139,170,"By logout day",gold);tiny(170,139,80,"Time",gold)
 tiny(253,139,196,"Gold",gold);tiny(451,139,134,"XP",gold)
 for i=0,2 do
  local p=days[offset+i]
  if p then
   local y=163+i*63
   tiny(0,y,170,p.stamp,paper);tiny(170,y,80,p.mins.." min",paper)
   tiny(253,y,196,F.money(p.net),paper);tiny(451,y,134,delta(p.xp),paper)
   tiny(0,y+20,593,F.skillSummary(p),gray,nil,40)
  end
 end
 if #days>3 then pager(#days,3,359) end
end
do
 local sections={"Appearance","General","Notifications","Market settings","Desktop","Help"}
 local section=sections[1]
 local sliders={}
 local function clearSliders()
  for _,s in pairs(sliders) do
   s:SetScript("OnValueChanged",nil);s:SetScript("OnMouseUp",nil);s:Hide()
  end
 end
 function F.clearSettings() clearSliders() end
 local function title(y,name)
  local b=label(221,y,586,name,gold,32)
  applyFont(b.t,18)
 end
 local function choice(y,name,value,change,color)
  local b=rowAction(221,y,350,37,name,change)
  local v=rowAction(572,y,236,37,value,change)
  v.t:SetJustifyH("RIGHT");v.t:SetTextColor(unpack(color or gold))
  if value~=">" then v:SetBackdropColor(ink[1],ink[2],ink[3],.65) end
  return b
 end
 local function toggle(y,name,on,change)
  choice(y,name,on and "On" or "Off",function() change();refresh() end,on and green or gray)
 end
 local function note(y,msg)
  tiny(221,y,586,msg,gray,nil,41)
 end
 local function slider(y,key,name,values,value,format,change)
  label(221,y,208,name,paper,34)
  local v=label(711,y,97,format(value),gold,34)
  v.t:SetJustifyH("RIGHT")
  local s=sliders[key]
  if not s then
   s=CreateFrame("Slider",nil,body,"BackdropTemplate");sliders[key]=s
   s:SetOrientation("HORIZONTAL")
   s:SetSize(250,28)
   s.track=edge(s,0,13,250,2,.37,.31,.22)
   s.handle=fill(s,"ARTWORK",.87,.69,.40)
   s.handle:SetSize(12,18);s:SetThumbTexture(s.handle)
   s:SetValueStep(1)
   if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
   s:EnableMouse(true)
   s.settingKey=key
  end
  s:ClearAllPoints();s:SetPoint("TOPLEFT",body,"TOPLEFT",446,-y-3)
  s:SetMinMaxValues(1,#values)
  local selected=1
  for i,a in ipairs(values) do if math.abs(a-value)<math.abs(values[selected]-value) then selected=i end end
  s:SetValue(selected)
  s:SetScript("OnValueChanged",function(_,pos)
   selected=math.max(1,math.min(#values,math.floor(pos+.5)))
   v.t:SetText(format(values[selected]))
   if key=="opacity" then
    local c=F.uiTheme().root;root:SetBackdropColor(c[1],c[2],c[3],values[selected]/100)
   end
  end)
  s:SetScript("OnMouseUp",function()
   change(values[selected]);refresh()
  end)
  s:Show()
 end
 local function percent(v) return v.."%" end
 local function range(lo,hi,step)
  local a={};for n=lo,hi,step do a[#a+1]=n end;return a
 end
 local function settings(market)
  local o=db.options
  local current=market and "Market settings" or section
  for i,name in ipairs(sections) do
   local target=name
   local selected=target==current
   local b=rowAction(16,21+(i-1)*44,183,39,name,not selected and function()
    if target=="Market settings" then go("MarketSettings")
    else
     section=target
     if market then go("Settings") else refresh() end
    end
   end or nil,selected)
   if selected then b:EnableMouse(false) end
  end
  title(21,current)
  if current=="Appearance" then
   local _,themeName=F.uiTheme()
   choice(75,"Theme",themeName,function() F.cycleTheme();refresh() end)
   choice(121,"Font",o.native and "WoW" or "IBM Plex Sans",function()
    o.native=not o.native
    for t,size in pairs(fonts) do applyFont(t,size) end
    refresh()
   end)
   slider(178,"scale","Window scale",range(75,125,5),o.scale,percent,function(n) o.scale=n end)
   slider(225,"opacity","Background opacity",range(65,100,5),o.opacity,percent,function(n) o.opacity=n end)
   choice(276,"Center window",">",function() root:ClearAllPoints();root:SetPoint("CENTER") end)
   title(344,"Overview")
   label(221,393,176,"Card density",paper,34)
   for i,mode in ipairs({"Compact","Standard","Expanded"}) do
    local density=mode
    action(401+(i-1)*137,395,132,density,function() o.density=density;refresh() end,density==F.overviewDensity())
   end
   choice(439,"Edit layout",">",function() go("Overview");root.dashboard.edit(true) end)
   note(483,"Preview module order, size and visibility. Changes are saved for this character.")
  elseif current=="General" then
   toggle(75,"Show Overview on login",o.login,function() o.login=not o.login;if F.ask then F.ask:Hide() end end)
   toggle(122,"Show journal",not o.hideJournal,function()
    o.hideJournal=not o.hideJournal
    if o.hideJournal then
     for i=#history,1,-1 do if history[i].page=="Journal" then table.remove(history,i) end end
     if quick then quick:Hide() end
    end
   end)
   title(209,"Quick Search")
   choice(257,"Keyboard shortcut",F.key(),function()
    if not InCombatLockdown() then root.capture:Show();root.capture:EnableKeyboard(true) end
   end)
   if F.key()~="Unbound" then choice(302,"Clear shortcut",">",function() F.keyNote=F.bind(nil);refresh() end) end
   note(361,F.keyNote or "Click the shortcut and press a key combination outside combat. Esc cancels.")
   toggle(420,"Show tracked goals",not db.trackerHidden,function() db.trackerHidden=not db.trackerHidden;F.updateTracker() end)
  elseif current=="Notifications" then
   choice(75,"Advice",F.noticeMode(),function()
    F.setNotices(({Off="Important",Important="All tips"})[F.noticeMode()] or "Off");refresh()
   end)
   note(115,"Important covers repairs, nearly full bags and profession caps.")
   toggle(179,"Personal remarks",o.humor,function() o.humor=not o.humor end)
   toggle(225,"Gear tips",not o.noGearTips,function() o.noGearTips=not o.noGearTips end)
   choice(303,"Hugin Intelligence",">",function() go("Advice") end)
  elseif current=="Market settings" then
   local d,t=F.desk(),F.tradeDB()
   slider(73,"minFlip","Minimum gain / item",{100,1000,2500,5000,10000},F.minFlip(),F.money,function(v) d.minFlip=v end)
   slider(118,"budget","Trading budget",{10,25,50,75,100},t.budget,percent,function(v) t.budget=v end)
   slider(163,"minROI","Minimum return",{0,10,20,30,50,100},t.minROI,percent,function(v) t.minROI=v end)
   slider(208,"fee","Auction fee estimate",range(0,30,1),o.fee,percent,function(v) o.fee=v end)
   toggle(274,"Auto scan",d.auto,function() d.auto=not d.auto;F.scanTick() end)
   toggle(320,"Read auction invoices",t.autoSales~=false,function()
    t.autoSales=t.autoSales==false;if t.autoSales then F.inspectMail() end
   end)
   toggle(366,"Auction house shortcut",not o.hideAH,function() o.hideAH=not o.hideAH;F.showAuctionShortcut() end)
   note(410,"Scans pause during searches and trades. Invoices are read at the mailbox. Hugin never collects items or gold.")
   choice(476,"Scan details & alerts",">",function() go("Scanner") end)
  elseif current=="Desktop" then
   toggle(75,"Automatic sync",db.autoBridge,function() F.sync(db.autoBridge and "off" or "auto") end)
   note(118,"Saves character snapshots to Logs/General.log even when Desktop is closed.")
   title(207,"Diagnostics")
   choice(258,"Send a snapshot",">",function() F.sync("push") end)
   choice(304,"Test sync","2 min",function() F.sync("test") end)
   choice(350,"Stop sync",">",function() F.sync("off");refresh() end)
  else
   choice(75,"Commands",">",function() go("Commands") end)
   choice(121,"About",">",function() go("About") end)
  end
 end
 draw.Settings=function() settings(false) end
 draw.MarketSettings=function() settings(true) end
end
draw.Commands=function()
 heading(4,"Slash commands")
 for i,a in ipairs({
 {"/hg or /hugin","Open Overview"},{"/forge or /fg","Open Overview or close"},{"/fg home   /   /fg milestones","Overview or completed goals"},{"/fg prof   /   /fg bs   /   /fg crates","Professions, smithing or crate bundles"},
 {"/fg terminal   /   /fg raids   /   /fg gph","Flips, raid materials and gold per hour"},
 {"/fg gold   /   /fg queue   /   /fg sales","Profit board, crafting queue or sales"},
 {"/fg intel   /   /fg quests","Intelligence or active dungeon quests"},{"/fg run   /   /fg run sfk","Current, pinned or named dungeon"},
 {"/fg gear   /   /fg runs   /   /fg study","Upgrades, dungeon comparison or training"},
 {"/fg goals   /   /fg portfolio   /   /fg trades","Savings, positions and transaction log"},
 {"/fg scanner   /   /fg acc","Scan options and historical discounts"},
 {"/fg data NAME","Enable and search optional community data"},
 {"/fq","Quick Search. Use arrows, Enter and Esc."},{"/fq # sfk   /   /fq > mining","Dungeon or guide"},{"/fq @ copper ore","Auctionator listing price"},{"/fq + Save for mount","Add a journal note"},
 {"/forge sync auto   /   off","Enable or stop local logging"},{"/forge check   /   /forge reset","Diagnostics or reset size and position"}
 }) do tiny(0,10+24*i,243,a[1],gold);tiny(241,10+24*i,354,a[2],paper) end
end
draw.About=function()
 if not root.emblem then
  root.emblem=body:CreateTexture(nil,"ARTWORK")
  root.emblem:SetTexture(F.raven);root.emblem:SetSize(72,72)
  root.emblem:SetPoint("TOPLEFT",body,"TOPLEFT",15,-12)
 end
 root.emblem:Show()
 label(94,12,485,"Hugin    /    "..addonVersion(),gold,32).t:SetFontObject(GameFontNormalLarge)
 label(94,48,485,"WoW Forever    /    "..build.."    /    "..interface)
 label(0,91,580,"Pack "..F.pack.revision.."    ·    "..#F.catalog.." recipes    ·    "..#F.instances.." dungeons",gold)
 label(0,132,580,"Dungeon quests and selected loot. Availability, stats and prices may change. Check restrictions in game.",gray,53)
 label(0,205,580,"WowAddons and Petit Oeil contributors    /    wowaddons.gg/data",paper)
 tiny(0,235,588,"Community observations: CC BY 4.0    ·    See docs/SOURCES.md for credits and scope.")
 action(0,310,196,"Slash commands",function() go("Commands") end)
end

refresh=function()
 if not root or not root:IsShown() then return end
 local theme=applyTheme()
 index=0
 scrollUsed=false
 if root.emblem then root.emblem:Hide() end
 for _,b in ipairs(pool) do b:Hide() end
 for name,b in pairs(nav) do
  local on=name==page or name==F.workspaceContext(page) or name=="Training" and page=="Study"
   or name=="Journal" and page=="Goals" or name=="Settings" and (page=="MarketSettings" or page=="Commands" or page=="About")
  b:SetBackdropColor(active[1],active[2],active[3],on and .46 or 0)
  b:SetBackdropBorderColor(0,0,0,0)
  if on then b.marker:Show() else b.marker:Hide() end
  b.t:SetTextColor(unpack(on and gold or paper))
 end
 if db.options.hideJournal then nav.Journal:Hide() else nav.Journal:Show() end
 local front=page=="Overview"
 local compact=front and root.dashboard.compact()
 local height=compact and 486+3*F.summarySpacing() or front and 622 or 662
 local scale=fitScale(888,height+18)
 root:SetSize(866,height)
 root.dashboard.resize(height)
 if front then root.head:Hide() else root.head:Show() end
 root:SetScale(scale)
 local alpha=db.options.opacity/100
 local c=theme.line;root:SetBackdropBorderColor(c[1],c[2],c[3],alpha);body:SetBackdropBorderColor(c[1],c[2],c[3],alpha)
 c=theme.root;root:SetBackdropColor(c[1],c[2],c[3],alpha)
 c=theme.body;body:SetBackdropColor(c[1],c[2],c[3],alpha)
 c=theme.side;sidebar:SetBackdropColor(c[1],c[2],c[3],alpha);sidebar:SetBackdropBorderColor(0,0,0,0)
 if searchButton then searchButton:SetBackdropColor(ink[1],ink[2],ink[3],.55) end
 -- Overview is the only full character canvas. Other pages either have a
 -- relevant context rail or use the entire central work area.
 local context=F.hasRail(page)
 F.clearSettings()
 local wide=page=="Settings" or page=="MarketSettings"
 workspace:SetSize(context and 611 or 842,558)
 bodyWidth=wide and 842 or 611
 body:SetSize(bodyWidth,wide and 558 or 416)
 body:SetScale(wide and 1 or context and 1 or 1.30)
 body:ClearAllPoints();body:SetPoint("CENTER",workspace,"CENTER")
 F.safe(body.EnableMouseWheel,body,false);body:SetScript("OnMouseWheel",nil)
 if page=="Overview" then body:Hide() else body:Show() end
 F.beginView()
 root.dashboard.render(page,dungeon)
 root.key:SetText("Search   "..((F.key() or ""):gsub("ALT%-SPACE","Alt+Space"):gsub("Unbound","")))
 root.head:SetText(({Ask="Ask Hugin",Advice="Hugin Intelligence",Inventory="My items",Depth="Item intelligence",MarketSettings="Settings",CraftFilters="Craft filters",Profit="Crafting profit",Radar="Price browser",Fill="Crate planner",Picks="Compare runs",Goals="Live goals",Study="Training priorities",Forecast="Skill route",Worth="Worth it?",Exit="Sell plan",Guide=profession,Smithing="Blacksmithing",Catalogue="Recipes",Sale="Sale estimate",Craft="Crafting plan",History="Price history",Route="Quest route",Run="Run planner",Tracker="Dungeon quests",Quests="Dungeon quests",Quest="Quest details",Loot="Dungeon loot",Gear="Compare gear"})[page] or page)
 local nested=#history>0 and page~="Overview" and page~="Recap" and not nav[page] and not (page=="MarketSettings" and history[#history].page=="Settings")
 if page=="Upgrades" and F.upBack(true) then nested=true end
 if nested then root.back:Show() else root.back:Hide() end
 root.head:ClearAllPoints()
 root.head:SetPoint("TOPLEFT",root,"TOPLEFT",nested and 104 or 21,-57)
 draw[page]()
 if scrollBar and not scrollUsed then scrollBar:Hide();scrollBar:SetScript("OnValueChanged",nil);scrollBar:SetScript("OnMouseWheel",nil) end
 F.view20=nil
end
local function view()
 return {ask22=answers22.get(),prep=prepOpen,goal=planGoal,strategy=planMode,route=route,questMode=questMode,hideDone=hideDone,objectivePage=objectivePage,econTab=econ.tab,econQuery=econ.query,econShowAll=econ.showAll,marketView=F.marketViewState(),autoTraining=root.autoTraining,trainingClass=trainingClass,focusSpell=focusSpell,boss=bossChoice[dungeon],bossTop=bossTop[dungeon],dungeon=dungeon,selectedQuest=selectedQuest,selectedGear=selectedGear,book=book,recipe=recipe,batch=batch,mode=mode,priceItem=priceItem,filter=filter,linkText=linkText,chosen=chosen,profession=profession,step=step,followGuide=root.followGuide,followSmith=root.followSmith,page=page,pick=pick,qty=qty,query=query,offset=offset}
end
local last
go=function(name,restore)
 if name=="Overview" and not restore then history={} end
 F.hideNotice()
 -- Explicit navigation always rechecks live quest and inventory state.
 F.dropContext()
 if name=="Crates" and not restore and page~="Fill" then F.resetCrates() end
 if name=="Terminal" then name="Markets" end
 if name=="Sales" then name="Portfolio" end
 if name=="Journal" and db.options.hideJournal then name="Overview";restore=nil end
 if name=="Upgrades" and not restore then F.resetUpgrades() end
 if name=="Planner" then planCache=nil end
 if name=="Professions" and not restore then root.profTools=false;offset=1 end
 if name=="Smithing" and not restore then root.batchTools=false end
 if F.tradePages[name] then F.invalidateTrade(true) end
 if name=="Inventory" then
  marketItems=nil;planCache=nil;saleSearchNote=nil
  if not restore then econ.tab=1;econ.query="";econ.showAll=false;marketSort[1]={key="priority"};marketSort[2]={key="watched"};offset=1 end
 end
 if name=="Markets" and not restore then offset=1;F.resetMarketLanding() end

 if name~=page or last and (last.chosen~=chosen or last.profession~=profession or last.selectedQuest~=selectedQuest or last.selectedGear~=selectedGear or last.dungeon~=dungeon or last.recipe~=recipe or last.priceItem~=priceItem) then
  if not restore and last and name~="Overview" then
   history[#history+1]=last
   if #history>32 then table.remove(history,1) end
  end
  editor:ClearFocus();editor:Hide();entry=nil;offset=1;page=name
 end
 if restore then
  planGoal,planMode=restore.goal,restore.strategy
  if restore.page=="Ask" then answers22.set(restore.ask22) end
  route=restore.route;prepOpen=restore.prep;prepNote=nil
  questMode,objectivePage=restore.questMode,restore.objectivePage
  hideDone=restore.hideDone or false
  if restore.page=="Inventory" then econ.tab,econ.query=math.min(2,restore.econTab or 1),restore.econQuery or "";econ.showAll=restore.econShowAll or false;marketItems=nil end
  F.restoreMarketView(restore.marketView)
  root.autoTraining=restore.autoTraining
  trainingClass,focusSpell=restore.trainingClass,restore.focusSpell
  dungeon,selectedQuest,selectedGear=restore.dungeon,restore.selectedQuest,restore.selectedGear
  if restore.page=="Loot" then bossChoice[dungeon]=restore.boss;bossTop[dungeon]=restore.bossTop end
  book,recipe,batch,mode=restore.book,restore.recipe,restore.batch,restore.mode
  priceItem,filter,linkText=restore.priceItem,restore.filter,restore.linkText
  chosen=restore.chosen;root.followSmith=restore.followSmith;root.followGuide=restore.followGuide;profession,step=restore.profession,restore.step;pick,qty,query,offset=restore.pick,restore.qty,restore.query,restore.offset end
 root:Show();refresh()
end
back=function()
 if page=="Upgrades" and F.upBack() then return end
 local state=table.remove(history)
 if state then go(state.page,state) end
end
local render=refresh
refresh=function()
 render()
 if root and root:IsShown() then last=view() end
end
F.refreshPins=function() if root and root:IsShown() then refresh() end end
local function create()
 root=panel(UIParent,0,0,866,622)
 _G.FORGE_MainPanel=root
 if UISpecialFrames then table.insert(UISpecialFrames,"FORGE_MainPanel") end
 root:ClearAllPoints();root:SetPoint("CENTER")
 root:SetFrameStrata("DIALOG");root:SetClampedToScreen(true)
 root:SetMovable(true);root:EnableMouse(true);root:RegisterForDrag("LeftButton")
 root:SetScript("OnDragStart",root.StartMoving);root:SetScript("OnDragStop",root.StopMovingOrSizing)
 root:SetScript("OnHide",function() root.dashboard.close();root.capture:Hide();editor:ClearFocus();GameTooltip:Hide() end)
 local side=panel(root,1,1,864,50);sidebar=side
 local raven=side:CreateTexture(nil,"ARTWORK")
 raven:SetTexture(F.mark);raven:SetSize(28,28);raven:SetPoint("TOPLEFT",side,"TOPLEFT",11,-10)
 logo=text(side,44,8,96,"H U G I N",gold,false,33)
 registerFont(logo,17)
 root.head=text(root,104,57,712,"",paper,false,30);registerFont(root.head,18)
 root.back=button(root,13,57,82,30,"< Back",back)
 local rule=edge(side,0,49,864,1,unpack(border));rule.role="line";chromeEdges[#chromeEdges+1]=rule
 local function tab(name,x,w,icon)
  local b=button(side,x,4,w,42,name,function()
   if name=="Training" then training(F.personalTraining()) else go(name) end
  end)
  b.marker=edge(b,6,40,w-12,2,unpack(gold));b.marker.role="gold";chromeEdges[#chromeEdges+1]=b.marker
  b.t:ClearAllPoints();b.t:SetPoint("TOPLEFT",b,"TOPLEFT",2,0);b.t:SetSize(w-4,42)
  if b.t.SetWordWrap then b.t:SetWordWrap(false) end
  if icon then
   b.t:Hide();b.accessibleLabel=name
   local tex=b:CreateTexture(nil,"ARTWORK")
   tex:SetPoint("CENTER",b,"CENTER");tex:SetSize(18,18);tex:SetTexture("Interface\\Icons\\"..icon)
   if tex.SetTexCoord then tex:SetTexCoord(.08,.92,.08,.92) end
  end
  b:SetScript("OnEnter",function(self)
   self.t:SetTextColor(unpack(gold))
   if icon then GameTooltip:SetOwner(self,"ANCHOR_BOTTOM");GameTooltip:AddLine(name);GameTooltip:Show() end
  end)
  b:SetScript("OnLeave",function(self) self.t:SetTextColor(unpack(self.marker:IsShown() and gold or paper));GameTooltip:Hide() end)
  nav[name]=b
 end
 local x=135
 for _,v in ipairs({{"Overview",77},{"Upgrades",79},{"Training",69},{"Professions",94},{"Dungeons",82},{"Markets",71}}) do
  tab(v[1],x,v[2]);x=x+v[2]
 end
 local search=button(side,612,10,124,30,"Quick Search",function() openQuick("") end)
 searchButton=search
 search.t:Hide()
 root.key=text(search,3,0,118,"",gold,false,30);root.key:SetJustifyH("CENTER");registerFont(root.key,12)
 search:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_BOTTOM");GameTooltip:AddLine("Quick Search");GameTooltip:AddLine(F.key() or "");GameTooltip:Show() end)
 search:SetScript("OnLeave",function() GameTooltip:Hide() end)
 tab("Journal",738,30,"INV_Misc_Book_09")
 tab("Milestones",768,30,"Achievement_Level_10")
 tab("Settings",798,30,"Trade_Engineering")
 local close=button(side,831,10,29,30,"×",function() root:Hide() end)
 close:SetBackdropColor(0,0,0,0)
 workspace=CreateFrame("Frame",nil,root)
 workspace:SetPoint("TOPLEFT",root,"TOPLEFT",12,-92);workspace:SetSize(842,558)
 body=panel(workspace,0,0,611,416)
 root.dashboard=F.createDashboard(root,{button=button,text=text,font=registerFont,
  follow=follow,quest=openQuest,refresh=function() refresh() end,go=go,coin=coin,skill=openSkill,dungeon=openDungeon,
  training=function() training(F.personalTraining()) end})
 local c=panel(root,321,254,427,98)
 root.capture=c;c:SetFrameStrata("FULLSCREEN_DIALOG");c:EnableMouse(true)
 text(c,24,16,382,"Press a shortcut for Quick Search",gold,true,30)
 text(c,24,52,382,"Use Ctrl, Shift or Alt with a key, or F1-F12. Esc cancels.",gray,false,32)
 c:SetScript("OnKeyDown",function(self,k)
  if k:match("SHIFT$") or k:match("CTRL$") or k:match("ALT$") then return end
  if k~="ESCAPE" then
   local mod=(IsAltKeyDown() and "ALT-" or "")..(IsControlKeyDown() and "CTRL-" or "")..(IsShiftKeyDown() and "SHIFT-" or "")
   if mod=="" and not k:match("^F%d%d?$") then return end
   local key=mod..k
   if key~=F.key() and GetBindingAction and (GetBindingAction(key,true) or "")~="" then F.keyNote="In use. Shortcut unchanged."
   else F.keyNote=F.bind(key) end
  end
  self:EnableKeyboard(false);self:Hide();refresh()
 end)
 c:Hide()
 editor=CreateFrame("EditBox",nil,body,"InputBoxTemplate")
 editor:SetHeight(30);editor:SetFontObject(GameFontHighlight);editor:SetMaxLetters(120)
 editor:SetAutoFocus(false);editor:SetScript("OnEscapePressed",function(self) self:ClearFocus() end);editor:Hide()
 root:Hide()
end
local auctionShortcut
function F.showAuctionShortcut(e)
 if not db or e=="AUCTION_HOUSE_CLOSED" or db.options.hideAH then
  if auctionShortcut then auctionShortcut:Hide() end
  return
 end
 local f=AuctionHouseFrame or AuctionFrame
 if not f or not f.CreateFontString or InCombatLockdown() then return end
 if not auctionShortcut then
  auctionShortcut=button(f,0,0,181,29,"Hugin   /   Markets",function()
   if not InCombatLockdown() then SlashCmdList.FORGE("markets") end
  end)
  auctionShortcut:ClearAllPoints()
  auctionShortcut:SetPoint("BOTTOMRIGHT",f,"TOPRIGHT",-8,3)
 end
 auctionShortcut:Show()
end
-- A single reused, silent notice. No keyboard focus or full-screen catcher.
do
 local box21,active
 function F.activeNotice() return active end
 function F.hideNotice()
  active=nil
  if box21 then box21:Hide() end
 end
 local function open()
  local v=active
  F.hideNotice()
  if not v or InCombatLockdown() then return end
  local current=F.currentNotice(v)
  if not root then create() end
  if current then follow(current) else go("Advice") end
 end
 function F.showNotice(v,preview)
  if InCombatLockdown() or F.ask and F.ask:IsShown() or quick and quick:IsShown() then return end
  if not preview and root and root:IsShown() then return end
  local w=box21
  if not w then
   w=panel(UIParent,0,0,418,70,"Button");box21=w
   w:ClearAllPoints();w:SetPoint("TOP",UIParent,"TOP",0,-83)
   w:SetFrameStrata("DIALOG");w:SetClampedToScreen(true)
   w:SetBackdropColor(.068,.059,.051,.97)
   w.rule=edge(w,1,1,3,68,.93,.69,.32)
   w.head=text(w,16,5,351,"",gold,false,20);registerFont(w.head,13)
   w.msg=text(w,16,24,358,"",paper,false,41);registerFont(w.msg,15)
   if w.msg.SetWordWrap then w.msg:SetWordWrap(true) end
   button(w,378,18,32,32,"×",F.hideNotice)
   w:SetScript("OnClick",open)
   w:SetScript("OnUpdate",function(self,elapsed)
    if InCombatLockdown() then F.hideNotice();return end
    if self.IsMouseOver and self:IsMouseOver() then self.left=math.max(self.left,1.5)
    else self.left=self.left-elapsed end
    if self.left<=0 then F.hideNotice()
    elseif self.SetAlpha then self:SetAlpha(math.min(1,self.left*2)) end
   end)
  end
  active=v
  local c=v and v.urgent and red or gold
  w.head:SetTextColor(unpack(c))
  if w.rule.SetColorTexture then w.rule:SetColorTexture(c[1],c[2],c[3],1) end
  w.head:SetText(preview and "Hugin   /   Notification preview" or "Hugin   /   "..F.intelLabel(v))
  w.msg:SetText(preview and ("All systems ready, "..UnitName("player")..".") or v.title)
  w.left=8
  if w.SetAlpha then w:SetAlpha(1) end
  w:SetScale(fitScale(426,170));w:Show()
  return true
 end
end
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
local pending=false
local bagEvents=CreateFrame("Frame")
for _,ev in ipairs({"BAG_UPDATE","ITEM_DATA_LOAD_RESULT"}) do F.safe(bagEvents.RegisterEvent,bagEvents,ev) end
bagEvents:SetScript("OnEvent",function(_,ev,id)
 if pending or not root or not root:IsShown() or InCombatLockdown() then return end
 if page~="Fill" and page~="Crates" and page~="Professions" then return end
 if ev=="ITEM_DATA_LOAD_RESULT" and id~=248549 and (not id or id<248682 or id>248713) then return end
 pending=true
 C_Timer.After(.2,function() pending=false;if root and root:IsShown() and not InCombatLockdown() then refresh() end end)
end)
function F.refreshDesk(scanDone)
 if page=="Inventory" or page=="Profit" or page=="Queue" or page=="Shopping" then
  marketItems=nil;F.invalidateTrade()
  if root and root:IsShown() and not InCombatLockdown() and not (editor.HasFocus and editor:HasFocus()) then refresh() end
  return
 end
 if (page=="Overview" or scanDone and page=="Advice" or page=="Fill" or page=="Crates" or page=="Scanner" or page=="Accumulate" or page=="Portfolio" or page=="Markets" or page=="Depth" or page=="Radar" or page=="Raids") and root and root:IsShown() and not InCombatLockdown() then refresh() end
end
function F.refreshSales()
 if page=="Inventory" then marketItems=nil end
 if (page=="Overview" or page=="Inventory" or page=="Sales" or page=="Profit" or page=="Portfolio" or page=="Ledger" or page=="Markets" or page=="Depth" or page=="Radar") and root and root:IsShown() and not InCombatLockdown() then refresh() end
end
local function redraw()
 pending=false;if not InCombatLockdown() then refresh() end
end
events:SetScript("OnEvent",function(self,e)
 if e=="AUCTION_HOUSE_SHOW" or e=="AUCTION_HOUSE_CLOSED" then F.deskAH(e);F.showAuctionShortcut(e) end
 if e=="PLAYER_LOGIN" then
  local clientVersion,clientBuild,_,toc=GetBuildInfo()
  version,build,interface=clientVersion,clientBuild,toc
  ForgeCharacter=ForgeCharacter or {}
  db=ForgeCharacter
  F.init(db,build);F.observeProgress();F.observeEquipment(true);F.enableGearTips();F.start();F.captureSession();current()

  _G.ForgeQuickSearch=function(q)
   if InCombatLockdown() then return end
   if not root then create() end
   openQuick(q or "")
  end
  SLASH_FORGEQUICK1="/fq"
  SlashCmdList.FORGEQUICK=function(q) ForgeQuickSearch(q) end
  SLASH_FORGE1="/forge";SLASH_FORGE2="/fg"
  SlashCmdList.FORGE=function(s)
   local cmd=s:lower():match("^%s*(%S+)")
   if InCombatLockdown() and cmd~="sync" then print("Hugin: Wait until combat ends.");return end
   if cmd=="overlay" then F.toggleOverlay();return end
   if cmd=="sync" then F.sync(s:lower():match("^%s*sync%s*(%S*)"));return end
   if cmd=="data" then
    local arg=s:match("^%s*%S+%s*(.*)$")
    if arg=="off" then F.db.options.communityData=nil;print("Hugin: Community search off (reload to release memory).");return end
    local msg,ready=F.communityEnable();print("Hugin Data:",msg)
    if ready then ForgeQuickSearch("? "..arg) end
    return
   end
   if not root then create() end
   if cmd=="search" then ForgeQuickSearch(s:match("^%s*%S+%s*(.*)$"));return end
   local trade=({portfolio="Portfolio",scanner="Scanner",acc="Accumulate",trades="Ledger",raids="Raids",terminal="Markets",flips="Markets",radar="Radar",restock="Restock",gph="Hourly",sales="Sales",gold="Profit",profit="Profit",queue="Queue",deals="Deals",shopping="Shopping",markets="Markets"})[cmd]
   if trade then go(trade);return end
   if cmd=="crates" then go("Crates");return end
 if cmd=="runs" then go("Picks");return end
 if cmd=="goals" then go("Goals");return end
 if cmd=="training" then training(F.personalTraining());return end
 if cmd=="milestones" then go("Milestones");return end
 if cmd=="study" then go("Study");return end
 if cmd=="gear" then go("Upgrades");return end
   if cmd=="layout" then go("Overview");root.dashboard.edit(true);return end
   if cmd=="home" then go("Overview");return end
   if cmd=="quests" then go("Tracker");return end
   if cmd=="advice" or cmd=="intel" or cmd=="next" then go("Advice");return end
   if cmd=="run" then
    local here=F.insideRun()
    local code=s:upper():match("^%s*%S+%s+(%S+)") or (here and here[1]) or db.pin12
    if F.byCode[code] then openDungeon(code,"Run") else go("Dungeons") end
    return
   end
   if cmd=="dungeons" then go("Dungeons");return end
   if cmd=="help" then go("Commands");return end
   if cmd=="prof" then go("Professions");return end
   if cmd=="ask" then ForgeQuickSearch("? "..s:match("^%s*%S+%s*(.*)$"));return end
   if cmd=="check" or cmd=="realm" then
    local market,status=F.marketIdentity()
    print("Hugin market",market,status,"/ Expected EU PvP Horde")
    if cmd=="realm" then return end
    local _,bags=F.crateInventory()
    print("Hugin "..addonVersion(),version,build,interface,"Pack",F.pack.revision,"BS",F.skill() or "?", "Bronze bars",F.count(2841) or "?", "AH / bar",F.money(F.quote(2841)))
    print("Hugin community data",F.communityStatus(false))
    print("Hugin bags",bags.slots,"slots checked",bags.total,"labelled crates",bags.unidentified,"unidentified")
    local study=F.trainingPlan(4)
    print("Hugin training",study.profile,study.source,"unconfirmed costs",study.partial,F.trainingTip() or "No reminder")
    local here=F.insideRun()
    print("Hugin context",here and here[2] or "Open world or unknown instance","pinned",db.pin12 or "none")
    local pin=F.byCode[db.pin12]
    if pin then
     local _,c=F.questList(pin)
     print("Hugin run",pin[2],c.active,"in log",c.ready,"ready",c.chain,"chains")
    end
    if db.plan and db.plan.route then print("Hugin route",db.plan.label,db.plan.rev~=F.pack.revision and "check revision" or db.plan.steps and "adaptive" or "legacy") end
    return
   end
   if cmd=="reset" then db.options.scale=100;root:ClearAllPoints();root:SetPoint("CENTER");go("Overview")
   elseif cmd=="bs" then current();go("Smithing")
   elseif cmd=="sfk" then openDungeon("SFK","Loot")
   elseif cmd=="settings" then go("Settings")
   elseif cmd=="note" then if db.options.hideJournal then go("Settings") else go("Journal");editor:SetFocus() end
   elseif cmd=="recap" then go("Recap")
   elseif root:IsShown() then root:Hide() else go("Overview") end
  end
  SLASH_HUGIN1="/hg";SLASH_HUGIN2="/hugin"
  SlashCmdList.HUGIN=function(s) SlashCmdList.FORGE(s:match("^%s*$") and "home" or s) end
  F.launch()
  if db.autoBridge then C_Timer.After(3,function() if db.autoBridge then F.sync("auto") end end) end
  for _,ev in ipairs({"TRAINER_SHOW","TRAINER_UPDATE","AUCTION_HOUSE_SHOW","AUCTION_HOUSE_CLOSED","PLAYER_LOGOUT","PLAYER_LEAVING_WORLD","PLAYER_REGEN_DISABLED","PLAYER_MONEY","BAG_UPDATE_DELAYED","PLAYER_EQUIPMENT_CHANGED","PLAYER_LEVEL_UP","SKILL_LINES_CHANGED","PLAYER_REGEN_ENABLED","ZONE_CHANGED_NEW_AREA","PLAYER_ENTERING_WORLD","QUEST_LOG_UPDATE","QUEST_WATCH_UPDATE","QUEST_TURNED_IN","QUEST_ACCEPTED","PLAYER_TALENT_UPDATE","SPELLS_CHANGED","UPDATE_INVENTORY_DURABILITY","QUEST_REMOVED","TRADE_SKILL_SHOW","TRADE_SKILL_LIST_UPDATE","PLAYER_XP_UPDATE"}) do
   F.safe(self.RegisterEvent,self,ev)
  end
 elseif e=="PLAYER_LOGOUT" then F.save()
 elseif e=="PLAYER_LEAVING_WORLD" then F.captureSession()
 elseif e=="PLAYER_REGEN_DISABLED" then
  if root then root.capture:Hide();root:Hide() end
  if quick then quick:Hide() end
  if F.ask and F.ask:IsShown() then F.ask:Hide();F.pendingPrompt=true end
 else
  if e=="TRAINER_SHOW" or e=="TRAINER_UPDATE" then F.rememberTrainer() end
  if e=="PLAYER_TALENT_UPDATE" or e=="PLAYER_ENTERING_WORLD" then F.captureBuild() end
  if e=="PLAYER_ENTERING_WORLD" or e=="BAG_UPDATE_DELAYED" or e=="QUEST_LOG_UPDATE" or e=="QUEST_WATCH_UPDATE" or
     e=="QUEST_ACCEPTED" or e=="QUEST_REMOVED" or e=="ZONE_CHANGED_NEW_AREA" then F.dropContext() end
  if e=="PLAYER_MONEY" and db.goals16 and db.goals16.Gold then F.observeGoal("Gold",GetMoney()/10000) end
  if e=="SKILL_LINES_CHANGED" then F.observeProgress() end
  if e=="PLAYER_LEVEL_UP" or e=="SKILL_LINES_CHANGED" or e=="PLAYER_XP_UPDATE" and UnitLevel("player")~=db.progress12.best.level then
   if not F.progressQueued then
    F.progressQueued=true
    C_Timer.After(.6,function()
     F.progressQueued=nil
     F.observeProgress()
     if root and root:IsShown() and not InCombatLockdown() then refresh() end
    end)
   end
  end
  if (e=="QUEST_LOG_UPDATE" or e=="QUEST_TURNED_IN") and db.focus14 and F.qstate(db.focus14)=="Complete" then db.focus14=nil end
  if e=="PLAYER_EQUIPMENT_CHANGED" then F.observeEquipment() end
  if e=="PLAYER_EQUIPMENT_CHANGED" or e=="SPELLS_CHANGED" or e=="QUEST_TURNED_IN" or e=="PLAYER_LEVEL_UP" or e=="PLAYER_TALENT_UPDATE" then F.invalidateRuns();F.resetUpgrades() end
  if e=="PLAYER_REGEN_ENABLED" and F.pendingPrompt then F.pendingPrompt=nil;F.prompt() end
  if e=="PLAYER_MONEY" or e=="PLAYER_XP_UPDATE" or e=="SKILL_LINES_CHANGED" or e=="PLAYER_REGEN_ENABLED" then
   if not InCombatLockdown() then F.captureSession() end
  end
  if e=="PLAYER_MONEY" and db.gearBudget and db.gearSource==11 then F.resetUpgrades() end
  if e=="PLAYER_MONEY" or e=="AUCTION_HOUSE_SHOW" or e=="AUCTION_HOUSE_CLOSED" then F.invalidateTrade();marketItems=nil end
  if e=="BAG_UPDATE_DELAYED" or e=="SKILL_LINES_CHANGED" or e=="TRADE_SKILL_SHOW" or e=="TRADE_SKILL_LIST_UPDATE" then marketItems=nil;planCache=nil;F.invalidateTrade() end
  if not pending and root and root:IsShown() and not InCombatLockdown() then
   pending=true;C_Timer.After(.3,redraw)
  end
 end
 if e=="PLAYER_LOGIN" then F.captureBuild() end
 if e=="PLAYER_LOGIN" or e=="PLAYER_ENTERING_WORLD" or e=="BAG_UPDATE_DELAYED" or e=="SKILL_LINES_CHANGED" or e=="PLAYER_EQUIPMENT_CHANGED" or
    e=="QUEST_LOG_UPDATE" or e=="QUEST_WATCH_UPDATE" or e=="QUEST_TURNED_IN" or e=="QUEST_ACCEPTED" or e=="QUEST_REMOVED" then F.queueTracker(e) end
 F.noticeEvent(e)
end)
