local _,D=...
local function data(role)
 local set=D.gearSets and D.gearSets[role]
 if set and not set.hasUnknown and D.comboSkills==D.skillKey and D.sim(role) then
  return D.comboResults[D.simKey(role)]
 end
end
local function name(id)
 return C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id) or D.itemName(id)
end
local function allowed(p,role)
 for j=2,#p do
  local id=p[j]
  if not D.pvpAllowed(id) or role==1 and D.db.mailOnly and D.metaLight[id] then return false end
 end
 return true
end
-- Neutralise only the outgoing threshold. Other stats and incoming bonuses stay intact.
local function adjusted(r,role,now,j)
 local g=D.roleGear(role)
 if not now or not j or not g or D.inSet(r,role) or r.sources[role]=="Referenz" then return now end
 local old,new=D.stats[g[j]],D.stats[r.key]
 local sid=old and old[3]
 local bonus=D.setBonus[role][sid]
 if not bonus or not new or new[3]==sid then return now end
 local n=0
 for _,id in ipairs(g) do
  if D.stats[id] and D.stats[id][3]==sid then n=n+1 end
 end
 local loss=(bonus[n] or 0)-(bonus[n-1] or 0)
 if sid==2111 and n==2 then
  local hit=D.swapHit(role,j,r.key)
  if hit then loss=loss+hit end
 elseif loss==0 then return now end
 local result=data(role)
 local sim=result and result.restored[r.key]
 return sim or now+loss,n,not sim,sid,result and result.singles and result.singles[r.key] or now
end
function D.adjustDPS(r,role)
 local x=r.values[role]
 if not x or role==3 then return end
 local value,n,estimate,sid,now=adjusted(r,role,x[1],x[2])
 if n then
  r.setChanges=r.setChanges or {}
  r.setChanges[role]={value,n,estimate,sid,now}
  -- Never overwrite the raw swap in the simulation cache.
  r.values[role]={value,x[2]}
 end
end
function D.setImpact(r,role)
 r=D.forRole(r,role)
 local change=r.setChanges and r.setChanges[role]
 if change then return unpack(change) end
 local _,v,j=D.rating(r,role)
 if role==3 then return adjusted(r,role,v,j) end
 return v
end
function D.gainText(r,role,v)
 local change=r.setChanges and r.setChanges[role]
 return (change and change[3] and "≈ " or "")..D.metric(v,role)
end
function D.setTip(tt,r,role)
 local long,n,estimate,sid,now=D.setImpact(r,role)
 if not n then return end
 D.section(tt,("Setbonus entfällt · %d → %d Teile"):format(n,n-1))
 if sid==1679 and n==6 then tt:AddLine("−23 Zauberschaden und Heilung",1,.71,.52) end
 D.pair(tt,"Sofort",D.metric(now,role))
 D.pair(tt,"Ohne Setverlust"..(estimate and " (geschätzt)" or ""),D.metric(long,role))
 local result=data(role)
 if not result then return end
 for _,p in ipairs(result.groups) do
  if #p==3 and (p[2]==r.key or p[3]==r.key) and allowed(p,role) then
   local other=p[2]==r.key and p[3] or p[2]
   local single=D.sim(role)[other]
   if result.singles and result.singles[other] then single={result.singles[other]} end
   if not single or p[1]>single[1] then
    tt:AddLine("Zusammen mit "..name(other),.84,.91,1,true)
    D.pair(tt,"Beide zusammen",D.metric(p[1],role))
    if single then D.pair(tt,"Davon nach dem ersten Tausch",D.metric(p[1]-single[1],role)) end
    break
   end
  end
 end
 tt:AddLine("Weitere Kombinationen mit /rld setwechsel",.6,.81,.9)
end

