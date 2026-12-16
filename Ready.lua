local _,D=...
local bankOpen=false
local function count(id,bank)
 local fn=C_Item and C_Item.GetItemCount or GetItemCount
 if not fn then return end
 local ok,v=pcall(fn,id,bank)
 if ok and D.safe(v) and type(v)=="number" then return v end
end
local function bankCount(id,bags)
 local total=count(id,true)
 if total==nil or bags==nil then return end
 local n=math.max(0,total-bags)
 if bankOpen or n>0 then
  D.db.switchBank=D.db.switchBank or {}
  D.db.switchBank[id]=n>0 and n or nil
 end
 return n
end
-- Only mark a bank balance as known after reading it at the bank.
local materialIDs={}
for _,e in ipairs(D.enchants) do
 for id in pairs(e[5]) do materialIDs[id]=true end
end
local function materialCount(id)
 local bags=count(id,false)
 local total=count(id,true)
 local saved=D.db.enchantBank
 local bank,cached
 if bags and total and total>=bags and (bankOpen or total>bags) then
  bank=total-bags
  if bankOpen then
   if not saved then saved={};D.db.enchantBank=saved end
   saved[id]=bank
  end
 elseif not bankOpen and saved and saved[id]~=nil then
  bank=saved[id];cached=true
 end
 return {bags=bags,bank=bank,cached=cached}
