local _,D=...
-- Skill lines identify the character's primary professions regardless of locale.
local known={[171]=true,[164]=true,[333]=true,[202]=true,[182]=true,[773]=true,[165]=true,[186]=true,[393]=true,[197]=true}
local requirements={[10725]={202,230},[16022]={202,300},[18638]={202,290}}
local ranks={}
function D.skillAllowed(id)
 local req=requirements[id]
 return not req or (ranks[req[1]] or 0)>=req[2]
end
function D.skillSetAllowed(gear)
 for _,k in ipairs(gear or {}) do if not D.skillAllowed(k) then return false end end
 return true
end
local function read()
 local a,b=GetProfessions()
 local list={}
 for _,index in pairs({a,b}) do
  local name,_,rank,_,_,_,line=GetProfessionInfo(index)
  if not known[line] or type(rank)~="number" or rank<1 or rank>999 or not name then return end
  list[#list+1]={line,rank,name}
 end
 table.sort(list,function(x,y)return x[1]<y[1]end)
 return list
end
function D.readSkills()
 if not D.db then return end
 local ok,list=pcall(read)
 if not ok or not list then
  D.skillLabel="Berufe noch nicht verfügbar"
  ranks={}
  D.skillKey=nil
  D.db.rldSkills=nil
  return
 end
 local parts,labels={},{}
 ranks={}
 for i,v in ipairs(list)do
  ranks[v[1]]=v[2]
  parts[i]=v[1]..":"..v[2]
  labels[i]=v[3].." "..v[2]
 end
 local key=table.concat(parts,",")
 D.skillLabel=#list>0 and table.concat(labels," · ") or "Keine Hauptberufe"
 if key~=D.skillKey then
  D.skillKey=key
  D.pvpRevision=(D.pvpRevision or 0)+1
 end
 D.db.rldSkills=key
end
function D.validSim()
 return D.simSkills==D.skillKey and (not D.skillKey or D.db.rldSkills~=nil)
end
D.loot[19120]={name="Rune of the Guard Captain",hit=7,zone="Hinterland",boss="Job Opening: Guard Captain of Revantusk Village",tests={}}
D.loot[10725]={name="Gnomish Battle Chicken",hit=0,zone="Ingenieurskunst",boss="Fertigkeit 230",tests={}}
D.casterExtra[19120]=13
D.casterExtra[10725]=13
D.withoutEngineering={best="053303101-055030110051212151-02",value=1088.48,goal={278488,278475,280956,278539,278935,279494,278496,278308,278414,280953,278311,278921,22321,19120,278217,0,272432},tested=75,talents=5,endweights={["Stärke"]=0.48681,["Beweglichkeit"]=0.303,["Ausdauer"]=0.0,["Intelligenz"]=0.7238,["Heilkraft"]=0.0,["Zauberschaden"]=0.3564,["Arkan"]=0.0,["Feuer"]=0.1421,["Frost"]=0.0,["Heilig"]=0.0,["Natur"]=0.2143,["Schatten"]=0.0,["Zauberdurchschlag"]=0.87681,["Willenskraft"]=0.05894,["Angriffskraft"]=0.22128,["Distanz-AP"]=0.0,["Feral-AP"]=0.0,["Hit"]=0.0,["Krit"]=0.63813,["Tempo"]=0.62993,["Rüstungsdurchschlag"]=0.09207,["Waffenkunde"]=1.107,["Mana pro 5 s"]=0.2104}}
