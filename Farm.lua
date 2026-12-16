local _,D=...
-- Forever honor vendor prices. Rare base, battleground marks, epic seal.
local prices={}
D.farmBankItems={}
local marks={[20560]="AV",[20558]="WSG",[20559]="AB",[274895]="DI"}
local function gear(base,mark,n,seal,upgrade,pairs)
 D.farmBankItems[mark]=true
 D.farmBankItems[seal]=true
 for i=1,#pairs,2 do
  local rare,epic=pairs[i],pairs[i+1]
  prices[rare]={base,mark,n}
  prices[epic]={base,mark,n,rare,seal,upgrade}
 end
end
gear(9000,20560,15,275241,2650,{272647,272543,272486,273341,273356,273349})
gear(6350,20559,10,275229,2250,{272489,272545,272648,273343,273360,273351})
gear(9350,20559,15,275238,2650,{272625,272542,272487,273340,273357,273348})
gear(4500,20558,10,275240,1200,{272497,272541,273353,273339,273361,273347})
gear(7500,20558,10,275239,2250,{272485,272539,272617,273337,273358,273345})
gear(6000,20559,10,275244,1500,{273352,272540,273372,273338,273362,273346})
gear(9000,20558,15,275242,2650,{272488,272544,272636,273342,273359,273350})
gear(7500,274895,10,275243,1500,{272609,272538,272484,273336,273355,273344})
for _,k in ipairs({272593,272601,272603,272682})do prices[k]={22500,20560,20} end
prices[272578]={4500,20559,10};prices[272589]={4500,20559,10};prices[274968]={7500,274895,10}

local function number(n)return n and tostring(n) or "?" end
local function missing(n,what)
 return n==0 and ("|cff65f5cb"..what.." erfüllt|r") or (number(n).." "..what)
end
function D.farmCost(id)
 local rank=D.pvpRank(id)
 if not rank then return end
 local faction,level,title=D.pvpFaction(id)
 local cost={id=id,rank=rank,faction=faction,level=title,owned=D.location(id)}
 if faction then
  cost.rep=D.repLeft(faction,level)
  cost.line=missing(cost.rep,"Ruf")
  cost.sub=title
 else
  cost.rp=D.rankLeft(rank)
  local p=prices[id]
  if p then
   local haveBase=p[4] and D.location(p[4])
   local haveSeal=p[5] and D.location(p[5])
   local _,_,honor=D.pvpProgress()
   cost.price=(haveBase and 0 or p[1])+(haveSeal and 0 or p[6] or 0)
   cost.honor=honor and math.max(0,cost.price-honor)
   cost.mark=marks[p[2]]
   cost.amount=haveBase and 0 or p[3]
   local have=D.ownedCount(p[2])
   cost.tokens=cost.amount==0 and 0 or have and math.max(0,cost.amount-have)
   cost.base=p[4];cost.seal=p[5]
  end
  cost.line=p and missing(cost.honor,"Ehre") or "Preis unbekannt"
  cost.sub=(rank>0 and ("R"..rank.." · "..number(cost.rp).." RP") or "Rangfrei")
  if p and cost.amount>0 then cost.sub=cost.sub.." · "..number(cost.tokens).." "..cost.mark end
 end
 return cost
end

function D.farmTip(tt,id)
 local c=D.farmCost(id)
 if not c then return end
 if c.owned then D.pair(tt,"Besitz",c.owned);return end
 if c.faction then
  D.pair(tt,"Aktuell · "..D.pvpStanding(c.faction),"Noch "..number(c.rep).." Ruf")
 else
  if c.rank>0 then D.pair(tt,"Bis Rang "..c.rank,number(c.rp).." Rangpunkte") end
  if c.price then
   D.pair(tt,"Kauf · "..c.price.." Ehre","Noch "..number(c.honor).." Ehre")
   if c.amount>0 then D.pair(tt,c.mark.." · "..c.amount.." Marken","Noch "..number(c.tokens)) end
   if c.base then
    D.pair(tt,"Grundteil · "..D.itemName(c.base),D.location(c.base) or "Fehlt")
    D.pair(tt,"Aufwertungssiegel",D.location(c.seal) or "Fehlt")
   end
  else D.pair(tt,"Ehrenpreis","Unbekannt") end
 end
 D.battleTip(tt,c)
end

D.farmFilters={"Empfehlungen","Alle fehlenden","Alle inkl. Besitz"}
D.farmSources={"Alle Quellen","Ehre","Alteractal","Kriegshymnenschlucht","Arathibecken","Dunkelspeerinseln"}
local groups={ [3]=729,[4]=889,[5]=510,[6]=2798 }
D.farmSorts={"DPS absteigend","DPS aufsteigend","Wenig Ruf fehlt","Wenig Ehre fehlt","Wenig RP fehlen","DPS / 1.000 Ruf","DPS / 1.000 Ehre","Kürzeste Farmzeit","Wenigste Partien","DPS pro Stunde","Frühester Kauf"}
function D.farmRows()
 local source,filter,sort=D.db.farmSource or 1,D.db.farmFilter or 1,D.db.farmSort or 1
 local result,goals={},{}
 local calendar,profile=D.weekly(),D.battleRates()
 for _,id in ipairs(D.bisSet(nil,true).gear)do goals[id]=true end
 for id in pairs(D.loot)do
  local faction=D.pvpFaction(id)
  local include=source==1 or (source==2 and not faction) or (source>2 and groups[source]==faction)
  local c=include and not D.casterExtra[id] and D.farmCost(id)
  if c and (not c.owned or filter==3) then
   local r=D.compare(id)
   local _,dv=D.rating(r,1)
   c.dv=dv;c.goal=goals[id];c.comparison=r
   if filter~=1 or c.goal or dv and dv>0 then
    c.plan=D.battlePlan(c,calendar,profile)
    if sort>=8 then
     if c.plan and not c.plan.partial then
      if sort==11 then c.score=c.plan.eta
      elseif sort==8 then c.score=c.plan.time
      elseif sort==9 then c.score=c.plan.n
      elseif dv and c.plan.time>0 then c.ratio=dv*60/c.plan.time;c.score=-c.ratio end
     end
    elseif sort==3 then c.score=c.rep
    elseif sort==4 then c.score=c.honor
    elseif sort==5 then c.score=c.rank>0 and c.rp or nil
    elseif sort==6 or sort==7 then
     local n=sort==6 and c.rep or nil
     if sort==7 then n=c.honor end
     if n and n>0 and dv then c.ratio=dv*1000/n;c.score=-c.ratio end
    elseif dv then c.score=sort==2 and dv or -dv end
    result[#result+1]=c
   end
  end
 end
 table.sort(result,function(a,b)
  if a.score~=b.score then return (a.score or math.huge)<(b.score or math.huge) end
  if a.dv~=b.dv then return (a.dv or -math.huge)>(b.dv or -math.huge) end
  return a.id<b.id
 end)
 return result
end
function D.farmSummary(source)
 local rank,points,honor=D.pvpProgress()
 local nextRank=rank and rank<14 and D.rankLeft(rank+1)
 local info=D.pvpStatus().."   ·   "..number(honor).." Ehre"
 if groups[source] then
  local id=groups[source]
  return info.."   ·   "..D.pvpStanding(id).."   ·   "..number(D.repLeft(id,8)).." Ruf bis ehrfürchtig"
 end
 return info.."   ·   "..number(points).." RP"..(nextRank and "   ·   "..nextRank.." RP bis Rang "..(rank+1) or "")
end
