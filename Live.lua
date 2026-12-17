local _,D=...
local keys,builds={},{}
local active
function D.mainRole(code)
 if not code then return end
 local best,num=nil,0
 local i=0
 for part in (code.."---"):gmatch("(%d*)%-") do
  i=i+1
  local n=0
  for s in part:gmatch("%d")do n=n+tonumber(s) end
  if n>num then best,num=({2,1,3})[i],n end
 end
 return num>=26 and best or nil
end
function D.prepare()
 local db=D.db
 active=D.mainRole(D.actualSpec)
 local valid=UnitLevel("player")==60 and select(2,UnitRace("player"))=="Orc"
 local jobs={}
 local gear
 keys={}
 for i=1,3 do
  local forced=i==1 and ({[2]=D.talents,[3]=D.optimized,[4]=D.wolf,[5]=D.freeBuild,[6]=D.guardBuild,[7]=D.guardFree,[8]=D.metaCodes[1],[9]=D.metaCodes[2],[10]=D.metaCodes[3],[11]=D.metaCodes[6],[12]=D.metaCodes[7]})[db.profile]
  builds[i]=forced or db.knownTrees[i] or D.defaults[i]
  local g,e=D.roleGear(i)
  if valid and g and D.skillSetAllowed(g) and (i~=1 or not D.healShield(g)) then
   local encoded=D.encodeGear(g,e)
   if i==1 then gear=encoded end
   keys[i]=i..";"..(i==1 and db.mode or D.casterJobMode(i))..";"..builds[i]..";"..encoded
   jobs[#jobs+1]=keys[i]
  end
 end
 D.adviceKey=gear and D.spec and ("1;"..db.mode..";"..D.spec..";"..gear) or nil
 db.rldAdvice=db.autoSim~=false and D.adviceKey or nil
 D.switchKey=gear and D.stats[D.gear[15]][2]==4 and (db.mode..";"..gear) or nil
 D.guardCheck=db.spiritOnly~=false or D.useGuard() or D.spec==D.guardBuild or D.spec==D.guardFree or (D.spec==D.talents and (db.profile or 1)==1)
 if D.switchKey and D.guardCheck then D.switchKey="g"..D.switchKey end
 db.rldRequest=#jobs>0 and db.autoSim~=false and table.concat(jobs,"/") or nil
 if db.rldRequest and D.switchKey and D.guardCheck and not D.useGuard() then
  db.rldRequest=db.rldRequest.."/1;"..db.mode..";"..D.guardBuild..";"..gear
 end
 D.hitCap=80-10*tonumber(builds[1]:match("^[^-]*%-[^-]*%-%d(%d)") or 0)
end
-- Custom talents borrow a tested set that meets their melee hit requirement.
function D.bisSet(mode,unfiltered)
 if builds[1]==D.metaCodes[D.manaIndex] then
  return D.metaGoal(D.manaIndex,mode or D.db.mode,unfiltered),true
 end
 if (mode or D.db.mode)==1 then
  local goal=D.resultGoal(26,builds[1],unfiltered)
  if goal then return goal,goal.code==builds[1] end
 end
 local idx=D.metaIndex[builds[1]]
 if idx then return D.metaGoal(idx,mode or D.db.mode,unfiltered),true end
 local profiles=D.db.mailOnly and D.mailProfiles or D.bisProfiles
 local exact=profiles[builds[1]]
 local fallback=(D.hitCap or 50)>50 and D.freeBuild or D.wolf
 if D.guardCheck then fallback=(D.hitCap or 50)>50 and D.guardFree or D.guardBuild end
 local profile=exact or profiles[fallback]
 local row=profile[mode or D.db.mode] or profile[1]
 return unfiltered and row or D.filteredSet(row),exact~=nil
end
function D.simKey(i)return keys[i] end
function D.sim(i)
 return D.validSim() and keys[i] and D.results and D.results[keys[i]]
end
function D.simState(i)
 if not keys[i] then return "Kein Set" end
 if D.sim(i) then return "Sim" end
 if D.db.autoSim==false then return "Auto aus" end
 if D.sentSkills==D.skillKey and D.sentKeys and D.sentKeys[keys[i]] then return "Gesendet" end
 return "Neu"
end
function D.syncStatus()
 local n,total,unsent=0,0,false
 for i=1,3 do
  if keys[i] then total=total+1 end
  if D.sim(i)then n=n+1 end
  if D.simState(i)=="Neu" then unsent=true end
 end
 local advice=D.adviceKey and not D.raidRecommendation() and not D.advice[D.adviceKey]
 for i=2,3 do if D.sim(i) and not D.sim(i).caster then advice=true end end
 local status=D.db.autoSim==false and "Auto aus" or total==0 and "Kein gültiges Set"
  or unsent and "Neue Sets" or n<total and "Gesendet" or advice and "Talente offen" or "Sets simuliert"
 return n.."/"..total.."  ·  "..status
end
function D.itemName(id)
 return id==0 and "leerer Slot" or D.loot[id] and D.loot[id].name or C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id) or D.raidItems[id] and D.raidItems[id][1] or ("Item "..tostring(id))
