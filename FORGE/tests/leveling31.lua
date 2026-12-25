-- End-to-end regressions for the reported Compact configuration and leveling flow.
local bag,rank,done={},101,false
function UnitName(unit) if unit=="npc" then return "Trainer A" end;return "Bengt","Hoven" end
function GetUnitName() return "Bengt Hoven" end
function UnitRace() return "Orc","Orc",2 end
function UnitLevel() return 27 end
function GetPrimaryTalentTree() return 3 end
function GetTalentTabInfo(i) return ({"Arms","Fury","Protection"})[i],nil,i==3 and 18 or 0 end
function GetNumTalents() return 1 end
function GetTalentInfo(i) return "Test",nil,1,1,i==3 and 5 or 0 end
local function skill(id)
 if id==164 then return {skillLevel=rank,maxSkillLevel=150} end
 if id==129 then return {skillLevel=134,maxSkillLevel=150} end
 if id==186 then return {skillLevel=119,maxSkillLevel=150} end
end
C_TradeSkillUI.GetProfessionInfoBySkillLineID=skill
C_Item.GetItemCount=function(id) return bag[id] or 0 end
C_QuestLog={IsOnQuest=function(id) return id==1014 end,IsQuestFlaggedCompleted=function(id) return done and id==1014 end,
 GetQuestObjectives=function() return {{text="Arugal slain: 0/1",finished=false}} end}
C_SpellBook={IsSpellKnown=function(id) if id==6178 then return false end end}
event("PLAYER_LOGIN")
local db,cmd=F.db,SlashCmdList.HUGIN
local function text(s)
 for _,w in ipairs(widgets) do if w:visible() and w.txt==s then return w end end
end
db.options.scale=80;db.options.opacity=65;db.options.native=false
local heights={Compact=471,Standard=486,Expanded=534}
for density,h in pairs(heights) do
 db.options.density=density;cmd("")
 local root=FORGE_MainPanel
 assert(text("Bengt Hoven") and root.drawHeight==h and root.drawScale==.8)
 assert(find("Session recap") and not text("Session") and find("All tips"))
 local art
 for _,w in ipairs(widgets) do
  if w:visible() and w.parent==root and w.kind=="tex" and w.drawWidth then assert(w.drawWidth<=866) end
  if w:visible() and tostring(w.texturePath):find("Dusk.tga",1,true) then art=w end
 end
 assert(art and art.drawWidth==842 and art.anchor[4]==0)
end
GetUnitName=nil;cmd("");assert(text("Bengt Hoven"))
print("PASS: UI-001/003/006 full name, three densities, 80% scale, 65% background, no protruding divider")
cmd("prof");click("Blacksmithing")
assert(find("Craft 30 x Heavy Grinding Stone") and find("30 crafts × 3 Heavy Stone = 90 needed"))
assert(not find("Check sale price") and not find("Reserve materials"))
click("Track materials")
local hud=assert(F.fieldTracker)
assert(text("0 / 90") and not db.plan)
FORGE_MainPanel:Hide()
bag[2838]=21;event("BAG_UPDATE_DELAYED");assert(text("21 / 90") and hud:visible())
bag[2838]=18;bag[3486]=1;rank=102;event("BAG_UPDATE_DELAYED");assert(text("18 / 87"))
rank=115;event("SKILL_LINES_CHANGED");assert(text("  Patterned Bronze Bracers") and not text("18 / 87"))
cmd("prof");click("First Aid");click("Track guide")
assert(F.levelStep("First Aid",134,150).hold and db.followSkills["First Aid"])
cmd("prof");click("Mining");click("Track guide")
cmd("sfk");click("Quests");click("Arugal Must Die");click("Track")
FORGE_MainPanel:Hide()
assert(db.watchQuests[1014] and not db.focus14)
assert(hud.wheel and #F.trackerLines()>9)
local allocated=#widgets
for i=1,20 do hud.scripts.OnMouseWheel(hud,-1) end
assert(#widgets==allocated and text("  Arugal slain: 0/1"))
local bar=hud.title.parent
bar.scripts.OnClick(bar);assert(db.trackerMini and hud.drawHeight==28 and not text("  Arugal slain: 0/1"))
bar.scripts.OnClick(bar);assert(text("  Arugal slain: 0/1"))
done=true;event("QUEST_LOG_UPDATE");assert(not db.watchQuests[1014])
cmd("settings");click("General");click("Show tracked goals");assert(not hud:visible())
click("Show tracked goals");assert(hud:visible())
local row=assert(text("Blacksmithing")).parent
row.scripts.OnClick(row,"RightButton");assert(not F.following("Blacksmithing"))
F.toggleSkill("Mining");F.toggleSkill("First Aid");assert(not hud:visible())
print("PASS: PROF-002/003 independent HUD 0/90 to 18/87, next step, multiple goals, scrolling, minimizing, completion and untracking")
assert(db.lastBuild.ranks["3:1"]==5)
GetTalentInfo=function() error("unavailable") end
event("PLAYER_TALENT_UPDATE");assert(not F.currentBuild and db.lastBuild.ranks["3:1"]==5)
local price=9000
function GetNumTrainerServices() return 1 end
function GetTrainerServiceInfo(i) return "Charge","Rank 2","available" end
function GetTrainerServiceCost(i) return price end
event("TRAINER_SHOW")
function UnitName(unit) if unit=="npc" then return "Trainer B" end return "Bengt Hoven" end
price=9500;event("TRAINER_UPDATE")
cmd("training");assert(find("Check trainer") and find("90s 0c"))
local charge=select(3,F.trainingTip())
assert(F.trainerQuote(charge).cost==9000 and F.trainerQuote(charge).name:find("Trainer A"))
function UnitLevel() return 35 end
assert(F.trainingPlan(4).due==10000 and F.trainingTip():find("Charge R2"))
print("PASS: TRN-001/002/003 automatic build, failed API, observed trainer prices, older missed rank")
local portrait
function SetPortraitTextureFromCreatureDisplayID(t,id) portrait=id end
local t=hud:CreateTexture()
F.bossPortrait(t,F.byCode.BFD,{name="Lorgus Jett",items={}})
assert(portrait==12822)
SetPortraitTextureFromCreatureDisplayID=nil
F.bossPortrait(t,F.byCode.BFD,{name="Unknown",items={}})
assert(t.texturePath:find("Head_Dragon"))
assert(F.swapSummary({values={[8]=70},f={[12]={[8]=41,[3]=4}}})=="-29 Armor   +4 Sta")
cmd("gear");click("Protection  >")
assert(find("< Back") and not find("Back") and FORGE_MainPanel.head.anchor[4]>=104)
click("< Back");assert(not find("< Back"))
db.trackedGear[7718]=true;F.updateTracker();assert(hud:visible())
function GetInventoryItemID(unit,slot) if slot==3 then return 7718 end end
event("PLAYER_EQUIPMENT_CHANGED");assert(not hud:visible())
print("PASS: DNG-001/GEAR-001 portrait, fallback, armor tradeoff, single back action and equipped goal retirement")
