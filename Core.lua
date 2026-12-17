local _, D = ...
local function safe(v) if not issecretvalue or not issecretvalue(v) then return v end end
D.safe=safe
D.slot={"Kopf","Hals","Schulter","Rücken","Brust","Armschienen","Hände","Taille","Beine","Füße","Ring 1","Ring 2","Schmuck 1","Schmuck 2","Waffe","Nebenhand","Totem"}
D.inv={1,2,3,15,5,9,10,6,7,8,11,12,13,14,16,17,18}
D.labels={[0]="Onyxia P1",[1]="1 Ziel",[2]="2 Ziele",[3]="3 Ziele",[5]="5 Ziele"}
D.history={}
D.db={mode=1,prices={}}
function D.number(n) return (("%.1f"):format(n):gsub("%.",",")) end
function D.delta(n) return n and ((n>0 and "+" or "")..D.number(n).." DPS") or "keine Sim" end
function D.linkID(v)
 v=safe(v)
 if type(v)=="number" then return v end
 if type(v)=="string" then return tonumber(v:match("item:(%d+)") or v:match("^%s*(%d+)%s*$")) end
end
function D.talentString()
 if not C_Traits then return end
 local c=C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_ClassTalents.GetActiveConfigID()
 if not c and C_SpecializationInfo and C_SpecializationInfo.GetCombatConfigIDForSpecGroup then
  c=C_SpecializationInfo.GetCombatConfigIDForSpecGroup(C_SpecializationInfo.GetActiveSpecGroup and C_SpecializationInfo.GetActiveSpecGroup() or 1)
 end
 if not c then return end
 local ranks,parts={},{}
 for _,tree in ipairs(C_Traits.GetConfigInfo(c).treeIDs) do
  for _,id in ipairs(C_Traits.GetTreeNodes(tree)) do
   local node=C_Traits.GetNodeInfo(c,id)
   if node and node.activeEntry then
    local entry=C_Traits.GetEntryInfo(c,node.activeEntry.entryID)
    if entry and entry.definitionID then ranks[entry.definitionID]=node.currentRank or node.ranksPurchased or 0 end
   end
  end
 end
 for i,t in ipairs(D.trees) do
  local a={}
  for j,id in ipairs(t) do a[j]=ranks[id] or 0 end
  parts[i]=table.concat(a):gsub("0+$","")
 end
 return (table.concat(parts,"-"):gsub("-+$",""))
end
function D.same(a,b)
 if not a or not b then return false end
 for i=1,17 do
  if i~=11 and i~=12 and i~=13 and i~=14 and a[i]~=b[i] then return false end
 end
 for _,i in ipairs({11,13}) do
  if not ((a[i]==b[i] and a[i+1]==b[i+1]) or (a[i+1]==b[i] and a[i]==b[i+1])) then return false end
 end
 return true
end
function D.itemDeltas()
 return D.freeGuardActive() and D.freeGuardItems or D.useGuard() and D.guardItems or D.useWolf() and D.wolfItems or D.adjusted
end
function D.useWolf()
 return D.useGuard() or D.activeBuild()=="19/32/0 Wolf" or D.db.profile==4 or ((D.db.profile or 1)==1 and D.activeBuild()=="17/31/3 Wolf")
end
function D.useOpt()
 if D.useWolf() then return true end
 return D.db.profile==3 or (D.db.profile~=2 and D.activeBuild()=="17/31/3")
end
function D.profileName() return D.activeBuild() end
function D.refreshGear(forced)
 D.readSkills()
 local ok,t=pcall(D.talentString)
 local g,ench={},{}
 D.linksReady=true
 for i,slot in ipairs(D.inv) do
  local link=safe(GetInventoryItemLink("player",slot))
  g[i]=safe(GetInventoryItemID("player",slot)) or 0
  ench[i]=tonumber(link and link:match("item:%d+:(%d+)") or "") or 0
  if g[i]~=0 and not link then D.linksReady=false end
 end
 local detected=D.selectGear(g,ench,ok and t or nil,D.linksReady,forced)
 local spec=D.spec
 local exact=D.linksReady and (spec==D.talents or spec==D.optimized or spec==D.wolf or spec==D.guardBuild or spec==D.guardFree) and select(2,UnitRace("player"))=="Orc" and UnitLevel("player")==60
 for i=1,17 do if (D.worn[i] or 0)~=(D.ench[i] or 0) then exact=false end end
 D.startMatch,D.exact=exact and D.same(D.gear,D.start),exact
 D.prepare()
 return detected
end
local function route(g)
 for _,line in ipairs(D.route) do if D.same(g,line[1]) then return line[2] end end
end
function D.multi()
 return D.db.mode==3 or D.db.mode==5
end
local function contains(arr,id)
 for _,k in ipairs(arr) do if k==id then return true end end
