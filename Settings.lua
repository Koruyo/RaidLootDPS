local name,D=...
local icon="Interface\\Icons\\Spell_Nature_Lightning"
local mini,lib
local panels={}
local function tip(tt)
 tt:AddLine("RaidLootDPS",.3,.96,.8)
 tt:AddLine("Links · Beute öffnen oder schließen",1,1,1)
 tt:AddLine("Umschalt + Links · Beutekatalog",1,1,1)
 tt:AddLine("Rechts · Einstellungen",1,1,1)
 tt:AddLine("Ziehen zum Verschieben",.7,.8,.9)
end
local function click(_,key)
 if key=="RightButton" then D.open(6)
 elseif IsShiftKeyDown() then D.open(3)
 else D.open(1,true) end
end
local function place()
 if not mini then return end
 local r=math.rad(D.db.minimap.minimapPos)
 mini:ClearAllPoints()
 mini:SetPoint("CENTER",Minimap,"CENTER",math.cos(r)*(Minimap:GetWidth()/2+5),math.sin(r)*(Minimap:GetHeight()/2+5))
 mini:SetShown(not D.db.minimap.hide)
end
local function createMini()
 if LibStub then
  local broker=LibStub("LibDataBroker-1.1",true)
  local library=LibStub("LibDBIcon-1.0",true)
  if broker then
   local launcher=broker:NewDataObject(name,{type="launcher",icon=icon,label=name,OnClick=click,OnTooltipShow=tip})
   if launcher and library then
    library:Register(name,launcher,D.db.minimap)
    lib=library
    return
   end
  end
 end
 if not Minimap then return end
 mini=CreateFrame("Button","RaidLootDPSMinimapButton",Minimap)
 mini:SetSize(31,31);mini:SetFrameLevel(9)
 mini:RegisterForClicks("LeftButtonUp","RightButtonUp");mini:RegisterForDrag("LeftButton")
 mini:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
 local im=mini:CreateTexture(nil,"ARTWORK")
 im:SetSize(19,19);im:SetPoint("CENTER");im:SetTexture(icon)
 local edge=mini:CreateTexture(nil,"OVERLAY")
 edge:SetSize(53,53);edge:SetPoint("TOPLEFT");edge:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
 mini:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_LEFT");tip(GameTooltip);GameTooltip:Show() end)
 mini:SetScript("OnLeave",function() GameTooltip:Hide() end)
 mini:SetScript("OnClick",click)
 mini:SetScript("OnDragStart",function(self)
  GameTooltip:Hide()
  self:SetScript("OnUpdate",function()
   local x,y=Minimap:GetCenter()
   local a,b=GetCursorPosition()
   local scale=Minimap:GetEffectiveScale()
   if x and y then
    D.db.minimap.minimapPos=math.deg(math.atan2(b/scale-y,a/scale-x))%360
    place()
   end
  end)
 end)
 mini:SetScript("OnDragStop",function(self) self:SetScript("OnUpdate",nil) end)
 place()
end
function D.layout(f)
 if not f then return end
 local scale=(D.db.scale or 100)/100
 if UIParent:GetWidth()>300 and UIParent:GetHeight()>300 then
  scale=math.min(scale,(UIParent:GetWidth()-10)/884,(UIParent:GetHeight()-10)/626)
 end
 f:SetScale(scale)
 f:ClearAllPoints()
 f:SetPoint("CENTER",UIParent,"CENTER",D.db.x or 0,D.db.y or 10)
end
function D.savePosition(f)
 f:StopMovingOrSizing()
 local x,y=f:GetCenter()
 local a,b=UIParent:GetCenter()
 local s=f:GetScale()
 if x and a then D.db.x,D.db.y=x-a/s,y-b/s end
end
function D.applySettings()
 if lib then
  lib:Refresh(name,D.db.minimap)
  if D.db.minimap.hide then lib:Hide(name) else lib:Show(name) end
 else place() end
 D.prepare()
 D.refreshReady()
 D.layout(RaidLootDPSFrame)
 D.refreshWindow()
 for _,p in ipairs(panels)do p:sync()end
end
function D.resetLayout()
 D.db.x,D.db.y,D.db.scale,D.db.locked=nil,nil,100,false
 D.db.minimap.minimapPos=325;D.db.minimap.hide=false
 D.applySettings()
