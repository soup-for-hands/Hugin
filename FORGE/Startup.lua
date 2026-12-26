local _,F=...
-- Private, character-scoped override. Never edit the user's saved binding sets.
local owner=CreateFrame("Frame",nil,UIParent)
local launcher=CreateFrame("Button","ForgeSearchShortcut09",UIParent)
launcher:SetScript("OnClick",function() if not InCombatLockdown() then ForgeQuickSearch("") end end)
local active
function F.bind(key)
 if InCombatLockdown() then return "Try again after combat." end
 if not (SetOverrideBindingClick and ClearOverrideBindings and GetBindingAction) then return "Use /fq on this client." end
 ClearOverrideBindings(owner);active=nil
 if not key then F.db.key=nil;return "Shortcut cleared." end
 if (GetBindingAction(key,true) or "")~="" then
  F.db.key=nil
  return key.." is already in use. Choose another."
 end
 local ok=pcall(SetOverrideBindingClick,owner,false,key,"ForgeSearchShortcut09","LeftButton")
 if ok then F.db.key=key;active=key;return "Quick Search: "..key end
 F.db.key=nil;return "Could not bind. Use /fq."
end
function F.key()
 return active or "Unbound"
end
local world=CreateFrame("Frame")
world:RegisterEvent("PLAYER_ENTERING_WORLD");world:RegisterEvent("PLAYER_REGEN_ENABLED")
local waiting,seen
local function start()
 if not waiting or not F.db or InCombatLockdown() then return end
 waiting=false
 if F.db.key then F.keyNote=F.bind(F.db.key) end
 F.bindOverlay()
 if F.fresh then
  if F.db.options.login==nil then F.prompt()
  elseif F.db.options.login then SlashCmdList.FORGE("home") end
 end
end
world:SetScript("OnEvent",function(_,event,initial,reload)
 if event=="PLAYER_ENTERING_WORLD" and not seen and F.db then
  seen=true;waiting=true
  F.fresh=initial and not reload
  if F.fresh then
   F.db.logins=(F.db.logins or 0)+1;F.message=nil;F.db.greeting=nil
  else F.message=F.db.greeting end
  C_Timer.After(.6,start)
 elseif event=="PLAYER_REGEN_ENABLED" then start() end
end)

-- Place a shortcut below the escape menu. Do not edit Blizzard's button list.
local menuLink
local function attachMenu()
 if menuLink or not GameMenuFrame or InCombatLockdown() then return end
 local b=CreateFrame("Button",nil,UIParent,"UIPanelButtonTemplate")
 b:SetSize(144,27);b:SetFrameStrata("FULLSCREEN_DIALOG")
 b:SetPoint("TOP",GameMenuFrame,"BOTTOM",0,-1)
 b:SetText("Hugin");b:Hide()
 b:SetScript("OnClick",function()
  if InCombatLockdown() then return end
  if HideUIPanel then HideUIPanel(GameMenuFrame) else GameMenuFrame:Hide() end
  SlashCmdList.FORGE("home")
 end)
 GameMenuFrame:HookScript("OnShow",function() if not InCombatLockdown() then b:Show() end end)
 GameMenuFrame:HookScript("OnHide",function() b:Hide() end)
 menuLink=b
end
local menuEvents=CreateFrame("Frame")
for _,e in ipairs({"PLAYER_LOGIN","PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED"}) do menuEvents:RegisterEvent(e) end
menuEvents:SetScript("OnEvent",function(_,event)
 if event=="PLAYER_REGEN_DISABLED" then F.hideOverlaySettings();if menuLink then menuLink:Hide() end
 else F.safe(attachMenu) end
end)