end
function D.useGuard()
 return D.metaIndex[builds[1]]~=nil or builds[1]==D.guardBuild or builds[1]==D.guardFree
end
function D.guardStats()
 return (builds[1]==D.guardFree and D.freeWeights or D.guardWeights)[D.db.mode]
end
function D.freeGuardActive() return builds[1]==D.guardFree end
local function weight(role,stat)
 if role==1 and D.useGuard() then
  local w=D.guardStats()
  if w[stat] then return w[stat] end
 end
 return D.weights[role][stat] or 0
end
local function baseValue(k,role)
 if k==0 then return 0 end
 local meta=D.stats[k]
 if not meta then return end
 local v=role==1 and meta[4]*2.3 or 0
 for stat,value in pairs(meta[5]) do
  if stat~=17 then v=v+value*weight(role,stat) end
 end
 return v
end
-- Current set thresholds and effective hit are non-linear. Preserve slot enchants.
local function context(gear,ench,role,j,key)
 local hit,sets=0,{}
 local weapon=D.stats[j==15 and key or gear[15]]
 for s,id in ipairs(gear) do
  if s==j then id=key end
  if s==16 and weapon and weapon[2]==4 then id=0 end
  if id~=0 then
   local m=D.stats[id]
   if not m then return end
   local e=D.enchantStats[ench[s] or 0]
   hit=hit+(m[5][17] or 0)+(e and e[17] or 0)
   if m[3]>0 then sets[m[3]]=(sets[m[3]] or 0)+1 end
  end
 end
 local v=0
 for set,n in pairs(sets)do
  local t=D.setBonus[role][set]
  v=v+(t and t[n] or 0)
  if set==2111 and n>=2 then hit=hit+10 end
 end
 return v+math.min(hit,role==1 and D.hitCap or 80)*weight(role,17),hit
end
function D.swapHit(role,slot,id)
 local g,e=D.roleGear(role)
 local _,hit=context(g,e or {},role,slot,id)
 if hit then return math.max(0,math.min(10,(role==1 and D.hitCap or 80)-hit))*weight(role,17) end
end
function D.gearHit()
 if not D.gear or not D.worn then return end
 local _,hit=context(D.gear,D.worn,1)
 return hit
end
function D.compatible(key,slot)
 local group=D.guardGroups[key]
 if not group or not D.useGuard() then return true end
 for i,id in ipairs(D.gear) do
  if i~=slot and D.guardGroups[id]==group then return false end
 end
 return true
