local _,D=...
local queue={}
local frame
local function match(id)
 if D.db.popup==false or D.db.switchPopup==false then return end
 local best,data=D.wolfAdvice()
 if not data or not data.raw and best==D.direction().target then return end
 for i,path in ipairs(data.routes) do
  for _,step in ipairs(path.items) do
   local key=step[2]
   if id==key or D.tokens[id]==key then return i,key,path end
   for _,reward in ipairs(D.raidTokens[id] or {}) do
    if key==reward then return i,key,path end
   end
  end
 end
end

local function paint(b,id)
 local index,key,path=match(id)
 local aoe,mode=D.aoeDropKey(id)
 if not index and not aoe then return false end
 key=key or aoe
 b.drop=id
 local tex=C_Item and C_Item.GetItemIconByID or GetItemIcon
 b.icon:SetTexture(tex and tex(key) or 134400)
 local lookup=C_Item and C_Item.GetItemNameByID
 b.item:SetText((id~=key and "Token für " or "")..(lookup and lookup(key) or D.itemName(key)))
 b.aoe:SetShown(index~=nil and aoe~=nil)
 if index then
  local dir=path.dir or D.direction()
  b.title:SetText("Für den Wechsel auf "..dir.name.." aufheben")
  b.detail:SetText(("Weg %d   ·   %d Hit im Set   ·   %s gegenüber %s"):format(index,path.hit,D.delta(path[dir.to]-path[dir.from]),dir.other))
  b.hint:SetText("|cff65f5cbKlick öffnet den Wechselcheck|r")
  if aoe then b.aoe:SetText("Auch AoE · "..mode.." Ziele") end
 else
  b.title:SetText("Fürs AoE-Set aufheben  ·  "..mode.." Ziele")
  b.detail:SetText("Fehlendes Zusatzteil zum Einzelziel-Set")
  b.hint:SetText("|cff65f5cbKlick öffnet die AoE-Liste|r")
 end
 return true
end

local advance
local function create()
 local b=CreateFrame("Button","RaidLootDPSSwitchPopup",UIParent,"BackdropTemplate")
 b:SetSize(454,98);b:SetPoint("TOP",0,-135);b:SetFrameStrata("FULLSCREEN_DIALOG")
 b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 b:SetBackdropColor(.025,.055,.083,.98);b:SetBackdropBorderColor(.19,.62,.62,1)
 local function line(y,font)
  local t=b:CreateFontString(nil,"OVERLAY",font)
  t:SetPoint("TOPLEFT",70,y);t:SetWidth(350);t:SetJustifyH("LEFT");t:SetWordWrap(false)
  return t
 end
 b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetPoint("LEFT",12,0);b.icon:SetSize(46,46)
 b.title=line(-10,"GameFontNormal")
 b.item=line(-31,"GameFontHighlight")
 b.detail=line(-52,"GameFontHighlightSmall")
 b.hint=line(-74,"GameFontHighlightSmall")
 b.aoe=CreateFrame("Button",nil,b,"UIPanelButtonTemplate")
 b.aoe:SetPoint("TOPRIGHT",-10,-68);b.aoe:SetSize(150,24)
 b.aoe:SetScript("OnClick",function()
  if InCombatLockdown() then return end
  local key=D.aoeDropKey(b.drop)
  if key then D.openAoeItem(key) end
  advance()
 end)
 b.close=CreateFrame("Button",nil,b,"UIPanelCloseButton");b.close:SetPoint("TOPRIGHT")
 b.close:SetScript("OnClick",function()advance()end)
 b:SetScript("OnClick",function(self)
  if InCombatLockdown() then return end
  local index=match(self.drop)
  if index then D.open(7);RaidLootDPSFrame.switch:choose(index)
  else
   local key=D.aoeDropKey(self.drop)
   if key then D.openAoeItem(key) end
  end
  advance()
 end)
 b:SetScript("OnUpdate",function(self,dt)
  self.check=self.check-dt
  if self.check<=0 then
   self.check=.5
   if not paint(self,self.drop) then advance();return end
  end
  if not self:IsMouseOver() then self.remaining=self.remaining-dt end
  if self.remaining<=0 then advance() end
 end)
 return b
end

advance=function()
 if frame then frame:Hide() end
 if InCombatLockdown() then return end
 while #queue>0 do
  local id=table.remove(queue,1)
  frame=frame or create()
  if paint(frame,id) then
   frame.remaining=18;frame.check=.5
   frame:Show()
   return
  end
 end
end
function D.switchDrop(id)
 if id and (match(id) or D.aoeDropKey(id)) then
  if frame and frame:IsShown() and frame.drop==id then return end
  for _,v in ipairs(queue)do if v==id then return end end
  queue[#queue+1]=id
 end
 if #queue>0 and not InCombatLockdown() and (not frame or not frame:IsShown()) then advance() end
end