-- Separate owner so changing Quick Search never clears the overlay binding.
local overlayOwner=CreateFrame("Frame",nil,UIParent)
local overlayKey=CreateFrame("Button","HuginOverlayShortcut",UIParent)
local overlay, feedback
local nextRequest=0
local function request(action,label)
 if InCombatLockdown() then return end
 if not F.db.autoBridge then feedback:SetText("Enable /hg sync auto, then try again.");return end
 if GetTime()<nextRequest then feedback:SetText("Wait a moment and try again.");return end
 nextRequest=GetTime()+.5
 local ok=pcall(function()
  C_Log.LogMessage("HUGIN_OVERLAY "..time().." "..action)
  local filler="FORGEflush "..string.rep(".",3989)
  for i=1,25 do C_Log.LogMessage(filler) end
 end)
 feedback:SetText(ok and ("Sent: "..label.."  ·  Check Desktop for status.") or "Could not write to the local game log.")
end
local function makeOverlay()
 local panel=CreateFrame("Frame","HuginOverlaySettings",UIParent,"BackdropTemplate")
 panel:SetSize(398,304);panel:SetPoint("CENTER");panel:SetFrameStrata("DIALOG")
 panel:SetClampedToScreen(true);panel:EnableMouse(true);panel:SetMovable(true)
 panel:RegisterForDrag("LeftButton");panel:SetScript("OnDragStart",panel.StartMoving)
 panel:SetScript("OnDragStop",panel.StopMovingOrSizing)
 panel:SetBackdrop({bgFile="Interface/Buttons/WHITE8X8",edgeFile="Interface/Buttons/WHITE8X8",edgeSize=1})
 panel:SetBackdropColor(.055,.067,.067,.98);panel:SetBackdropBorderColor(.57,.45,.25,1)
 if UISpecialFrames then table.insert(UISpecialFrames,"HuginOverlaySettings") end
 local function text(x,y,value,style)
  local t=panel:CreateFontString(nil,"OVERLAY",style or "GameFontHighlight")
  t:SetPoint("TOPLEFT",x,-y);t:SetText(value);return t
 end
 local function button(x,y,w,title,action,label)
  local b=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
  b:SetSize(w,26);b:SetPoint("TOPLEFT",x,-y);b:SetText(title)
  b:SetScript("OnClick",function()
   if action then request(action,label or title) else panel:Hide() end
  end)
 end
 text(18,16,"Hugin   /   Overlay","GameFontNormalLarge")
 button(320,10,62,"Close")
 text(18,58,"Nattvarvet","GameFontNormal")
 button(172,51,98,"Play","open");button(278,51,102,"Minimize","hide")
 local function choice(y,name,prefix)
  text(18,y+6,name)
  button(172,y,98,"On",prefix.."on",name.." on")
  button(278,y,102,"Off",prefix.."off",name.." off")
 end
 choice(87,"Open on takeoff","")
 choice(120,"Minimize on landing","land-")
 choice(153,"Always on top","top-")
 text(18,193,"Window size","GameFontNormal")
 button(18,214,116,"Compact","compact");button(140,214,116,"Standard","standard")
 button(262,214,118,"Large","large")
 feedback=text(18,252,"","GameFontHighlightSmall")
 feedback:SetWidth(362);feedback:SetJustifyH("LEFT")
 panel:Hide()
 return panel
end
function F.toggleOverlay()
 if InCombatLockdown() then return end
 if not overlay then overlay=makeOverlay() end
 if overlay:IsShown() then overlay:Hide();return end
 feedback:SetText(F.db.autoBridge and "Commands go to Hugin Desktop. View saved settings there." or "Start Desktop and type /hg sync auto to send commands.")
 overlay:Show()
end
overlayKey:SetScript("OnClick",function() F.toggleOverlay() end)
function F.bindOverlay()
 if InCombatLockdown() or not (SetOverrideBindingClick and GetBindingAction and ClearOverrideBindings) then return end
 ClearOverrideBindings(overlayOwner)
 if (GetBindingAction("ALT-H",true) or "")~="" then return end
 pcall(SetOverrideBindingClick,overlayOwner,false,"ALT-H","HuginOverlayShortcut","LeftButton")
end
function F.hideOverlaySettings()
 if overlay then overlay:Hide() end
end
