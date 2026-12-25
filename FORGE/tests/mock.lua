F={}; SlashCmdList={};widgets={}; events={}
local m={}
local function noop() end
local function obj(kind,parent)
 local o=setmetatable({kind=kind,parent=parent,scripts={},shown=true,txt=""},{__index=m})
 widgets[#widgets+1]=o
 return o
end
function m:CreateMaskTexture() return obj("mask",self) end
m.AddMaskTexture=noop;m.SetAllPoints=noop
for n in ("SetPoint SetSize SetBackdrop SetBackdropColor SetBackdropBorderColor SetJustifyH SetJustifyV SetTextColor ClearAllPoints EnableMouse SetWidth SetHeight SetFontObject SetMaxLetters SetAutoFocus SetFrameStrata SetClampedToScreen SetMovable RegisterForDrag StartMoving StopMovingOrSizing SetTexture SetFocus ClearFocus SetOwner ClearLines SetHyperlink AddLine SetScale"):gmatch("%S+") do m[n]=noop end
function m:SetBackdropColor(...) self.bg={...} end
function m:SetBackdropBorderColor(...) self.border={...} end
function m:SetTextColor(...) self.color={...} end
function m:SetColorTexture(...) self.color={...} end
function m:SetFont(face,size) self.fontFace,self.fontSize=face,size;return true end
function m:SetTexCoord(...) self.uv={...} end
function m:SetSize(w,h) self.drawWidth,self.drawHeight=w,h end
function m:EnableMouseWheel(on) self.wheel=on end
function m:SetOrientation(o) self.orientation=o end
function m:SetThumbTexture(t) self.thumb=t end
function m:SetValueStep(v) self.step=v end
function m:SetObeyStepOnDrag(v) self.obey=v end
function m:SetMinMaxValues(lo,hi) self.min,self.max=lo,hi end
function m:SetValue(v)
 local old=self.value;self.value=math.max(self.min or v,math.min(self.max or v,v))
 if old~=self.value and self.scripts.OnValueChanged then self.scripts.OnValueChanged(self,self.value) end
end
function m:GetValue() return self.value end
function m:SetScale(n) self.drawScale=n end
function m:SetPoint(...) self.anchor={...} end
function m:ClearAllPoints() self.anchor=nil end
function m:SetTexture(path) self.texturePath=path end
function m:GetWidth() return 1920 end
function m:GetHeight() return 1080 end
function m:CreateFontString() return obj("text",self) end
function m:CreateTexture() return obj("tex",self) end
function m:SetText(s) self.txt=s end
function m:GetText() return self.txt end
function m:GetScript(k) return self.scripts[k] end
function m:SetScript(k,v) self.scripts[k]=v end
function m:RegisterForClicks(...) self.clicks={...} end
function m:RegisterEvent(k) events[k]=self end
function m:Hide() self.shown=false;if self.scripts.OnHide then self.scripts.OnHide(self) end end
function m:Show() self.shown=true end
function m:IsShown() return self.shown end
function m:visible() return self.shown and (not self.parent or self.parent:visible()) end
function CreateFrame(kind,n,parent) return obj(kind,parent) end
UIParent=obj("Frame");GameTooltip=obj("Tooltip")
function event(e) local o=assert(events[e],e);o.scripts.OnEvent(o,e) end
function find(s)
 for _,w in ipairs(widgets) do if w:visible() and w.accessibleLabel==s then return w end end
 for _,w in ipairs(widgets) do if w:visible() and w.txt==s and w.parent and w.parent.kind=="Button" then return w.parent end end
end
function click(s) local b=assert(find(s),s);assert(b.scripts.OnClick,s)(b) end
function enter(s)
 for _,w in ipairs(widgets) do
  if w:visible() and w.kind=="EditBox" then w:SetText(s);w.scripts.OnEnterPressed(w);return end
 end
 error("No editor")
end
function GetBuildInfo() return "1.60.1","abc","",16001 end
function UnitClass() return "Warrior","WARRIOR" end
function UnitFactionGroup() return "Horde" end
function UnitName() return "Bengt Hoven" end
function UnitRace() return "Orc" end
function UnitLevel() return 26 end
function GetZoneText() return "Undercity" end
function GetTime() return 200 end
function GetMoney() return 61143 end
function UnitXP() return 12000 end
function GetInventoryItemID() return nil end
function GetInventoryItemLink() return nil end
function InCombatLockdown() return false end
date=os.date;time=os.time
C_Timer={After=function(t,f) f() end}
C_Item={GetItemCount=function(id) return ({[2841]=20,[3478]=60})[id] or 0 end}
C_TradeSkillUI={GetProfessionInfoBySkillLineID=function() return {skillLevel=94} end}

function dragSetting(key,pos)
 for _,w in ipairs(widgets) do
  if w:visible() and w.settingKey==key then
   w:SetValue(pos);w.scripts.OnMouseUp(w);return w
  end
 end
 error("Missing slider: "..key)
end
