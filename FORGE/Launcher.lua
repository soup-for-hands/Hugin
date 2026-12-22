local _,F=...
F.raven="Interface\\AddOns\\FORGE\\Art\\Hugin.tga"
F.mark="Interface\\AddOns\\FORGE\\Art\\Mark.tga"
local icon=F.raven
local function open(_,key)
 SlashCmdList.FORGE(key=="RightButton" and "settings" or "")
end
local function hint(t)
 t:AddLine("Hugin",1,.8,.25)
 t:AddLine("Left-click to open. Right-click for settings.",1,1,1)
end
function F.launch()
 if not Minimap then return end
 local db=F.db
 db.minimap=db.minimap or {minimapPos=210}
 if LibStub then
  local ldb=LibStub("LibDataBroker-1.1",true)
  local icons=LibStub("LibDBIcon-1.0",true)
  if ldb and icons then
   local ok=pcall(function()
    local o=ldb:NewDataObject("FORGE",{type="launcher",icon=icon,label="Hugin",OnClick=open,OnTooltipShow=hint})
    icons:Register("FORGE",o,db.minimap)
   end)
   if ok then return end
  end
 end
 local b=CreateFrame("Button","LibDBIcon10_FORGE",Minimap)
 b:SetSize(30,30);b:SetFrameStrata("MEDIUM");b:SetFrameLevel(Minimap:GetFrameLevel()+6)
 b:SetNormalTexture(icon)
 b:RegisterForClicks("LeftButtonUp","RightButtonUp")
 b:SetScript("OnClick",open)
 b:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_LEFT");hint(GameTooltip);GameTooltip:Show() end)
 b:SetScript("OnLeave",function() GameTooltip:Hide() end)
 local function place()
  local a=math.rad(db.minimap.minimapPos)
  b:ClearAllPoints()
  b:SetPoint("CENTER",Minimap,"CENTER",math.cos(a)*(Minimap:GetWidth()/2+5),math.sin(a)*(Minimap:GetHeight()/2+5))
 end
 place()
 b:RegisterForDrag("LeftButton")
 b:SetScript("OnDragStart",function(self)
  if self:GetParent()~=Minimap then return end
  self:SetScript("OnUpdate",function()
   local x,y=GetCursorPosition()
   local cx,cy=Minimap:GetCenter()
   local k=Minimap:GetEffectiveScale()
   db.minimap.minimapPos=math.deg(math.atan2(y/k-cy,x/k-cx))
   place()
  end)
 end)
 b:SetScript("OnDragStop",function(self) self:SetScript("OnUpdate",nil) end)
end
