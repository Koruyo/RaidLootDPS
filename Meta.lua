local _,D=...
D.metaCodes={"053303102-055030110051212051-02","053303102-055030110051212151-01","053303102-055030110051212251",D.guardBuild,D.guardFree,"053303101-055030110051212151-02"}
D.metaNames={"17/32/2","17/33/1","17/34/0","16/32/3","19/32/0","16/33/2"}
D.metaCaps={60,70,80,50,80,60}
D.manaIndex=7
D.metaCodes[7]="0531031-055030210051212251-03"
D.metaNames[7]="13/35/3"
D.metaCaps[7]=50
D.metaIndex={}
for _,i in ipairs({1,2,3,6,7}) do D.metaIndex[D.metaCodes[i]]=i end
function D.metaGoal(i,m,all)
 if i==6 and m==1 then
  local goal=D.resultGoal(26,D.metaCodes[6],all)
  if goal and goal.single then return goal end
 end
 for _,row in ipairs(D.metaSets[i][m]) do
  local good=(not D.db.mailOnly or row.mail) and D.skillSetAllowed(row.gear)
  if not all then
   for _,k in ipairs(row.gear) do if not D.pvpAllowed(k) then good=false;break end end
  end
  if good then return row end
 end
end
local function top(row,n)
 local best=1
 for i=2,n do if row.scores[i]>row.scores[best] then best=i end end
 return best
end
local last
function D.multiAdvice()
 local record=D.multiSkills==D.skillKey and D.guardCheck and D.switchKey and D.adviceKey and D.multiResults[D.adviceKey]
 local raw=record and record.meta
 if not raw then return end
 if last and last.raw==raw and last.rev==D.pvpRevision and last.limit==D.db.pvpLimit and last.mail==D.db.mailOnly then return last end
 local active=raw.active
 local n=record.mana and record.mana[180][6] and 6 or 5
 local function path(r,i)
  local dir={target=D.metaCodes[i],name=D.metaNames[i],other=active<=n and D.metaNames[active] or "gespeichert",to="free",from="wolf",cap=D.metaCaps[i],multi=true}
  return {hit=r.hit,items=r.items,wolf=r.scores[active],free=r.scores[i],dir=dir,scores=r.scores}
 end
 local winner=top(raw.now,n)
 local now=path(raw.now,winner)
 local result={mana=record.mana,raw=raw,rev=D.pvpRevision,limit=D.db.pvpLimit,mail=D.db.mailOnly,now=now,routes={},dir=now.dir}
 if winner~=active and now.free>now.wolf+3 then result.best=now.dir.target end
 for _,r in ipairs(raw.routes) do
  local option=path(r,top(r,n))
  local valid=option.free>option.wolf+3 and option.free>now.free+3
  for _,step in ipairs(r.items) do
   if not D.pvpAllowed(step[2]) or not D.loot[step[2]] or D.db.mailOnly and D.metaLight[step[2]] then valid=false end
  end
  if valid then result.routes[#result.routes+1]=option end
 end
 last=result
 return result
end
-- Only match a real two-hander and the recorded enchants. The raid comparison
-- shares its key across encounter selections, never across different gear.
function D.raidRecommendation()
 if not D.switchKey or not D.adviceKey then return end
 local single=D.singleAdvice()
 if single then return single end
 local key=D.adviceKey:match("^1;%d;(.+)$")
 return (D.nightSkills==D.skillKey and D.deepBuilds and D.deepBuilds[key]) or (D.raidSkills==D.skillKey and D.raidBuilds[key] or nil)
end
function D.raidScenario(raid)
 local slot=({[1]=1,[2]=3,[3]=5,[0]=7})[D.db.mode]
 if not slot then return end
 local best=raid.ranked[1]
 for _,entry in ipairs(raid.ranked) do
  if entry.rows[slot][1]+entry.rows[slot+1][1]>best.rows[slot][1]+best.rows[slot+1][1] then best=entry end
 end
 return best,slot
end

-- Preserve the raw ranking. For essentially tied builds, prefer a material
-- reduction in simulated mana downtime on a five-minute single-target fight.
function D.practicalRaidBuild(raid)
 if raid.single then return raid.ranked[2] end
 local top=raid.ranked[1]
 local best=top
 for _,candidate in ipairs(raid.ranked)do
  if top.pct-candidate.pct<=0.05 and top.rows[2][2]-candidate.rows[2][2]>=15
    and candidate.rows[2][2]<best.rows[2][2] then
   best=candidate
  end
 end
 return best
end
