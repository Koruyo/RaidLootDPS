local _,D=...
local short={tank="weniger DTPS",heal="Roh-HPS",dps="DPS",model="Modell-HPS"}
local function line(x)
 local spec=D.raidSpecs[x[1]]
 local f=spec[2]=="tank" and "−" or "+"
 return spec[1].."    "..(x[4]==0 and "~" or "").."+"..D.number(x[3]).."%   ("..f..D.number(x[2]).." "..(spec[2]=="tank" and "DTPS" or short[spec[2]])..")"..(x[5]==1 and " ¹" or "")
end
local function rank(id)
 local all,model={},nil
 for _,k in ipairs(D.raidTokens[id] or {id})do
  local it=D.raidItems[k]
  if it then
   for _,x in ipairs(it[5]) do
    if D.raidSpecs[x[1]][2]=="model" then
     if not model or x[3]>model[3] then model=x end
    elseif not all[x[1]] or all[x[1]][3]<x[3] then all[x[1]]=x end
   end
  end
 end
 local rows={}
 for _,x in pairs(all)do rows[#rows+1]=x end
 table.sort(rows,function(a,b) if a[3]==b[3] then return a[1]<b[1] end return a[3]>b[3] end)
 return rows,model
end
D.raidRank=rank
function D.raidTip(tt,id,full)
 if not D.raidItems[id] and not D.raidTokens[id] then return end
 if not full and D.db.priority==false then return end
 if IsInRaid() and next(D.members.roster) then D.members.watch(id) end
 local rows,model=rank(id)
 local bis=D.resultLabels(id)
 if bis then
  D.section(tt,"BiS · simulierte Gesamtsets")
  tt:AddLine(bis,1,.84,.42,true)
 end
 local item=D.raidItems[id]
 if item then
  local zone=item[2]
  local labels={}
  for _,spec in ipairs(D.classProfiles()) do
   local set=D.instanceSet(spec,zone)
   if set then
    for _,k in ipairs(set.gear) do
     if k==id then labels[#labels+1]=D.raidSpecs[spec][1]:match("· (.*)") or D.raidSpecs[spec][1];break end
    end
   end
  end
  if #labels>0 then D.pair(tt,(zone=="Barrow" and "Barrow Deeps" or zone).." · Instanzset",table.concat(labels,", ")) end
 end
 if #rows==0 and not model and not full then return end
 D.section(tt,"BiS-Referenzsets · Gewinn je Specc")
 local limit=full and 5 or 3
 local uncertain,alt=false,false
 for n=1,math.min(limit,#rows) do
  local x=rows[n]
  D.pair(tt,n..".  "..D.resultName(x[1])..(x[5]==1 and " ¹" or ""),(x[4]==0 and "~" or "").."+"..D.number(x[3]).."%")
  if full and x[6] then tt:AddLine("    statt "..D.itemName(x[6]),.72,.81,.9,true) end
  uncertain=uncertain or x[4]==0;alt=alt or x[5]==1
 end
 if #rows==0 then tt:AddLine("Kein bestätigter Vergleich ab 0,3 %.",.8,.85,.9) end
 if model then D.pair(tt,D.raidSpecs[model[1]][1].." (Modell)","+"..D.number(model[3]).."%") end
 if alt or uncertain then tt:AddLine((alt and "¹ Einhand + Nebenhand   " or "")..(uncertain and "~ unsicher" or ""),.72,.81,.9,true) end
 if #rows>0 then tt:AddLine("Tausch im BiS-Set · für BiS-Teile gegen das Startitem im selben Slot.",.72,.81,.9,true) end
 if #rows>limit then
  local more={}
  for n=limit+1,#rows do more[#more+1]=D.resultName(rows[n][1]) end
  tt:AddLine("Weitere Upgrades · "..table.concat(more,", "),.65,.82,.88,true)
 end
end
local frame,offset,which
local live=false
local function order()return D.db.raidSort or 1 end
local function label(f,x,y,w,font)
 local t=f:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
 t:SetPoint("TOPLEFT",x,y);t:SetWidth(w);t:SetJustifyH("LEFT");t:SetWordWrap(false)
 return t
end
local btn=D.button
local previous
local function draw(paging)
 local q=frame.search:GetText():lower()
 local id=D.linkID(q)
 local token=id and D.raidTokens[id]
 local choices,best={},{}
 local n=order()
 local personal
 local snapshot=paging==true and frame.sortedList
 if snapshot and snapshot.query==q and snapshot.order==n and snapshot.spec==which then
  choices,personal=snapshot.rows,snapshot.personal
 else
  local function objective(x)
   if n==2 or n==3 or n>=12 then
    local kind=n==15 and "tank" or n>=13 and "heal" or "dps"
    return D.raidSpecs[x[1]][2]==kind and x[2] or -math.huge
   end
   return x[3]
  end
  for k,it in pairs(D.raidItems)do
   local match=id==k or not id and (it[1].." "..it[2].." "..it[3].." "..it[4]):lower():find(q,1,true)
   if token then for _,key in ipairs(token)do if key==k then match=true end end end
   if match then
    local seen={}
    for _,x in ipairs(it[5])do
     if which==0 and D.raidSpecs[x[1]][2]~="model" or which==x[1] then
      seen[x[1]]=true
      if id then choices[#choices+1]={k,x}
      elseif not best[k] or objective(best[k][2])<objective(x) then best[k]={k,x} end
     end
    end
    for i=1,27 do
     if (which==0 or which==i) and not seen[i] and D.resultBis(i,k) then
      local row={k,{i,0,0,1,0},nil,bisOnly=true}
      if id then choices[#choices+1]=row elseif not best[k] then best[k]=row end
     end
    end
   end
  end
  for _,v in pairs(best)do choices[#choices+1]=v end
  table.sort(choices,function(a,b)
   if a[2][3]~=b[2][3] then return a[2][3]>b[2][3] end
   if a[1]~=b[1] then return a[1]<b[1] end
   return a[2][1]<b[2][1]
  end)
  personal=id and live and which==0 and next(D.members.roster) and IsInRaid()
  if personal then
   D.members.watch(id)
   choices={}
   for _,v in ipairs(D.members.rank(id))do
    choices[#choices+1]={v.key,{v.p.talents.spec,v.value or 0,v.gain,1},v}
   end
  end
  choices=D.sortRows(choices,n,1,true)
  frame.sortedList={query=q,order=n,spec=which,rows=choices,personal=personal}
 end
 frame.gainHeader:SetText("DPS-Gewinn "..(n==2 and "↓" or n==3 and "↑" or "↕"))
 frame.order:SetText(D.sortChoices(8,1)[n].."  >")
 frame.spec:SetText((which==0 and "Alle Speccs" or D.raidSpecs[which][1]).."  >")
 frame.back:SetShown(previous~=nil)
 frame.research:SetShown(previous==nil)
 frame.empty:SetShown(#choices==0)
 frame.empty:SetText(personal and "Keine positiven Spielervergleiche. Prüfe den Raidscan oder die Referenzsets." or "Keine Treffer. Prüfe die Suche und die Specc-Auswahl.")
 frame.playerButton:SetShown(id~=nil and next(D.members.roster)~=nil)
 frame.playerButton:SetText(personal and "Referenzsets" or "Raidspieler")
 local pages=math.max(1,math.ceil(#choices/9))
 offset=math.min(math.max(1,offset),pages)
 frame.desc:SetText((personal and "Dein Raid" or which==0 and (id and "BiS-Referenzsets" or "Bester Specc je Item") or D.raidSpecs[which][1]).."   ·   "..#choices.." Treffer   ·   Seite "..offset.." / "..pages)
 frame.prev:SetEnabled(offset>1);frame.next:SetEnabled(offset<pages)
 for i,b in ipairs(frame.rows)do
  local v=choices[(offset-1)*9+i];b:SetShown(v~=nil)
  if v then
   local it=D.raidItems[v[1]]
   b.key=v[1];D.bindItem(b,b.key);b.title:SetText((n==2 or n==3) and (((offset-1)*9+i)..".  "..it[1]) or it[1]);b.out:SetText(v[3] and D.raidSpecs[v[2][1]][1] or D.resultName(v[2][1]))
   b.gain:SetText((v[2][4]==0 and "~" or "").."+"..D.number(v[2][3]).."%")
   b.unit:SetText(line(v[2]):match("%(([^()]*)%)") or "")
   b.sub:SetText(it[4].."   ·   "..it[2].."   ·   "..it[3])
   if not v[3] and D.resultBis(v[2][1],v[1]) then
    b.out:SetText("|cffffd66bBiS|r · "..D.resultName(v[2][1]))
    if v.bisOnly then b.gain:SetText("BiS");b.unit:SetText(D.referenceScenario(v[2][1])) end
   end
   if not v[3] and v[2][6] then
    b.sub:SetText("Statt "..D.itemName(v[2][6]).." · "..it[2])
   end
   if v[3] then
    local member=v[3]
    b.title:SetText(((offset-1)*9+i)..". "..member.p.name)
    if not member.value then b.unit:SetText("Schätzung") end
    b.sub:SetText(it[1].." · "..member.p.talents.points..(member.p.gear.lfl and " · LFL" or " · Inspect"))
   end
   if (n==2 or n==3) and not v.bisOnly and D.raidSpecs[v[2][1]][2]=="dps" and (not v[3] or v[3].value) then
    b.gain:SetText(D.delta(v[2][2]))
    b.unit:SetText("+"..D.number(v[2][3]).."%")
   end
   if v.sortText then b.sub:SetText(v.sortText.."   ·   "..it[3])end
   if not v[3] and D.resultBis(v[2][1],v[1]) then
    b.sub:SetText(D.referenceScenario(v[2][1]).." · "..b.sub:GetText())
   end
   b.icon:SetTexture(C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(v[1]) or 134400)
  end
 end
end
local function make()
 local f=CreateFrame("Frame","RaidLootDPSRaid",UIParent,"BackdropTemplate");frame=f
 f:SetSize(756,552);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG")
 f:SetClampedToScreen(true);f:SetMovable(true);f:EnableMouse(true);f:RegisterForDrag("LeftButton")
 f:SetScript("OnDragStart",f.StartMoving);f:SetScript("OnDragStop",f.StopMovingOrSizing)
 f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 f:SetBackdropColor(.025,.054,.083,.99);f:SetBackdropBorderColor(.19,.62,.62,.9)
 table.insert(UISpecialFrames,"RaidLootDPSRaid")
 local close=CreateFrame("Button",nil,f,"UIPanelCloseButton");close:SetPoint("TOPRIGHT")
 label(f,16,-14,160,"GameFontNormalLarge"):SetText("Raid-Priorität")
 f.gainHeader=btn(f,183,-8,150,"",function()
  D.db.raidSort=order()==2 and 3 or 2;offset=1;draw()
 end)
 f.home=btn(f,540,-8,165,"Meine Beute",D.returnToLoot)
 f.home:SetShown(select(2,UnitClass("player"))=="SHAMAN")
 label(f,16,-49,150,"GameFontHighlightSmall"):SetText("Item, ID oder Boss")
 f.search=CreateFrame("EditBox",nil,f,"InputBoxTemplate");f.search:SetSize(228,24);f.search:SetPoint("TOPLEFT",138,-42);f.search:SetAutoFocus(false)
 f.search:SetScript("OnEnterPressed",function(self) self:ClearFocus();offset=1;draw() end)
 f.search:SetScript("OnTextChanged",function(_,user)if user then previous=nil;offset=1;draw() end end)
 f.search:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
 local menu=D.menu(f)
 f.sortMenu=menu
 f.order=btn(f,340,-8,194,"",function(self)
  menu:open(self,D.sortChoices(8,1),order(),function(i)D.db.raidSort=i;offset=1;draw()end,210)
 end)
 local items={"Alle Speccs"}
 for _,v in ipairs(D.raidSpecs)do items[#items+1]=v[1]end
 f.spec=btn(f,382,-41,224,"",function(self)menu:open(self,items,which+1,function(i)which=i-1;offset=1;draw()end,231)end)
 btn(f,613,-41,125,"Zurücksetzen",function()D.openRaid()end)
 f.research=btn(f,424,-71,150,"Simulationen",function()f:Hide();D.openResearch(which~=0 and which or D.defaultResearchSpec())end)
 f.back=btn(f,424,-71,150,"Zur Ergebnisliste",function()
  frame.search:SetText(previous.q);offset=previous.offset;which=previous.which;previous=nil;draw()
 end)
 f:SetScript("OnHide",function()menu:Hide();f.search:ClearFocus()end)
 f.empty=label(f,42,-264,670)
 f.playerButton=btn(f,580,-70,158,"Referenzsets",function() live=not live;which=0;offset=1;draw() end)
 f.desc=label(f,18,-77,398,"GameFontNormal")
 f.rows={}
 for i=1,9 do
  local b=CreateFrame("Button",nil,f);f.rows[i]=b
  b:SetSize(724,39);b:SetPoint("TOPLEFT",16,-99-(i-1)*42)
  local bg=b:CreateTexture(nil,"BACKGROUND");bg:SetAllPoints();bg:SetColorTexture(.05,.13,.18,i%2==1 and .85 or .45)
  b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetSize(31,31);b.icon:SetPoint("LEFT",4,0)
  b.title=label(b,42,-4,280);b.sub=label(b,42,-22,374,"GameFontHighlightSmall")
  b.out=label(b,390,-11,204)
  b.gain=label(b,602,-4,112,"GameFontNormal");b.gain:SetJustifyH("RIGHT")
  b.unit=label(b,597,-21,117,"GameFontHighlightSmall");b.unit:SetJustifyH("RIGHT")
  b.previewExtra=function(self,tt)
   local it=D.raidItems[self.key]
   tt:AddLine(it[2].." • "..it[3],.8,.85,.9,true)
   D.raidTip(tt,self.key,true)
  end
  b:SetScript("OnEnter",D.showItem)
  b:SetScript("OnLeave",D.leaveItem)
  b:SetScript("OnHide",D.leaveItem)
  b:SetScript("OnClick",function(self,button)
   if not D.tryItem(self,button) and not D.linkID(f.search:GetText()) then
    local saved={q=f.search:GetText(),offset=offset,which=which}
    D.openRaid(tostring(self.key));previous=saved;f.back:Show()
   end
  end)
 end
 f.prev=btn(f,15,-483,43,"<",function()offset=offset-1;draw(true)end)
 f.next=btn(f,60,-483,43,">",function()offset=offset+1;draw(true)end)
 f:EnableMouseWheel(true);f:SetScript("OnMouseWheel",function(_,v)offset=offset+(v>0 and -1 or 1);draw(true)end)
 label(f,117,-489,620,"GameFontHighlightSmall"):SetText("Strg + Klick zum Anprobieren   ·   Klick zum Vergleichen   ·   ~ unsicher   ·   Heal = Rohheilung")
 f:SetScript("OnUpdate",function(self,dt)
  self.elapsed=(self.elapsed or 0)+dt
  if self.elapsed>3 then self.elapsed=0;self.status:SetText(D.members.status());if D.linkID(self.search:GetText())then draw()end end
 end)
 f.status=label(f,16,-518,550,"GameFontHighlightSmall")
 btn(f,580,-511,158,"Raidscan",function() D.members.command("");f.status:SetText(D.members.status()) end)
end
function D.openRaid(query,reference)
 if reference then live=false end
 if query then D.members.watch(D.linkID(query)) end
 if not frame then make() end
 previous=nil;offset,which=1,0
 if RaidLootDPSFrame then RaidLootDPSFrame:Hide() end
 if not query then frame.search:ClearFocus() end
 frame.status:SetText(D.members.status());frame.search:SetText(query or "");frame:Show();draw()
end
