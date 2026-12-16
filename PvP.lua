local _,D=...
-- Honor ranks for Forever Premier rewards and epic upgrade seals.
-- https://wowfdb.com/pvp/rewards/honor-gear/
-- Zero means no honor rank, not zero reputation or currency.
local ranks={
 [17909]=0,[19083]=0,[19085]=0,[19088]=0,[19089]=0,[19090]=0,[19095]=0,[19096]=0,[19101]=0,[19323]=0,[19325]=0,[19510]=0,[19534]=0,[20072]=0,[20150]=0,[20154]=0,[20158]=0,[20159]=0,[20163]=0,[20167]=0,[20171]=0,[20175]=0,[20176]=0,[20186]=0,[20190]=0,[20194]=0,[20195]=0,[20199]=0,[20203]=0,[21563]=0,[22673]=0,[22676]=0,[22740]=0,[22741]=0,[22747]=0,[272484]=0,[272485]=0,[272486]=0,[272487]=0,[272488]=0,[272489]=0,[272497]=0,[272609]=0,[272617]=0,[272625]=0,[272636]=0,[272647]=0,[272648]=0,[273352]=0,[273353]=0,[273355]=0,[273356]=0,[273357]=0,[273358]=0,[273359]=0,[273360]=0,[273361]=0,[273362]=0,[273372]=0,
 [18845]=2,[209625]=2,
 [18461]=3,[272578]=3,[272589]=3,
 [16335]=4,[274968]=4,
 [16532]=5,
 [16518]=7,[16519]=7,
 [16522]=8,[16523]=8,[272540]=8,[272541]=8,[273338]=8,[273339]=8,[273346]=8,[273347]=8,
 [272538]=9,[273336]=9,[273344]=9,
 [16521]=10,[16524]=10,[272539]=10,[273337]=10,[273345]=10,
 [16575]=12,[16576]=12,[272544]=12,[272545]=12,[273342]=12,[273343]=12,[273350]=12,[273351]=12,
 [272542]=13,[272543]=13,[273340]=13,[273341]=13,[273348]=13,[273349]=13,
 [272591]=14,[272592]=14,[272596]=14,[272597]=14,[272600]=14,[272681]=14,[272683]=14,[272685]=14,[272686]=14,[278469]=14,
 [272593]=14,[272601]=14,[272603]=14,[272682]=14,
}
-- Horde battleground reputation thresholds. Standing 5 = friendly, 8 = exalted.
local factions={
 {729,"Frostwolfklan"},{889,"Vorhut des Kriegshymnenklans"},
 {510,"Die Entweihten"},{2798,"Dunkelspeerinseln"},
}
local requirements={}
local function requires(faction,standing,ids)
 for _,id in ipairs(ids) do requirements[id]={faction,standing} end
end
requires(729,6,{19083,19085,19088,19089,19090,19095,19096})
requires(729,7,{19101})
requires(729,8,{17909,19323,19325,21563})
requires(889,6,{19510,19534})
requires(889,8,{22673,22676,22740,22741,22747})
requires(510,5,{20072})
requires(510,6,{20150,20163,20171,20190,20195})
requires(510,7,{20154,20159,20167,20186,20199})
requires(510,8,{20158,20175,20176,20194,20203})
requires(2798,6,{272063,272064,272068,272072})
requires(2798,7,{272079})
requires(2798,8,{272097,272099,272101,272103,272104,272105,272106,272958})
for id in pairs(requirements) do ranks[id]=0 end
local labels={"Hasserfüllt","Feindselig","Unfreundlich","Neutral","Freundlich","Wohlwollend","Respektvoll","Ehrfürchtig"}
local function standing(v)return labels[v] or "Unbekannt" end
local function readNumber(fn,low,high,...)
 if not fn then return end
 local ok,v=pcall(fn,...)
 if ok and type(v)=="number" and D.safe(v) and v>=low and v<=high and v==math.floor(v) then return v end
end
local function playerRank()
 local id=D.safe(UnitPVPRank("player"))
 if type(id)~="number" or id<0 or id>18 or id~=math.floor(id) then return end
 if id==0 then return 0 end
 if GetPVPRankInfo then
  local _,rank=GetPVPRankInfo(id)
  return D.safe(rank)
 end
 -- Classic rank IDs 5 through 18 correspond to ranks 1 through 14.
 return math.max(0,id-4)
end
-- Forever PvP progression is major faction 2800. Currency 1792 is spendable honor.
local thresholds={[0]=0,750,1650,2700,3900,5250,6750,8400,10200,12150,14250,16600,19100,21750,24750}
D.rankPoints=thresholds
local function numeric(n)
 n=D.safe(n)
 if type(n)=="number" and n==math.floor(n) and math.abs(n)<100000000 then return n end
end
local function progression()
 local info=D.safe(C_MajorFactions.GetMajorFactionProgressionInfo(2800))
 local level=numeric(info.renownLevel)
 if not level or not thresholds[level] then return end
 local points=numeric(info.renownReputationEarned)
 local need=numeric(info.renownLevelThreshold)
 if level==14 then return level,thresholds[14] end
 if points and points>=0 and points<=thresholds[level+1]-thresholds[level] and
    (not need or need==thresholds[level+1]-thresholds[level]) then
  return level,thresholds[level]+points
 end
 return level
end
local function honorBalance()
 local info=D.safe(C_CurrencyInfo.GetCurrencyInfo(1792))
 return info.quantity
