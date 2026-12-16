local _,D=...
D.casterModes={[2]={1,0,2,3,5},[3]={3,1,5,0}}
local healing={[3]="Raid · 4 Ziele",[1]="Einzelheilung",[5]="Mana · 300 s",[0]="Onyxia · Raid"}
function D.casterMode(r)
 local m=D.db[r==2 and "eleMode" or "healMode"]
 if r==2 then return D.labels[m] and m or 1 end
 return healing[m] and m or 3
end
function D.casterLabel(r,m)
 return (r==2 and D.labels or healing)[m or D.casterMode(r)]
end
function D.casterJobMode(r)
 local m=D.casterMode(r)
 if r==3 then return m==3 and 1 or m==1 and 4 or m end
 return m
end
local cache={}
function D.casterGoal(r)
 if D.casterJobMode(r)==1 then
  local goal=D.resultGoal(r==2 and 25 or 27)
  if goal then return goal end
 end
 local sets=D.casterSets[r][D.casterMode(r)]
 local limit=D.db.pvpLimit
 local prev=cache[r]
 if prev and prev.sets==sets and prev.limit==limit and prev.rev==D.pvpRevision and prev.mail==D.db.mailOnly then return prev.row end
 for _,row in ipairs(sets) do
  local ok=not D.db.mailOnly or row.mail
  for _,id in ipairs(row.gear) do if not D.pvpAllowed(id) then ok=false;break end end
  if ok then
   cache[r]={sets=sets,limit=limit,rev=D.pvpRevision,mail=D.db.mailOnly,row=row}
   return row
  end
 end
end
function D.casterPower(r,v)
 return D.number(v)..(r==3 and " Roh-HPS" or " DPS")
end
function D.sharedCasterGear()
 if D.same(D.roleGear(2),D.roleGear(3)) then
  return "|cffffce63Elementar und Heilung nutzen dieselben Gegenstände.|r Zuordnung unter Ausrüstung prüfen."
 end
end
