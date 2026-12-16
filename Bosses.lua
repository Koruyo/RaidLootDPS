local _,D=...
-- Melee recommendations, not encounter simulations. See README for the fight guides.
local raids={
 {"Hyjal Summit",{
  {"Bandalar",2,"Treants am Boss? Bei langen Wellen 3 Ziele."},
  {"Old Gloomlurker",1,"Die Gruppen kämpfen getrennt."},
  {"Gharalis the Abyssal",1,"Bossfokus, der Geist kommt erst zum Schluss."},
  {"Kathris the Haunted",2,"Kopien mitnehmen, bei Bossfokus 1 Ziel."},
  {"Anara Chillwind",1,"Zwischen den Bewegungsphasen Bossfokus."},
  {"Elder Minderel",2,"Addwechsel, bei getrennten Zielen 1 Ziel."},
  {"Tracker Stillwind",1,"Am Boss bleiben, Fallen umgehen."},
  {"Ancient of Decay",1,"Bossfokus zwischen den Positionswechseln."},
  {"Time-Lost Battalion",2,"Kurze Überschneidungen und kleine Adds."},
  {"Sylvestris Dusksong",2,"Nur 1 Ziel, solange der Greif Priorität hat."},
  {"Council of Thorns",3,"Treants bündeln. Bei Einzelauftrag 1 Ziel."},
  {"Nythus the Dreambound",1,"Schaden für die Betäubung aufsparen."},
  {"The Wild King",1,"Bei längeren Addphasen 2 Ziele erwägen."},
 }},
 {"Barrow Deeps",{
  {"Chillhowl",1,"Bossfokus mit Bewegungspausen."},
  {"Elder Tangleclaw",1,"Totems gezielt einzeln ausschalten."},
  {"Amethrax",1,"Ein Boss, bei Kristallen ausweichen."},
  {"Well of Sorrow",1,"Tränen getrennt ausschalten."},
  {"Khalith the Dreadspinner",2,"Arrax und Khalith nebeneinander treffen."},
 }},
 {"Onyxia",{
  {"Onyxia",1,"Bodenphasen. Für Welpen das AoE-Set nutzen."},
 }},
 {"Trash",{
  {"Kleine Gruppen",2,"Zwei erreichbare Ziele, wenig Zeit für AoE."},
  {"Größere Gruppen",3,"Standard für längere Gruppen mit 3+ Zielen."},
  {"Dichte Gruppen",5,"Bei dauerhaft fünf oder mehr Zielen."},
 }}
}
function D.bossPanel(f,label,button,openSet)
 local p=CreateFrame("Frame",nil,f)
 p:SetSize(662,530);p:SetPoint("TOPLEFT",194,-68)
 local zone=1
 p.tabs={};p.rows={}
 for i,raid in ipairs(raids)do
  local index=i
  p.tabs[i]=button(p,(i-1)*167,0,161,raid[1],function()zone=index;p:draw()end)
 end
 label(p,0,-43,662,"GameFontHighlightSmall"):SetText("Verstärker   ·   Klick öffnet die empfohlene BiS-Liste. Entscheidend sind gleichzeitig erreichbare Ziele.")
 for i=1,13 do
  local row=CreateFrame("Button",nil,p)
  p.rows[i]=row
  row:SetSize(662,31);row:SetPoint("TOPLEFT",0,-72-(i-1)*33)
  D.tint(row,0,0,662,31,.05,.12,.17)
  row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
  row.name=label(row,8,-9,195)
  row.mode=label(row,207,-9,79,"GameFontNormal")
  row.reason=label(row,288,-9,372,"GameFontHighlightSmall")
  row:SetScript("OnClick",function(self)openSet(self.targets)end)
 end
 local note=label(p,0,-509,662,"GameFontHighlightSmall")
 function p:draw()
  for i,b in ipairs(self.tabs)do if i==zone then b:LockHighlight()else b:UnlockHighlight()end end
  for i,row in ipairs(self.rows)do
   local entry=raids[zone][2][i]
   row:SetShown(entry~=nil)
   if entry then
    row.targets=entry[2]
    row.name:SetText(entry[1]);row.mode:SetText(D.labels[row.targets].."  >");row.reason:SetText(entry[3])
   end
  end
  note:SetText(zone==2 and "Barrow Deeps   ·   Die fünf Kämpfe im aktuellen Lootkatalog." or "Empfehlungen für Nahkämpfer. Die Simulationen rechnen mit einer festen Zielanzahl.")
 end
 return p
end
-- Compare by item identity, including both interchangeable ring and trinket slots.
local function includes(gear,id)
 for _,k in ipairs(gear)do if k==id then return true end end
end
function D.aoePart(id,mode)
 return id~=0 and not includes(D.bisSet(1).gear,id) and includes(D.bisSet(mode).gear,id)
end
function D.aoeRows(mode,missing)
 local rows,total,owned={},0,0
 for slot,id in ipairs(D.bisSet(mode).gear)do
  if D.aoePart(id,mode)then
   total=total+1
   local loc=D.location(id)
   if loc then owned=owned+1 end
   if not loc or not missing then
    rows[#rows+1]={id=id,slot=D.slot[slot],location=loc}
   end
  end
 end
 return rows,total,owned
end
-- Compare the selected Enhancement profiles without changing the active fight.
function D.weaponTip(tt,id)
 local single,exact=D.bisSet(1)
 local main=single.gear[15]
 local groups,order={},{}
 local relevant=main==id
 for _,mode in ipairs({2,3,5}) do
  local set,match=D.bisSet(mode)
  local weapon=set and set.gear[15]
  if weapon and weapon>0 then
   if weapon==id then relevant=true end
   if not groups[weapon] then
    groups[weapon]={targets={},exact=true}
    order[#order+1]=weapon
   end
   local g=groups[weapon]
   g.targets[#g.targets+1]=mode
   g.exact=g.exact and match
  end
 end
 if not relevant then return end
 D.section(tt,"BiS-Waffen · Verstärker")
 local function show(label,key,match)
  local name=D.itemName(key)
  D.pair(tt,label..(match and "" or " (Ref.)"),key==id and "|cffffd66b"..name.."|r" or name)
 end
 show("Einzelziel",main,exact)
 for _,key in ipairs(order) do
  local g=groups[key]
  show("AoE · "..table.concat(g.targets,"/").." Ziele",key,g.exact)
 end
 return true
end
function D.aoeTip(tt,id)
 local list={}
 for _,mode in ipairs({2,3,5})do
  if D.aoePart(id,mode)then list[#list+1]=tostring(mode) end
 end
 if #list>0 then D.pair(tt,"Fürs AoE-Set aufheben",table.concat(list," / ").." Ziele")end
end

function D.aoeDropKey(id)
 if D.db.popup==false or D.db.aoePopup==false then return end
 local mode=({[2]=2,[3]=3,[5]=5})[D.db.aoeMode] or 3
 local function missing(key)
  return key and D.aoePart(key,mode) and not D.location(key)
 end
 if missing(id) then return id,mode end
 if missing(D.tokens[id]) then return D.tokens[id],mode end
 for _,reward in ipairs(D.raidTokens[id] or {}) do
  if missing(reward) then return reward,mode end
 end
end