end
local function prediction(r,role)
 local gear,worn=D.roleGear(role)
 if not gear then return end
 local m=D.stats[r.key]
 if not m or r.item.zone=="Theorie" then return end
 local slot=m[1]
 local j=slot==13 and ((m[6]==5 or m[6]==7) and 16 or 15) or slot==14 and 17 or slot==12 and 13 or slot
 if j==16 and (not D.stats[gear[15]] or D.stats[gear[15]][2]==4) then return end
 local old=context(gear,worn,role)
 if not old then return end
 local function score(key,idx)
  if key==0 then return 0 end
  local v=baseValue(key,role)
  if not v then return end
  -- Use measured item effects against the original slot as a residual.
  local data=D.roleData[role]
  local test=data and data.values[key]
  local value,at
  if test then value,at=test[1],test[2]
  elseif role==1 then
   for _,a in ipairs(D.loot[key] and D.loot[key].tests or {})do
    if a[1]==idx then
     at=idx
     local tuned=D.itemDeltas()[key*100+idx]
     for n,mode in ipairs(D.modes)do if mode==D.db.mode then value=D.useOpt() and tuned and tuned[n] or a[n+1] end end
    end
   end
  end
  if value and at~=16 and not (role==1 and D.hitCap~=50 and not D.freeGuardActive()) then
   local before=context(D.start,D.ench,role)
   local after=context(D.start,D.ench,role,at,key)
   if after then v=baseValue(D.start[at],role)+value-(after-before) end
  end
  return v
 end
 local best
 for idx=j,j+((slot==11 or slot==12) and 1 or 0)do
  local a,b=score(r.key,idx),score(gear[idx],idx)
  local new=context(gear,worn,role,idx,r.key)
  if new and a and b and (role~=1 or D.compatible(r.key,idx)) then
   local diff=a-b+new-old
   if idx==15 and m[2]==4 and gear[16]~=0 then diff=diff-(baseValue(gear[16],role) or 0) end
   if not best or diff>best[1] then best={diff,idx} end
  end
 end
 return best
end
function D.live(r)
 r.setChanges=nil
 r.values={};r.sources={};r.inSet={}
 for i=1,3 do
  local sim=D.sim(i)
  local snapshot=i==1 and D.singleBuild(keys[i])
  local measured=i==1 and D.manaSwap(builds[i],r.key) or snapshot and snapshot.swaps[r.key]
  local x=measured or sim and sim[r.key]
  local g=D.roleGear(i)
  r.inSet[i]=false
  for _,id in ipairs(g or {}) do if id==r.key then r.inSet[i]=true;break end end
  local matched=active==i and D.actualSpec==builds[i]
  local src=measured and (D.db.mode==1 and "Einzelziel-Sim" or "Profil-Sim") or matched and "Sim" or "Profil-Sim"
  if not x and not r.inSet[i] then
   x=D.resultSwap(i,r.key,g,builds[i])
   if x then src="Nachtlauf" end
  end
  if not g then
   x=i==1 and r.dv and {r.dv,r.index} or i>1 and D.casterJobMode(i)==1 and D.roleData[i].values[r.key] or nil
   src=x and "Referenz" or "ohne Wert"
  elseif r.inSet[i] then x=nil;src=D.gearRole==i and "angelegt" or "im Set"
  elseif not x and i==1 and r.dv and (not r.reference or D.useGuard() and not D.metaIndex[builds[1]] and D.startMatch) then x={r.dv,r.index}
  elseif not x then
   x=prediction(r,i);src="Schätzung"
   if not x then
    x=i==1 and r.dv and {r.dv,r.index} or i>1 and D.casterJobMode(i)==1 and D.roleData[i].values[r.key] or nil
    src=x and "Referenz" or "ohne Wert"
   end
  end
  if x and D.gearSets[i] and D.gearSets[i].hasUnknown and sim and sim[r.key] then src="Sim · VZ ?" end
  if i==1 and x and not D.compatible(r.key,x[2]) then x=nil;src="Auswahlkonflikt" end
  r.values[i]=x;r.sources[i]=src
  D.adjustDPS(r,i)
 end
 local main=r.values[1]
 if r.sources[1]=="Auswahlkonflikt" then r.dv,r.index,r.replace,r.hit=nil,nil,nil,nil end
 if main then
  r.dv,r.index=main[1],main[2]
  r.reference=r.sources[1]=="Referenz"
  local g=r.reference and D.start or D.gear
  r.replace=g[r.index]
  local _,hit=context(g,r.reference and D.ench or D.worn,1,r.index,r.key)
  r.hit=hit
 end
end
function D.metaProfile() return D.metaIndex[builds[1]] end
function D.activeBuild()
 if D.metaIndex[builds[1]] then return D.metaNames[D.metaIndex[builds[1]]].." Wolf" end
 if builds[1]==D.guardFree then return "19/32/0 Wolf + Waffen" end
 if builds[1]==D.guardBuild then return "16/32/3 Wolf" end
 if builds[1]==D.freeBuild then return "19/32/0 Wolf" end
 if builds[1]==D.wolf then return "17/31/3 Wolf" end
 if builds[1]==D.optimized then return "17/31/3" end
 if builds[1] and builds[1]~=D.talents then return "eigene Talente" end
 return "12/36/3"
end