end
local function modernRep(id)
 local info=D.safe(C_Reputation.GetFactionDataByID(id))
 if info then return info.reaction,info.currentStanding,info.nextReactionThreshold end
end
local function legacyRep(id)
 local _,_,reaction,_,top,current=GetFactionInfoByID(id)
 return reaction,current,top
end
local function readRep(fn,id)
 local ok,level,current,top=pcall(fn,id)
 if not ok then return end
 level=numeric(level)
 if not level or not labels[level] then return end
 current,top=numeric(current),numeric(top)
 if current and top and top>=current then return level,top-current end
 return level
end
local rank,reps,remaining,points,honor=nil,{},{},nil,nil
D.pvpRevision=0
function D.readPvP()
 local ok,current,rp=pcall(progression)
 if not ok or not current then current=readNumber(playerRank,0,14);rp=nil end
 local h=readNumber(honorBalance,0,10000000)
 local changed=current~=rank or rp~=points or h~=honor
 rank,points,honor=current,rp,h
 for _,f in ipairs(factions) do
  local id=f[1]
  local value,left=readRep(modernRep,id)
  if not value then value,left=readRep(legacyRep,id) end
  if value~=reps[id] or left~=remaining[id] then changed=true end
  reps[id],remaining[id]=value,left
 end
 if changed then D.pvpRevision=D.pvpRevision+1 end
 return changed
end
local widths={36000,3000,3000,3000,6000,12000,21000}
function D.pvpStanding(id)return standing(reps[id])end
function D.pvpProgress()return rank,points,honor end
function D.rankLeft(target)
 if target==0 or rank and rank>=target then return 0 end
 if points and thresholds[target] then return math.max(0,thresholds[target]-points) end
end
function D.repLeft(id,target)
 local level=reps[id]
 if not level then return end
 if level>=target then return 0 end
 local left=remaining[id]
 if not left then return end
 for i=level+1,target-1 do left=left+widths[i] end
 return left
end
function D.pvpFaction(id)
 local req=requirements[id]
 if req then return req[1],req[2],standing(req[2]) end
end
function D.pvpAuto()
 local n=D.db.pvpLimit
 return not (type(n)=="number" and n>=-1 and n<=14 and n==math.floor(n))
end
function D.pvpRank(id)return ranks[id]end
function D.pvpLimit()
 if D.pvpAuto() then return rank or 0 end
 return D.db.pvpLimit
end
function D.pvpAllowed(id)
 if not D.skillAllowed(id) then return false end
 local minimum=ranks[id]
 if minimum==nil then return true end
 if minimum>D.pvpLimit() then return false end
 local req=requirements[id]
 return not req or not D.pvpAuto() or (reps[req[1]] or 0)>=req[2]
end
function D.pvpRequirement(id)
 local req=requirements[id]
 if req then
  for _,f in ipairs(factions) do
   if req[1]==f[1] then return f[2].." · "..standing(req[2]) end
  end
 end
 return ranks[id]==0 and "PvP · ohne Rangvorgabe" or "PvP · Rang "..ranks[id]
end
function D.pvpStatus()
 return rank and "Rang "..rank or "Rang ?"
end
function D.pvpDetails(tt)
 D.pair(tt,"Dein Ehrenrang",rank and tostring(rank) or "Unbekannt")
 D.pair(tt,"Ausgebbare Ehre",honor or "Unbekannt")
 if rank and rank<14 then D.pair(tt,"Rangpunkte bis Rang "..(rank+1),D.rankLeft(rank+1) or "Unbekannt") end
 for _,f in ipairs(factions) do
  local n=D.repLeft(f[1],8)
  D.pair(tt,f[2],standing(reps[f[1]])..(n and n>0 and (" · "..n.." bis ehrfürchtig") or ""))
 end
 tt:AddLine("Automatisch prüft Rang und Ruf. Fehlen Daten, bleiben betroffene Teile außen vor.",.8,.87,.96,true)
 tt:AddLine("Manuelle Ranggrenzen ignorieren Ruf. „PvP aus“ schließt alle PvP-Teile aus.",.8,.87,.96,true)
end

-- Full WoWSims finalists, with unchanged slot enchants. Keep the primary
-- result on ties and never substitute an individual item into a measured set.
local alternatives={}
local function register(profile,mode,row)
 local primary=D.mailProfiles[profile][mode]
 alternatives[primary]=row
end
register(D.optimized,1,{dps=1078.3,hit=54,gear={280957,278475,280956,278539,280955,278499,278496,279497,278443,280953,278311,278921,22321,278304,278217,0,272432}})
register(D.optimized,2,{dps=1253.3,hit=50,gear={278417,278475,280956,278539,278931,279494,278496,278320,278443,280953,278433,278921,22321,278304,278217,0,272432}})
register(D.guardFree,1,{dps=1042.4,hit=81,gear={280957,278475,280956,278539,280955,278499,278496,279497,279516,280953,278921,272406,22321,278304,278669,0,272432}})
register(D.guardFree,0,{dps=1044.7,hit=81,gear={280957,278475,278431,278539,278931,278499,278496,279497,279516,280953,278921,272406,22321,278304,278217,0,272432}})

function D.filteredSet(row)
 if alternatives[row] then
  for _,id in ipairs(row.gear) do
   if not D.pvpAllowed(id) then return alternatives[row] end
  end
 end
 return row
end