-- 16/33/2, 180 s, 10,000 iterations per finalist. Keep the two boss types separate.
-- Columns are head, shoulders, chest, gloves, belt, legs and boots.
local benchmarks={
 {1119.76,278488,280956,278935,278496,278308,278414,280953,element=1126.44,tier=2},
 {1110.86,278488,280956,280955,278496,278308,278414,278274,element=1117.29,tier=2},
 {1095.49,280957,280956,280955,278496,278308,278934,280953,element=1109.11,tier=4},
 {1116.18,278488,280956,278935,280952,278308,280954,280953,element=1130.67,tier=4,theory=true},
 {1101.60,280957,280956,280955,280952,278308,278934,280953,element=1115.35,tier=5,theory=true},
}
local function isTier(id)
 return D.stats[id] and D.stats[id][3]==2110
end
function D.hasTierComparison(role)
 if role~=1 or D.db.mode~=1 then return false end
 local goal=D.bisSet()
 if not goal.single or goal.code~=D.metaCodes[6] then return false end
 for j,slot in ipairs({1,3,5,7,8,9,10}) do
  if goal.gear[slot]~=benchmarks[1][j+1] then return false end
 end
 return true
end
function D.tierTip(tt,id)
 if not isTier(id) then return end
 local worn=0
 for _,item in ipairs(D.roleGear(1) or {}) do if isTier(item) then worn=worn+1 end end
 D.section(tt,"T1 · Verstärker · "..worn.."/6 im Set")
 D.pair(tt,"2 Teile","+1 % Angriffs- und Zaubertempo")
 tt:AddLine("4 Teile   +24 Angriffskraft, weitere +36 gegen Elementare",.85,.9,1,true)
 D.pair(tt,"5 Teile","Sturmschlag · −0,5 s Abklingzeit")
 if not D.hasTierComparison(1) then return end
 local partner=id==280956 and 280953 or id==280953 and 280956
 if partner then tt:AddLine("BiS für 1 Ziel mit "..name(partner),.45,.95,.8,true) end
 if id==280952 or id==280954 or partner then
  tt:AddLine("Elementare · 4× T1 mit Schultern, Händen, Beinen und Füßen (+4,2 DPS gegenüber 2× T1). Hände und Beine unbestätigt.",1,.8,.42,true)
 end
 local res=data(1)
 if res and res.tier and (id==280955 or id==280956) and allowed(res.tier[1],1) then
  tt:AddLine("Wechsel mit deinem Gear · Schultern + Brust für 2× T1",.45,.95,.8,true)
  D.pair(tt,"Mit allen sieben Wechseln",D.metric(res.tier[1][1],1))
 end
 tt:AddLine("T1-Vergleich mit /rld t1",.6,.81,.9)
end

local panel
local function label(f,x,y,w,font)
 local t=f:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
 t:SetPoint("TOPLEFT",x,y);t:SetWidth(w);t:SetJustifyH("LEFT");t:SetWordWrap(false)
 return t
