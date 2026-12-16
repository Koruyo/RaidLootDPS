local _,D=...
local f,draw
local spec,section,page=26,1,1
local views={"BiS-Set","Einzeltausche","Statgewichte","Talente"}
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
  f.tabs[i]=D.button(f,16+(i-1)*182,-72,177,v,function()section=n;page=1;draw()end)
 end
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
   D.section(tt,D.raidSpecs[spec][1].."   ·   "..views[section])
   D.pair(tt,self.mid:GetText(),self.value:GetText())
   D.raidTip(tt,self.previewID)
  end
  b:SetScript("OnEnter",D.showItem);b:SetScript("OnLeave",D.leaveItem);b:SetScript("OnHide",D.leaveItem)
  b:SetScript("OnClick",function(self,button)
   if self.previewID and not D.tryItem(self,button) then f:Hide();D.openRaid(tostring(self.previewID)) end
  end)
  f.rows[i]=b
 end
 f.prev=D.button(f,16,-470,50,"<",function()page=page-1;draw()end)
 f.next=D.button(f,72,-470,50,">",function()page=page+1;draw()end)
 f.page=label(f,138,-477,124)
 f.note=label(f,16,-516,726,"GameFontHighlightSmall")
 f.copy=CreateFrame("EditBox",nil,f,"InputBoxTemplate");f.copy:SetSize(438,24);f.copy:SetPoint("TOPLEFT",280,-470);f.copy:SetAutoFocus(false)
 f.copy:SetScript("OnEditFocusGained",function(self) self:HighlightText()end)
 f:EnableMouseWheel(true);f:SetScript("OnMouseWheel",function(_,v)page=page+(v>0 and -1 or 1);draw()end)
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
draw=function()
 local r=D.researchProfile(spec)
 local state=D.nightState
 f.choose:SetText(D.raidSpecs[spec][1].."  >")
 f.status:SetText((state.stage or "Lokaler Nachtlauf ausstehend").."   ·   "..(state.done or 0).."/"..(state.total or 0).. "   ·   "..(D.skillLabel or "Stand beim Laden"))
 for i,b in ipairs(f.tabs)do if section==i then b:LockHighlight()else b:UnlockHighlight()end end
 local rows={}
 local function add(k,a,b,c)rows[#rows+1]={k,a,b,c}end
 local unit=r and units[r.kind]
 f.copy:SetShown(r~=nil and section==4)
 local note="Daten im lokalen Bericht unter Downloads. Mit /reload neue Ergebnisse laden."
 local header=spec==28 and "Heildruide · kein Heilmodell in WoWSims. Richtwerte unter Raid-Priorität." or "Für diese Rolle ist der Lauf noch offen."
 if r then
  header="Ausgangsset "..D.number(r.base).."   →   BiS "..D.number(r.value).." "..(r.kind=="tank" and "DTPS" or unit).."    ·    "..r.tested.." Sets    ·    "..r.talents.." Skillungen"
  if section==1 then
   for j,id in ipairs(r.goal)do if id>0 then
    add(id,D.itemName(id),D.slot[j],r.basegear[j]==id and "Behalten" or "BiS-Kandidat")
   end end
   note="Stärkstes getestetes Gesamtset. Strg + Klick zum Anprobieren. Einzeltausch separat bewertet."
  elseif section==2 then
   for _,v in ipairs(r.upgrades)do
    if spec<25 or spec>27 or D.skillAllowed(v[3]) then add(v[3],D.itemName(v[3]),D.slot[v[2]+1],(v[1]>0 and "|cff65f5cb+" or "|cffff9984")..D.number(v[1]).." "..unit.."|r") end
   end
   note="Je Tausch am Ausgangsset. Bei Tanks ist weniger erlittener Schaden positiv. Kleine Differenzen können streuen."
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
  if section==1 then
   for _,id in ipairs(D.druidGuide) do
    local m=D.nightItems[id]
    add(id,m[1],m[4],"Guide")
   end
  end
 elseif spec==26 and D.raidRecommendation() then
  local raid=D.raidRecommendation()
  header="Vorabvergleich mit deinem Zweihand-Set    ·    "..raid.count.." Talentvarianten"
  for _,e in ipairs(raid.ranked)do add(nil,split(e.code).."   ·   "..e.code,D.number(e.pct).."% Raidmittel",D.number(e.rows[1][1]).." DPS")end
  note="Persönliche Talente unter /rld skill. Die endgültigen Listen erscheinen nach dem Nachtlauf."
 end
 if r and r.legacy then header="Vor Hotfix · "..header end
 if r and spec>=25 and spec<=27 and D.nightSkills~=D.skillKey then
  note="Referenzlauf mit anderen Berufen. Unter Ausrüstung den aktuellen Vergleich laden."
 end
 f.summary:SetText(header);f.note:SetText(note)
 local pages=math.max(1,math.ceil(#rows/9))
 page=math.min(pages,math.max(1,page))
 f.prev:SetEnabled(page>1);f.next:SetEnabled(page<pages);f.page:SetText(page.." / "..pages)
 for i,b in ipairs(f.rows)do
  local a=rows[(page-1)*9+i]
  D.bindItem(b,a and a[1]);b:SetShown(a~=nil)
  if a then
   b.icon:SetShown(a[1]~=nil)
   if a[1] then local tex=C_Item and C_Item.GetItemIconByID or GetItemIcon;b.icon:SetTexture(tex and tex(a[1]) or 134400)end
   b.title:SetText(a[2]);b.mid:SetText(a[3]);b.value:SetText(a[4])
  end
 end
end
function D.openResearch(i)
 if not f then make()end
 if RaidLootDPSFrame then RaidLootDPSFrame:Hide()end
 if RaidLootDPSRaid then RaidLootDPSRaid:Hide()end
 spec=D.raidSpecs[i] and i or D.defaultResearchSpec();section=1;page=1;f:Show();draw()
end
