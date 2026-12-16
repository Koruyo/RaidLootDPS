local _,D=...
local function complete(g,e)
 if type(g)~="table" or type(e)~="table" then return false end
 for j=1,17 do
  local id=g[j]
  if type(id)~="number" or type(e[j])~="number" then return false end
  if id==0 then
   if j~=16 or not D.stats[g[15]] or D.stats[g[15]][2]~=4 then return false end
  elseif not D.stats[id] then return false end
  if e[j]~=0 and not D.enchantStats[e[j]] then return false end
 end
 return D.stats[g[15]][2]~=4 or g[16]==0
end
local function decode(key)
 local t,items=key:match("^%d;%d;([0-5%-]+);(.+)$")
 if not t then return end
 local g,e={},{}
 for id,en in items:gmatch("(%d+):(%d+)") do g[#g+1]=tonumber(id);e[#e+1]=tonumber(en) end
 if complete(g,e) then return {gear=g,worn=e,initial=true},t end
end
function D.encodeGear(g,e)
 local a={}
 for j=1,17 do a[j]=g[j]..":"..(e[j] or 0) end
 return table.concat(a,",")
end
local function migrate(db,g)
 if db.sets then return end
 db.sets={}
 local initial,trees={},{}
 local matches=false
 for i,key in pairs(D.seedGear or {}) do
  initial[i],trees[i]=decode(key)
  if initial[i] and (D.same(g,initial[i].gear) or (db.rldRequest or ""):find(D.encodeGear(initial[i].gear,initial[i].worn),1,true)) then matches=true end
 end
 if matches then
  db.sets=initial
  for i,t in pairs(trees) do db.knownTrees[i]=db.knownTrees[i] or t end
 end
end
function D.healShield(g)
 local off=g and D.stats[g[16]]
 return off and off[6]==7 and true or false
end
local function repair(sets)
 local wrong=sets[1]
 if not wrong or not D.healShield(wrong.gear) then return end
 sets[3]=sets[3] or wrong
 sets[1]=nil
 -- Only recover an export that belongs to the same character's healer set.
 local seed=D.seedGear or {}
 local heal=seed[3] and decode(seed[3])
 local enh=seed[1] and decode(seed[1])
 if heal and enh and D.same(heal.gear,wrong.gear) and not D.healShield(enh.gear) then sets[1]=enh end
end
local function recognize(g,active)
 if D.healShield(g) then
  local ele=D.db.sets[2]
  local savedEle=D.gearSets and D.gearSets[2]
  if ele and ele.manual and D.same(g,ele.gear) or active==2 and savedEle and savedEle.setID and D.same(g,savedEle.gear) then return 2 end
  return 3
 end
 local physical,spell,heal=0,0,0
 for _,id in ipairs(g) do
  if id~=0 then
   local s=D.stats[id][5]
   physical=physical+(s[0] or 0)+(s[1] or 0)+(s[21] or 0)/2
   spell=spell+(s[5] or 0)+(s[10] or 0)
   heal=heal+(s[4] or 0)-(s[5] or 0)
  end
 end
 local closest,best,tie=nil,0,false
 for i=1,3 do
  local saved=D.db.sets[i]
  if saved then
   local n=0
   for j=1,17 do if g[j]==saved.gear[j] and g[j]~=0 then n=n+1 end end
   if D.same(g,saved.gear) then
    if saved.manual then return i end
    closest,best=i,17
   elseif n>best then closest,best,tie=i,n,false
   elseif n==best then tie=true end
  end
 end
 if best==17 then return closest end
 if best>=13 and not tie and D.db.sets[closest].manual and D.db.sets[closest].gear[15]==g[15] then return closest end
 if D.stats[g[15]][2]==4 and active==1 and heal<60 then return 1 end
 -- Healing-only power distinguishes healer gear from shared caster gear.
 if heal>=60 and physical<45 then return 3 end
 if physical>=45 and heal<60 then return 1 end
 if spell>=75 and physical<35 and heal<30 and active==2 then return 2 end
 if best>=13 and not tie and D.db.sets[closest].gear[15]==g[15] then return closest end
 if spell>=75 and physical<35 and heal<30 and active~=3 then return 2 end
 if active and not D.db.sets[active] and (active~=1 or physical>30) and not closest then return active end
end
function D.selectGear(g,e,spec,ready,forced)
 local db=D.db
 db.knownTrees=db.knownTrees or {}
 local active=D.mainRole(spec)
 D.actualGear,D.actualSpec,D.actualEnch=g,spec,e
 local valid=ready and complete(g,e)
 if valid or db.rldRequest then migrate(db,g) end
 if active then
  local spent=0
  for n in spec:gmatch("%d")do spent=spent+tonumber(n) end
  if spent==51 or not db.knownTrees[active] then db.knownTrees[active]=spec end
 end
 local sets=db.sets or {}
 repair(sets)
 if forced==1 and D.healShield(g) then forced=nil end
 local role=valid and (forced or recognize(g,active))
 D.gearRole=role
 if role then
  local prev=sets[role]
  if forced then
   -- Undo the most recent automatic assignment if it was a misclassification.
   local old=D.lastAssignment
   if old and old.role~=role and sets[old.role] and D.same(g,sets[old.role].gear) then
    sets[old.role]=old.previous
   end
   D.lastAssignment=nil
   for i,s in pairs(sets)do if i~=role and D.same(g,s.gear) then s.manual=nil end end
  elseif not prev or not D.same(g,prev.gear) then
   D.lastAssignment={role=role,previous=prev}
  end
  sets[role]={gear=g,worn=e,manual=forced~=nil or prev and prev.manual and prev.gear[15]==g[15] or nil}
 end
 if forced and db.setChoice then db.setChoice[forced]=-1 end
 D.gearSets=D.readSets(g,e,sets,complete)
 local enh=D.gearSets[1]
 D.gear=enh and enh.gear or D.start
 D.worn=enh and enh.worn or D.ench
 D.spec=db.knownTrees[1]
 D.linksReady=enh~=nil
 return role
end
function D.roleGear(i)
 local s=D.gearSets and D.gearSets[i]
 if s then return s.gear,s.worn end
end
function D.inSet(r,i)
 if r.inSet then return r.inSet[i] end
 return r.equipped
end
function D.gearLabel(i)
 local s=D.gearSets and D.gearSets[i]
 if not s then return "Referenz" end
 if s.setID then return "WoW · "..s.name end
 if D.gearRole==i then return "Angelegt" end
 return s.initial and "Export" or "Gespeichert"
end
function D.gearSummary()
 return "Verstärker: "..D.gearLabel(1).."   ·   Ele: "..D.gearLabel(2).."   ·   Heilung: "..D.gearLabel(3)
end
function D.assignGear(i)
 if not D.roles[i] then return end
 if D.refreshGear(i)~=i then
  if i==1 and D.healShield(D.actualGear) then
   print("|cff44decaRaidLootDPS|r  Schild erkannt. Das Zweihand-Set bleibt erhalten.")
   return
  end
  print("|cff44decaRaidLootDPS|r  Unvollständige oder unbekannte Ausrüstung. Gespeicherte Sets bleiben erhalten.")
  return
 end
 D.refreshReady()
 D.refreshWindow()
 print("|cff44decaRaidLootDPS|r  Aktuelles Set für "..D.roles[i].." gespeichert.")
end