end
function D.enchantStock(e,cache,prices)
 local costs,rest={},0
 local ids,missing,unknown,withdraw,cached={},0,false,false,false
 for id,need in pairs(e[5]) do
  ids[#ids+1]=id
  local m=cache[id] or materialCount(id)
  cache[id]=m
  if not m.bags then unknown=true
  elseif m.bags<need then
   withdraw=true
   if m.cached then cached=true end
   if not m.bank then unknown=true
   elseif m.bags+m.bank<need then
    local qty=need-m.bags-m.bank
    missing=missing+qty
    local price=D.auctionPrice(id,prices)
    costs[id]=price and price*qty
    if rest and costs[id] then rest=rest+costs[id] else rest=nil end
   end
  end
 end
 table.sort(ids)
 local state,label
 if #ids==0 then state,label="unknown","|cffb4c6ceKein Rezept"
 elseif missing>0 then state,label="missing","|cffff9075Es fehlen "..missing..(unknown and "+" or "").." Stk."
 elseif unknown then state,label="unknown","|cffb4c6ceBestand prüfen"
 elseif withdraw then state,label="bank","|cff76caffMit Bank bereit"
 else state,label="bags","|cff65f5cbMats bereit" end
 if unknown or #ids==0 then rest=nil end
 return {unknown=unknown,rest=rest,costs=costs,state=state,label=label..(cached and " *" or "").."|r",ids=ids,counts=cache}
end
function D.ownedCount(id)
 local bags=count(id,false)
 local bank=bankCount(id,bags)
 if bank==nil then return end
 if not bankOpen and bank==0 and D.db.switchBank then bank=D.db.switchBank[id] or 0 end
 return bags+bank
end
function D.location(id)
 for _,k in ipairs(D.actualGear or {})do if k==id then return "Angelegt" end end
 local bags=count(id,false)
 local bank=bankCount(id,bags)
 if bags and bags>0 then return "In der Tasche" end
 if bank and bank>0 then return "Bank" end
 if not bankOpen and D.db.switchBank and D.db.switchBank[id] then return "Bank (gespeichert)" end
end
function D.routeOwned(path)
 local bank=0
 for _,step in ipairs(path.items)do
  local place=D.location(step[2])
  if not place then return end
  if place:find("Bank") then bank=bank+1 end
 end
 return bank
end
local panel
local function make()
 local b=CreateFrame("Button","RaidLootDPSReady",UIParent,"BackdropTemplate")
 b:SetSize(474,108);b:SetPoint("TOP",0,-18);b:SetFrameStrata("FULLSCREEN_DIALOG")
 b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 b:SetBackdropColor(.025,.055,.083,.99);b:SetBackdropBorderColor(.3,.88,.66,1)
 local function label(y,font)
  local t=b:CreateFontString(nil,"OVERLAY",font)
  t:SetPoint("TOPLEFT",18,y);t:SetWidth(425);t:SetJustifyH("LEFT");t:SetWordWrap(false)
  return t
 end
 b.title=label(-13,"GameFontNormalLarge")
 b.status=label(-40,"GameFontHighlight")
 b.info=label(-63,"GameFontHighlight")
 label(-85,"GameFontHighlightSmall"):SetText("Klick öffnet den Wechselcheck mit den passenden Items.")
 b.close=CreateFrame("Button",nil,b,"UIPanelCloseButton");b.close:SetPoint("TOPRIGHT")
 b.close:SetScript("OnClick",function()b:Hide()end)
 b:SetScript("OnClick",function()
  if InCombatLockdown() then return end
  b:Hide();D.open(7)
  if b.index then RaidLootDPSFrame.switch:choose(b.index) end
 end)
 return b
end
local function ready()
 local best,data=D.wolfAdvice()
 local dir=D.direction()
 if not data or not D.spec then return end
 local chosen,index,bank
 if best==dir.target then return data.now,nil,0 end
 for i,r in ipairs(data.routes) do
  if r[dir.to]-r[dir.from]>3 and (not chosen or r[dir.to]>chosen[dir.to]+3) then
   local n=D.routeOwned(r)
   if n then chosen,index,bank=r,i,n end
  end
 end
 return chosen,index,bank
end
function D.refreshReady()
 if not D.db then return end
 local path,index,bank=ready()
 if not path or D.db.popup==false or D.db.readyPopup==false then
  if panel then panel:Hide() end
  if D.switchKey and D.switchResults[D.switchKey] then D.db.readyShown=nil end
  return
 end
 local dir=path.dir or D.direction()
 local signature=D.targetKey(path).."|"..dir.name..(index and "|ready" or "|worn")
 if InCombatLockdown() then return end
 if D.db.readyShown==signature and (not panel or not panel:IsShown()) then return end
 panel=panel or make()
 panel.index=index
 panel.title:SetText("|cff65f5cb"..(index and "Set bereit für " or dir.to=="wolf" and "Jetzt zurück zu " or "Jetzt wechseln auf ")..dir.name..(D.guardCheck and " mit Waffen der Geister|r" or " mit Geisterwolf|r"))
 panel.status:SetText((not index and "Bereits angelegt" or bank>0 and (bank.." auf der Bank   ·   Weg "..index) or "Alle Teile in den Taschen   ·   Weg "..index).."   ·   "..path.hit.." Hit")
 panel.info:SetText(D.delta(path[dir.to]-path[dir.from]).." gegenüber "..dir.other.." mit diesem Set   ·   "..D.labels[D.db.mode])
 D.db.readyShown=signature
 panel:Show()
end
local scan=0
function D.bankEvent(event)
 if event=="BANKFRAME_OPENED" then bankOpen=true end
 if event=="BANKFRAME_CLOSED" then bankOpen=false end
 scan=scan+1
 local n=scan
 C_Timer.After(.35,function()
  if n~=scan then return end
  if bankOpen then
   for id in pairs(materialIDs) do materialCount(id) end
   for id in pairs(D.loot)do bankCount(id,count(id,false)) end
   for id in pairs(D.farmBankItems or {})do D.ownedCount(id) end
   D.db.bankChecked=true
  end
  D.refreshReady()
  local f=RaidLootDPSFrame
  if f and f:IsShown() and (f.materialFilter:IsShown() or f.collecting or f.farming or f.ownership:IsShown()) then D.refreshWindow() end
  if RaidLootDPSFrame and RaidLootDPSFrame:IsShown() and RaidLootDPSFrame.switch:IsShown() then RaidLootDPSFrame.switch:draw() end
 end)
end
