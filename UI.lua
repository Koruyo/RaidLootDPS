local _,D=...
local role,filter=1,1
local filters={"Alle","BiS","Upgrade","Prüfen","Ignorieren","Brauchbar","Für eine Rolle brauchbar"}
local function say(s) print("|cff44decaRaidLootDPS|r  "..s) end
local function onShaman() return select(2,UnitClass("player"))=="SHAMAN" end
local function lookup(id)
 local fn=C_Item and C_Item.GetItemInfo or GetItemInfo
 if fn then
  local n,l=fn(id)
  return D.safe(n),D.safe(l)
 end
end
local function icon(id)
 local fn=C_Item and C_Item.GetItemIconByID or GetItemIcon
 return fn and fn(id) or 134400
end
local function talentInfo()
 return D.spec==D.guardFree and "19/32/0 Wolf + Waffen" or D.spec==D.guardBuild and "16/32/3 Wolf" or D.spec==D.freeBuild and "19/32/0 Wolf" or D.spec==D.wolf and "17/31/3 Wolf" or D.spec==D.talents and "12/36/3" or D.spec==D.optimized and "17/31/3" or "andere / unbekannt"
end
local function leader()
 if not IsInRaid() then return end
 for i=1,GetNumGroupMembers() do
  local u="raid"..i
  if UnitIsGroupLeader(u) and not UnitIsUnit(u,"player") then
   return D.safe(GetUnitName(u,true))
  end
 end
end
local function chat(r,whisper,link)
 local _,l=lookup(r.id)
 local body=D.message(r,link or l,role)
 if not body then say("Für diesen Eintrag gibt es keinen DPS-Vergleich.");return end
 local who=whisper and leader()
 if whisper and not who then say("Kein anderer Raidlead gefunden. Klicke auf den Eintrag zum Kopieren.");return end
 if not IsInRaid() then say("Du bist in keinem Raid. Klicke auf den Eintrag zum Kopieren.");return end
 local open=ChatFrameUtil and ChatFrameUtil.OpenChat or ChatFrame_OpenChat
 local prefix=whisper and ("/w "..who.." ") or "/raid "
 if #prefix+#body>254 then body=D.message(r,nil,role) end
 if #prefix+#body>254 then say("Entwurf zu lang. Klicke auf die Zeile und kürze den Text.");return end
 if open then open(prefix..body,DEFAULT_CHAT_FRAME) else say(body) end
end
local function label(f,x,y,w,font)
 local l=f:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
 l:SetPoint("TOPLEFT",x,y);l:SetWidth(w);l:SetJustifyH("LEFT");l:SetWordWrap(false)
 return l
end
local button=D.button
local function box(f,x,y,w)
 local e=CreateFrame("EditBox",nil,f,"InputBoxTemplate")
 e:SetSize(w,22);e:SetPoint("TOPLEFT",x,y);e:SetAutoFocus(false)
 e:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
 return e
end
local function fill(f,alpha)
 local t=f:CreateTexture(nil,"BACKGROUND")
 t:SetAllPoints();t:SetColorTexture(.04,.105,.15,alpha);return t
