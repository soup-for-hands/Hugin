local bags={[8365]=17}
function UnitLevel() return 27 end
function GetPrimaryTalentTree() return 3 end
function GetInventoryItemID(unit,slot) if slot==9 then return 99999 end end
function GetInventoryItemLink(unit,slot) if slot==9 then return "item:99999" end end
C_Item.GetItemStats=function() return {ITEM_MOD_STRENGTH_SHORT=3,ITEM_MOD_AGILITY_SHORT=3,RESISTANCE0_NAME=76} end
C_Item.GetItemCount=function(id) return bags[id] or 0 end
C_TradeSkillUI.GetProfessionInfoBySkillLineID=function(id)
 if id==185 then return {skillLevel=175,maxSkillLevel=225} end
 if id==356 then return {skillLevel=119,maxSkillLevel=150} end
end
C_QuestLog={IsOnQuest=function(id) return id==1014 end,IsQuestFlaggedCompleted=function() return false end}
event("PLAYER_LOGIN")
local db,cmd=F.db,SlashCmdList.HUGIN
local function right(title)
 local b
 for _,w in ipairs(widgets) do if w:visible() and w.trackClick and w.t.txt==title then b=w;break end end
 assert(b,title)
 assert(b.clicks[2]=="RightButtonUp")
 b.scripts.OnEnter(b)
 b.scripts.OnClick(b,"RightButton")
 return b
end
for _,s in ipairs(F.specs) do
 local crafting=not ({Mining=true,Herbalism=true,Skinning=true,Fishing=true})[s[2]]
 for i=1,299 do
  local t=assert(F.levelStep(s[2],i,300),s[2])
  assert((t.hold and next(t.hold)~=nil or false)==crafting,s[2].." "..i)
 end
end
local enchant=F.levelStep("Enchanting",271,300)
assert(enchant.hold[11176]==24 and enchant.n==4)
assert(F.levelStep("Enchanting",271,273).hold[11176]==12)
assert(not F.levelStep("Enchanting",271,271).hold)
local fish=F.catchPlan(F.ranks())
assert(fish.id==8365 and fish.have==17 and fish.need==50)
assert(not F.catchPlan({Cooking={150,225},Fishing={120,150}}))
assert(not F.catchPlan({Cooking={175,225}}))
cmd("prof");click("Fishing")
local fishRow
for _,w in ipairs(widgets) do if w:visible() and w.txt:find("17 / 50",1,true) then fishRow=w.parent end end
assert(fishRow).scripts.OnClick(fishRow)
assert(find("Mithril Head Trout") and find("Track guide"))
click("Track guide");assert(F.following("Cooking"));F.toggleSkill("Cooking")
print("PASS: 8 crafting guides across 299 ranks, 4 gathering guides, enchant caps and Fishing to Cooking")
cmd("sfk");assert(find("Map entrance"));click("Baron Silverlaine")
right("Silverlaine's Family Seal")
assert(db.gearHints[6321]:find("Baron Silverlaine",1,true) and db.trackedGear[6321])
assert(F.trackerLines()[2].title==db.gearHints[6321])
right("Silverlaine's Family Seal");assert(not db.trackedGear[6321] and not db.gearHints[6321])
click("Commander Springvale");right("Worgenbane Talisman")
assert(F.trackerLines()[1].title=="Worgenbane Talisman")
right("Worgenbane Talisman")
click("Quests");local q=right("Arugal Must Die")
assert(db.watchQuests[1014]);right("Arugal Must Die");assert(not db.watchQuests[1014])
click("Arugal Must Die");assert(find("Track"))
cmd("");assert(not q:visible() or not q.clicks[2])
print("PASS: quest, SFK loot with and without comparison data, boss retention, pooled click reset")
local items=F.gearIndex(1).slots[9].list
local bracers
for _,opt in ipairs(items) do if opt.id==18948 then bracers=opt end end
assert(bracers and bracers.tankTradeoff and bracers.review)
assert(F.swapSummary(bracers)=="-29 Armor   +6 Sta   +1 Str   +1 Agi")
cmd("gear");click("All sources  >")
assert(find("Equipment") and find("Protection  >"))
click("Leatherworking")
assert(find("Equipment") and find("Leatherworking  >"))
click("Protection  >");assert(find("Equipment") and find("Auto spec"))
click("Protection");assert(find("Leatherworking  >"))
print("PASS: Protection trade-off on Barbaric Bracers, inline source and specialization")
local old={ITEM_MOD_STRENGTH_SHORT=3,ITEM_MOD_AGILITY_SHORT=3,RESISTANCE0_NAME=76}
local new={ITEM_MOD_STRENGTH_SHORT=4,ITEM_MOD_AGILITY_SHORT=4,ITEM_MOD_STAMINA_SHORT=6,ITEM_MOD_ARMOR_SHORT=47}
local scores=F.assess("WARRIOR",new,old)
assert(scores[3][2]=="-29 Armor  ·  Trade-off")
C_Item.GetItemStats=function(link) return link=="item:18948" and new or old end
assert(F.deltas(18948,9):find("-29 armor",1,true))
local function prefix(s)
 for _,w in ipairs(widgets) do
  if w:visible() and w.kind=="text" and w.txt:sub(1,#s)==s then return w.parent end
 end
end
local hand=assert(prefix("Hands    "))
hand.scripts.OnClick(hand)
click("Leatherworking  >");assert(prefix("Hands    "))
click("All sources");assert(prefix("Hands   ·"))
local item
for _,w in ipairs(widgets) do if w:visible() and w.trackClick then item=w;break end end
local title=assert(item).t.txt
right(title);assert(next(db.trackedGear));right(title);assert(not next(db.trackedGear))
print("PASS: armor tooltip and dungeon comparison, retained slot across sources and direct gear tracking")