end
function D.options(parent)
 local p=CreateFrame("Frame",nil,parent)
 p:SetSize(570,480);p:SetPoint("TOPLEFT",parent,"TOPLEFT",20,-12)
 panels[#panels+1]=p
 local checks={}
 local function text(x,y,s,style)
  local t=p:CreateFontString(nil,"OVERLAY",style or "GameFontHighlight")
  t:SetPoint("TOPLEFT",x,-y);t:SetText(s)
 end
 local function check(x,y,title,key)
  local b=CreateFrame("CheckButton",nil,p,"UICheckButtonTemplate")
  b:SetSize(26,26);b:SetPoint("TOPLEFT",x,-y)
  text(x+30,y+6,title)
  b:SetHitRectInsets(0,-150,0,0)
  b:SetScript("OnClick",function(self)
   local on=self:GetChecked() and true or false
   if key=="mini" then D.db.minimap.hide=not on else D.db[key]=on end
   if key=="scanRaid" or key=="readLFL" or key=="autoSim" then D.members.refreshAt=0;pcall(D.members.tick) end
   D.applySettings()
  end)
  checks[key]=b
 end
 local function btn(x,y,w,s,action)
  local b=CreateFrame("Button",nil,p,"UIPanelButtonTemplate")
  b:SetSize(w,25);b:SetPoint("TOPLEFT",x,-y);b:SetText(s)
  b:SetScript("OnClick",action)
  return b
 end
 text(0,0,"RaidLootDPS   ·   Anzeige","GameFontNormalLarge")
 check(0,29,"Minimap-Button","mini")
 check(200,29,"Item-Tooltips","tips")
 check(390,29,"Fenster fixieren","locked")
 check(0,68,"Popup bei komplettem Wechselset","readyPopup")
 check(328,68,"Extra-Popup für Wechselitems","switchPopup")
 check(0,98,"Popup aktiv","popup")
 check(200,98,"Nur BiS-Kandidaten","onlyBis")
 check(390,98,"Auto-Sim lokal","autoSim")
 check(0,129,"Verstärker","notify1")
 check(200,129,"Elementar","notify2")
 check(390,129,"Heilung","notify3")
 check(390,162,"Raid-Priorität","priority")
 check(0,162,"Raid inspizieren","scanRaid")
 check(200,162,"LFL-Gear lesen","readLFL")
 check(328,193,"Raid-Popup für alle Klassen","allRaidDrops")
 text(0,198,"Fenstergröße und Position","GameFontNormal")
 local scale=btn(0,221,168,"",function()
  local s=(D.db.scale or 100)+10
  D.db.scale=s>120 and 80 or s;D.applySettings()
 end)
 btn(180,221,240,"Position und Größe zurücksetzen",D.resetLayout)
 btn(333,261,213,"Raid-Prioritäten",function()
  if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
  D.openRaid()
 end)
 check(0,261,"Extra-Popup für fehlende AoE-Teile","aoePopup")
 for i,v in ipairs({"Drops","BiS","Katalog","Enchants","Talente"}) do
  local n=i
  btn((i-1)*110,295,106,v,function()
   if parent~=RaidLootDPSFrame and SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
   D.open(n)
  end)
 end
 text(0,341,"/rld test   ·   Testdrop      /rld minimap   ·   Button umschalten      /rld reset   ·   Positionen","GameFontHighlightSmall")
 local status=p:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
 status:SetPoint("TOPLEFT",0,-367)
 text(0,400,"Angelegtes Set zuordnen","GameFontNormal")
 local setInfo=p:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
 setInfo:SetPoint("TOPLEFT",0,-424)
 for i,name in ipairs(D.roles)do
  local index=i
  btn((i-1)*182,449,176,name,function()D.assignGear(index);p:sync()end)
 end
 local function showStatus()
  status:SetText(D.members.status().."   ·   /rld scan")
  setInfo:SetText(D.gearSummary())
 end
 p:SetScript("OnUpdate",function(self,dt) self.elapsed=(self.elapsed or 0)+dt;if self.elapsed>2 then self.elapsed=0;showStatus() end end)
 function p:sync()
  showStatus()
  for k,b in pairs(checks)do
   local on=D.db[k]~=false
   if k=="mini" then on=not D.db.minimap.hide
   elseif k=="locked" or k=="onlyBis" then on=D.db[k]==true end
   b:SetChecked(on)
  end
  scale:SetText("Größe   "..(D.db.scale or 100).." %   >")
 end
 p.checks=checks
 p:SetScript("OnShow",p.sync);p:sync()
 return p
end
function D.setup()
 local cfg=D.db.minimap
 if type(cfg)~="table" then cfg={};D.db.minimap=cfg end
 cfg.minimapPos=tonumber(cfg.minimapPos) or 325
 createMini()
 if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
  local canvas=CreateFrame("Frame")
  canvas:Hide()
  D.options(canvas)
  local category=Settings.RegisterCanvasLayoutCategory(canvas,name)
  Settings.RegisterAddOnCategory(category)
 end
end
