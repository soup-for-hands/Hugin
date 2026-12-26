-- Optional local desktop playtest. Player-initiated per session. Never reads chat.
local _,F=...
local bus=CreateFrame("Frame")
local enabled,fastUntil,lastSent,previous,pending=false,0,-100,nil,false
local serial=0
local lastPad=-100
local queued=false
local bankOpen=false
local function say(s) print("|cffffc24aHugin|r   "..s) end
local function safe(v)
 if issecretvalue and issecretvalue(v) then error("restricted field") end
 return v
end
local function str(v)
 v=tostring(safe(v) or "")
 return '"'..v:gsub('[%c]',' '):gsub('\\','\\\\'):gsub('"','\\"')..'"'
end
local function number(v)
 assert(type(safe(v))=="number" and v>=0 and v==math.floor(v))
 return tostring(v)
end
local function nameOf(id)
 return F.safe(C_Item and C_Item.GetItemInfo or GetItemInfo,id) or ("Item #"..id)
end
local function item(id,n,slot)
 return '{"id":'..number(id)..',"name":'..str(nameOf(id))..',"count":'..number(n)..',"slot":'..number(slot)..'}'
end
local function containers(indices)
 local counts,out,ids={},{},{}
 for _,b in ipairs(indices) do
  local size=(C_Container and C_Container.GetContainerNumSlots or GetContainerNumSlots)(b)
  assert(b~=0 or size>0)
  for j=1,size do
   local id,n
   if C_Container and C_Container.GetContainerItemInfo then
    local x=safe(C_Container.GetContainerItemInfo(b,j))
    if x then id,n=assert(safe(x.itemID)),assert(safe(x.stackCount)) end
   else
    local tex,k,_,_,_,_,_,_,_,key=GetContainerItemInfo(b,j)
    if tex then id,n=assert(key),assert(k) end
   end
   if id then
    if not counts[id] then ids[#ids+1]=id end
    counts[id]=(counts[id] or 0)+n
   end
  end
 end
 table.sort(ids)
 for _,id in ipairs(ids) do out[#out+1]=item(id,counts[id],0) end
 return out
end
local function bags()
 local indices={}
 for b=0,NUM_BAG_SLOTS or 4 do indices[#indices+1]=b end
 return containers(indices)
end
local function bank()
 if not bankOpen then error("bank closed") end
 local indices={}
 local main=(Enum and Enum.BagIndex and Enum.BagIndex.Bank) or BANK_CONTAINER
 if not main then error("bank API unavailable") end
 indices[#indices+1]=main
 if Enum and Enum.BagIndex then
  for i=1,7 do
   local id=Enum.BagIndex["BankBag_"..i]
   if id then indices[#indices+1]=id end
  end
 end
 if #indices==1 and NUM_BANKBAGSLOTS and NUM_BAG_SLOTS then
  for i=1,NUM_BANKBAGSLOTS do indices[#indices+1]=NUM_BAG_SLOTS+i end
 end
 local n=(C_Container and C_Container.GetContainerNumSlots or GetContainerNumSlots)(main)
 assert(n>0)
 return containers(indices)
end
local function signed(v)
 assert(type(safe(v))=="number" and v==math.floor(v));return tostring(v)
end
-- Exportera bokförda kundtransaktioner, utan postnamn eller meddelandetext.
local function trades()
 if F.ensureLedger then F.ensureLedger() end
 local out={}
 for i,r in ipairs(F.desk().log or {}) do
  if i>100 then break end
  local gain=r.gain and signed(r.gain) or "null"
  out[#out+1]='{"uid":'..(r.uid and number(r.uid) or 'null')..',"id":'..number(r.id)..',"name":'..str(r.name)..',"kind":'..str(r.kind)..',"count":'..number(r.n)..',"total":'..number(r.total)..',"at":'..number(r.at)..',"gain":'..gain..',"evidence":'..str(r.receipt and "receipt" or r.checkout and "checkout" or r.mail and "invoice" or "manual")..',"receipt":'..(r.receipt and number(r.receipt) or 'null')..'}'
 end
 return out
end
local function receipts()
 if F.ensureLedger then F.ensureLedger() end
 local out,rs={},F.tradeDB().receipts or {}
 for i=#rs,math.max(1,#rs-99),-1 do
  local r=rs[i]
  out[#out+1]='{"uid":'..(r.uid and number(r.uid) or 'null')..',"name":'..str(r.name)..',"at":'..number(r.at)..',"gross":'..number(r.gross)..',"net":'..number(r.net)..',"count":'..(r.qty and number(r.qty) or "null")..',"gain":'..(r.gain and signed(r.gain) or "null")..',"booked":'..(r.booked and number(r.booked) or 'null')..'}'
 end
 return out
end
local function ledger()
 if not F.ensureLedger then return "null" end
 local a=F.ensureLedger();local out={}
 for _,id in ipairs(a.undone or {}) do out[#out+1]=number(id) end
 return '{"epoch":'..str(a.epoch)..',"serial":'..number(a.serial)..',"undone":['..table.concat(out,",")..']}'
end
local function talents()
 local out={}
 local id=C_ClassTalents.GetActiveConfigID()
 local cfg=C_Traits.GetConfigInfo(id)
 for _,tree in ipairs(cfg.treeIDs) do
  for _,node in ipairs(C_Traits.GetTreeNodes(tree)) do
   local n=C_Traits.GetNodeInfo(id,node)
   if n and n.currentRank and n.currentRank>0 then
    out[#out+1]='{"node":'..number(node)..',"rank":'..number(n.currentRank)..'}'
   end
  end
 end
 return out
end
-- Enskilda API-anrop kan vara begränsade. Utelämna då värdet, aldrig hela synken.
local function optional(fn,...)
 if type(fn)~="function" then return end
 local ok,v=pcall(fn,...)
 if ok and not (issecretvalue and issecretvalue(v)) then return v end
end
local function numeric(v)
 if issecretvalue and issecretvalue(v) then return end
 if type(v)=="number" and v==v and math.abs(v)<1e10 then return v end
end
local function gear()
 local out={}
 for i=1,19 do
  local id=safe(GetInventoryItemID("player",i))
  if id then
   local row=item(id,1,i)
   local quality=numeric(optional(GetInventoryItemQuality,"player",i))
   local link=optional(GetInventoryItemLink,"player",i)
   local ilvl=link and numeric(optional(C_Item and C_Item.GetDetailedItemLevelInfo or GetDetailedItemLevelInfo,link))
   if quality and quality>=0 and quality<=8 and quality%1==0 then row=row:sub(1,-2)..',"quality":'..number(quality)..'}' end
   if ilvl and ilvl>0 and ilvl%1==0 then row=row:sub(1,-2)..',"itemLevel":'..number(ilvl)..'}' end
   out[#out+1]=row
  end
 end
 return out
end
local function stats()
 local out={}
 local function add(key,read)
  local v=numeric(optional(read))
  if v then out[#out+1]='{"key":'..str(key)..',"value":'..tostring(math.floor(v*100+0.5)/100)..'}' end
 end
 local function effective(fn,...)
  local base,total=fn(...)
  if issecretvalue and issecretvalue(total) then return end
  if total~=nil then return total end
  return base
 end
 for i,key in ipairs({"strength","agility","stamina","intellect","spirit"}) do
  add(key,function() return effective(UnitStat,"player",i) end)
 end
 add("health",function()return UnitHealthMax("player")end)
 add("power",function()return UnitPowerMax("player")end)
 add("armor",function()return effective(UnitArmor,"player")end)
 add("attackPower",function()
  local base,pos,neg=UnitAttackPower("player")
  return safe(base)+safe(pos)+safe(neg)
 end)
 add("crit",GetCritChance)
 add("dodge",GetDodgeChance)
 add("parry",GetParryChance)
 add("block",GetBlockChance)
 return out
end
local function powerType()
 local _,token=UnitPowerType("player")
 return safe(token)
end
local function skills()
 local out,known={},{}
 local function add(name,n,cap)
  if name and n and n>0 and not known[name] then
   known[name]=true
   out[#out+1]='{"name":'..str(name)..',"rank":'..number(n)..',"cap":'..number(cap or 0)..'}'
  end
 end
 if GetProfessions and GetProfessionInfo then
  for _,idx in pairs({GetProfessions()}) do
   local title,_,rank,cap=GetProfessionInfo(idx)
   add(title,rank,cap)
  end
 end
 if #out==0 and C_TradeSkillUI then
  for _,id in ipairs({164,186,129,185,356,171,333,202,182,165,393,197}) do
   local x=F.safe(C_TradeSkillUI.GetProfessionInfoBySkillLineID,id)
   if x then add(x.professionName or x.name,x.skillLevel,x.maxSkillLevel) end
  end
 end
 if #out==0 then add("Blacksmithing",F.skill()) end
 table.sort(out)
 return out
end
local function section(fn)
 local ok,rows=pcall(fn)
 if ok then return "["..table.concat(rows,",").."]" end
 return "null"
end
local function capture()
 return table.concat({
  '{"market":',F.marketJSON(),',"name":',str(assert(UnitName("player"))),',"level":',number(UnitLevel("player")),
  ',"guid":',str(UnitGUID and UnitGUID("player")),',"realm":',str(GetRealmName and GetRealmName()),
  ',"class":',str(UnitClass("player")),',"race":',str(optional(UnitRace,"player")),',"powerType":',str(optional(powerType)),',"zone":',str(GetZoneText()),
  ',"xp":',number(UnitXP("player")),',"maxXP":',number(UnitXPMax("player")),
  ',"money":',number(GetMoney()),',"gear":',section(gear),',"stats":',section(stats),
  ',"bags":',section(bags),',"bank":',section(bank),',"skills":',section(skills),
  ',"talents":',section(talents),',"trades":',section(trades),',"receipts":',section(receipts),',"ledger":',ledger(),'}'})
end
local function emit(force,pad)
 local data=capture()
 if not force and data==previous then return false end
 serial=serial+1
 local prefix="FORGE2 "..time().." "..serial.." "
 local n=math.ceil(#data/360)
 assert(n<=256)
 for i=1,n do
  local part=data:sub(1+(i-1)*360,i*360)
  -- ASCII framing also protects UTF-8 characters split across chunks.
  local ascii=part:gsub(".",function(c) return string.format("%02x",c:byte()) end)
  C_Log.LogMessage(prefix..i.."/"..n.." "..ascii)
 end
 if not pad and F.db.autoBridge and not queued then
  queued=true
  local anchor=lastPad
  C_Timer.After(math.max(1,20-(GetTime()-anchor)),function()
   queued=false
   if enabled and F.db.autoBridge and lastPad==anchor and not InCombatLockdown() then
    pcall(emit,true,true)
   end
  end)
 end
 if pad then
  lastPad=GetTime()
  local filler="FORGEflush "..string.rep(".",3989)
  for i=1,25 do C_Log.LogMessage(filler) end
 end
 previous,lastSent=data,GetTime()
 return true
end
local function send(force,flush)
 if InCombatLockdown() then
  if force then say("Wait until combat ends, then try again.") end
  return
 end
 local ok=pcall(emit,force,flush or GetTime()<fastUntil or F.db.autoBridge and GetTime()-lastPad>=20)
 if not ok then say("Snapshot failed. Check the game APIs or retry outside combat.") end
end
bus:SetScript("OnEvent",function(_,event,unit)
 if (event=="UNIT_STATS" or event=="UNIT_MAXHEALTH" or event=="UNIT_MAXPOWER") and unit~="player" then return end
 if event=="BANKFRAME_OPENED" then bankOpen=true elseif event=="BANKFRAME_CLOSED" then bankOpen=false end
 if enabled and not pending and not InCombatLockdown() then
  pending=true
  C_Timer.After(math.max(.6,lastSent+4-GetTime()),function()
   pending=false
   if enabled then send(false,false) end
  end)
 end
end)
for _,evt in ipairs({"PLAYER_MONEY","BAG_UPDATE_DELAYED","PLAYER_EQUIPMENT_CHANGED","PLAYER_XP_UPDATE","PLAYER_LEVEL_UP","ZONE_CHANGED","ZONE_CHANGED_NEW_AREA","SKILL_LINES_CHANGED","PLAYER_REGEN_ENABLED","PLAYER_ENTERING_WORLD","BANKFRAME_OPENED","BANKFRAME_CLOSED","PLAYERBANKSLOTS_CHANGED","PLAYERBANKBAGSLOTS_CHANGED","MAIL_INBOX_UPDATE","TRAIT_CONFIG_UPDATED","UNIT_STATS","UNIT_MAXHEALTH","UNIT_MAXPOWER"}) do
 F.safe(bus.RegisterEvent,bus,evt)
end
-- Only taxi routes count. A mount, glider or ordinary movement must not start a game.
local taxiActive, taxiSent, taxiTimer = false, 0, nil
local function flightSignal(active)
 local ok=pcall(function()
  C_Log.LogMessage("HUGIN_FLIGHT "..time().." "..(active and "1" or "0"))
  -- General.log is buffered. Use the same padding as a forced character snapshot.
  local filler="FORGEflush "..string.rep(".",3989)
  for i=1,25 do C_Log.LogMessage(filler) end
 end)
 if ok then taxiActive=active;taxiSent=GetTime() end
end
local function observeFlight()
 if not enabled or not F.db.autoBridge then return end
 local active=not not optional(UnitOnTaxi,"player")
 if active~=taxiActive or (active and GetTime()-taxiSent>=40) then
  flightSignal(active)
 end
end
local function stopFlight()
 if taxiTimer then taxiTimer:Cancel();taxiTimer=nil end
 if taxiActive then flightSignal(false) end
end
function F.sync(mode)
 if mode=="off" then stopFlight();F.db.autoBridge=nil;enabled=false;fastUntil=0;say("Sync off.");return end
 if not (C_Log and C_Log.LogMessage) then say("This client does not expose C_Log.LogMessage.");return end
 if mode=="auto" then
  F.db.autoBridge=true;enabled=true;fastUntil=0
  if not taxiTimer and C_Timer.NewTicker and UnitOnTaxi then
   taxiTimer=C_Timer.NewTicker(1,observeFlight)
   observeFlight()
  end
  say("Auto sync on. Local log only. /forge sync off to disable.")
  if not InCombatLockdown() then send(true,true) end
  return
 end
 if mode=="on" or mode=="test" or mode=="push" then
  if mode~="push" then
   if mode=="on" then stopFlight();F.db.autoBridge=nil end
   enabled=true;fastUntil=mode=="test" and GetTime()+120 or 0
   if mode=="test" then
    local untilTime=fastUntil
    C_Timer.After(120,function()
     if enabled and fastUntil==untilTime then enabled=F.db.autoBridge or false;fastUntil=0;say(enabled and "Auto sync resumed." or "Two-minute test finished. Sync off.") end
    end)
   end
  end
  say(mode=="test" and "Fast test for 2 minutes. Writes local game log." or mode=="push" and "One snapshot requested." or "Buffered sync on until reload or /forge sync off.")
  send(true,mode=="push")
 else
  say("Local log sync: "..(enabled and "on" or "off")..". Use /forge sync auto, test, push, on or off.")
 end
end
