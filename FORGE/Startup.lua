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
 if event=="PLAYER_REGEN_DISABLED" then if menuLink then menuLink:Hide() end
 else F.safe(attachMenu) end
end)
