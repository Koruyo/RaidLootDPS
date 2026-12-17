local _,D=...
D.guardBuild="053303101-055030110051212051-03"
-- WoWSims Forever v1.0.65, spell, name, maximum, row and column (zero based).
local trees={
{
{16039,"Convection",5,0,1},
{16035,"Concussion",5,0,2},
{30160,"Elemental Devastation",3,1,0},
{16040,"Reverberation",5,1,1},
{16578,"Elemental Alacrity",3,1,2},
{16038,"Call of Flame",3,1,3},
{16164,"Elemental Focus",1,2,0},
{28996,"Elemental Warding",3,2,1},
{16086,"Trial by Fire",2,3,0},
{29062,"Eye of the Storm",3,3,1},
{1222988,"Earthbound",1,3,3},
{28999,"Elemental Reach",2,4,0},
{16120,"Call of Thunder",1,4,1},
{408438,"Lightning Overload",3,4,2},
{16089,"Elemental Fury",5,5,2},
{16166,"Lightning Mastery",1,6,1},
},
{
{16043,"Earth's Grasp",2,0,0},
{16255,"Thundering Strikes",5,0,1},
{17485,"Ancestral Knowledge",5,0,2},
{16258,"Guardian Totems",2,1,0},
{415140,"Mental Dexterity",3,1,1},
{16261,"Improved Lightning Shield",3,1,2},
{16266,"Elemental Weapons",3,2,0},
{1223030,"Shamanistic Focus",1,2,2},
{16254,"Anticipation",3,2,3},
{16252,"Toughness",5,3,0},
{16256,"Flurry",5,3,1},
{17364,"Stormstrike",1,3,2},
{16262,"Improved Ghost Wolf",2,3,3},
{16268,"Spirit Weapons",1,4,0},
{30812,"Mental Quickness",2,4,1},
{1223031,"Improved Stormstrike",2,4,2},
{408498,"Maelstrom Weapon",5,5,2},
{425336,"Rage of the Farseer",1,6,1},
},
{
{16182,"Improved Healing Wave",5,0,1},
{16179,"Tidal Focus",5,0,2},
{1223033,"Mindfulness",3,1,0},
{29187,"Natural Grace",3,1,1},
{16173,"Totemic Focus",5,1,2},
{16184,"Improved Reincarnation",2,1,3},
{16176,"Ancestral Healing",3,2,0},
{16181,"Healing Focus",3,2,1},
{408510,"Water Shield",1,2,2},
{16194,"Tidal Mastery",5,3,0},
{16187,"Restorative Totems",5,3,1},
{16190,"Mana Tide Totem",1,3,2},
{29206,"Healing Way",3,4,1},
{16188,"Nature's Swiftness",1,4,2},
{16178,"Purification",5,5,2},
{408521,"Riptide",1,6,1},
},
}
local names={"Elementar","Verstärkung","Wiederherstellung"}
local function ranks(code)
 local parts={}
 for tree in (code.."---"):gmatch("(%d*)%-") do parts[#parts+1]=tree end
 return parts
end

local function talentInfo(t)
 local api=C_Spell
 local name=api and api.GetSpellName and api.GetSpellName(t[1])
 local texture=api and api.GetSpellTexture and api.GetSpellTexture(t[1])
 return name or t[2],texture or 134400
end
local function describe(b)
 local t=b.t
 local tt=GameTooltip
 tt:SetOwner(b,"ANCHOR_RIGHT")
 if tt.SetSpellByID then pcall(tt.SetSpellByID,tt,t[1]) end
 tt:AddLine(t[2].."  •  "..names[b.tree],1,.82,.39)
 tt:AddLine("Reihe "..(t[4]+1).."  ·  Spalte "..(t[5]+1),.78,.85,.96)
 tt:AddLine(b.change.."  •  "..b.before.."/"..t[3].." → "..b.after.."/"..t[3],1,1,1)
 if t[1]==16179 then tt:AddLine("Zweihand gegen Bosse   ·   3/5 benötigt 50 Hit, 0/5 benötigt 80 Hit.",.44,.95,.8,true) end
 if t[1]==408498 then tt:AddLine("5/5 gibt dauerhaft 9 % Trefferchance für alle Zauber. Die Stapel verstärken Blitzschlag.",.44,.95,.8,true) end
 if t[1]==16268 then tt:AddLine("Ohne Spirit Weapons entfallen Parade und die Bedrohungsreduktion.",1,.78,.38,true) end
 if t[1]==16262 and b.after==0 then tt:AddLine("Ohne die Punkte dauert der Wechsel in den Geisterwolf länger.",1,.78,.38,true) end
 tt:Show()
end
function D.talentPanel(f,label,button,fill)
 local panel=CreateFrame("Frame",nil,f)
 panel:SetSize(662,361);panel:SetPoint("TOPLEFT",14,-96)
 local grid,list={},{}
 local function cell(full)
  local b=CreateFrame("Button",nil,panel)
  b:SetSize(full and 51 or 660,full and 35 or 42)
  b.bg=fill(b,.9)
  b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetSize(30,30);b.icon:SetPoint("LEFT",3,0)
  b.rank=label(b,full and 34 or 420,full and -10 or -13,full and 17 or 115,"GameFontHighlightSmall")
  if not full then
   b.title=label(b,44,-4,370)
   b.sub=label(b,44,-22,370,"GameFontHighlightSmall")
   b.action=label(b,530,-13,125)
  end
  b:SetScript("OnEnter",describe)
  b:SetScript("OnLeave",function() GameTooltip:Hide() end)
  return b
 end
 local headings={}
 for i,tree in ipairs(trees) do
  headings[i]=label(panel,(i-1)*222+5,-1,220,"GameFontNormal")
  for j,t in ipairs(tree) do
   local b=cell(true)
   b:SetPoint("TOPLEFT",(i-1)*222+t[5]*54,-21-t[4]*37)
   b.t,b.tree,b.j=t,i,j
   grid[#grid+1]=b
  end
 end
 for i=1,6 do
  local b=cell(false);b:SetPoint("TOPLEFT",0,-(i-1)*46);list[i]=b
 end
 local foot=label(panel,4,-286,654,"GameFontHighlightSmall")
 local bars,values,deltas,costs,titles={},{},{},{},{}
 local adviceLines={}
 for i=1,3 do adviceLines[i]=label(panel,4,-305-(i-1)*23,654,"GameFontHighlight") end
 local function points(s)
  local n=0
  for x in s:gmatch("%d")do n=n+tonumber(x) end
  return n
 end
 local function split(code)
  local t=ranks(code)
  return {points(t[1]),points(t[2]),points(t[3])}
 end
 for i,mode in ipairs(D.modes) do
  local x=(i-1)*132
  titles[i]=label(panel,x+4,-302,130,"GameFontNormalSmall");titles[i]:SetText(D.labels[mode])
  values[i]=label(panel,x+4,-318,128,"GameFontHighlightSmall")
  deltas[i]=label(panel,x+4,-342,130,"GameFontHighlightSmall")
  costs[i]=label(panel,x+4,-358,130,"GameFontHighlightSmall")
  costs[i]:SetText("|cffffcf91Wolf −"..D.number(D.wolfCost[i]).." DPS|r")
  local bar=panel:CreateTexture(nil,"ARTWORK")
  bar:SetPoint("TOPLEFT",x+4,-335);bar:SetColorTexture(.2,.87,.73,1)
  bars[i]=bar
 end
 local full=false
 local free={940.2,942.2,1102.7,1290.8,1617.6}
 f.free=button(f,194,-100,205,"Wolf ohne Gezeitenfokus",function() D.db.guardPreview=false;D.db.noFocus=true;D.db.noWolf=false;panel:draw() end)

 -- Exported gear, 6000 iterations per scenario, seed 419.
 local guarded={956.7,956.8,1113.4,1282.3,1555.9}
 f.guard=button(f,692,-68,160,"Wolf + Waffen d. Geister",function()
  D.db.noFocus=false;D.db.noWolf=false;D.db.guardPreview=true;panel:draw()
 end)
 f.guardFree=button(f,692,-68,128,"19/32/0 + Waffen",function()
  D.db.noFocus=true;D.db.noWolf=false;D.db.guardPreview=true;panel:draw()
 end)
 function panel:draw()
  local guided=f.advising
  local advice=guided and D.adviceKey and D.advice[D.adviceKey]
  if advice then
   local saved=advice[1] and advice[1].code:match("^[^-]*%-([0-5]+)")
   if not saved or saved:sub(13,14)~="21" then advice=nil end
  end
  local pick=1
  local caster=f.casterRole
  local meta=f.metaPick
  local mana=meta==D.manaIndex
  local strikes=mana and 2 or meta and (meta==6 and 1 or meta-1)
  local tidal=mana and 3 or meta and (meta==6 and 2 or 3-meta)
  local multi=meta and not mana and D.multiAdvice()
  local raid=guided and not caster and not meta and D.raidRecommendation()
  local entry,slot
  if raid then
   local specific
   specific,slot=D.raidScenario(raid)
   if raid.single then specific=raid.ranked[1] end
   pick=specific and f.byBoss and 2 or 1
   advice={D.practicalRaidBuild(raid),specific}
   entry=advice[pick]
  end
  if meta then
   pick=1
   advice={{code=D.metaCodes[meta],dps=multi and multi.now.scores[meta] or 0}}
  end
  f.raidProfile=raid and (D.metaIndex[entry.code] or raid.single and entry.code==D.guardBuild and 4) or nil
  if guided then
   f.adviceToggle:SetText((meta or f.raidProfile) and "BiS für diese Skillung" or caster and "Zur BiS-Liste" or "Referenzprofile")
  end
  local personal
  if caster then
   local goal=D.casterGoal(caster)
   local sim=D.sim(caster)
   personal=sim and sim.caster
   advice={{code=goal.code,dps=goal.power},personal and {code=personal.code,dps=personal.best} or nil}
   pick=personal and f.personal and 2 or 1
  end
  for i=1,5 do
   for _,widget in ipairs({bars[i],values[i],deltas[i],costs[i],titles[i]}) do widget:SetShown(not guided) end
  end
  for _,widget in ipairs(adviceLines)do widget:SetShown(guided) end
  if guided then
   for i,b in ipairs({f.pickWolf,f.pickBare})do
    local entry=advice and advice[i]
    if raid then
     b:SetText((i==1 and (raid.single and entry.code==D.spec and "Behalten" or "Jetzt skillen") or raid.single and "Kurzer Kampf" or "Vergleich · "..D.labels[D.db.mode])..(entry and "   ·   "..table.concat(split(entry.code),"/") or "   ·   kein Bossprofil"))
    else
     b:SetText(i==1 and "Mit Wolf"..(entry and ("  ·  "..table.concat(split(entry.code),"/").."  ·  "..D.number(entry.dps).." DPS") or "") or "")
    end
    b:SetShown(i==1 or caster~=nil or meta~=nil or raid~=nil)
    b:SetEnabled(not meta and entry~=nil)
    if meta then
     b:SetText(i==1 and (D.metaNames[meta].."   ·   Wolf und Waffen der Geister") or ("Sturmschlag verbessert "..strikes.."/2   ·   Fokus "..tidal.."/5"))
    end
    if caster then
     b:SetText((i==1 and "BiS-Set" or "Dein Set")..(entry and ("  ·  "..table.concat(split(entry.code),"/").."  ·  "..D.casterPower(caster,entry.dps)) or " · Sim offen"))
    end
    if i==pick then b:LockHighlight() else b:UnlockHighlight() end
   end
   f.copy:SetShown(advice~=nil);f.treeButton:SetShown(advice~=nil);f.input:SetShown(advice~=nil)
   if not advice then
    for _,set in ipairs({headings,grid,list}) do for _,b in ipairs(set) do b:Hide() end end
    f.note:SetText("Waffen der Geister 1/1   ·   "..D.labels[D.db.mode].."   ·   Kein passender Simulationslauf")
    foot:SetText("Empfehlung für deine angelegten Gegenstände und Verzauberungen")
    adviceLines[1]:SetText(not D.adviceKey and "Verstärker-Set oder Talente fehlen. Set mit /rld gear zuordnen." or D.db.autoSim==false and "Aktiviere die automatische Simulation in den Optionen." or "Unter Ausrüstung „Simulation starten“ wählen oder ausloggen.")
    adviceLines[2]:SetText("Nach der Desktop-Meldung „Ergebnisse laden“ oder beim nächsten Login ansehen.")
    adviceLines[3]:SetText("Die Referenzprofile oben verwenden andere Ausrüstung.")
    f.hint:SetText("Für Stufe 60, Orc und aktive Verstärker-Skillung.")
    return
   end
  end
  local guard=D.db.guardPreview
  local wolf=D.db.noWolf~=true
  local zero=D.db.noFocus
  local target=zero and {19,32,0} or guard and {16,32,3} or {17,31,3}
  local code=guard and zero and D.guardFree or guard and D.guardBuild or zero and D.freeBuild or wolf and D.wolf or D.optimized
  if guided then code=advice[pick].code;target=split(code) end
  local goal=ranks(code)
  local actual=ranks(caster and (D.db.knownTrees[caster] or D.defaults[caster]) or D.spec or D.talents)
  local focus,changes,totals=nil,{}, {0,0,0}
  local function chosen(b,on) if on then b:LockHighlight() else b:UnlockHighlight() end end
  chosen(f.free,zero and not guard);chosen(f.guard,guard and not zero);chosen(f.guardFree,guard and zero);chosen(f.withWolf,wolf and not zero and not guard);chosen(f.noWolf,not wolf)
  f.input:SetText(code)
  f.hint:SetText(wolf and "Hier fehlt das Talent Waffen der Geister (Parade und weniger Bedrohung). Code anklicken und kopieren." or "Ohne Wolf bleibt das Talent Waffen der Geister. Der Geisterwolf braucht länger. Code anklicken und kopieren.")
  for i=1,5 do
   local a,b,c=D.builds[1][i+1],D.builds[2][i+1],D.builds[3][i+1]
   local z=guard and zero and D.guardFreeDps[i] or guard and guarded[i] or zero and free[i] or wolf and c or b
   costs[i]:SetText(guard and ("|cffffcf91vs. "..(zero and "16" or "19").." "..D.delta(z-(zero and guarded[i] or D.guardFreeDps[i])).."|r") or zero and ("|cffffcf91vs. Wolf "..D.delta(z-c).."|r") or ("|cffffcf91Wolf −"..D.number(D.wolfCost[i]).." DPS|r"))
   values[i]:SetText(D.number(z).." DPS")
   bars[i]:SetSize(math.max(1,116*(z-a)/210),4)
   deltas[i]:SetText("|cff60e7c4"..D.delta(z-a).."|r")
  end
  local function paint(b,src)
   local t,i,j=src.t,src.tree,src.j
   local a=tonumber(actual[i]:sub(j,j)) or 0
   local z=tonumber(goal[i]:sub(j,j)) or 0
   local df=z-a
   local name,tex=talentInfo(t)
   local color=df>0 and "|cff65f5cb" or df<0 and "|cffff9984" or "|cffe0ebff"
   b.t,b.tree,b.before,b.after=t,i,a,z
   b.change=df>0 and ("+"..df.." rein") or df<0 and (df.." raus") or "Behalten"
   b.icon:SetTexture(tex)
   if b.icon.SetDesaturated then b.icon:SetDesaturated(a==0 and z==0) end
   b.bg:SetColorTexture(df<0 and .38 or .04,df>0 and .31 or .105,.15,.96)
   if b.title then
    b.title:SetText(name)
    b.sub:SetText(names[i].."  ·  Reihe "..(t[4]+1).."  ·  Spalte "..(t[5]+1))
    b.rank:SetText(a.."/"..t[3].."  →  "..z.."/"..t[3])
    b.action:SetText(color..b.change.."|r")
   else
    b.rank:SetText(color..z.."|r")
    totals[i]=totals[i]+a
    if df~=0 then changes[#changes+1]=b end
   end
  end
  for _,b in ipairs(grid) do
   paint(b,b);b:SetShown(full)
   if b.t[1]==16179 then focus=b end
  end
  if not guided and #changes<6 and focus.before==focus.after and #changes>0 then changes[#changes+1]=focus end
  if #changes==0 or #changes>6 then full=true;for _,b in ipairs(grid)do b:Show()end end
  for i,h in ipairs(headings)do h:SetShown(full);h:SetText(names[i].."  "..totals[i].." → "..target[i]) end
  for i,b in ipairs(list)do
   b:SetShown(not full and changes[i]~=nil)
   if not full and changes[i]then paint(b,changes[i])end
  end
  f.treeButton:SetText(#changes==0 and "Ziel erreicht" or #changes>6 and "Alle Änderungen" or full and "Änderungsliste" or "Talentbäume")
  f.treeButton:SetEnabled(#changes>0 and #changes<=6)
  f.note:SetText((D.spec and (D.actualSpec==D.spec and "Aktiv " or "Gespeichert ") or "Export ")..table.concat(totals,"/").."   →   "..table.concat(target,"/").." Verstärker    •    |cff65f5cbRein|r    |cffff9984Raus|r    •    "..(full and "Zahl = Zielrang" or "Mouseover für Details"))
  local hit=D.gearHit()
  local cap=zero and 80 or 50
  foot:SetText("Startgear (50 Hit)  ·  DPS vs. Export     |     Dein Gear   "..(hit and ((hit>=cap and "|cff65f5cb" or "|cffff9984")..hit.."/"..cap.." Hit|r") or "unbekannt"))
  if raid then
   local p=slot or 1
   local a,b=entry.rows[p],entry.rows[p+1]
   local focusPoints=tonumber((goal[3] or ""):sub(2,2)) or 0
   foot:SetText(D.gearLabel(1).."   ·   "..(hit or "?").."/"..(80-10*focusPoints).." Hit   ·   Geisterwolf 2/2   ·   Waffen der Geister 1/1   ·   "..raid.count.." Varianten")
   local top=raid.ranked[1]
   local label=pick==1 and (code==D.spec and "Behalten" or "Jetzt skillen") or "Nur Szenariovergleich"
   adviceLines[1]:SetText("|cff65f5cb"..label.."  ·  "..table.concat(target,"/").."|r    ·    Dein Zweihand-Set    ·    "..(raid.single and "Einzelziel" or pick==1 and "19 Bossprofile" or D.labels[D.db.mode]))
   adviceLines[2]:SetText((slot and D.labels[D.db.mode] or "1 Ziel").."    ·    3 min  "..D.number(a[1]).." DPS    ·    5 min  "..D.number(b[1]).." DPS    ·    "..D.number(b[2]).." s Manamangel")
   if raid.single then
    adviceLines[3]:SetText("16/32/3 gewinnt bei 3 min rund 8 DPS. Mit 16/33/2 hast du bei 5 min rund 32 s weniger Manamangel.")
    f.hint:SetText("Einzelziel · 16/33/2 für längere Kämpfe und das BiS-Set. Für kurze Kämpfe rechts vergleichen.")
   elseif pick==1 and entry~=top then
    adviceLines[3]:SetText("Gegenüber "..table.concat(split(top.code),"/").." am 5-Minuten-Einzelboss "..D.number(top.rows[2][2]-entry.rows[2][2]).." s weniger Manamangel. Raidmittel fast gleich.")
   else
    adviceLines[3]:SetText(pick==1 and "Beste durchschnittliche Leistung für dein Set. Die BiS-Liste zeigt ein späteres Ausrüstungsziel." or "Für die allgemeine Empfehlung oben links auf „Jetzt skillen“ klicken.")
   end
   f.hint:SetText("Grün hinzufügen, Rot entfernen. Bei bis zu 0,05 Prozentpunkten Abstand zählt ab 15 s weniger Manamangel.")
  elseif mana then
   local set=D.metaGoal(meta,D.db.mode)
   local sample=D.manaSample(D.db.mode)
   foot:SetText(D.labels[D.db.mode].."  ·  13/35/3  ·  "..(hit or "?").."/50 Hit  ·  Geisterwolf 2/2  ·  Waffen der Geister 1/1")
   local function compare(label,row)
    return label.."   ·   "..D.number(row[1][1]).." / "..D.number(row[2][1]).." DPS   ·   "..D.number(row[2][2]).." s Manamangel"
   end
   adviceLines[1]:SetText("BiS 13/35/3   ·   "..D.number(set.dps).." / "..D.number(set.long).." DPS   ·   "..D.number(set.oom).." s Manamangel")
   adviceLines[2]:SetText(sample and compare("Dein Set 13/35/3",sample.rows) or "Elementarwaffen 2/3   ·   Verbesserter Sturmschlag 2/2   ·   Gezeitenfokus 3/5")
   adviceLines[3]:SetText(sample and compare("Dein Set 16/33/2",sample.normal) or "Für dein Set liegt noch kein passender Mana-Vergleich vor.")
   if sample and D.db.mode>=2 then
    f.hint:SetText("17/33/1 bei dauerhaften Adds · "..D.number(sample.adds[1][1]).." / "..D.number(sample.adds[2][1]).." DPS (3 / 5 min) · "..D.number(sample.adds[2][2]).." s Manamangel bei 5 min")
   else
    f.hint:SetText("DPS über 3 / 5 Minuten. Manamangel im 5-Minuten-Kampf. Oben rechts öffnest du die BiS-Liste.")
   end
  elseif meta then
   local goal=D.metaGoal(meta,D.db.mode)
   foot:SetText(D.labels[D.db.mode].."    ·    "..D.metaNames[meta].."    ·    "..(hit or "?").."/"..D.metaCaps[meta].." Hit    ·    Geisterwolf 2/2    ·    Waffen der Geister 1/1")
   adviceLines[1]:SetText("BiS-Set    "..D.number(goal.dps).." DPS    ·    "..goal.hit.." Hit    ·    "..(multi and ("Dein Set    "..D.number(multi.now.scores[meta]).." DPS") or "Persönliche Simulation offen"))
   adviceLines[2]:SetText("Elementarwaffen 1/3    ·    Verbesserter Sturmschlag "..strikes.."/2    ·    Gezeitenfokus "..tidal.."/5")
   adviceLines[3]:SetText(meta==1 and "Ohne verbesserten Sturmschlag fehlt die zusätzliche Manaregeneration dieses Talents." or "Mehr Punkte in verbessertem Sturmschlag erhöhen die Chance auf Manaregeneration.")
   if multi and multi.mana and multi.mana[180][meta] then
    local a,b=multi.mana[180][meta],multi.mana[300][meta]
    adviceLines[3]:SetText("Manamangel   ·   3 min: "..D.number(a.oom).." s   ·   5 min: "..D.number(b.oom).." s   ·   "..D.number(b.dps).." DPS über 5 min")
   end
   f.hint:SetText("Unten die Skillung wechseln. Oben rechts öffnest du die passende BiS-Liste.")
  elseif caster then
   local data=D.casterSets[caster][D.casterMode(caster)]
   local origin=D.db.knownTrees[caster] and "Gespeichert" or "Referenz"
   f.note:SetText(origin.."  "..table.concat(totals,"/").."   →   "..table.concat(target,"/").."    ·    |cff65f5cbRein|r    |cffff9984Raus|r    ·    "..(full and "Zahl = Zielrang" or "Mouseover für Details"))
   foot:SetText(D.casterLabel(caster).."   ·   "..(pick==1 and "BiS-Set mit Verzauberungen" or D.gearLabel(caster)).."   ·   5.000 Durchläufe")
   adviceLines[1]:SetText("|cff65f5cb"..table.concat(target,"/").."   ·   "..D.casterPower(caster,advice[pick].dps).."|r   ·   "..(pick==1 and (data.builds.." Skillungen vorausgewählt und geprüft, "..data.tested.." Set-Kombinationen") or (personal.count.." Skillungen mit deinem Set")))
   if personal then
    adviceLines[2]:SetText("Dein Set   ·   "..D.casterPower(caster,personal.current).."   →   "..D.casterPower(caster,personal.best).."   ·   "..D.metric(personal.best-personal.current,caster).." durch Talente")
   else
    adviceLines[2]:SetText(D.roleGear(caster) and "Für deinen Talentvergleich unter Ausrüstung die Simulation starten und Ergebnisse laden." or "Für den persönlichen Vergleich zuerst ein Set unter Ausrüstung zuordnen.")
   end
   adviceLines[3]:SetText(caster==3 and "Rohheilung inklusive Überheilung. Der tatsächliche Heilbedarf im Raid kann abweichen." or "Kleine Unterschiede können durch Simulationsstreuung entstehen.")
   f.hint:SetText(D.sharedCasterGear() or D.gearSets[caster] and D.gearSets[caster].hasUnknown and "Unbekannte Verzauberungen zählen als 0. Für genaue Werte das Set einmal anlegen." or "Beste getestete Kombination im jeweiligen Szenario. Die Vorauswahl deckt nicht alle Möglichkeiten ab.")
  elseif guided then
   local z=advice[pick].dps
   local delta=z-advice.current

   local need=80-10*(tonumber(goal[3]:sub(2,2)) or 0)
   local title="Mit Wolf"
   foot:SetText(D.gearLabel(1).." · "..(D.stats[D.gear[15]][2]==4 and "Zweihand" or "Einhand").."   ·   "..D.labels[D.db.mode].."   ·   "..(hit or "?").."/"..need.." Hit   ·   "..target[3].."/5 Gezeitenfokus   ·   1/1 Waffen der Geister")
   adviceLines[1]:SetText("|cff65f5cbEmpfehlung · "..title.."   "..table.concat(target,"/").."   ·   "..D.number(z).." DPS|r   ·   "..D.delta(delta).." gegenüber aktuell "..D.number(advice.current))
   adviceLines[2]:SetText("Einzelszenario   ·   "..advice.count.." Varianten getestet   ·   Raidvergleich ausstehend")
   adviceLines[3]:SetText(#changes==0 and "Du hast diese Punkte bereits gesetzt." or (math.abs(delta)<3 and "Kleiner Unterschied im Bereich der Simulationsstreuung." or delta<0 and "Weniger DPS als aktuell. Die Empfehlung behält die Aggroreduktion." or "Die Änderungen oben zeigen den Wechsel von deiner aktiven Skillung."))
   f.hint:SetText(D.gearSets[1].hasUnknown and "Unbekannte Verzauberungen zählen als 0. Für genaue Werte Set einmal anlegen. Kein Felsbeißer." or "Aggroreduktion mit Waffen der Geister   ·   Kein Felsbeißer   ·   Simuliert mit Windzorn")
  elseif guard then
   f.hint:SetText("Waffen der Geister  ·  Ohne Felsbeißer −30 % Angriffsbedrohung, mit Felsbeißer +30 % Bedrohung.")
  elseif zero then
   f.hint:SetText("80 Hit nötig   ·   Mahlstrom 5/5 gibt dauerhaft 9 % Zaubertrefferchance, keinen Nahkampf-Hit.")
  end
 end
 f.withWolf=button(f,260,-9,195,"Mit Wolf  ·  "..D.number(D.builds[3][2]).." DPS",function() D.db.guardPreview=false;D.db.noFocus=false;D.db.noWolf=false;panel:draw() end)
 f.noWolf=button(f,456,-9,194,"Ohne Wolf  ·  "..D.number(D.builds[2][2]).." DPS",function() D.db.guardPreview=false;D.db.noFocus=false;D.db.noWolf=true;panel:draw() end)
 f.copy=button(f,13,-482,136,"Code markieren",function() f.input:SetFocus();f.input:HighlightText() end)
 f.treeButton=button(f,506,-44,170,"",function()full=not full;panel:draw()end)
 return panel
end
