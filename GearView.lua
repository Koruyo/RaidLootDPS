local _,D=...
local function nameOf(id)
 if not id or id==0 then return "Leer" end
 local lookup=C_Item and C_Item.GetItemInfo or GetItemInfo
 local name=lookup and D.safe(lookup(id))
 return name or D.itemName(id)
end
local function paintItem(cell)
 local id=cell.previewID
 if not id then return end
 local icon=C_Item and C_Item.GetItemIconByID or GetItemIcon
 cell.icon:SetTexture(icon and icon(id) or 134400)
 cell.title:SetText(nameOf(id))
end
local function extra(cell,tt)
 D.pair(tt,D.roles[cell.role],D.slot[cell.slot])
 D.pair(tt,"Gegenstand",tostring(cell.previewID))
 D.pair(tt,"Verzauberung",cell.unknown and "Unbekannt" or cell.enchant>0 and ("ID "..cell.enchant) or "Keine")
 if cell.diff then D.pair(tt,"Angelegt",nameOf(cell.current))
 elseif cell.unknown then D.pair(tt,"Angelegt","Gleiche Item-ID")
 else D.pair(tt,"Angelegt","Identisch") end
 if cell.current and cell.current>0 and cell.diff then
  D.pair(tt,"Angelegte Verzauberung",cell.currentEnch>0 and ("ID "..cell.currentEnch) or "Keine")
 end
end
local function bind(b,set,j)
 local id=set and set.gear[j] or 0
 b.current=D.actualGear[j];b.currentEnch=D.actualEnch[j] or 0
 b.enchant=set and set.worn[j] or 0
 b.unknown=set and set.unknown and set.unknown[j]
 b.diff=set and (id~=b.current or not b.unknown and b.enchant~=b.currentEnch)
 local link=set and set.links and set.links[j]
 if not link and id>0 and b.enchant>0 then link="item:"..id..":"..b.enchant end
 local changed=id~=b.previewID
 D.bindItem(b,id>0 and id or nil,link)
 b.icon:SetShown(id>0)
 if id==0 then
  local two=j==16 and set and D.stats[set.gear[15]] and D.stats[set.gear[15]][2]==4
  b.title:SetText(two and "Zweihand" or set and "Leer / ignoriert" or "–")
 else
  paintItem(b)
  if changed and Item and Item.CreateFromItemID then
   local item=Item:CreateFromItemID(id)
   if item and item.IsItemDataCached and not item:IsItemDataCached() then
    item:ContinueOnItemLoad(function()if b.previewID==id then paintItem(b) end end)
   end
  end
 end
 if not set then b.stripe:SetColorTexture(.15,.23,.28,1)
 elseif b.diff then b.stripe:SetColorTexture(1,.66,.2,1)
 elseif b.unknown then b.stripe:SetColorTexture(.54,.65,.76,1)
 else b.stripe:SetColorTexture(.21,.85,.68,1) end
end
function D.gearView(f,label,button)
 local p=CreateFrame("Frame",nil,f)
 p:SetSize(662,550);p:SetPoint("TOPLEFT",194,-62)
 p.cols={}
 label(p,0,-6,76,"GameFontNormalSmall"):SetText("SLOT")
 for j=1,17 do
  local y=-72-(j-1)*25
  D.tint(p,0,y,662,24,.065,.114,.16,j%2==1 and 1 or .6)
  label(p,3,y-6,81,"GameFontHighlightSmall"):SetText(D.slot[j])
 end
 for i=1,3 do
  local role=i
  local x=86+(i-1)*192
  local col={}
  p.cols[i]=col
  label(p,x+2,-3,188,"GameFontNormal"):SetText("|T"..D.roleIcons[i]..":17|t  "..D.roles[i])
  col.pick=button(p,x,-23,188,"",function(self)
   local choices,ids={"Automatisch","Letztes getragenes Set"},{[2]=-1}
   local selected=D.db.setChoice[role]
   local idx=selected==-1 and 2 or 1
   for _,entry in ipairs(D.wowList)do
    choices[#choices+1]=entry.name;ids[#choices]=entry.id
    if entry.id==selected then idx=#choices end
   end
   f.menu:open(self,choices,idx,function(n)D.chooseSet(role,ids[n])end,192)
  end,24)
  col.status=label(p,x+3,-52,189,"GameFontHighlightSmall")
  for j=1,17 do
   local b=CreateFrame("Button",nil,p)
   b:SetPoint("TOPLEFT",x,-72-(j-1)*25);b:SetSize(190,24)
   b.role=role;b.slot=j
   b.stripe=D.tint(b,0,-1,3,22,.15,.23,.28,1)
   b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetSize(22,22);b.icon:SetPoint("TOPLEFT",6,-1)
   b.title=label(b,33,-6,154,"GameFontHighlightSmall")
   b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
   b.previewExtra=extra
   b:SetScript("OnEnter",D.showItem);b:SetScript("OnLeave",D.leaveItem);b:SetScript("OnHide",D.leaveItem)
   b:SetScript("OnClick",D.tryItem)
   col[j]=b
  end
 end
 p.prof=label(p,0,-505,660,"GameFontHighlightSmall")
 p.prof:SetText("|cff35d9adGleich|r   ·   |cffffb445Abweichend|r   ·   Grau = ungeklärt   ·   Vergleich mit angelegtem Gear")
 p.help=label(p,0,-527,662,"GameFontHighlightSmall")
 function p:draw()
  self.prof:SetText("Berufe · "..(D.skillLabel or "Unbekannt").."    |    Grau = ungeklärt")
  local problem,uncertain=false,false
  for i,col in ipairs(self.cols)do
   local set=D.wowPreview[i] or D.gearSets[i]
   local blocked=i==1 and set and D.healShield(set.gear)
   if blocked then
    set=D.gearSets[i]
    if set and D.healShield(set.gear) then set=nil end
   end
   local choice=D.db.setChoice[i]
   local name=set and set.name or D.gearLabel(i)
   local status
   if blocked then
    status="|cffffb445Schild-Set übersprungen|r";problem=true
   elseif set and set.incomplete then
    status="|cffffb445Für Sim unvollständig|r";problem=true
   elseif not set then status="Kein Set zugeordnet"
   else
    local different=0
    for j=1,17 do
     if set.gear[j]~=D.actualGear[j] or not (set.unknown and set.unknown[j]) and set.worn[j]~=D.actualEnch[j] then different=different+1 end
    end
    local mode=choice==nil and "Auto" or "Manuell"
    if set.hasUnknown then mode=mode.." |cffffb445?|r";uncertain=true end
    local state=D.simState(i)
    local color=state=="Sim" and "|cff65f5cb" or "|cffffce63"
    status=mode.." · "..(different==0 and "Gleich" or different.." anders").." · "..color..state.."|r"
   end
   if choice and choice~=-1 and not D.wowPreview[i] then status="WoW-Set nicht verfügbar" end
   col.pick:SetText((not set and "Set auswählen" or name).."  >")
   col.status:SetText(status)
   for j=1,17 do bind(col[j],set,j) end
  end
  self.help:SetText(problem and "Unvollständige WoW-Sets sind Vorschauen. Die Sim nutzt das letzte gültige Set oder Referenzwerte." or
   uncertain and "? = unbekannte Verzauberungen zählen als 0. Für genaue Werte das Set einmal anlegen." or
   "Auto beim Ausloggen   ·   Sofort starten und nach der Desktop-Meldung Ergebnisse laden")
 end
 return p
end