end
D.roles={"Verstärker","Elementar","Heilung"}
D.roleIcons={136051,136048,136052}
D.roleData={[2]=D.ele,[3]=D.heal}
D.colors={BiS="|cffffce63",Upgrade="|cff55ebbc",Ignorieren="|cffadbacb",["Prüfen"]="|cff97cfff",Angelegt="|cffaaaaaa"}
function D.metric(value,role)
 if not value then return "keine Sim" end
 return (value>0 and "+" or "")..D.number(value)..(role==3 and " HPS" or " DPS")
end
function D.rating(r,role)
 if not D.skillAllowed(r.key) then return "Ignorieren",nil,nil,"|cffffce63Beruf fehlt|r",false end
 local data=D.roleData[role]
 local dv,bis,j,limit=r.dv,r.bis,r.index,(r.mode==1 and not D.useOpt()) and 3 or 7
 if data then
  local test=r.values[role]
  dv=test and test[1]
  j=test and test[2]
  bis=contains(D.casterGoal(role).gear,r.key)
  limit=role==3 and 5 or 7
 end
 local cat=bis and "BiS" or D.inSet(r,role) and "Angelegt" or not dv and "Prüfen" or dv>=limit and "Upgrade" or dv<=-limit and "Ignorieren" or "Prüfen"
 local text=cat
 if bis and D.inSet(r,role) then text="BiS · angelegt"
 elseif bis and dv then text=dv>=limit and "BiS + Upgrade" or "BiS · sammeln" end
 if D.inSet(r,role) and D.gearRole~=role then text=bis and "BiS · im Set" or "Im Set" end
 if bis and role==1 and (type(r.bis)=="string" and r.bis:find("Referenz",1,true)) then text=text:gsub("BiS","BiS-Ref.") end
 return cat,dv,j,D.colors[cat]..text.."|r",not D.inSet(r,role) and dv and dv>=limit
end
function D.interesting(r)
 if not D.pvpAllowed(r.key) then return false end
 for i=1,3 do
  local cat=D.rating(r,i)
  if not D.inSet(D.forRole(r,i),i) and D.db["notify"..i]~=false and (cat=="BiS" or not D.db.onlyBis and cat=="Upgrade") then return true end
 end
 return false
end
function D.setScenarioLabel(role,mode)
 if role==3 then return D.casterLabel(3) end
 mode=role==2 and D.casterMode(2) or mode or D.db.mode
 if mode==1 then return "Einzelziel" end
 if mode==0 then return D.labels[0] end
 return "AoE · "..D.labels[mode]
end
function D.roleText(r,role)
 r=D.forRole(r,role)
 local cat,v,j,tag=D.rating(r,role)
 return "|T"..D.roleIcons[role]..":14|t "..D.roles[role].." · "..D.setScenarioLabel(role,r.mode)..(r.id~=r.key and " → "..r.item.name or "").."  "..tag..(v and "  "..D.gainText(r,role,v).." · "..(r.setChanges and r.setChanges[role] and "ohne Setverlust" or r.sources[role]) or "")
end
function D.compare(id)
 local key=D.tokens[id] or id
 local item=D.loot[key]
 if not item then return end
 local mode=D.db.mode
 local opt=D.useOpt()
 local equipped=false
 for _,k in ipairs(D.roleGear(1) or {}) do if key==k then equipped=true end end
 local r={item=item,key=key,id=id,equipped=equipped,mode=mode}
 local pos
 for j,m in ipairs(D.modes) do if mode==m then pos=j+1 end end
 for _,test in ipairs(item.tests) do
  local dv=pos and test[pos]
  if opt then
   local values=D.itemDeltas()[key*100+test[1]]
   dv=values and values[pos-1]
  end
  if dv and D.compatible(key,test[1]) and (not r.dv or dv>r.dv) then r.dv,r.index=dv,test[1] end
 end
 r.reference=(D.hitCap~=50 and not D.freeGuardActive()) or not D.startMatch or (opt and D.spec~=(D.freeGuardActive() and D.guardFree or D.useGuard() and D.guardBuild or D.useWolf() and D.wolf or D.optimized) or not opt and D.spec~=D.talents)
 if not opt and D.spec==D.talents and D.exact and not D.startMatch and mode==1 and not equipped then
  local before=route(D.gear)
  if before then
   local best
   for _,test in ipairs(item.tests) do
    local tmp={unpack(D.gear)}
    tmp[test[1]]=key
    local after=route(tmp)
    if after and (not best or after-before>best) then
     best,r.index,r.reference=after-before,test[1],false
    end
   end
   if best then r.dv=best end
  end
 end
 if equipped then r.dv=nil end
 if r.index and not equipped then
  local g=r.reference and D.start or D.gear
  r.replace=g[r.index]
  r.hit=0
  for i,k in ipairs(g) do
   if i==r.index then r.hit=r.hit+item.hit
   elseif k~=0 and D.loot[k] then r.hit=r.hit+D.loot[k].hit end
  end
 end
 D.live(r)
 r.status=equipped and "Angelegt" or not r.dv and "Kein Vergleich" or r.dv>=(mode==1 and not opt and 3 or 7) and "Upgrade" or r.dv<=-(mode==1 and not opt and 3 or 7) and "Schwächer" or "Knapp"
 local goal,exact=D.bisSet()
 if contains(goal.gear,key) then
  r.bis=(exact and "BiS" or "BiS-Referenz").." ("..D.labels[mode]..", "..goal.hit.." Hit)"
 end
 return r