end
local function build()
 local f=CreateFrame("Frame","RaidLootDPSSetPlans",UIParent)
 f:SetSize(828,550);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG")
 f:SetMovable(true);f:EnableMouse(true);f:SetClampedToScreen(true);f:RegisterForDrag("LeftButton")
 f:SetScript("OnDragStart",f.StartMoving);f:SetScript("OnDragStop",f.StopMovingOrSizing)
 table.insert(UISpecialFrames,"RaidLootDPSSetPlans")
 D.tint(f,0,0,828,550,.024,.052,.086)
 f.title=label(f,18,-16,700,"GameFontNormalLarge")
 D.button(f,744,-10,68,"Zurück",function()f:Hide()end)
 f.tabs={};f.rows={}
 for size=2,7 do
  local count=size
  f.tabs[size]=D.button(f,18+(size-2)*66,-49,63,size.." Teile",function()
   f.count=count;f.page=1;f:update()
  end)
 end
 f.path=D.button(f,417,-49,121,"Reihenfolge",function()
  f.count=1;f.page=1;f:update()
 end)
 f.tier=D.button(f,542,-49,116,"T1-Wechsel",function()
  f.count=0;f.page=1;f:update()
 end)
 f.bis=D.button(f,662,-49,150,"T1-BiS vergleichen",function()
  f.count=-1;f.page=1;f:update()
 end)
 f.summary=label(f,238,-494,574,"GameFontHighlightSmall")
 f.legend=label(f,238,-512,578,"GameFontHighlightSmall")
 for i=1,7 do
  local y=-87-(i-1)*56
  D.tint(f,14,y,800,53,.037,.087,.13)
  local row={gain=label(f,708,y-19,104,"GameFontNormal")}
  row.gain:SetWordWrap(true)
  f.rows[i]=row
  row.badge=label(f,18,y-18,77,"GameFontNormalSmall")
  row.step=label(f,209,y-19,480)
  for j=1,7 do
   local x=20+(j-1)*112
   local b=CreateFrame("Button",nil,f)
   b:SetPoint("TOPLEFT",x,y-2);b:SetSize(168,49)
   b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetPoint("LEFT");b.icon:SetSize(32,32)
   b.title=label(b,38,-8,127,"GameFontHighlightSmall")
   b.sub=label(b,38,-26,127,"GameFontNormalSmall")
   b.previewExtra=function(self,tt)
    if D.loot[self.previewID] and D.loot[self.previewID].zone=="Theorie" then
     tt:AddLine("Token-Drop unbestätigt",1,.7,.35)
    end
    if self.benchmark then
     D.pair(tt,"1 Ziel",D.number(self.total).." DPS")
     D.pair(tt,"Elementar",D.number(self.benchmark).." DPS")
     tt:AddLine("Vollständiges Set · 16/33/2 · 10.000 Durchläufe",.6,.81,.9)
     if self.theory then tt:AddLine("Diese Variante enthält unbestätigte Token-Drops.",1,.7,.35) end
     return
    end
    local sim=D.sim(f.role)
    local v=sim and sim[self.previewID]
    if v then
     local g=D.roleGear(f.role)
     tt:AddLine("Ersetzt "..name(g[v[2]]),.85,.9,1,true)
     local res=data(f.role)
     D.pair(tt,"Sofort bei Einzeltausch",D.metric(res and res.singles and res.singles[self.previewID] or v[1],f.role))
    end
    D.pair(tt,f.count==1 and "Bis zu diesem Schritt" or "Gesamter Wechsel",D.metric(self.total,f.role))
    if self.iterations then tt:AddLine(self.iterations.." Durchläufe pro Variante",.65,.8,.9) end
   end
   b:SetScript("OnEnter",D.showItem);b:SetScript("OnLeave",D.leaveItem);b:SetScript("OnClick",D.tryItem)
   row[j]=b
  end
 end
 f.empty=label(f,38,-218,750)
 f.prev=D.button(f,18,-494,48,"<",function()f.page=f.page-1;f:update()end)
 f.pages=label(f,78,-501,90)
 f.next=D.button(f,166,-494,48,">",function()f.page=f.page+1;f:update()end)
 function f:update()
  local role=self.role
  local result=data(role)
  local list={}
  local extended=result and result.extended
  local path=extended and result.route
  local routeOK=path and (#path==6 or #path==7)
  for _,step in ipairs(path or {}) do
   if not allowed({0,step[1]},role) then routeOK=false end
  end
  local tier=result and result.tier
  local bis=D.hasTierComparison(role)
  if self.count==7 and not tier or self.count==0 and not tier or self.count==-1 and not bis or
     self.count>4 and not extended or self.count==1 and not routeOK then self.count=2;self.page=1 end
  self.path:SetShown(not not routeOK)
  if self.count==1 then self.path:LockHighlight() else self.path:UnlockHighlight() end
  self.tier:SetShown(not not tier);self.bis:SetShown(not not bis)
  if self.count==0 then self.tier:LockHighlight() else self.tier:UnlockHighlight() end
  if self.count==-1 then self.bis:LockHighlight() else self.bis:UnlockHighlight() end
  self.summary:SetText(self.count==-1 and "DPS oben für 1 Ziel, unten gegen Elementare · übrige Slots wie im BiS-Set" or "Gesamtgewinn zum Ausgangsset · gleiche Verzauberungen pro Slot")
  self.legend:SetText(self.count<=0 and "* Unbestätigte Token-Drops · T1-Teile in Türkis · Details per Maus" or "T1-Teile in Türkis · Strg + Klick zum Anprobieren")
  if self.count==1 then
   local pieces=0
   for i,step in ipairs(path) do
    if isTier(step[1]) then pieces=pieces+1 end
    list[i]={step[2],step[1],hit=step[3],pieces=pieces,gain=step[2]-(i>1 and path[i-1][2] or 0),iterations=10000}
   end
  else
   local rows=self.count==-1 and benchmarks or self.count==0 and tier or result and result.groups or {}
   for _,p in ipairs(rows) do
    if (self.count<=0 or #p==self.count+1) and allowed(p,role) then list[#list+1]=p end
   end
  end
  self.title:SetText(self.count==-1 and "T1 · 16/33/2 · Vollständiges BiS-Gear im Vergleich" or
   "Setwechsel · "..D.roles[role].." · "..D.setScenarioLabel(role).." · "..D.gearLabel(role))
  for j,b in pairs(self.tabs) do b:SetShown(j<=4 or j<=6 and not not extended or j==7 and not not tier);if j==self.count then b:LockHighlight() else b:UnlockHighlight() end end
  local pages=math.max(1,math.ceil(#list/7))
  self.page=math.max(1,math.min(self.page,pages))
  self.pages:SetText(self.page.." / "..pages.."  ·  "..#list)
  self.prev:SetEnabled(self.page>1);self.next:SetEnabled(self.page<pages)
  self.empty:SetText(#list>0 and "" or result and "Keine passenden positiven Wechsel in dieser Auswahl." or "Für dieses Gear und Profil liegt keine passende Setwechsel-Simulation vor.")
  for i,row in ipairs(self.rows) do
   local p=list[(self.page-1)*7+i]
   row.badge:SetText(p and p.tier and (p.tier.."× T1"..(p.theory and " *" or "")) or "")
   row.gain:SetText(p and (p.element and (D.number(p[1]).." DPS\n|cff74ddec"..D.number(p.element).." DPS|r") or D.metric(p[1],role)) or "")
   row.step:SetText(p and p.hit and ("Schritt "..i.."    ·    "..p.hit.." Hit    ·    "..D.metric(p.gain,role).." zum vorigen Schritt"..(p.pieces==2 and " · 2× T1 aktiv" or "")) or "")
   local offset=self.count<=0 and 74 or 0
   local width=math.floor((680-offset)/(self.count<=0 and 7 or math.max(4,self.count)))
   for j,b in ipairs(row) do
    local id=p and p[j+1]
    b.benchmark=p and p.element;b.theory=p and p.theory
    b.total=p and p[1]
    b.iterations=p and p.iterations
    if id then
     b:ClearAllPoints();b:SetPoint("TOPLEFT",20+offset+(j-1)*width,-89-(i-1)*56)
     b:SetWidth(width-2);b.title:SetWidth(width-42);b.sub:SetWidth(width-42)
    end
    D.bindItem(b,id);b:SetShown(id~=nil)
    if id then
     local icon=C_Item and C_Item.GetItemIconByID or GetItemIcon
     b.icon:SetTexture(icon and icon(id) or 134400)
     local compact=width<120
     local title=compact and D.stats[id] and D.slot[D.stats[id][1]] or name(id)
     local sub=D.location(id) or D.loot[id] and D.loot[id].boss or ("ID "..id)
     if D.loot[id] and D.loot[id].zone=="Theorie" then sub="|cffffa14aToken ?|r"
     elseif compact and isTier(id) then sub="T1" end
     b.title:SetText(isTier(id) and ("|cff65f5cb"..title.."|r") or title)
     b.sub:SetText(sub)
    end
   end
  end
 end
 return f
end
function D.refreshSetPlans()
 if panel and panel:IsShown() then panel:update() end
end
function D.openSets(role,view)
 panel=panel or build()
 if view==-1 and not D.hasTierComparison(role) then
  print("|cff44decaRaidLootDPS|r  Der T1-BiS-Vergleich benötigt das 16/33/2-Einzelzielprofil ohne einschränkende Filter.")
  return
 end
 panel.role=role;panel.count=view or 2;panel.page=1
 panel:update();panel:Show()
 if panel.Raise then panel:Raise() end
end
