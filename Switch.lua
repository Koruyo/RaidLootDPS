local _,D=...
-- Reuse an already simulated full combination only when all slots and enchants match.
local known,partial={},{}
function D.targetKey(route)
 local slots={}
 for slot in D.switchKey:gmatch("[^;,]+:[^,]+")do slots[#slots+1]=slot end
 for _,change in ipairs(route.items)do
  local j,k=unpack(change)
  slots[j]=k..slots[j]:match(":%d+$")
 end
 return (D.guardCheck and "g" or "")..D.db.mode..";"..table.concat(slots,",")
end
for identity,data in pairs(D.switchResults or {}) do
 local mode,slots=identity:match("^(g?%d);(.+)$")
 for _,field in ipairs({"routes","back"}) do
 for _,route in ipairs(data[field] or {}) do
  local gear={}
  for v in slots:gmatch("[^,]+")do gear[#gear+1]=v end
  for _,change in ipairs(route.items)do
   local j,k=unpack(change)
   gear[j]=k..gear[j]:match(":%d+$")
  end
  known[mode..";"..table.concat(gear,",")]={now=route,routes={},matched=true}
  -- Simulated final gear remains valid if a subset has already been equipped.
  if #route.items<=4 then
   for mask=1,2^#route.items-2 do
    local mid,remaining={},{}
    for slot in slots:gmatch("[^,]+") do mid[#mid+1]=slot end
    for i,step in ipairs(route.items) do
     if math.floor(mask/2^(i-1))%2==1 then mid[step[1]]=gear[step[1]]
     else remaining[#remaining+1]=step end
    end
    local key=mode..";"..table.concat(mid,",")
    partial[key]=partial[key] or {routes={},back={}}
    local routes=partial[key][field]
    if #routes<4 then routes[#routes+1]={pvp=route.pvp,items=remaining,hit=route.hit,free=route.free,wolf=route.wolf} end
   end
  end
 end
end
end
local forward={target=D.freeBuild,name="19/32/0",other="17/31/3",to="free",from="wolf",cap=80}
local reverse={target=D.wolf,name="17/31/3",other="19/32/0",to="wolf",from="free",cap=50}
local protectedForward={target=D.guardFree,name="19/32/0",other="16/32/3",to="free",from="wolf",cap=80}
local protectedReverse={target=D.guardBuild,name="16/32/3",other="19/32/0",to="wolf",from="free",cap=50}
function D.direction()
 local multi=D.multiAdvice()
 if multi then return multi.dir end
 if D.guardCheck then
  return (D.spec==D.guardFree or (D.spec~=D.guardBuild and D.freeGuardActive())) and protectedReverse or protectedForward
 end
 return D.spec==D.freeBuild and reverse or forward
end
local function hitText(v)
 if not v then return "Hit unbekannt" end
 local cap=D.direction().cap
 return v>=cap and ("|cff61e1bb"..v.."/"..cap.." Hit|r") or (v.."/"..cap.." Hit   ·   "..(cap-v).." fehlen")
end
local reverseViews={}
local filteredViews={}
local function allowedRoutes(data)
 local limit=D.pvpLimit()
 if limit==14 and not D.pvpAuto() then return data end
 local revision=D.pvpAuto() and D.pvpRevision or -1
 local cached=filteredViews[data]
 if cached and cached.limit==limit and cached.revision==revision then return cached end
 local view={limit=limit,revision=revision,now=data.now,matched=data.matched,routes={}}
 for _,route in ipairs(data.routes) do
  local allowed=true
  for _,step in ipairs(route.items) do
   if not D.pvpAllowed(step[2]) then allowed=false;break end
  end
  if allowed then view.routes[#view.routes+1]=route end
 end
 filteredViews[data]=view
 return view
end
function D.wolfAdvice()
 local multi=D.multiAdvice()
 if multi then return multi.best,multi end
 local data=D.switchSkills==D.skillKey and D.switchKey and (D.switchResults[D.switchKey] or known[D.switchKey] or partial[D.switchKey])
 if data and D.direction().to=="wolf" then
  if not reverseViews[data] then
   reverseViews[data]={now=data.now,routes=data.back or {},matched=data.matched or data.back==nil}
  end
  data=reverseViews[data]
 end
 if data then data=allowedRoutes(data) end
 if not data or not data.now then return nil,data end
 local delta=data.now.free-data.now.wolf
 local best=delta>3 and (D.guardCheck and D.guardFree or D.freeBuild) or delta< -3 and (D.guardCheck and D.guardBuild or D.wolf) or nil
 return best,data
end
function D.switchPanel(f,label,button,fill,openBuild)
 local p=CreateFrame("Frame",nil,f)
 p:SetSize(662,536);p:SetPoint("TOPLEFT",194,-68)
 local function text(y,font)return label(p,0,-y,660,font or "GameFontHighlight")end
 local title=label(p,0,-3,478,"GameFontNormalLarge")
 p.title=title
 p.open=button(p,481,0,180,"Empfohlene Talente",function()
  local best=D.wolfAdvice()
  if best or D.direction().multi then openBuild(best or D.direction().target) end
 end)
 local hit=text(30)
 local function comparison(y)
  local left=label(p,0,-y,210)
  local right=label(p,219,-y,210)
  local change=label(p,437,-y,225)
  change:SetJustifyH("RIGHT")
  return function(r)
   local dir=r and r.dir or D.direction()
   local diff=r and r[dir.to]-r[dir.from]
   left:SetText(r and ((dir.multi and dir.other.."    " or D.guardCheck and "16/32/3    " or "17/31/3    ")..D.number(r.wolf).." DPS") or "")
   right:SetText(r and ((dir.multi and dir.name or "19/32/0").."    "..D.number(r.free).." DPS") or "")
   change:SetText(r and ((diff>3 and "|cff65f5cb" or diff< -3 and "|cffff9984" or "|cffffcf91")..D.delta(diff).."|r mit "..dir.name) or "")
  end
 end
 local values=comparison(55)
 local note=text(81,"GameFontHighlightSmall")
 D.tint(p,0,-109,662,1,.1,.23,.27)
 local routeTitle=label(p,0,-125,452,"GameFontNormal")
 local after=comparison(198)
 local gain=text(222,"GameFontHighlightSmall")
 local foot=text(482,"GameFontHighlightSmall")
 local help=text(506,"GameFontHighlightSmall")
 local selected=1
 local function ordered(routes)
  local indices={}
  for i in ipairs(routes)do indices[i]=i end
  if D.db.routeSort then
   local dir=D.direction()
   table.sort(indices,function(i,j)
    local a,b=routes[i],routes[j]
    local x,y=a[dir.to]-a[dir.from],b[dir.to]-b[dir.from]
    if x==y then return i<j end
    if D.db.routeSort=="asc" then return x<y end
    return x>y
   end)
  end
  return indices
 end
 p.gainSort=button(p,463,-116,199,"",function()
  D.db.routeSort=D.db.routeSort=="desc" and "asc" or "desc"
  local _,data=D.wolfAdvice()
  selected=ordered(data.routes)[1] or 1
  p:draw()
 end)
 local previous
 function p:choose(index) selected=index;self:draw() end
 p.buttons={};p.rows={}
 for i=1,4 do
  local n=i
  p.buttons[i]=button(p,(i-1)*222,-153,216,"",function(self)selected=self.routeIndex or n;p:draw()end)
 end
 for i=1,4 do
  local b=CreateFrame("Button",nil,p)
  b:SetSize(662,51);b:SetPoint("TOPLEFT",0,-249-(i-1)*55)
  fill(b,.9);b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
  b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetSize(38,38);b.icon:SetPoint("LEFT",6,0)
  b.name=label(b,52,-7,410)
  b.source=label(b,52,-28,475,"GameFontHighlightSmall")
  b.state=label(b,474,-7,178);b.state:SetJustifyH("RIGHT")
  b.hit=label(b,531,-28,121,"GameFontHighlightSmall");b.hit:SetJustifyH("RIGHT")
  b:SetScript("OnEnter",D.showItem);b:SetScript("OnLeave",D.leaveItem);b:SetScript("OnHide",D.leaveItem)
  b:SetScript("OnClick",function(self,mouse)if not D.tryItem(self,mouse) then D.add(self.previewID,nil,true)end end)
  b.previewExtra=function(self,tt)
   D.section(tt,"Wechsel auf "..(self.targetName or D.direction().name))
   tt:AddLine("Ersetzt "..D.itemName(self.old),.83,.9,1,true)
   tt:AddLine("Die DPS oben gelten für alle Tausche zusammen.",.83,.9,1,true)
  end
  p.rows[i]=b
 end
 function p:draw()
  local best,data=D.wolfAdvice()
  if previous~=data then selected=data and ordered(data.routes)[1] or 1;previous=data end
  local cur=data and data.now
  local dir=D.direction()
  p.open:SetShown(best~=nil or dir.multi==true)
  local action=best==D.spec and "Behalten" or dir.to=="wolf" and "Jetzt zurückskillen" or "Jetzt skillen"
  local build=(best==D.freeBuild or best==D.guardFree) and "19/32/0 ohne Fokus" or D.guardCheck and "16/32/3 mit Fokus" or "17/31/3 mit Fokus"
  title:SetText(not cur and "Vergleich ausstehend" or best and ("|cff65f5cb"..action.."   ·   "..build.."|r") or "Gleichstand   ·   kein Wechsel nötig")
  hit:SetText("Gear für "..dir.name.."    "..hitText(D.gearHit())..(D.guardCheck and "   ·   2/2 Geisterwolf + Waffen der Geister" or "   ·   2/2 Geisterwolf ohne Waffen der Geister"))
  values(cur)
  note:SetText(cur and "Differenz für "..dir.name.." auf demselben Gear   ·   Bis ±3 DPS gilt als Gleichstand." or
   not D.switchKey and "Benötigt vollständige Itemdaten und einen Stufe-60-Orc mit Zweihänder." or
   D.db.autoSim==false and "Auto-Sim ist aus. Unter Optionen einschalten." or
   "Mit /reload übertragen. Nach der WoWSims-Meldung noch einmal /reload eingeben.")
  if dir.multi then
   title:SetText((best and "3 min · Wechsel auf " or "3 min · Beste Sim ")..dir.name)
   local labels={}
   for i,name in ipairs(D.metaNames) do if i<=5 or i==6 and data.mana and data.mana[180][6] then labels[i]=name.." "..math.floor(cur.scores[i]+.5) end end
   note:SetText("3 min · "..table.concat(labels,"   ·   ").." DPS")
   if data.mana then
    local lines={}
    for i=1,3 do
     local v=data.mana[300][i]
     lines[i]=D.metaNames[i].."  "..D.number(v.dps).." DPS · "..math.floor(v.oom+.5).." s"
    end
    hit:SetText("5 min · Manamangel     "..table.concat(lines,"     "))
   end
  end
  local routes=data and data.routes or {}
  local route=routes[selected]
  if route and route.dir then dir=route.dir end
  local indices=ordered(routes)
  p.gainSort:SetShown(#routes>1)
  p.gainSort:SetText("DPS-Gewinn je Weg "..(D.db.routeSort=="asc" and "↑" or D.db.routeSort=="desc" and "↓" or "↕"))
  routeTitle:SetText(route and (best==dir.target and "Weitere Upgrades für "..dir.name or "Auf "..dir.name.." wechseln, wenn alle Teile angelegt sind") or cur and (data.matched and "Kombination angelegt. Mit /reload neue Alternativen berechnen." or "Kein weiterer Wechselweg mit klarem Vorteil gefunden.") or "")
  local compact=#indices>3
  for i,b in ipairs(p.buttons)do
   local span=compact and 167 or 222
   b:ClearAllPoints();b:SetPoint("TOPLEFT",p,"TOPLEFT",(i-1)*span,-153)
   b:SetWidth(span-6);b:Fit(span+2)
   b.routeIndex=indices[i]
   local r=routes[b.routeIndex]
   b:SetShown(r~=nil)
   if r then
    local prefix=D.routeOwned(r) and "|cff65f5cbBereit|r" or r.pvp and "PvP" or (compact and "#" or "Weg ")..b.routeIndex
    local delta=D.delta(r[dir.to]-r[dir.from])
    b:SetText(r.dir and (prefix.." · "..r.dir.name.." · "..r.hit.." Hit") or compact and (prefix.." · "..r.hit.." Hit · "..delta:gsub(" DPS","")) or (prefix.."  ·  "..r.hit.." Hit  ·  "..delta))
    if b.routeIndex==selected then b:LockHighlight()else b:UnlockHighlight()end
   end
  end
  after(route)
  gain:SetText(route and (hitText(route.hit)..(cur and "      ·      "..D.delta(route[dir.to]-cur[dir.from]).." gegenüber "..dir.other.." mit heutigem Gear" or "   ·   Vergleich für das vollständige Set")) or "")
  local entries={}
  local order=D.db.sortBy and D.db.sortBy[7] or 1
  if route then
   for _,step in ipairs(route.items)do entries[#entries+1]={id=step[2],change=step} end
  end
  entries=D.sortRows(entries,order,1)
  for i,b in ipairs(p.rows)do
   local change=entries[i] and entries[i].change
   b:SetShown(change~=nil)
   if not change then D.bindItem(b,nil) end
   if change then
    b.targetName=dir.name
    local j,id=unpack(change)
    local item=D.loot[id]
    b.old=D.gear[j]
    D.bindItem(b,id)
    local tex=C_Item and C_Item.GetItemIconByID or GetItemIcon
    local lookup=C_Item and C_Item.GetItemNameByID
    b.icon:SetTexture(tex and tex(id) or 134400)
    b.name:SetText((lookup and lookup(id) or D.itemName(id)).."   ·   "..D.slot[j])
    local detail=entries[i].sortText
    if order==2 or order==3 then detail="Einzeln "..D.delta(select(2,D.rating(D.compare(id),1))) end
    b.source:SetText((detail and detail.."   ·   " or "")..(item and item.zone.."   ·   "..item.boss or ""))
    local owned=D.location(id)
    b.state:SetText(owned and "|cff65f5cb"..owned.."|r" or D.db.bankChecked and "Fehlt" or "Bank prüfen")
    local function raw(k)return D.stats[k] and D.stats[k][5][17] or 0 end
    b.hit:SetText(("%+d Hit (Item)"):format(raw(id)-raw(b.old)))
   end
  end
  foot:SetText(route and "Alle angezeigten Items gemeinsam tauschen. Die Bank zählt mit. Tokens erst einlösen." or "")
  help:SetText(route and "Klick zum Prüfen   ·   Strg + Klick zum Anprobieren   ·   Slot-Verzauberungen bleiben gleich." or "")
 end
 return p
end