end
function D.describe(r)
 local text=r.status
 if r.dv then text=text.."  "..D.delta(r.dv) end
 if r.bis then text=text.."  •  "..r.bis end
 return text
end
function D.note(r)
 local a=D.profileName().." · "..r.sources[1]
 if r.replace then a=a.." statt "..D.itemName(r.replace) end
 if r.hit then a=a.."  •  "..(r.hit<D.hitCap and "|cffff875e" or "|cff64debd")..r.hit.."/"..D.hitCap.." Hit|r" end
 return a
end
function D.message(r,link,role)
 role=role or 1
 r=D.forRole(r,role)
 local cat,v,j=D.rating(r,role)
 if not v or D.inSet(r,role) then return end
 local source=r.sources[role]
 local ref=source=="Referenz"
 local old=D.itemName((ref and D.start or D.roleGear(role) or D.start)[j])
 if ref and j==16 and role>1 then old="Partner "..D.roleData[role].main end
 local spec=role==1 and "Verstärker "..D.profileName() or "Offspec "..D.roles[role]
 local mode=role>1 and D.casterLabel(role) or D.labels[r.mode]
 local bis=cat=="BiS" and (role==1 and r.bis or "BiS (Set-Sim)") or nil
 local tok=link and D.tokens[r.id] and " → "..r.item.name or ""
 return (link or ("["..r.item.name.."]"))..tok.." · "..spec..(bis and " · "..bis or "").." · "..source.." "..mode.." · "..D.gainText(r,role,v)..(r.setChanges and r.setChanges[role] and " ohne Setverlust" or "").." vs "..old
end
-- Cache per list refresh, including failed lookups. Only the full recipe
-- estimate may fall back to the bundled price snapshot.
function D.auctionPrice(id,cache)
 if cache and cache[id]~=nil then return cache[id] or nil end
 local api=Auctionator and Auctionator.API and Auctionator.API.v1
 local value
 if api and api.GetAuctionPriceByItemID then
  local ok,x=pcall(api.GetAuctionPriceByItemID,"RaidLootDPS",id)
  if ok and type(x)=="number" and x>0 then value=x end
 end
 if cache then cache[id]=value or false end
 return value
end
function D.price(e,prices)
 local own=D.db.prices[e[6]]
 if own then return own,"Manuell" end
 local total,src=0,"Auctionator"
 for id,n in pairs(e[5]) do
  local value=D.auctionPrice(id,prices)
  if not value then value=D.prices[id];src="AH 15.12.26" end
  if not value then return nil,"Preis fehlt" end
  total=total+value*n
 end
 if total>0 then return total,src end
 return nil,"Preis fehlt"
end
function D.ranking(sort,slot,prices)
 prices=prices or {}
 local rows={}
 for _,e in ipairs(D.enchants) do
  if not slot or e[1]==slot then
   local cost,src=D.price(e,prices)
   local alt=D.useOpt() and (D.useWolf() and D.wolfEnch or D.optEnch)[100*e[2]+e[1]]
   if alt then e={e[1],e[2],e[3],alt,e[5],e[6]} end
   local score=cost and e[4]>0 and e[4]*10000/cost or nil
   rows[#rows+1]={e=e,cost=cost,src=src,score=score,alt=alt}
  end
 end
 table.sort(rows,function(a,b)
  if sort==1 and a.score~=b.score then return (a.score or -1)>(b.score or -1) end
  if sort==3 and a.cost~=b.cost then return (a.cost or math.huge)<(b.cost or math.huge) end
  if a.e[4]~=b.e[4] then return a.e[4]>b.e[4] end
  if a.e[1]~=b.e[1] then return a.e[1]<b.e[1] end
  return a.e[2]<b.e[2]
 end)
 return rows
end

-- Token reward selection is independent for each role.
local singleCompare=D.compare
function D.forRole(r,role)
 return r.rewards and r.rewards[role] or r
end
local singleRating=D.rating
function D.rating(r,role)
 return singleRating(D.forRole(r,role),role)
end
function D.compare(id)
 if not D.tokens[id] or not D.raidTokens[id] then return singleCompare(id) end
 local rewards,score={},{}
 for _,key in ipairs(D.raidTokens[id]) do
  local candidate=singleCompare(key)
  if candidate then
   candidate.id=id
   for role=1,3 do
    local cat,value=singleRating(candidate,role)
    local weight=D.inSet(candidate,role) and -1e6 or (cat=="BiS" and 10000 or 0)+(value or -5000)
    if not score[role] or weight>score[role] then score[role]=weight;rewards[role]=candidate end
   end
  end
 end
 if not rewards[1] then return singleCompare(id) end
 local r={}
 for k,v in pairs(rewards[1])do r[k]=v end
 r.rewards=rewards
 return r
end
