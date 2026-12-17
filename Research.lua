local _,D=...
local f,draw
local spec,section,page=26,1,1
local views={"BiS-Set","Einzeltausche","Statgewichte","Talente","Schmuck"}
local source,globalOnly=1,false
local useOwn=true
local order=1
local orders={"Bester Tausch","Schmuck 1","Schmuck 2","Name A–Z"}
local units={tank="weniger DTPS",heal="Roh-HPS",dps="DPS"}
local function split(t)
 local totals={}
 for s in (t.."---"):gmatch("(%d*)%-") do
  local n=0
  for x in s:gmatch("%d")do n=n+tonumber(x) end
  totals[#totals+1]=n
  if #totals==3 then break end
 end
 return table.concat(totals,"/")
end
local function showPage()
 local rows=f.sortedRows or {}
 local pages=math.max(1,math.ceil(#rows/9))
 page=math.min(pages,math.max(1,page))
 f.prev:SetEnabled(page>1);f.next:SetEnabled(page<pages);f.page:SetText(page.." / "..pages)
 for i,b in ipairs(f.rows)do
  local a=rows[(page-1)*9+i]
  b.swapSlot=a and a.slot
  D.bindItem(b,a and a[1]);b:SetShown(a~=nil)
  if a then
   b.icon:SetShown(a[1]~=nil)
   if a[1] then local tex=C_Item and C_Item.GetItemIconByID or GetItemIcon;b.icon:SetTexture(tex and tex(a[1]) or 134400)end
   local mark,dim=D.rewardMark(a[1])
   b.title:SetText(mark..a[2]);b.mid:SetText(a[3]);b.value:SetText(a[4])
   if b.SetAlpha then b:SetAlpha(dim and .48 or 1) end
   if b.icon.SetDesaturated then b.icon:SetDesaturated(dim) end
  end
 end
end
local function make()
 f=CreateFrame("Frame","RaidLootDPSResearch",UIParent,"BackdropTemplate")
 f:SetSize(756,550);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG");f:SetClampedToScreen(true)
 f:SetMovable(true);f:EnableMouse(true);f:RegisterForDrag("LeftButton");f:SetScript("OnDragStart",f.StartMoving);f:SetScript("OnDragStop",f.StopMovingOrSizing)
 f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 f:SetBackdropColor(.025,.054,.083,.99);f:SetBackdropBorderColor(.19,.62,.62,.9)
 table.insert(UISpecialFrames,"RaidLootDPSResearch")
 local close=CreateFrame("Button",nil,f,"UIPanelCloseButton");close:SetPoint("TOPRIGHT")
 local function label(parent,x,y,w,font)
  local t=parent:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
  t:SetPoint("TOPLEFT",x,y);t:SetWidth(w);t:SetJustifyH("LEFT");t:SetWordWrap(false)
  return t
 end
 label(f,16,-14,212,"GameFontNormalLarge"):SetText("Raid-Simulationen")
 local names={}
 for i,a in ipairs(D.raidSpecs) do names[i]=a[1] end
 local menu=D.menu(f)
 f.menu=menu
 f:SetScript("OnHide",function() menu:Hide() end)
 f.choose=D.button(f,224,-8,277,"",function(self)
  menu:open(self,names,spec,function(i)spec=i;page=1;draw()end,278)
 end)
 D.button(f,510,-8,190,"Zur Raid-Priorität",function() f:Hide();D.openRaid()end)
 f.status=label(f,18,-48,720,"GameFontHighlightSmall")
 f.tabs={}
 for i,v in ipairs(views) do
  local n=i
  f.tabs[i]=D.button(f,16+(i-1)*146,-72,140,v,function()section=n;page=1;draw()end)
 end
 f.source=D.button(f,275,-470,207,"",function(self)
  menu:open(self,D.instanceNames,source,function(i)source=i;page=1;draw()end,207)
 end)
 f.globalOnly=D.button(f,491,-470,248,"",function(self)
  menu:open(self,{"Bestes getestetes Instanzset","Nur Teile des Gesamt-BiS"},globalOnly and 2 or 1,
   function(i)globalOnly=i==2;page=1;draw()end,248)
 end)
 f.switchSet=D.button(f,275,-470,145,"",function()useOwn=not useOwn;page=1;draw()end)
 f.order=D.button(f,425,-470,145,"",function(self)
  menu:open(self,orders,order,function(i)order=i;page=1;draw()end,160)
 end)
 f.find=CreateFrame("EditBox",nil,f,"InputBoxTemplate")
 f.find:SetPoint("TOPLEFT",584,-472);f.find:SetSize(150,24);f.find:SetAutoFocus(false)
 f.find:SetScript("OnEscapePressed",function(self) self:SetText("");self:ClearFocus() end)
 f.find:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
 f.find:SetScript("OnTextChanged",function() if section==5 then page=1;draw() end end)
 f.findLabel=label(f,590,-478,142,"GameFontHighlightSmall")
 f.findLabel:SetText("Name, ID oder Quelle")
 f.summary=label(f,18,-112,720,"GameFontNormal")
 f.rows={}
 for i=1,9 do
  local b=CreateFrame("Button",nil,f)
  b:SetSize(722,34);b:SetPoint("TOPLEFT",17,-139-(i-1)*36)
  local bg=b:CreateTexture(nil,"BACKGROUND");bg:SetAllPoints();bg:SetColorTexture(.05,.13,.18,i%2==1 and .85 or .45)
  b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetSize(29,29);b.icon:SetPoint("LEFT",3,0)
  b.title=label(b,42,-10,328);b.mid=label(b,375,-10,166);b.value=label(b,545,-10,165);b.value:SetJustifyH("RIGHT")
  b.previewExtra=function(self,tt)
   if not self.previewID then return end
   if section==1 and source>1 and spec~=28 then
    local item=D.raidItems[self.previewID]
    D.section(tt,D.instanceNames[source].." · "..D.raidSpecs[spec][1].." · "..D.referenceScenario(spec))
    D.pair(tt,self.mid:GetText(),item and item[3] or "Quelle offen")
    tt:AddLine(D.resultBis(spec,self.previewID) and "Auch im Gesamt-BiS" or "Empfehlung für das Instanzset",1,.86,.54)
   elseif section==5 and spec~=28 then
    local item=D.trinketItems[self.previewID]
    D.section(tt,D.raidSpecs[spec][1].." · "..f.scenario)
    if item[2]~="Quest" then D.pair(tt,item[2],item[3]) end
    if f.personalRole then
     local g=D.roleGear(f.personalRole)
     local slot=self.swapSlot
     if g and slot then D.pair(tt,"Ersetzt "..D.slot[slot],D.itemName(g[slot])) end
     D.pair(tt,"Persönlicher Tausch",self.value:GetText())
    else
     D.pair(tt,"Statt Schmuck 1",self.mid:GetText())
     D.pair(tt,"Statt Schmuck 2",self.value:GetText())
    end
    tt:AddLine("Spezialeffekte sind je nach Item nur teilweise simuliert.",.9,.75,.44,true)
   else
    D.section(tt,D.raidSpecs[spec][1].."   ·   "..views[section].." · "..D.referenceScenario(spec))
    D.pair(tt,self.mid:GetText(),self.value:GetText())
   end
   D.rewardTip(tt,self.previewID)
   D.raidTip(tt,self.previewID)
  end
  b:SetScript("OnEnter",D.showItem);b:SetScript("OnLeave",D.leaveItem);b:SetScript("OnHide",D.leaveItem)
  b:SetScript("OnClick",function(self,button)
   if self.previewID and not D.tryItem(self,button) then f:Hide();D.openRaid(tostring(self.previewID)) end
  end)
  f.rows[i]=b
 end
 f.prev=D.button(f,16,-470,50,"<",function()page=page-1;showPage()end)
 f.next=D.button(f,72,-470,50,">",function()page=page+1;showPage()end)
 f.page=label(f,138,-477,124)
 f.note=label(f,16,-516,726,"GameFontHighlightSmall")
 f.copy=CreateFrame("EditBox",nil,f,"InputBoxTemplate");f.copy:SetSize(438,24);f.copy:SetPoint("TOPLEFT",280,-470);f.copy:SetAutoFocus(false)
 f.copy:SetScript("OnEditFocusGained",function(self) self:HighlightText()end)
 f:EnableMouseWheel(true);f:SetScript("OnMouseWheel",function(_,v)page=page+(v>0 and -1 or 1);showPage()end)
end
function D.researchProfile(i)
 local data=D.nightSpecs[i]
 if not data or i<25 or i>27 then return data end
 if not D.skillSetAllowed(data.goal) then
  if i~=26 then return end
  local result={}
  for k,v in pairs(data) do result[k]=v end
  for k,v in pairs(D.withoutEngineering) do result[k]=v end
  return result
 end
 return data
end
function D.refreshResearch()
 if f and f:IsShown() then draw() end
end
local function trinketRows(rows,unit)
 local data=D.trinketComparisons(spec)
 local sim,role=D.personalTrinkets(spec)
 f.switchSet:SetShown(sim~=nil)
 f.switchSet:SetText(useOwn and "Zur Referenz" or "Zu meinem Set")
 if not useOwn then sim,role=nil,nil end
 f.personalRole=role
 f.scenario=role and D.setScenarioLabel(role) or D.referenceScenario(spec)
 f.order:SetText(orders[order].."  >")
 if not data and not sim then return "Kein passender Schmuckvergleich","Für dieses Profil liegt kein passender Simulationslauf vor." end
 local query=(f.find:GetText() or ""):lower()
 local function formatted(value)
  if not value then return "–" end
  return (value>0 and "|cff65f5cb+" or value<0 and "|cffff9984" or "|cffadbacb")..D.number(value).." "..unit.."|r"
 end
 for id,meta in pairs(D.trinketItems) do
  local a,b,slot
  if sim then
   local v=sim[id]
   if v and v[2]==13 then a,slot=v[1],13 elseif v and v[2]==14 then b,slot=v[1],14 end
  elseif data[id] then a,b=data[id][1],data[id][2] end
  if (a or b) and (spec<25 or D.skillAllowed(id)) then
   local name=C_Item and C_Item.GetItemNameByID and D.safe(C_Item.GetItemNameByID(id)) or meta[1]
   if (id.." "..name.." "..table.concat(meta," ")):lower():find(query,1,true) then
    local best=math.max(a or -math.huge,b or -math.huge)
    local score=best
    if order==2 then score=a elseif order==3 then score=b end
    local _,dim=D.rewardMark(id)
    local prefix=D.resultBis(spec,id) and "|cffffd66bBiS-Ref.|r  " or ""
    rows[#rows+1]={id,prefix..name,slot and ("Ersetzt "..D.slot[slot]) or "1   "..formatted(a),
     slot and formatted(best) or "2   "..formatted(b),dim=dim,score=score or -math.huge,name=name,slot=slot}
   end
  end
 end
 table.sort(rows,function(a,b)
  if order~=4 and a.score~=b.score then return a.score>b.score end
  if a.dim~=b.dim then return not a.dim end
  if a.name~=b.name then return a.name<b.name end
  return a[1]<b[1]
 end)
 if #rows==0 then return "Keine Treffer","Suche mit Esc löschen oder einen anderen Namen eingeben." end
 local title=(role and "Mein Set" or "Referenz").." · "..f.scenario.." · "..#rows.." Schmuckstücke"
 local note=role and "Bester Tausch mit deinem gespeicherten Set. BiS-Ref. bezieht sich auf das Referenzset."
  or "1 und 2 bezeichnen den ersetzten Platz. Strich = kein Vergleich. Spezialeffekte teils unvollständig."
 return title..(role and "   ·   Bester Einzeltausch" or "   ·   Statt Schmuck 1 / 2"),note
end
local function instanceRows(rows,r)
 local zone=D.instanceZones[source]
 local set=D.instanceSet(spec,zone)
 if not globalOnly and not set then
  return "Kein passendes Instanzset","Wähle „Nur Teile des Gesamt-BiS“ oder „Alle Quellen“."
 end
 for j,id in ipairs(globalOnly and r.goal or set.gear) do
  local it=D.raidItems[id]
  if id>0 and it and it[2]==zone then
   local name=it[1]
   if D.resultBis(spec,id) then name="|cffffd66bBiS|r  "..name end
   rows[#rows+1]={id,name,D.slot[j],it[3]~="" and it[3] or "Quelle offen"}
  end
 end
 local header=D.instanceNames[source].." · "..D.referenceScenario(spec).." · "..#rows.." Teile"
 if globalOnly then
  return header.." · Gesamt-BiS","Nur die Teile des besten Gesamtsets, die in dieser Instanz erhältlich sind."
 end
 local metric=r.kind=="tank" and "DTPS" or units[r.kind]
 return header.." · "..split(r.code).." · "..D.number(set.value).." "..metric.." · "..set.tested.." Sets",
  "Referenzprofil. Offene Plätze bleiben im Ausgangsset. Gold = auch im Gesamt-BiS. Wert fürs ganze Set."
end
draw=function()
 local r=D.researchProfile(spec)
 local state=D.nightState
 f.choose:SetText(D.raidSpecs[spec][1].."  >")
 f.status:SetText((state.stage or "Lokaler Nachtlauf ausstehend").."   ·   "..(state.done or 0).."/"..(state.total or 0).. "   ·   "..(D.skillLabel or "Stand beim Laden"))
 for i,b in ipairs(f.tabs)do if section==i then b:LockHighlight()else b:UnlockHighlight()end end
 local rows={}
 local function add(k,a,b,c)rows[#rows+1]={k,a,b,c}end
 local unit=r and units[r.kind]
 f.source:SetShown(section==1 and r~=nil)
 f.source:SetText(D.instanceNames[source].."  >")
 f.globalOnly:SetShown(section==1 and source>1 and r~=nil)
 f.globalOnly:SetText((globalOnly and "Nur Teile des Gesamt-BiS" or "Bestes getestetes Instanzset").."  >")
 f.copy:SetShown(r~=nil and section==4)
 f.switchSet:Hide()
 f.order:SetShown(section==5 and r~=nil)
 f.find:SetShown(section==5 and r~=nil)
 f.findLabel:SetShown(section==5 and r~=nil and (f.find:GetText() or "")=="")
 local note="Daten im lokalen Bericht unter Downloads. Mit /reload neue Ergebnisse laden."
 local header=spec==28 and "Heildruide · kein Heilmodell in WoWSims. Richtwerte unter Raid-Priorität." or "Für diese Rolle ist der Lauf noch offen."
 if r then
  header=D.referenceScenario(spec).."   ·   Start "..D.number(r.base).."   →   BiS "..D.number(r.value).." "..(r.kind=="tank" and "DTPS" or unit).."    ·    "..r.tested.." Sets    ·    "..r.talents.." Skillungen"
  if r.single then header="Einzelziel · BiS 16/33/2 · 1.119 DPS (3 min) · 1.101 DPS (5 min) · 866 Skillungen" end
  if section==5 then header,note=trinketRows(rows,unit)
  elseif section==1 and source>1 then header,note=instanceRows(rows,r)
  elseif section==1 then
   for j,id in ipairs(r.goal)do if id>0 then
    add(id,D.itemName(id),D.slot[j],r.basegear[j]==id and "Behalten" or "BiS · "..D.referenceScenario(spec))
   end end
   note="Stärkstes getestetes Gesamtset. Strg + Klick zum Anprobieren. Einzeltausch separat bewertet."
  elseif section==2 then
   for _,v in ipairs(r.upgrades)do
    if spec<25 or spec>27 or D.skillAllowed(v[3]) then
     add(v[3],D.itemName(v[3]),D.slot[v[2]+1],(v[1]>0 and "|cff65f5cb+" or "|cffff9984")..D.number(v[1]).." "..unit.."|r")
     rows[#rows].gain=v[1]
    end
   end
   table.sort(rows,function(a,b)
    if a.gain==b.gain then return a[1]<b[1] end
    return a.gain>b.gain
   end)
   for i,row in ipairs(rows)do row[2]=i..".  "..row[2] end
   note="Tausch am Ausgangsset. Für beide Schmuckplätze und weitere Items öffne „Schmuck“. Bei Tanks zählt weniger Schaden."
  elseif section==3 then
   for k,v in pairs(r.weights)do add(nil,k,v,r.endweights[k]) end
   table.sort(rows,function(a,b)return a[3]>b[3]end)
   for _,a in ipairs(rows)do a[3]=("%.3f"):format(a[3]);a[4]=("%.3f"):format(a[4])end
   header="Gewinn je Punkt ("..unit..")                         Ausgangsset                    BiS-Set"
   note="Gemessen mit +10 Punkten, bei Rüstung +100. Treffergrenzen und Ausrüstung verändern die Werte."
  else
   add(nil,"Ausgangsset",split(r.code),D.number(r.base))
   add(nil,"BiS-Set",split(r.best),D.number(r.value))
   f.copy:SetText(r.best)
   note="Talentcode des BiS-Sets unten markieren und kopieren. Ein Ziel bzw. vier Heilziele, 180 Sekunden."
  end
 elseif spec==28 and D.druidGuide and #D.druidGuide>0 then
  header="Wiederherstellung · Guide-Empfehlungen ohne Heilungssimulation"
  note="Quelle wowtbc.gg · Alternativen je Slot. Keine gemessenen HPS oder BiS-Popups."
  if section==5 then header="Heildruide · kein simulierter Schmuckvergleich" end
  if section==1 or section==5 then
   for _,id in ipairs(D.druidGuide) do
    local m=D.nightItems[id]
    if section==1 or m[5]==12 then add(id,m[1],m[4],"Guide") end
   end
  end
 elseif spec==26 and D.raidRecommendation() then
  local raid=D.raidRecommendation()
  header="Vorabvergleich mit deinem Zweihand-Set    ·    "..raid.count.." Talentvarianten"
  for _,e in ipairs(raid.ranked)do add(nil,split(e.code).."   ·   "..e.code,D.number(e.pct).."% Raidmittel",D.number(e.rows[1][1]).." DPS")end
  note="Persönliche Talente unter /rld skill. Die endgültigen Listen erscheinen nach dem Nachtlauf."
 end
 if r and r.legacy then header="Vor Hotfix · "..header end
 if section~=5 and not (section==1 and source>1) and r and spec>=25 and spec<=27 and D.nightSkills~=D.skillKey then
  note="Referenzlauf mit anderen Berufen. Unter Ausrüstung den aktuellen Vergleich laden."
 end
 f.summary:SetText(header);f.note:SetText(note)
 f.sortedRows=rows
 showPage()
end
function D.openResearch(i,view,zone)
 source=zone or 1;globalOnly=false
 if not f then make()end
 if RaidLootDPSFrame then RaidLootDPSFrame:Hide()end
 if RaidLootDPSRaid then RaidLootDPSRaid:Hide()end
 spec=D.raidSpecs[i] and i or D.defaultResearchSpec();section=view or 1;page=1;f.find:SetText("");f:Show();draw()
end
