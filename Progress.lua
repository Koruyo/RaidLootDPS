local _,D=...
local function seconds(n)
 n=math.ceil(math.max(0,n))
 return ("%d:%02d min"):format(math.floor(n/60),n%60)
end
local function estimate(key)
 local i,mode,t=key:match("^(%d);(%d);([^;]+);")
 local guard=t==D.guardBuild or t==D.guardFree
 local measured=D.simTimes[i..mode..(guard and "1" or "0")]
 if measured then return measured end
 -- Short local benchmarks, with headroom for service CPU limits and the game.
 local base=i=="3" and 190 or i=="2" and 145 or guard and 205 or 100
 if i=="3" then return mode=="5" and base*1.6 or base end
 return base*(1+math.max(0,tonumber(mode)-1)*.18)
end
function D.progressNow()
 local now=GetServerTime and GetServerTime()
 local started=D.sentAt
 local cursor=started and started+4
 local stages={}
 for _,key in ipairs(D.sentOrder or {}) do
  local duration=estimate(key)
  local row=D.progressRows[key]
  if row and (not started or row[3]<started-5) then row=nil end
  local start=cursor
  if row then start=row[3] end
  local pct,summary,detail=0,"Gesendet","Warte auf Messwerte"
  if D.validSim() and D.results[key] then
   pct,summary,detail=1,"Geladen","Ergebnisse verfügbar"
  elseif row and row[4]==-1 then
   summary,detail="Fehler","Bitte erneut starten"
  elseif row and row[4]==1 then
   pct,summary,detail=.99,"Berechnet","Ergebnisse laden"
  elseif start and now then
   local elapsed=now-start
   if row and row[1]>2 and row[2]>0 then
    local sample=math.max(1,(D.progressReadAt or now)-start)
    duration=math.max(sample,sample*row[2]/row[1])
   end
   local remaining=duration-elapsed
   cursor=start+duration
   pct=math.max(0,math.min(.99,elapsed/duration))
   if elapsed<0 then
    summary="Wartet · ~"..seconds(remaining)
    detail="Voraussichtlicher Start in "..seconds(-elapsed)
   elseif remaining<=0 then
    summary="Bestätigung offen"
    detail="Zeitansatz erreicht. Auf Desktop-Meldung warten."
   else
    summary="~"..math.floor(100*pct).."% · "..seconds(remaining)
    detail="Geschätzte Restzeit inklusive Warteschlange"
   end
   if row then detail="Beim Laden: "..row[1].." von "..row[2].." Vergleichen" end
  end
  stages[key]={pct=pct,summary=summary,detail=detail}
 end
 local rows={}
 for i=1,3 do
  local key=D.simKey(i)
  local value=key and stages[key]
  if D.sim(i) then value={pct=1,summary="100 % · Geladen",detail="Ergebnisse für das ausgewählte Set vorhanden"}
  elseif D.db.autoSim==false then value={pct=0,summary="Auto aus",detail="Auto-Sim in den Optionen aktivieren"}
  elseif not key then value={pct=0,summary="Kein Set",detail="Vollständiges Set unter Ausrüstung auswählen"}
  elseif not value then value={pct=0,summary="Neu · ~"..seconds(estimate(key)),detail="Noch nicht übermittelt. Starten oder ausloggen."} end
  rows[i]=value
 end
 return rows
end

function D.progressView(f,label,button)
 local frame=CreateFrame("Frame",nil,f)
 frame:SetSize(662,530);frame:SetPoint("TOPLEFT",194,-69)
 label(frame,0,0,662,"GameFontNormalLarge"):SetText("Itemvergleiche nach Spezialisierung")
 label(frame,0,-28,662,"GameFontHighlightSmall"):SetText("~ Schätzung ab Übergabe   ·   KDE zeigt die live gezählten Vergleiche.")
 frame.lines={}
 for i=1,3 do
  local y=-57-(i-1)*114
  D.tint(frame,0,y,662,103,.063,.113,.16,1)
  label(frame,14,y-12,260,"GameFontNormal"):SetText("|T"..D.roleIcons[i]..":18|t  "..D.roles[i])
  local value=label(frame,284,y-14,362)
  value:SetJustifyH("RIGHT")
  D.tint(frame,14,y-44,632,9,.14,.21,.27,1)
  local bar=frame:CreateTexture(nil,"ARTWORK")
  bar:SetPoint("TOPLEFT",14,y-44)
  frame.lines[i]={bar=bar,text=value,note=label(frame,14,y-68,630,"GameFontHighlightSmall")}
 end
 frame.extra=label(frame,0,-417,660,"GameFontNormal")
 label(frame,0,-448,662,"GameFontHighlightSmall"):SetText("Talent- und Wechselchecks laufen separat. Erst nach der gemeinsamen Meldung laden.")
 label(frame,0,-474,662,"GameFontHighlightSmall"):SetText("WoW liest neue Messwerte beim Neuladen ein. Restzeiten können bei hoher Last abweichen.")
 function frame:draw()
  local rows=D.progressNow()
  for i,row in ipairs(rows) do
   local b=self.lines[i]
   b.text:SetText(row.summary)
   b.note:SetText(row.detail)
   b.bar:SetSize(math.max(1,632*row.pct),9)
   b.bar:SetShown(row.pct>0)
   if row.pct==1 then b.bar:SetColorTexture(.22,.86,.68,1) else b.bar:SetColorTexture(.94,.69,.27,1) end
  end
  local function state(key,results)return not key and "–" or results[key] and "geladen" or "offen" end
  self.extra:SetText("Talente: "..(D.raidRecommendation() and "Geladen" or state(D.adviceKey,D.advice)).."     ·     Wechselcheck: "..(D.multiAdvice() and "Geladen" or state(D.switchKey,D.switchResults)))
 end
 frame:SetScript("OnUpdate",function(self,dt)
  self.elapsed=(self.elapsed or 0)+dt
  if self.elapsed>=1 then self.elapsed=0;self:draw() end
 end)
 return frame
end