end
local function info(tt,r)
 D.rewardTip(tt,r.key)
 if not D.skillAllowed(r.key) then
  tt:AddLine("RaidLootDPS · Ingenieurskunst 230 erforderlich",1,.77,.3)
  return
 end
 local first=role or 1
 local selected=D.forRole(r,first)
 D.section(tt,"Deine Bewertung   ·   "..D.setScenarioLabel(first,selected.mode))
 local function result(i)
  local item=D.forRole(r,i)
  local _,value,_,tag=D.rating(item,i)
  local delta=value and D.gainText(item,i,value) or D.inSet(item,i) and "Im Set" or "keine Sim"
  if value and value<0 then delta="|cffff9785"..delta.."|r" end
  D.pair(tt,"|T"..D.roleIcons[i]..":15|t "..D.roles[i]..(i~=first and " · "..D.setScenarioLabel(i,item.mode) or "").."   "..tag,delta.."  ·  "..(item.setChanges and item.setChanges[i] and "ohne Setverlust" or D.gearLabel(i)))
  if item.key~=item.id then tt:AddLine("    "..item.item.name,.78,.85,.93,true) end
 end
 result(first)
 local rank=D.pvpRank(selected.key)
 if rank then
  D.farmTip(tt,selected.key)
  D.pair(tt,D.pvpRequirement(selected.key),D.pvpAllowed(selected.key) and "Für BiS zugelassen" or "Für BiS ausgeschlossen")
 end
 local source=selected.sources[first] or "Keine Daten"
 if first==1 then source=D.profileName().."  ·  "..source end
 D.pair(tt,source,first==1 and selected.hit and ((selected.hit<D.hitCap and "|cffff9785" or "|cff66ddbc")..selected.hit.."/"..D.hitCap.." Hit|r") or "")
 if first~=1 and D.rating(selected,first)=="BiS" then
  local goal=D.casterGoal(first)
  D.pair(tt,"Komplettes BiS-Set",D.casterPower(first,goal.power))
  for j,id in ipairs(goal.gear) do
   local ench=D.casterEnchants[goal.ench[j]]
   if id==selected.key and ench then D.pair(tt,"Verzauberung",ench) end
  end
  tt:AddLine("Der Einzeltausch wird separat bewertet. Das Set enthält auch die empfohlenen Talente.",.86,.8,.58,true)
 end
 if first==1 and selected.bis then
  local goal=D.bisSet()
  if goal.mana then
   D.pair(tt,"13/35/3 · "..D.labels[selected.mode],D.number(goal.dps).." / "..D.number(goal.long).." DPS (3 / 5 min)")
  end
  if goal.single then
   D.pair(tt,"Einzelziel · "..(goal.code==D.guardBuild and "16/32/3" or "16/33/2"),D.number(goal.dps).." DPS · 3 min")
   if selected.key==260205 then tt:AddLine("Alternative mit Herz von Wyrmthalak: Dunkelmond-Karte: Maelstrom (unter 1 DPS Abstand im Mittel bei 16/32/3).",.8,.85,.9,true) end
  end
  D.pair(tt,"Vollständiges BiS-Set",goal.hit.."/"..(goal.cap or D.hitCap).." Hit")
 end
 if first==1 then
  D.tierTip(tt,selected.key)
  if not D.weaponTip(tt,selected.key) then D.aoeTip(tt,selected.key) end
  local best,data=D.wolfAdvice()
  if data and (data.raw or best~=D.direction().target) then
   for n,path in ipairs(data.routes) do
    for _,step in ipairs(path.items)do
     if step[2]==selected.key then
      D.pair(tt,(path.dir or D.direction()).name.."   ·   Weg "..n.." mit "..#path.items.." Items",path.hit.." Hit")
     end
    end
   end
  end
 end
 local _,_,slot=D.rating(selected,first)
 local selectedGear=D.roleGear(first)
 if slot and selectedGear and selected.sources[first]~="Referenz" and not D.inSet(selected,first) then
  D.pair(tt,"Vergleich · "..D.gearLabel(first),"statt "..D.itemName(selectedGear[slot]))
  D.setTip(tt,selected,first)
 elseif slot and selected.sources[first]=="Referenz" then
  tt:AddLine("Vergleich mit dem Referenzset",.72,.8,.89,true)
 end
 if selected.item.zone=="Theorie" then tt:AddLine("Token-Drop unbestätigt",1,.65,.35) end
 D.section(tt,"Andere Rollen")
 for i=1,3 do if i~=first then result(i) end end
 local other={}
 for i=1,3 do if i~=first then
  local t=D.forRole(r,i)
  other[#other+1]=({"Enh","Ele","Heal"})[i].."  "..(t.sources[i] or "–")
 end end
 tt:AddLine(table.concat(other,"    ·    "),.7,.8,.88,true)
end
local function attach()
 local function post(tt,data)
  if D.ownsPreview(tt) or D.db.tips==false or tt~=GameTooltip and tt~=ItemRefTooltip then return end
  local id=data and D.safe(data.id)
  if not id and tt.GetItem then local _,l=tt:GetItem();id=D.linkID(l) end
  if id and onShaman() and (D.loot[id] or D.tokens[id]) then info(tt,D.compare(id)) end
  if id then
   if not onShaman() or not (D.loot[id] or D.tokens[id]) then D.rewardTip(tt,id) end
   D.raidTip(tt,id)
  end
 end
 if TooltipDataProcessor and Enum and Enum.TooltipDataType then
  TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item,function(tt,data) pcall(post,tt,data) end)
 else
  for _,tt in ipairs({GameTooltip,ItemRefTooltip}) do
   if tt and tt.HookScript then pcall(tt.HookScript,tt,"OnTooltipSetItem",function(t) pcall(post,t) end) end
  end
 end
end
local win,refresh
local tab,page,sort,slotIdx=1,1,1,1
local slots={0,1,2,3,4,5,6,7,9,10,15}
local sorts={"DPS / Gold","DPS absteigend","Preis aufsteigend","Preis absteigend","DPS aufsteigend","Name A–Z","Slot","Restkosten ↑","Restkosten ↓"}
local function order()
 local n=D.db.sortBy and D.db.sortBy[tab]
 if role~=3 and tab~=8 and (n==13 or n==14) then return n-11 end
 return D.sortChoices(tab,tab==7 and 1 or role)[n] and n or 1
end
local names={"Drops","BiS","Katalog","Enchants","Talente","Optionen","Wechselcheck","Bosse","AoE-Set","PvP-Farm","Ausrüstung"}
local bisView=1
local materialMode=1
local materialModes={"Alle Bestände","Nur Taschen","Inkl. Bank","Mats fehlen"}
local function matchesStock(stock)
 return materialMode==1 or stock.state=="bags" and materialMode<=3
  or materialMode==3 and stock.state=="bank" or materialMode==4 and stock.state=="missing"
end
local function gold(copper)
 if not copper then return "Preis fehlt" end
 if copper==0 then return "0 G" end
 if copper<100 then return copper.." K" end
 return (("%.2f G"):format(copper/10000):gsub("%.",","))
end
local function enchantMark(e)
 local slot,id=e[1],e[2]
 local set=D.gearSets and D.gearSets[1]
 local saved=set and (set.gear[slot] or 0)>0 and not (set.unknown and set.unknown[slot]) and set.worn[slot]==id
 if D.actualGear and (D.actualGear[slot] or 0)>0 and D.actualEnch[slot]==id then
  return "|TInterface\\RaidFrame\\ReadyCheck-Ready:16|t |cff69f59b"..e[3].."|r","|cff69f59bAktiv|r",
   saved and "Aktuell angelegt und im Verstärker-Set" or "Aktuell angelegt"
 elseif saved then
  return "|cff76caff"..e[3].."|r","|cff76caffEnh-Set|r","Im gespeicherten Verstärker-Set"
 end
 return e[3],""
end
local function materialTip(tt,e,stock)
 D.section(tt,"Material für 1×   ·   "..stock.label)
 local cached,unknown=false,false
 for _,id in ipairs(stock.ids) do
  local m,need=stock.counts[id],e[5][id]
  local left=m.bags and math.max(0,need-m.bags)
  local status
  if not left then status="Bestand unbekannt"
  elseif left==0 then status="|cff65f5cbBereit|r"
  elseif not m.bank then status="|cffffd372"..left.." offen · Bank prüfen|r"
  elseif left<=m.bank then status="|cff76caff"..left.." abholen|r"
  else status="|cffff9075"..(left-m.bank).." fehlen|r · "..gold(stock.costs[id]) end
  local name=lookup(id) or ("Item "..id)
  D.pair(tt,"|T"..icon(id)..":16|t "..name.." × "..need,
   "Tasche "..(m.bags or "?").."   Bank "..(m.bank or "?")..(m.cached and "*" or "").."   "..status)
  if m.cached then cached=true end
  if not left or left>0 and not m.bank then unknown=true end
 end
 D.pair(tt,"Restkosten · Auctionator",unknown and "Bestand prüfen" or gold(stock.rest))
 if cached then tt:AddLine("* Letzter gespeicherter Bankbestand.",.65,.8,1) end
 if unknown then tt:AddLine("Öffne die Bank, um fehlende Bestände zu prüfen.",1,.83,.49) end
 tt:AddLine(" ")
end
local bisOnly=true
local bisSort=7
local function resetEdit()
 win.input:SetText("");win.input:ClearFocus();win.edit=nil;win.selection=nil
end
local function setScenario(n)
 role=1;D.db.role=1;D.db.mode=n;D.prepare();D.refreshReady()
end
local function pickTab(n,manual,caster,meta)
 win.raidProfile=nil;win.metaPick=meta;win.byBoss=false
 win.casterRole=caster
 win.personal=false
 win.showProgress=false
 win.advising=n==5 and not manual
 if n==10 then role=1;D.readPvP() elseif tab==10 then role=D.roles[D.db.role] and D.db.role or 1 end
 if n==9 then setScenario(({[2]=2,[3]=3,[5]=5})[D.db.aoeMode] or 3) end
 tab,page,filter=n,1,1
 win.menu:Hide();win.search:ClearFocus();win.search:SetText("")
 resetEdit();refresh()
end
local function reloadSets(start)
 if InCombatLockdown() then say("Bitte außerhalb des Kampfes neu laden.");return end
 local reload=ReloadUI or C_UI and C_UI.Reload
 if not reload then say("Bitte die Oberfläche mit /reload neu laden.");return end
 D.refreshGear()
 if start and D.db.autoSim==false then say("Aktiviere Auto-Sim lokal in den Optionen.");return end
 if start and not D.db.rldRequest then say("Kein vollständiges Set für WoWSims verfügbar.");return end
 D.db.rldReturn=start and "start" or "load"
 reload()
end
local function syncButton(f,x,w,name,start)
 local b=button(f,x,-13,w,name,function()reloadSets(start)end)
 local enter=b.GetScript and b:GetScript("OnEnter")
 local leave=b.GetScript and b:GetScript("OnLeave")
 b:SetScript("OnEnter",function(self)
  if enter then enter(self) end
  GameTooltip:SetOwner(self,"ANCHOR_BOTTOM")
  GameTooltip:AddLine(name)
  GameTooltip:AddLine(start and "Lädt die Oberfläche neu und überträgt alle vollständigen Sets. Unveränderte Ergebnisse werden wiederverwendet." or "Erst nach der Desktop-Meldung klicken. Lädt die Oberfläche neu und liest die fertigen Ergebnisse ein.",.85,.9,1,true)
  GameTooltip:Show()
 end)
 b:SetScript("OnLeave",function(self)if leave then leave(self) end;GameTooltip:Hide()end)
 return b
end
local function make()
 local f=CreateFrame("Frame","RaidLootDPSFrame",UIParent,"BackdropTemplate")
 win=f;f:SetSize(884,626);f:SetPoint("CENTER",0,10);f:SetFrameStrata("DIALOG")
 f:SetClampedToScreen(true);f:SetMovable(true);f:EnableMouse(true);f:RegisterForDrag("LeftButton")
 D.layout(f)
 f:SetScript("OnDragStart",function(self) if not D.db.locked then self:StartMoving() end end);f:SetScript("OnDragStop",D.savePosition)
 f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 f:SetBackdropColor(.025,.054,.083,.98);f:SetBackdropBorderColor(.19,.62,.62,.9)
 table.insert(UISpecialFrames,"RaidLootDPSFrame")
 D.tint(f,1,-1,171,624,.038,.085,.124)
 D.tint(f,172,-1,1,624,.1,.23,.27)
 D.tint(f,194,-53,662,1,.1,.23,.27)
 label(f,16,-19,150,"GameFontNormalLarge"):SetText("|cff43dec5RaidLoot|rDPS")
 label(f,18,-61,140,"GameFontNormalSmall"):SetText("BEUTE")
 label(f,18,-359,140,"GameFontNormalSmall"):SetText("CHARAKTER")

 f.status=label(f,18,-581,144,"GameFontHighlightSmall")
 f.status:SetWordWrap(true)
 f.heading=label(f,194,-19,220,"GameFontNormalLarge")
 local close=CreateFrame("Button",nil,f,"UIPanelCloseButton");close:SetPoint("TOPRIGHT",-1,-1)
 f.menu=D.menu(f)
 local function dropdown(x,y,w,items,current,apply)
  return button(f,x,y,w,"",function(self)
   f.menu:open(self,items,current(),function(i)resetEdit();apply(i);page=1;refresh()end,math.max(w,180))
  end)
 end
 f.profile=dropdown(501,-13,195,{"Automatisch","12/36/3","17/31/3","17/31/3 Wolf","19/32/0 ohne Fokus","16/32/3 Wolf + Waffen","19/32/0 Wolf + Waffen","17/32/2 · Allround","17/33/1 · Wolf","17/34/0 · Wolf","16/33/2 · Balance","13/35/3 · Mana"},function()return D.db.profile or 1 end,function(i) D.db.profile=i;D.prepare();D.refreshReady() end)
 f.casterMenus={}
 for r=2,3 do
  local index=r
  local entries,labels=D.casterModes[r],{}
  for i,m in ipairs(entries) do labels[i]=D.casterLabel(r,m) end
  f.casterMenus[r]=dropdown(679,-13,171,labels,function()
   for i,m in ipairs(entries) do if m==D.casterMode(index) then return i end end
  end,function(i)
   D.db[index==2 and "eleMode" or "healMode"]=entries[i]
   D.prepare()
  end)
 end
 local modes={}
 for i,v in ipairs(D.modes)do modes[i]=D.labels[v]end
 f.mode=dropdown(702,-13,148,modes,function()for i,v in ipairs(D.modes)do if v==D.db.mode then return i end end end,function(i)D.db.mode=D.modes[i];D.prepare();D.refreshReady()end)
 local function setOrder(i)
  D.db.sortBy=D.db.sortBy or {};D.db.sortBy[tab]=i
  page=1;resetEdit();refresh()
 end
 f.order=button(f,315,-13,178,"",function(self)
  local choices=D.sortChoices(tab,tab==7 and 1 or role)
  local action
  if tab==1 or tab==2 or tab==3 or tab==9 then action=#choices+1;choices[action]="Setwechsel anzeigen" end
  local tier
  if tab==2 and role==1 and D.hasTierComparison(1) then tier=#choices+1;choices[tier]="T1-BiS vergleichen" end
  f.menu:open(self,choices,order(),function(i)
   if i==tier then D.openSets(1,-1) elseif i==action then D.openSets(role) else setOrder(i) end
  end,212)
 end)
 local function gainOrder()
  if tab==10 then return (D.db.farmSort or 1)==1 and 2 or D.db.farmSort==2 and 3 or 1 end
  if tab==4 then return bisOnly and bisSort or sort end
  if tab==3 and order()==1 then return 2 end
  return order()
 end
 f.gainHeader=button(f,716,-166,140,"",function()
  if tab==10 then D.db.farmSort=(D.db.farmSort or 1)==1 and 2 or 1;page=1;resetEdit();refresh();return end
  if tab==4 then
   local n=gainOrder()==2 and 5 or 2
   if bisOnly then bisSort=n else sort=n end
   page=1;resetEdit();refresh()
  elseif tab~=8 and (gainOrder()==13 or gainOrder()==14) then setOrder(gainOrder()==13 and 14 or 13)
  else setOrder(gainOrder()==2 and 3 or 2) end
 end,24)
 function f:gainLabel(show)
  self.gainHeader:SetShown(show)
  if not show then return end
  local ench=tab==4
  local n=gainOrder()
  self.gainHeader:ClearAllPoints()
  self.gainHeader:SetPoint("TOPLEFT",ench and 548 or 716,-166)
  local metric=not ench and role==3 and "HPS" or "DPS"
  local arrow=n==2 and " ↓" or n==(ench and 5 or 3) and " ↑" or " ↕"
  if tab~=8 and (n==13 or n==14) then
   self.gainHeader:SetText("|cffffd27aLangfristig "..metric..(n==13 and " ↓" or " ↑").."|r");return
  end
  self.gainHeader:SetText("|cffffd27a"..metric.."-Gewinn"..arrow.."|r")
 end
 f.armor=dropdown(629,-68,227,{"Alle Rüstungen","Nur schwere Rüstung"},function()return D.db.mailOnly and 2 or 1 end,function(n)D.db.mailOnly=n==2 end)
 f.farmFilter=dropdown(194,-68,202,D.farmFilters,function()return D.db.farmFilter or 1 end,function(n)D.db.farmFilter=n end)
 f.farmSource=dropdown(402,-68,218,D.farmSources,function()return D.db.farmSource or 1 end,function(n)D.db.farmSource=n end)
 f.farmOrder=dropdown(626,-68,230,D.farmSorts,function()return D.db.farmSort or 1 end,function(n)D.db.farmSort=n end)
 f.farmHelp=label(f,194,-137,662,"GameFontHighlightSmall")
 local elapsed=0
 f:SetScript("OnUpdate",function(_,dt)
  if not f.farming then return end
  elapsed=elapsed+dt
  if elapsed>=60 then elapsed=0;D.readPvP();refresh() end
 end)
 f.tabs={}
 local y={82,162,122,418,456,532,494,202,242,282,380}
 for i,t in ipairs(names) do
  local n=i
  f.tabs[i]=button(f,10,-y[i],152,t,function() pickTab(n,false,n==5 and role>1 and role or nil) end,36,true)
 end
 f.raidList=button(f,10,-320,152,"Raid-Priorität",function() D.openRaid() end,36,true)
 f.sort=dropdown(545,-68,148,sorts,function()return bisOnly and bisSort or sort end,function(i)if bisOnly then bisSort=i else sort=i end end)
 local slotNames={}
 for i,k in ipairs(slots)do slotNames[i]=D.slot[k] or "Alle Slots" end
 f.slot=dropdown(702,-68,154,slotNames,function()return slotIdx end,function(i)slotIdx=i end)
 f.bis=button(f,194,-68,108,"BiS pro Slot",function()bisOnly=true;page=1;resetEdit();refresh()end)
 f.list=button(f,307,-68,63,"Liste",function()bisOnly=false;page=1;resetEdit();refresh()end)
 f.materialFilter=dropdown(375,-68,164,materialModes,function()return materialMode end,function(i)materialMode=i end)
 f.note=label(f,194,-111,662,"GameFontHighlightSmall")
 f.roles={}
 for i,name in ipairs(D.roles) do
  local n=i
  f.roles[i]=button(f,194+(i-1)*142,-68,136,"|T"..D.roleIcons[i]..":15|t "..name,function()
   role=n;D.db.role=role;page=1;resetEdit();refresh()
  end)
 end
 f.filter=dropdown(629,-68,227,filters,function()return filter end,function(i)filter=i end)
 f.searchLabel=label(f,195,-108,135,"GameFontHighlightSmall")
 f.searchLabel:SetText("Item, ID oder Boss")
 f.search=box(f,332,-102,467)
 f.search:SetScript("OnTextChanged",function(_,user)if user then page=1;resetEdit();refresh()end end)
 f.search:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
 f.clear=button(f,812,-101,44,"X",function()f.search:SetText("");f.search:ClearFocus();page=1;resetEdit();refresh()end)
 f.bosses=D.bossPanel(f,label,button,function(n)setScenario(n);pickTab(2)end)
 local limits={"PvP aus","Nur rangfreie PvP-Items"}
 for rank=1,14 do limits[#limits+1]="PvP bis Rang "..rank end
 table.insert(limits,1,"Auto · Rang und Ruf")
 f.pvp=dropdown(692,-132,164,limits,function()return D.pvpAuto() and 1 or D.pvpLimit()+3 end,function(i)
  if i==1 then D.db.pvpLimit=nil else D.db.pvpLimit=i-3 end
  D.readPvP()
  D.refreshReady()
 end)
 f.pvp:SetScript("OnEnter",function(self)
  local tt=GameTooltip
  tt:SetOwner(self,"ANCHOR_RIGHT")
  tt:AddLine("PvP in BiS-Listen",1,.81,.39)
  D.pvpDetails(tt)
  tt:AddLine("Gilt auch für AoE-Teile und neue Wechselitems. Dein angelegtes Gear bleibt im Vergleich.",.8,.87,.96,true)
  tt:Show()
 end)
 f.pvp:SetScript("OnLeave",function()GameTooltip:Hide()end)
 f.metaSkill=button(f,526,-132,160,"Talente anzeigen",function()
  pickTab(5,false,nil,D.metaProfile() or 1)
 end)
 f.metaMenu=dropdown(436,-526,237,{"17/32/2 · Allround","17/33/1 · Wolf","17/34/0 · Wolf","16/33/2 · Balance","13/35/3 · Mana","Meine Empfehlung"},function()return f.metaPick==7 and 5 or f.metaPick==6 and 4 or f.metaPick or 6 end,function(i)
  f.metaPick=i==5 and 7 or i==4 and 6 or i<4 and i or nil
 end)
 f.casterSkill=button(f,194,-132,204,"Set und Talente",function()pickTab(5,false,role)end)
 f.bossLink=button(f,194,-132,160,"Boss-Empfehlungen",function()pickTab(8)end)
 f.aoeLink=button(f,360,-132,160,"",function()
  D.db.aoeMode=D.db.mode>=2 and D.db.mode or 3
  pickTab(9)
 end)
 local function weightsTip(self)
  local tt=GameTooltip
  local w=D.guardStats()
  tt:SetOwner(self,"ANCHOR_RIGHT")
  tt:AddLine((D.freeGuardActive() and "19/32/0" or "16/32/3").."   ·   "..D.labels[D.db.mode],1,.81,.39)
  tt:AddLine("DPS je Punkt auf dem Startgear   ·   2.400 Durchläufe",.75,.85,.96)
  local rows={}
  for k,label in pairs({[0]="Stärke",[1]="Beweglichkeit",[3]="Intelligenz",[5]="Zauberschaden",[7]="Feuerschaden",[10]="Naturschaden",[14]="Angriffskraft",[17]=D.freeGuardActive() and "Hit von 50 bis 80" or "Hit von 40 bis 50",[18]="Kritwertung",[19]="Tempowertung",[20]="Rüstungsdurchschlag",[21]="Waffenkundewertung",[117]=D.freeGuardActive() and "Hit von 80 bis 90" or "Hit von 50 bis 60"}) do
   rows[#rows+1]={label,w[k]}
  end
  table.sort(rows,function(a,b)return a[2]>b[2]end)
  for _,row in ipairs(rows)do D.pair(tt,row[1],(("%.2f"):format(row[2]):gsub("%.",","))) end
  tt:AddLine("Richtwerte. Setboni und Procs können die Reihenfolge ändern.",.75,.85,.96,true)
  tt:Show()
 end
 f.statWeights=button(f,526,-132,160,"Statgewichte",weightsTip)
 f.statWeights:SetScript("OnEnter",weightsTip)
 f.statWeights:SetScript("OnLeave",function()GameTooltip:Hide()end)
 f.aoeFilter=button(f,194,-68,204,"",function()D.db.aoeMissing=not D.db.aoeMissing;page=1;resetEdit();refresh()end)
 f.aoeFull=button(f,405,-68,205,"Komplette BiS-Liste",function()pickTab(2)end)
 local targets={2,3,5}
 f.aoeMode=dropdown(702,-13,148,{"2 Ziele","3 Ziele","5 Ziele"},function()
  for i,n in ipairs(targets)do if n==D.db.mode then return i end end
 end,function(i)D.db.aoeMode=targets[i];setScenario(targets[i])end)
 f.switch=D.switchPanel(f,label,button,fill,function(best)
  if D.metaIndex[best] then role=1;D.db.role=1;pickTab(5,false,nil,D.metaIndex[best]);return end
  D.db.guardPreview=D.guardCheck;D.db.noWolf=false;D.db.noFocus=best==D.freeBuild or best==D.guardFree;pickTab(5,true)
 end)
 f.checkBuild=button(f,194,-526,230,"Wechselcheck",function()pickTab(7)end)
 f.panel=D.talentPanel(f,label,button,fill)
 f.skillRole=dropdown(312,-13,147,D.roles,function()return f.casterRole or 1 end,function(r)
  role=r;D.db.role=r
  f.advising=true;f.personal=false;f.metaPick=nil;f.casterRole=r>1 and r or nil
 end)
 f.adviceToggle=button(f,465,-13,210,"",function()if f.metaPick or f.raidProfile then
  local idx=f.metaPick or f.raidProfile
  D.db.profile=idx==4 and 6 or idx==7 and 12 or idx==6 and 11 or idx+7;role=1;D.db.role=1;D.prepare();pickTab(2)
 elseif f.casterRole then pickTab(2) else pickTab(5,f.advising) end end)
 f.pickWolf=button(f,194,-68,325,"Mit Wolf",function() if f.casterRole then f.personal=false else f.byBoss=false end;f.panel:draw() end)
 f.pickBare=button(f,526,-68,330,"Ohne Wolf",function() if f.casterRole then f.personal=true else f.byBoss=true end;f.panel:draw() end)
 f.catalog=D.catalog(f,function(reset) if reset then filter=1;f.search:SetText("") end;resetEdit();page=1;refresh() end)
 f.options=D.options(f)
 f.gearPage=D.gearView(f,label,button)
 f.startSim=syncButton(f,362,169,"Simulation starten",true)
 f.loadSim=syncButton(f,537,174,"Ergebnisse laden",false)
 f.progress=D.progressView(f,label,button)
 f.gearSettings=button(f,717,-13,139,"Fortschritt",function()
  f.showProgress=not f.showProgress;f.menu:Hide();refresh()
 end)
 local function move(b,x,y)b:ClearAllPoints();b:SetPoint("TOPLEFT",f,"TOPLEFT",x,y)end
 move(f.options,209,-83);move(f.panel,194,-144)
 f.withWolf:SetText("17/31/3 Wolf");f.noWolf:SetText("17/31/3 ohne")
 f.free:SetText("19/32/0 Wolf");f.guard:SetText("16/32/3 Wolf + W.");f.guardFree:SetText("19/32/0 Wolf + W.")
 for i,b in ipairs({f.withWolf,f.noWolf,f.free,f.guard,f.guardFree}) do b:SetWidth(128);b:Fit(138);move(b,194+(i-1)*133,-68) end
 move(f.treeButton,686,-526);move(f.copy,194,-565)
 f.hitHelp=button(f,194,-526,230,"80 Hit   ·   Beispiel mit Gear",function() end)
 f.hitHelp:SetScript("OnEnter",function(self)
  local tt=GameTooltip
  tt:SetOwner(self,"ANCHOR_RIGHT")
  D.section(tt,"Zweihand   ·   50 auf 80 Hit")
  for _,x in ipairs({{278669,15},{278499,10},{278934,5}}) do
   local id=x[1];local item=D.loot[id]
   D.pair(tt,"|T"..icon(id)..":18|t "..(lookup(id) or item.name),"+"..x[2].." Hit")
   tt:AddLine(item.zone.."   ·   "..item.boss,.68,.8,.93)
  end
  D.section(tt,"Ein Ziel   ·   2/2 Geisterwolf")
  if D.db.guardPreview then
   D.section(tt,"Mit Waffen der Geister")
   D.pair(tt,"Startgear   ·   16/32/3","956,7 DPS")
   D.pair(tt,"Startgear   ·   19/32/0","929,1 DPS")
   D.pair(tt,"Mit den drei Items   ·   16/32/3","977,0 DPS")
   D.pair(tt,"Mit den drei Items   ·   19/32/0","997,6 DPS")
  else
  D.pair(tt,"Startgear   ·   3/5 Fokus","969,9 DPS")
  D.pair(tt,"Startgear   ·   0/5 Fokus","940,2 DPS")
  D.pair(tt,"Mit den drei Items   ·   3/5 Fokus","989,7 DPS")
  D.pair(tt,"Mit den drei Items   ·   0/5 Fokus","1.007,7 DPS")
  end
  tt:AddLine("Referenzvergleich   ·   6.000 Durchläufe je Variante",.68,.8,.93)
  tt:Show()
 end)
 f.hitHelp:SetScript("OnLeave",function()GameTooltip:Hide()end)
 f.hitHelp:SetScript("OnClick",function()D.db.noFocus=true;D.db.noWolf=false;f.panel:draw()end)
 f.buildBis=button(f,454,-526,208,"BiS für diese Skillung",function()
  D.db.profile=D.db.guardPreview and (D.db.noFocus and 7 or 6) or D.db.noFocus and 5 or D.db.noWolf and 3 or 4
  role=1;D.db.role=1;D.prepare();pickTab(2)
 end)
 f.instance=button(f,194,-166,314,"BiS nach Instanz  >",function(self)
  f.menu:open(self,D.instanceNames,1,function(i)
   if i>1 then D.openResearch(({26,25,27})[role],1,i) end
  end,215)
 end,24)
 f.ownership=dropdown(548,-166,162,{"Alle BiS-Teile","Nur fehlende","Nur vorhandene"},function()return bisView end,function(i)bisView=i end)
 f.head={}
 for i,x in ipairs({194,548,716}) do f.head[i]=label(f,x,-174,i==1 and 340 or 145,"GameFontNormalSmall") end
 f.head[3]:SetJustifyH("RIGHT")
 f.whisper=button(f,567,-565,92,"Raidlead",function()local t=f.selection;if t then chat(t.r,true,t.link)end end)
 f.raid=button(f,665,-565,66,"Raid",function()local t=f.selection;if t then chat(t.r,false,t.link)end end)
 f.compare=button(f,737,-565,119,"Raidvergleich",function()if f.selection then D.openRaid(tostring(f.selection.r.id))end end)
 f.rows={}
 for i=1,7 do
  local row=CreateFrame("Button",nil,f)
  f.rows[i]=row;row:SetPoint("TOPLEFT",194,-194-(i-1)*46);row:SetSize(662,44);fill(row,i%2==1 and .85 or .45)
  row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
  row.icon=row:CreateTexture(nil,"ARTWORK");row.icon:SetSize(35,35);row.icon:SetPoint("LEFT",5,0)
  row.title=label(row,48,-5,300);row.detail=label(row,48,-24,300,"GameFontHighlightSmall")
  row.value=label(row,354,-5,165)
  row.extra=label(row,354,-24,175,"GameFontHighlightSmall")
  row.cost=label(row,525,-5,128);row.cost:SetJustifyH("RIGHT")
  row.source=label(row,532,-24,121,"GameFontHighlightSmall");row.source:SetJustifyH("RIGHT")
  row.mark=D.tint(row,0,0,3,44,.25,.94,.78)
  row:SetScript("OnClick",function(self,button)
   if D.tryItem(self,button) then return end
   f.edit=row.e;f.selection=row.r and {r=row.r,link=row.link} or nil
   f.actions()
   if row.e then
    local x=D.db.prices[row.e[6]]
    f.input:SetText(x and tostring(x/10000) or "")
    f.hint:SetText("Preis in Gold für "..row.e[3].." eingeben. Enter speichert. Leer + Enter setzt zurück.")
   else
    f.input:SetText(D.message(row.r,nil,role) or row.r.item.name)
    f.hint:SetText("Strg+C kopiert   ·   Raidlead und Raid öffnen einen Chatentwurf.")
   end
   f.input:SetFocus();f.input:HighlightText()
  end)
  row.previewExtra=function(self,tt)
   local selected=D.forRole(self.r,role)
   tt:AddLine(selected.item.zone.." • "..selected.item.boss,.8,.85,.9,true)
   info(tt,self.r)
   D.raidTip(tt,self.r.id)
  end
  row:SetScript("OnHide",function(self) D.leaveItem(self);if GameTooltip.GetOwner and GameTooltip:GetOwner()==self then GameTooltip:Hide() end end)
  row:SetScript("OnEnter",function(self)
   if self.r then return D.showItem(self) end
   local tt=GameTooltip
   tt:SetOwner(self,"ANCHOR_RIGHT")
   if self.e then
    local e=self.e
    tt:AddLine(e[3],1,.85,.45);tt:AddLine("Effekt "..e[2].." • "..self.src,.6,.87,1)
    if self.enchantStatus then D.pair(tt,D.slot[e[1]],self.enchantStatus) end
    if self.score then D.pair(tt,"DPS pro Gold · Gesamtpreis",self.score) end
    materialTip(tt,e,self.stock)
    tt:AddLine("BiS für diesen Slot   ·   "..self.best,1,.83,.49,true)
    tt:AddLine("Klicken zum Überschreiben des Gesamtpreises.",.4,1,.8)
   end
   tt:Show()
  end)
  row:SetScript("OnLeave",function(self) if self.r then D.leaveItem(self) else GameTooltip:Hide() end end)
 end
 f.empty=label(f,204,-300,642);f.empty:SetJustifyH("CENTER")
 f.browse=button(f,350,-338,160,"Katalog öffnen",function()pickTab(3)end)
 f.test=button(f,520,-338,160,"Testdrop",function()D.add(278217,nil,true)end)
 f.prev=button(f,194,-524,84,"Zurück",function() page=math.max(1,page-1);refresh(true) end)
 f.next=button(f,421,-524,84,"Weiter",function() page=page+1;refresh(true) end)
 f.page=label(f,285,-530,129);f.page:SetJustifyH("CENTER")
 f.count=label(f,537,-530,319,"GameFontHighlightSmall");f.count:SetJustifyH("RIGHT")
 f.input=box(f,201,-566,650)
 f.placeholder=label(f.input,6,-5,550,"GameFontHighlightSmall")
 local function prompt()
  f.placeholder:SetShown(not f.input:HasFocus() and tab~=5 and (f.input:GetText() or "")=="")
  f.placeholder:SetText("|cff90aabc"..(tab==4 and (f.edit and "Preis in Gold" or "Wähle eine Verzauberung, um den Preis zu ändern") or "Itemlink oder ID zum Vergleichen einfügen").."|r")
 end
 f.input:SetScript("OnTextChanged",prompt)
 f.input:SetScript("OnEditFocusGained",prompt)
 f.input:SetScript("OnEditFocusLost",prompt)
 function f.actions()
  prompt()
  local t=f.selection
  local send=t and D.message(t.r,nil,role)~=nil
  f.whisper:SetShown(send or false);f.raid:SetShown(send or false);f.compare:SetShown(t~=nil)
  move(f.input,tab==5 and 347 or 201,-566)
  f.input:SetWidth(tab==5 and 500 or t and 352 or 648)
  for _,row in ipairs(f.rows)do row.mark:SetShown((t and row.r and row.r.id==t.r.id or f.edit and row.e and row.e[6]==f.edit[6]) or false)end
 end
 f.input:SetScript("OnEnterPressed",function(self)
  if tab==5 then self:HighlightText();return end
  local s=self:GetText()
  if tab==4 then
   if not f.edit then return end
   local n=tonumber((s:gsub(",","."):match("^%s*%d*%.?%d*%s*$") or ""))
   if s~="" and (not n or n<=0 or n>10000000) then say("Gib einen gültigen Goldpreis ein.");return end
   D.db.prices[f.edit[6]]=n and math.max(1,math.floor(n*10000+.5)) or nil
   f.edit=nil;self:ClearFocus();self:SetText("");refresh()
  else
   local id=D.linkID(s)
   if id then self:ClearFocus();D.add(id,nil,true) else self:HighlightText() end
  end
 end)
 f.hint=label(f,194,-601,662,"GameFontHighlightSmall")
 f:EnableMouseWheel(true);f:SetScript("OnMouseWheel",function(_,v) page=math.max(1,page-(v>0 and 1 or -1));refresh(true) end)
 f:SetScript("OnHide",function()f.menu:Hide();f.search:ClearFocus();resetEdit()end)
end
local function matchesFilter(r)
 if filter==1 then return true end
 local c,v,_,_,upgrade=D.rating(r,role)
 if filter==6 then return c=="BiS" or upgrade end
 if filter==7 then
  for i=1,3 do
   local category=D.rating(r,i)
   if category=="BiS" or category=="Upgrade" then return true end
  end
  return false
 end
 return c==filters[filter] or (filter==3 and upgrade)
end
local function rowsForTab(matches)
 if tab==1 then
  if filter==1 then return D.history end
  local matches={}
  for _,e in ipairs(D.history) do
   if matchesFilter(D.compare(e.id)) then matches[#matches+1]=e end
  end
  return matches
 end
 if tab==4 then
  local by=bisOnly and bisSort or sort
  local prices={}
  local rows=D.ranking(by,slots[slotIdx]~=0 and slots[slotIdx] or nil,prices)
  local best,out,stockCache={},{},{}
  for _,v in ipairs(rows) do
   local k=v.e[1];local old=best[k]
   if not old or v.e[4]>old.e[4] or v.e[4]==old.e[4] and (v.cost or math.huge)<(old.cost or math.huge) then best[k]=v end
  end
  for _,v in ipairs(rows) do
   local top=best[v.e[1]]
   v.gap=top.e[4]-v.e[4];v.top=top.e[3]
   if not bisOnly or top==v then
    v.stock=D.enchantStock(v.e,stockCache,prices)
    if matchesStock(v.stock) then out[#out+1]=v end
   end
  end
  if by>=4 then
   table.sort(out,function(a,b)
    if (by==8 or by==9) and a.stock.rest~=b.stock.rest then
     local x,y=a.stock.rest,b.stock.rest
     if not x or not y then return x~=nil end
     if by==8 then return x<y end
     return x>y
    end
    if by==4 and a.cost~=b.cost then return (a.cost or -1)>(b.cost or -1) end
    if by==5 and a.e[4]~=b.e[4] then return a.e[4]<b.e[4] end
    if by==6 and a.e[3]~=b.e[3] then return a.e[3]<b.e[3] end
    if by==7 and a.e[1]~=b.e[1] then return a.e[1]<b.e[1] end
    if a.e[4]~=b.e[4] then return a.e[4]>b.e[4] end
    return a.e[6]<b.e[6]
   end)
  end
  return out
 end
 local rows={}
 if tab==2 then
  local goal=role~=1 and D.casterGoal(role) or D.bisSet()
  for i,id in ipairs(goal.gear) do
   if id>0 then rows[#rows+1]={id=id,slot=D.slot[i],enchant=role~=1 and D.casterEnchants[goal.ench[i]]} end
  end
 else
  for id,item in pairs(D.loot) do
   local group=D.catalogEntry(id,item)

   if group and (not matches or matches(id.." "..item.name.." "..(lookup(id) or "").." "..item.zone.." "..item.boss.." "..group)) then
    local r=D.compare(id)
    if matchesFilter(r) then rows[#rows+1]={id=id,slot=group,comparison=r} end
   end
  end
  table.sort(rows,function(a,b) return a.id<b.id end)
 end
 return rows
end
refresh=function(paging)
 if not win then return end
 local f=win
 local ench=tab==4
 local talents=tab==5
 local opts=tab==6
 local collect=tab==9
 local farm=tab==10
 local listing=tab<5 or collect or farm
 f.farming=farm
 f.farmFilter:SetShown(farm);f.farmSource:SetShown(farm);f.farmOrder:SetShown(farm);f.farmHelp:SetShown(farm)
 if farm then
  f.farmFilter:SetText(D.farmFilters[D.db.farmFilter or 1].."  >")
  f.farmSource:SetText(D.farmSources[D.db.farmSource or 1].."  >")
  f.farmOrder:SetText(D.farmSorts[D.db.farmSort or 1].."  >")
  f.farmHelp:SetText(D.weeklySummary())
 end
 f.collecting=collect
 f.bosses:SetShown(tab==8)
 if tab==8 then f.bosses:draw() end
 f.pvp:SetShown(collect or tab==2)
 f.casterSkill:SetShown(tab==2 and role~=1)
 for r,b in pairs(f.casterMenus) do
  b:SetShown(tab<=3 and role==r or f.casterRole==r)
  b:SetText(D.casterLabel(r).."  >")
 end
 local limit=D.pvpLimit()
 f.pvp:SetText((D.pvpAuto() and "PvP Auto · "..D.pvpStatus() or limit==-1 and "PvP aus" or limit==0 and "PvP nur rangfrei" or "PvP bis Rang "..limit).."  >")
 local metaActive=D.metaProfile()
 f.metaSkill:SetShown(tab==2 and role==1 and not not metaActive)
 f.statWeights:SetShown((collect or tab==2 and role==1) and D.useGuard() and not metaActive)
 f.metaMenu:SetShown(f.advising and not f.casterRole)
 f.metaMenu:SetText((f.metaPick and D.metaNames[f.metaPick] or "Weitere Wolf-Skillungen").."  >")
 f.bossLink:SetShown(tab==2 and role==1)
 f.aoeLink:SetText("AoE · "..D.labels[D.db.mode>=2 and D.db.mode or 3])
 f.aoeLink:SetShown(tab==2 and role==1)
 f.aoeMode:SetShown(collect);f.aoeFull:SetShown(collect);f.aoeFilter:SetShown(collect)
 f.aoeMode:SetText(D.labels[D.db.mode].."  >")
 f.aoeFilter:SetText(D.db.aoeMissing and "Alle Zusatzteile anzeigen" or "Nur fehlende anzeigen")
 f.skillRole:SetShown(talents)
 f.skillRole:SetText(D.roles[f.casterRole or 1].."  >")
 f.adviceToggle:SetShown(talents)
 f.adviceToggle:SetText(f.metaPick and "BiS für diese Skillung" or f.casterRole and "Zur BiS-Liste" or f.advising and "Referenzprofile" or "Meine Empfehlung")
 f.pickWolf:SetShown(f.advising);f.pickBare:SetShown(f.advising)
 f.checkBuild:SetShown(f.advising and not f.casterRole and D.switchKey~=nil)
 f.checkBuild:SetText("Wechselcheck mit Wolf")
 f.switch:SetShown(tab==7)
 if tab==7 then f.switch:draw() end
 f.startSim:SetShown(tab==11);f.loadSim:SetShown(tab==11)
 f.gearSettings:SetShown(tab==11)
 f.gearSettings:SetText(f.showProgress and "Zu den Sets" or "Fortschritt")
 f.gearPage:SetShown(tab==11 and not f.showProgress)
 f.progress:SetShown(tab==11 and f.showProgress)
 if tab==11 then
  if f.showProgress then f.progress:draw() else f.gearPage:draw() end
 end
 f.options:SetShown(opts);f.catalog:SetShown(tab==3)
 f.hitHelp:SetShown(talents and not f.advising);f.buildBis:SetShown(talents and not f.advising)
 f.heading:SetText(f.showProgress and "Simulation" or names[tab])
 f.instance:SetShown(tab==2)
 if tab==2 then f.instance:SetText("BiS · "..D.setScenarioLabel(role).."   |   Instanz wählen  >") end
 f.status:SetText(D.syncStatus())
 f.tabs[1]:SetText("Drops   "..#D.history)
 f.note:SetShown(tab~=3 and (tab<=5 or collect or farm));f.hint:SetShown(tab<=5 or collect or farm);f.input:SetShown(tab<=5 or collect or farm)
 if tab==3 then f.catalog:draw() end
 if opts then f.options:sync() end
 local a,total,owned
 local matches=listing and D.query(f.search:GetText())
 -- Only navigation reuses a snapshot. All data, order and filter changes rebuild it.
 local snapshot=paging==true and f.sortedList
 if snapshot and snapshot.tab==tab and snapshot.role==role then
  a,total,owned=snapshot.rows,snapshot.total,snapshot.owned
 else
  if farm then a=D.farmRows()
  elseif collect then a,total,owned=D.aoeRows(D.db.mode,D.db.aoeMissing)
  else a=tab>=5 and {} or rowsForTab(matches) end
  f.ownership:SetShown(tab==2)
  if tab==2 then
   local all=#a
   owned=0
   local filtered={}
   for _,entry in ipairs(a) do
    entry.owned=D.location(entry.id)
    if entry.owned then owned=owned+1 end
    if bisView==1 or (bisView==3)==(entry.owned~=nil) then filtered[#filtered+1]=entry end
   end
   f.ownership:SetText((bisView==1 and "Besitz "..owned.."/"..all or bisView==2 and "Fehlend "..(all-owned) or "Vorhanden "..owned).."  >")
   a=filtered
  end
  if listing and tab~=3 then a=D.filterList(a,matches,role,lookup) end
  f.order:SetShown(tab<=3 or tab==7 or collect)
  f.armor:SetShown(collect or tab==2)
  if tab<=3 or tab==7 or collect then
   f.order:SetText(D.sortChoices(tab,tab==7 and 1 or role)[order()].."  >")
   f.armor:SetText((D.db.mailOnly and "Nur schwere Rüstung" or "Alle Rüstungen").."  >")
   local by=order()
   if tab==3 and by==1 then by=2 end
   a=D.sortRows(a,by,role)
  end
  f.sortedList=listing and {rows=a,total=total,owned=owned,tab=tab,role=role} or nil
 end
 local catalog=tab==3
 for _,b in ipairs({f.search,f.searchLabel,f.clear})do b:SetShown(listing)end
 if listing then
  local function at(b,x,y,w)
   b:ClearAllPoints();b:SetPoint("TOPLEFT",f,"TOPLEFT",x,y);b:SetWidth(w)
  end
  at(f.searchLabel,catalog and 195 or 619,catalog and -108 or -530,catalog and 135 or 55)
  f.searchLabel:SetText(catalog and "Item, ID oder Boss" or "Suche")
  at(f.search,catalog and 332 or 674,catalog and -102 or -525,catalog and 467 or 132)
  at(f.clear,catalog and 812 or 818,catalog and -101 or -523,catalog and 44 or 38)
  at(f.count,catalog and 537 or 511,-530,catalog and 319 or 96)
  f.clear:SetEnabled(matches~=nil)
 end
 for _,b in ipairs({f.withWolf,f.noWolf,f.free,f.guard,f.guardFree})do b:SetShown(talents and not f.advising)end
 for _,b in ipairs({f.copy,f.panel,f.treeButton}) do b:SetShown(talents) end
 f.materialFilter:SetText(materialModes[materialMode].."  >")
 for _,b in ipairs({f.bis,f.list,f.slot,f.materialFilter})do b:SetShown(ench)end
 if bisOnly then f.bis:LockHighlight();f.list:UnlockHighlight() else f.list:LockHighlight();f.bis:UnlockHighlight() end
 for i,b in ipairs(f.roles) do
  b:SetShown(tab<=3)
  if i==role then b:LockHighlight() else b:UnlockHighlight() end
 end
 f.filter:SetShown(tab==1 or tab==3)
 f.filter:SetText((filter==1 and "Alle Bewertungen" or filters[filter]).."  >")
 for _,b in ipairs({f.prev,f.next,f.page,f.count}) do b:SetShown(listing)end
 local pages=math.max(1,math.ceil(#a/7));page=math.min(pages,page)
 f.profile:SetShown(farm or tab==7 or collect or ench or tab<=3 and role==1)
 f.profile:SetText(((D.db.profile or 1)==1 and "Auto · " or "Sim · ")..D.profileName().." >")
 f.page:SetText("Seite "..page.." / "..pages);f.next:SetEnabled(page<pages);f.prev:SetEnabled(page>1)
 f.count:SetText(#a..(catalog and " Treffer   ·   Mausrad zum Blättern" or " Treffer"))
 f.sort:SetShown(ench);f.mode:SetShown(f.advising and not f.casterRole or farm or tab==7 or tab<=3 and role==1)
 f.mode:SetText(D.labels[D.db.mode].."  >")
 f.sort:SetText(sorts[bisOnly and bisSort or sort].."  >");f.slot:SetText((D.slot[slots[slotIdx]] or "Alle Slots").."  >")
 for i,b in ipairs(f.tabs) do if i==tab then b:LockHighlight() else b:UnlockHighlight() end end
 f.note:SetText(ench and "Verstärker   ·   Startausrüstung   ·   1 Ziel   ·   Materialkosten ohne Trinkgeld" or
  (role==1 and "Aktive Talente   "..talentInfo() or role==2 and "Elementar   ·   1 Ziel" or "Heilung   ·   Roh-HPS").."     ·     BiS = beste Ausrüstung im Referenzset")
 if tab==1 then f.note:SetText(D.gearSummary())
 elseif farm then f.note:SetText(D.farmSummary(D.db.farmSource or 1))
 elseif collect then
  local goal,exact=D.bisSet()
  f.note:SetText(D.setScenarioLabel(1).."   ·   Zusätzlich zu 1 Ziel   ·   "..owned.." von "..total.." vorhanden   ·   "..(total-owned).." offen   ·   "..goal.hit.." Hit"..(exact and "" or "   ·   Referenzprofil"))
 elseif tab==2 and role~=1 then
  local goal=D.casterGoal(role)
  local sets=D.casterSets[role][D.casterMode(role)]
  f.note:SetText("Bestes getestetes Set   ·   "..D.casterPower(role,goal.power).."   ·   "..(goal.tested or sets.tested).." Kombinationen   ·   Werte je Einzeltausch unten")
 elseif tab==2 and role==1 then
  local goal,exact=D.bisSet()
  local count=0
  for _,id in ipairs(goal.gear) do if D.pvpRank(id) then count=count+1 end end
  local power=goal.mana and ("13/35/3 · "..D.number(goal.dps).." / "..D.number(goal.long).." DPS (3 / 5 min)") or goal.single and ((goal.code==D.guardBuild and "16/32/3" or "16/33/2").." · "..D.number(goal.dps).." DPS (3 min)") or goal.night and ((exact and "Nachtlauf · " or "Referenz · ")..D.number(goal.dps).." DPS") or exact and D.number(goal.dps).." DPS (Sim)" or "Vergleichsprofil"
  local tier=D.hasTierComparison(1) and " · 2× T1" or ""
  f.note:SetText("Dein Gear   "..(D.gearHit() or "?").."/"..D.hitCap.." Hit     ·     |cff65f5cbBiS-Set   "..goal.hit.."/"..(goal.cap or D.hitCap).." Hit|r     ·     "..power..tier.."     ·     "..count..(count==1 and " PvP-Teil" or " PvP-Teile"))
 elseif ench and (D.useGuard() or D.activeBuild()=="19/32/0 Wolf") then
  f.note:SetText("Enchant-Referenz   ·   17/31/3 mit Wolf   ·   Startausrüstung   ·   1 Ziel")
 end
 if not f.input:HasFocus() then
  f.hint:SetText(ench and "Enchant anklicken, Goldpreis unten eintragen und mit Enter speichern." or
   "Itemlink oder ID eingeben + Enter   ·   Klick zum Teilen   ·   Strg + Klick zum Anprobieren")
 end
 if tab==2 and not f.input:HasFocus() then
  f.hint:SetText(role>1 and D.sharedCasterGear() or D.roles[role].." · "..D.gearLabel(role).."   ·   Bank für aktuelle Bestände öffnen   ·   Strg + Klick zum Anprobieren")
 end
 if collect and not f.input:HasFocus() then
  f.hint:SetText("DPS je Einzeltausch. Bank einmal öffnen, um gelagerte Teile zu prüfen. Tokens vorher einlösen.")
 end
 if farm and not f.input:HasFocus() then
  f.hint:SetText("Kaufdatum geschätzt inkl. Warteschlange. Details im Tooltip. /rld cap · /rld bg")
 end
 local empty=listing and #a==0
 f.empty:SetShown(empty);f.empty:SetText(tab==1 and #D.history==0 and "Noch keine Beute erfasst. Öffne den Katalog oder teste einen Drop." or "Keine Treffer. Ändere die Suche oder setze die Filter zurück.")
 if ench and empty then f.empty:SetText("Keine passenden Enchants. Öffne die Bank oder wähle „Alle Bestände“.") end
 if farm then f.empty:SetText("Keine passenden Gegenstände. Probiere „Alle fehlenden“ oder eine andere Quelle.") end
 if collect then f.empty:SetText(total==0 and "Das Set benötigt keine zusätzlichen Teile." or "Alle Zusatzteile vorhanden.") end
 if tab==2 and empty then f.empty:SetText(bisView==2 and "Alle BiS-Teile vorhanden. Wähle oben „Alle BiS-Teile“." or "Keine Teile gefunden. Öffne deine Bank oder wähle „Alle BiS-Teile“.") end
 if empty and matches then f.empty:SetText("Keine Treffer. Mit X die Suche löschen oder Filter ändern.") end
 local firstDrop=empty and tab==1 and #D.history==0 and not matches
 f.browse:SetShown(firstDrop);f.test:SetShown(firstDrop)
 f:gainLabel(listing and not empty)
 for i,b in ipairs(f.head)do
  b:SetShown(listing and not empty and not (tab==2 and i<=2) and i~=(ench and 2 or 3))
  b:SetText((ench and {"VERZAUBERUNG","DPS-GEWINN","GESAMT / REST"} or {"GEGENSTAND","BEWERTUNG","GEWINN"})[i])
 end
 if farm then f.head[2]:SetText("NOCH NÖTIG") end
 if collect then f.head[2]:SetText("BESITZ")end
 if talents then f.panel:draw() end
 for i,row in ipairs(f.rows) do
  local position=(page-1)*7+i
  local entry=a[position]
  row:SetShown(entry~=nil)
  if not entry then row.r=nil;row.e=nil end
  if entry then
   row.r=nil;row.e=nil;row.link=nil
   local mark,dim=D.rewardMark(entry.id)
   local gainSort=ench and (bisOnly and bisSort or sort) or farm and (D.db.farmSort or 1) or order()
   local ranked=(ench and (gainSort==2 or gainSort==5)) or (farm and gainSort<=2)
    or (not ench and not farm and (gainSort==2 or gainSort==3 or gainSort==13 or gainSort==14 or tab==3 and gainSort==1))
   local number=ranked and ("|cff9eb4cc"..position..".|r  ") or ""
   if row.SetAlpha then row:SetAlpha(dim and .48 or 1) end
   if row.icon.SetDesaturated then row.icon:SetDesaturated(dim) end

   if ench then
    local e=entry.e
    row.e=e;row.src=entry.src;row.stock=entry.stock
    D.bindItem(row,nil)
    local title,mark,status=enchantMark(e)
    row.enchantStatus=status
    row.title:SetText(number..title)
    row.extra:SetText(entry.gap==0 and (e[4]>0 and "|cffffd372BiS|r" or "Kein DPS-Gewinn") or D.number(entry.gap).." DPS unter BiS")
    row.score=entry.score and (("%.3f DPS/G"):format(entry.score):gsub("%.",","))
    local rest=entry.stock.rest
    row.source:SetText(rest and ((rest==0 and "|cff65f5cb" or "|cffffd372").."Rest "..gold(rest).."|r")
     or entry.stock.unknown and "Bestand prüfen" or "Restpreis fehlt")
    row.best=entry.top
    if GameTooltip.GetOwner and GameTooltip:GetOwner()==row and GameTooltip:IsShown() then row:GetScript("OnEnter")(row) end
    row.icon:SetTexture(icon(D.start[e[1]]))
    row.value:SetText(D.delta(e[4]))
    row.cost:SetText(gold(entry.cost))
    row.detail:SetText((status and mark.."  ·  " or "")..D.slot[e[1]].."   ·   "..entry.stock.label..(row.score and (bisOnly and bisSort or sort)==1 and "  •  "..row.score or "")..(D.useOpt() and not entry.alt and "  •  12/36/3" or ""))
   else
    local token=entry.comparison or D.compare(entry.id)
    local r=D.forRole(token,role)
    row.r=token;row.link=entry.link
    D.bindItem(row,r.key,r.key==entry.id and entry.link or nil)
    local title=lookup(entry.id) or r.item.name
    local cat,v,j,tag=D.rating(r,role)
    local tier=tab==2 and role==1 and D.stats[r.key] and D.stats[r.key][3]==2110 and "|cff65f5cbT1|r  " or ""
    row.title:SetText(number..mark..tier..(entry.manual and "Check · " or "")..(D.tokens[entry.id] and "Token → "..r.item.name or title))
    row.icon:SetTexture(icon(r.key))
    row.value:SetText(tag)
    row.cost:SetText(v and D.gainText(r,role,v) or "Keine Sim")
    row.source:SetText(D.gearRole~=role and D.roleGear(role) and r.sources[role]=="Sim" and "Set-Sim" or r.sources[role] or "")
    local bits={}
    for i=1,3 do
     if i~=role then
      local c=D.rating(token,i)
      if c=="BiS" or c=="Upgrade" then bits[#bits+1]=({"Enh","Ele","Heal"})[i].." "..D.colors[c]..c.."|r" end
     end
    end
    if role==1 and r.hit and r.hit<D.hitCap then
     row.source:SetText((r.sources[role] or "").."  |cffff9785"..(D.hitCap-r.hit).." Hit fehlen|r")
    end
    if v and r.setChanges and r.setChanges[role] then
     local short=role==1 and r.hit and r.hit<D.hitCap
     row.source:SetText(short and ("Ohne Set · |cffff9785−"..(D.hitCap-r.hit).." Hit|r") or "Ohne Setverlust")
    elseif not farm and (gainSort==13 or gainSort==14) then
     local long,n,estimate=D.setImpact(r,role)
     if n then
      row.cost:SetText((estimate and "≈ " or "")..D.metric(long,role))
      row.source:SetText("Jetzt "..D.metric(v,role))
     end
    end
    if tab==2 and entry.owned then table.insert(bits,1,"|cff65f5cb"..entry.owned.."|r") end
    row.extra:SetText(entry.enchant and ("|cff65f5cb"..entry.enchant:gsub("^Enchant [^-]+ %- ","").."|r") or table.concat(bits,"  "))
    if collect then
     row.value:SetText(entry.location and "|cff65f5cb"..entry.location.."|r" or D.db.bankChecked and "Fehlt" or "Bank prüfen")
     row.extra:SetText(tag)
    end
    local stat=D.stats[r.key]
    local hit=tab==2 and role==1 and stat and stat[5][17] or 0
    local suffix=hit>0 and ("  |cff65f5cb+"..hit.." Hit|r") or ""
    local scenario=cat=="BiS" and (tab==1 or tab==3) and D.setScenarioLabel(role).." · " or ""
    row.detail:SetText(scenario..(entry.sortText and ("|cffffce63"..entry.sortText.."|r   ·   ") or "")..(entry.slot or D.slot[j] or "")..suffix.."   ·   "..r.item.boss.."   ·   "..r.item.zone)
    if farm then
     local from=entry.faction and (r.item.boss.." · "..entry.level) or (entry.rank>0 and "Ehre · Rang "..entry.rank or "Ehre")
     local desc=entry.goal and ("|cffffcf91BiS · "..D.setScenarioLabel(1).."|r") or v and v>=7 and "|cff65f5cbUpgrade|r" or v and v>0 and "Kleiner Gewinn" or v and "Kein Gewinn" or "Prüfen"
     if entry.plan then
      local src=entry.faction and ({[729]="AV",[889]="WSG",[510]="AB",[2798]="DI"})[entry.faction].." · "..entry.level or entry.rank>0 and "R"..entry.rank or "Ehre"
      from="|cff65f5cb"..entry.plan.buy.."|r · "..src
     end
     row.detail:SetText(from.."   ·   "..desc)
     row.value:SetText(entry.owned or entry.line)
     row.extra:SetText(entry.owned and "Vorhanden" or entry.faction and D.pvpStanding(entry.faction) or entry.sub)
     if entry.ratio then row.detail:SetText(from.." · "..D.number(entry.ratio)..(D.db.farmSort==10 and " DPS/h" or " DPS / 1k")) end
     row.source:SetText(entry.plan and entry.plan.label or "")
    end
   end
  end
 end
 if f.edit then
  local found=false
  for _,row in ipairs(f.rows) do if row.e and row.e[6]==f.edit[6] then found=true;break end end
  if not found then resetEdit();f.hint:SetText("Enchant anklicken, Goldpreis unten eintragen und mit Enter speichern.") end
 end
 if f.selection then
  local found
  for _,row in ipairs(f.rows) do
   if row.r and row.r.id==f.selection.r.id then found=row;break end
  end
  if found then f.selection.r=found.r else resetEdit() end
 end
 f.actions()
end
function D.returnToLoot()
 if not win then D.open(1);return end
 RaidLootDPSRaid:Hide();win:Show();refresh()
end
local function show(n)
 if RaidLootDPSRaid and RaidLootDPSRaid:IsShown() then RaidLootDPSRaid:Hide() end
 if not win then make() end
 win:Show();pickTab(n)
end
local last,waiting={},false
function D.add(id,link,manual)
 D.members.watch(id)
 if not manual then D.dropSummary(id) end
 if not onShaman() then return end
 if not D.loot[id] and not D.tokens[id] then
  if not manual and D.raidTokens[id] then D.switchDrop(id) end
  if manual then say("Für diese Item-ID fehlt ein WoWSims-Vergleich.") end
  return
 end
 local now=GetTime()
 if not manual and last[id] and now-last[id]<15 then return end
 if not manual then last[id]=now end
 for i=#D.history,1,-1 do if D.history[i].id==id then table.remove(D.history,i) end end
 table.insert(D.history,1,{id=id,link=link,manual=manual});D.history[41]=nil
 local r=D.compare(id)
 if manual then show(1);return end
 D.switchDrop(id)
 if D.interesting(r) then
  if D.db.popup~=false then
   local triggers={}
   for i=1,3 do
    local cat=D.rating(r,i)
    if not D.inSet(D.forRole(r,i),i) and D.db["notify"..i]~=false and (cat=="BiS" or cat=="Upgrade" and not D.db.onlyBis) then triggers[#triggers+1]=D.roleText(r,i) end
   end
   say(r.item.name.."  •  "..table.concat(triggers,"  /  "))
   if tab==1 then filter=1 end
   if InCombatLockdown() then waiting=true
   elseif RaidLootDPSRaid and RaidLootDPSRaid:IsShown() then return
   elseif not win or not win:IsShown() then show(1)
   end
  end
 end
 if win and win:IsShown() and tab==1 and not win.input:HasFocus() then refresh() end
end
local function scan(link)
 local id=D.linkID(link)
 if id then D.add(id,link) end
end
local function loot()
 if GetNumLootItems and GetLootSlotLink then
  for i=1,GetNumLootItems() do scan(GetLootSlotLink(i)) end
 end
end
local function roll(id)
 if GetLootRollItemLink then scan(GetLootRollItemLink(id)) end
end
local gearRevision=0
local function update()
 D.readPvP()
 D.refreshGear()
 D.refreshSetPlans()
 if D.refreshResearch then D.refreshResearch() end
 if win and win:IsShown() then if win.selection then resetEdit() end;refresh() end
end
function D.open(n,toggle)
 if RaidLootDPSRaid then RaidLootDPSRaid:Hide() end
 if toggle and win and win:IsShown() then win:Hide();return end
 update();show(n)
end
function D.openAoeItem(key)
 D.open(9)
 local items=D.aoeRows(D.db.mode,D.db.aoeMissing)
 for i,row in ipairs(D.sortRows(items,order(),1)) do
  if row.id==key then page=math.ceil(i/7);refresh();return end
 end
end
function D.refreshWindow()
 D.refreshSetPlans()
 if win and win:IsShown() then refresh() end
end
local bgEvents={PLAYER_ENTERING_WORLD=true,UPDATE_BATTLEFIELD_STATUS=true,PVP_MATCH_COMPLETE=true,UPDATE_BATTLEFIELD_SCORE=true}
local pvpEvents={CURRENCY_DISPLAY_UPDATE=true,MAJOR_FACTION_RENOWN_LEVEL_CHANGED=true,MAJOR_FACTION_UNLOCKED=true,UPDATE_FACTION=true,HONOR_UPDATE=true,PLAYER_PVP_RANK_CHANGED=true,PLAYER_PVP_KILLS_CHANGED=true}
local pendingPvP=false
local function schedulePvP()
 if pendingPvP then return end
 pendingPvP=true
 C_Timer.After(.4,function()
  pendingPvP=false
  if D.readPvP() then if D.pvpAuto() then D.refreshReady() end;D.refreshWindow() end
 end)
end
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent",function(self,event,arg)
 if bgEvents[event] and D.db and onShaman() then
  D.bgEvent(event,arg)
  if event~="PLAYER_ENTERING_WORLD" then return end
 end
 if event=="PLAYER_LOGIN" then
  RaidLootDPSDB=type(RaidLootDPSDB)=="table" and RaidLootDPSDB or {}
  D.db=RaidLootDPSDB
  D.readSkills()
  D.indexResults()
  D.members.start()
  if not onShaman() then
   for _,ev in ipairs({"LOOT_OPENED","LOOT_READY","START_LOOT_ROLL","CHAT_MSG_LOOT","SKILL_LINES_CHANGED","PLAYER_REGEN_ENABLED"}) do pcall(self.RegisterEvent,self,ev) end
   D.readSkills();attach();return
  end
  D.db.spiritOnly=true
  if not D.db.wolfProfiles21 then
   -- Keep explicit references available, start old unprotected previews on the Wolf preset.
   if D.db.profile and D.db.profile>=2 and D.db.profile<=5 then D.db.profile=8 end
   D.db.wolfProfiles21=true
  end
  local returning=D.db.rldReturn
  D.db.rldReturn=nil
  D.sentKeys,D.sentOrder={},{}
  D.sentSkills=D.db.rldSkills
  D.sentAt,D.sentRequest=D.db.rldStarted,D.db.rldRequest
  D.progressReadAt=GetServerTime and GetServerTime()
  for key in (D.sentRequest or ""):gmatch("[^/]+") do
   if not D.sentKeys[key] then D.sentOrder[#D.sentOrder+1]=key end
   D.sentKeys[key]=true
  end
  D.db.prices=D.db.prices or {}
  if not D.labels[D.db.mode] then D.db.mode=1 end
  for _,ev in ipairs({"SKILL_LINES_CHANGED","TRADE_SKILL_LIST_UPDATE","EQUIPMENT_SETS_CHANGED","EQUIPMENT_SWAP_FINISHED","PLAYER_LOGOUT","BANKFRAME_OPENED","BANKFRAME_CLOSED","PLAYERBANKSLOTS_CHANGED","BAG_UPDATE_DELAYED","LOOT_OPENED","LOOT_READY","START_LOOT_ROLL","CHAT_MSG_LOOT","PLAYER_EQUIPMENT_CHANGED","PLAYER_REGEN_ENABLED","PLAYER_ENTERING_WORLD","TRAIT_CONFIG_UPDATED","PLAYER_TALENT_UPDATE","ACTIVE_COMBAT_CONFIG_CHANGED"}) do pcall(self.RegisterEvent,self,ev) end
  for ev in pairs(bgEvents) do pcall(self.RegisterEvent,self,ev) end
  for ev in pairs(pvpEvents) do pcall(self.RegisterEvent,self,ev) end
  role=D.roles[D.db.role] and D.db.role or 1
  update();attach();D.setup();D.bankEvent(event)
  schedulePvP()
  if returning then
   C_Timer.After(.6,function()
    if not InCombatLockdown() then show(11);win.showProgress=true;refresh() end
    say(returning=="start" and "Sets übermittelt. Nach der Desktop-Meldung „Ergebnisse laden“ anklicken." or D.syncStatus())
   end)
  end
 elseif event=="PLAYER_LOGOUT" then
  D.refreshGear()
  if not D.db.rldRequest then D.db.rldStarted=nil
  elseif not D.sentAt or D.db.rldReturn=="start" or D.sentRequest~=D.db.rldRequest or D.simSkills~=D.db.rldSkills then
   D.db.rldStarted=GetServerTime and GetServerTime()
  end
 elseif pvpEvents[event] then schedulePvP()
 elseif event=="BAG_UPDATE_DELAYED" or event:find("BANK") then
  D.bankEvent(event)
  if event=="BANKFRAME_OPENED" and D.wowList and #D.wowList>0 then C_Timer.After(.5,update) end
  if win and win:IsShown() and tab==7 then win.switch:draw() end
 elseif event=="LOOT_OPENED" or event=="LOOT_READY" then
  pcall(loot);C_Timer.After(.4,function() pcall(loot) end)
 elseif event=="START_LOOT_ROLL" and D.safe(arg) then
  pcall(roll,arg);C_Timer.After(.4,function() pcall(roll,arg) end)
 elseif event=="CHAT_MSG_LOOT" and D.safe(arg) and type(arg)=="string" then
  for link in arg:gmatch("|Hitem:[^|]+|h.-|h") do scan(link) end
 elseif event=="SKILL_LINES_CHANGED" and not onShaman() then D.readSkills()
 elseif event=="PLAYER_REGEN_ENABLED" then
  D.flushDrops()
  if not onShaman() then return end
  update()
  D.switchDrop();D.refreshReady()
  if waiting then
   waiting=false
   if D.db.popup~=false and (not win or not win:IsShown()) and not (RaidLootDPSRaid and RaidLootDPSRaid:IsShown()) then show(1) end
  end
 else
  gearRevision=gearRevision+1
  local rev=gearRevision
  C_Timer.After(.65,function()
   if rev~=gearRevision then return end
   update();D.refreshReady()
  end)
 end
end)
SLASH_RAIDLOOTDPS1="/rld"
SLASH_RAIDLOOTDPS2="/raidlootdps"
SlashCmdList.RAIDLOOTDPS=function(text)
 text=text:match("^%s*(.-)%s*$")
 if text=="barrow" or text=="barrows" then D.openResearch(onShaman() and ({26,25,27})[role] or nil,1,2);return end
 if text=="schmuck" or text=="trinkets" then D.openResearch(nil,5);return end
 if text=="sims" or text=="nacht" then D.openResearch();return end
 if text=="scan" or text:match("^scan ") then D.members.command(text:sub(6));return end
 if text=="raid" or text:match("^raid ") then D.openRaid(text:match("^raid%s+(.+)"));return end
 if text=="prio" then D.db.priority=D.db.priority==false;say(D.db.priority and "Raid-Priorität an" or "Raid-Priorität aus");return end
 if text=="raidloot" then
  D.db.allRaidDrops=D.db.allRaidDrops==false
  if D.db.allRaidDrops then D.db.popup=true end
  say(D.db.allRaidDrops and "Beutefenster für alle Klassen an" or "Beutefenster für alle Klassen aus")
  return
 end
 if text=="bisloot" then
  D.db.popup=D.db.popup==false
  say(D.db.popup and "Beutefenster an" or "Beutefenster aus")
  return
 end
 if not onShaman() then
  if text=="bis" then D.openResearch() else D.openRaid(text) end
  return
 end
 update()
 if text=="gear" or text=="sets" then show(11);return end
 local assign=({["gear enh"]=1,["gear ele"]=2,["gear heal"]=3})[text]
 if assign then D.assignGear(assign);return end
 if text=="cap" or text:match("^cap ") then D.capCommand(text:sub(5),say);return end
 if text=="bg" or text:match("^bg ") then D.bgCommand(text:sub(4),say);return end
 local section,query=text:match("^(%S+)%s+(.+)$")
 local target=({pvp=10,farm=10,bis=2,items=3,katalog=3,ench=4,enchants=4,aoe=9,drops=1})[section]
 if target then show(target);win.search:SetText(query);refresh();return end
 if text=="pvp" or text=="farm" then show(10);return end
 if text=="bosse" or text=="boss" then show(8);return end
 if text=="aoe" then show(9);return end
 if text=="wechsel" or text=="switch" then show(7);return end
 if text=="sync" or text=="fortschritt" then show(11);win.showProgress=true;refresh();return end
 if text=="options" or text=="optionen" then show(6);return end
 if text=="minimap" then D.db.minimap.hide=not D.db.minimap.hide;D.applySettings();return end
 if text=="reset" then D.resetLayout();show(6);return end
 if text=="help" or text=="hilfe" then say("/rld   raid · scan · prio · items · bis · setwechsel · t1 · bosse · pvp · cap · bg · aoe · wechsel · ele · heal · ench · skill · mana · builds · gear · sync · options · minimap · reset · test · clear");return end
 if text=="build" or text=="talente" or text=="skill" then show(5);if role>1 then pickTab(5,false,role) end;return end
 if text=="t1" then D.openSets(1,-1);return end
 if text=="setwechsel" then D.openSets(role);return end
 if text=="mana" or text=="skill mana" then
  role=1;D.db.role=1;show(5);pickTab(5,false,nil,D.manaIndex);return
 end
 if text=="skill enh" then role=1;D.db.role=1;show(5);return end
 if text=="skill ele" or text=="skill heal" then
  role=text=="skill ele" and 2 or 3;D.db.role=role;show(2);pickTab(5,false,role);return
 end
 if text=="builds" then show(5);pickTab(5,true);return end
 if text=="ele" or text=="heal" or text=="enh" then role=text=="ele" and 2 or text=="heal" and 3 or 1;D.db.role=role;show(3);return end
 local id=D.linkID(text)
 if id then D.add(id,text:match("|Hitem:[^|]+|h.-|h"),true)
 elseif text=="test" then D.add(278217,nil,true)
 elseif text=="bis" then show(2)
 elseif text=="ench" or text=="enchants" then show(4)
 elseif text=="items" or text=="katalog" then show(3)
 elseif text=="clear" then D.history={};last={};show(1)
 else show(1) end
end
