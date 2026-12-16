local _,D=...
local M={roster={},wanted={},last={},nextTry=0}
D.members=M
local treeID={[1]=1117,[2]=1100,[3]=1091,[4]=1111,[5]=1114,[7]=1082,[8]=1112,[9]=1116,[11]=1089}
local specs={[1]={17,18,19},[2]={24,3,2},[3]={5,6,7},[4]={14,15,16},[5]={22,23,4},[7]={25,26,27},[8]={11,12,13},[9]={8,9,10},[11]={1,20,28}}
D.memberSpecs=specs
specs[11][4]=21
local races={BloodElf=1,Dwarf=2,Gnome=3,Human=4,NightElf=5,Orc=6,Tauren=7,Troll=8,Scourge=9,Undead=9,HighOrderSkyborne=10,WindshaperSkyborne=11}
local plain=D.safe
local function read(fn,...)
 if not fn then return nil end
 local ok,v=pcall(fn,...)
 if ok and not (issecretvalue and issecretvalue(v)) then return v end
 return nil
end
local function enabled()return D.db.scanRaid~=false end
local function suspended()
 if InCombatLockdown() or (InspectFrame and InspectFrame:IsShown()) then return true end
 local _,kind=IsInInstance()
 return kind=="pvp" or kind=="arena"
end
local function talentInfo(unit,cid,self)
 local t=C_Traits
 if not t then return end
 local cfg
 if self then
  cfg=read(C_ClassTalents and C_ClassTalents.GetActiveConfigID)
  if not cfg and C_SpecializationInfo then
   cfg=read(C_SpecializationInfo.GetCombatConfigIDForSpecGroup,read(C_SpecializationInfo.GetActiveSpecGroup) or 1)
  end
 else
  if t.HasValidInspectData and not read(t.HasValidInspectData) then return end
  cfg=Constants and Constants.TraitConsts and Constants.TraitConsts.INSPECT_TRAIT_CONFIG_ID or -1
 end
 if not cfg then return end
 local tree=treeID[cid]
 local info=read(t.GetConfigInfo,cfg)
 if info and info.treeIDs and #info.treeIDs>0 then
  local found=false
  for _,id in ipairs(info.treeIDs)do if id==tree then found=true end end
  if not found then return end
 end
 local ranks,parts,points={}, {}, {}
 for _,id in ipairs(read(t.GetTreeNodes,tree)or {}) do
  local node=read(t.GetNodeInfo,cfg,id)
  local ae=node and node.activeEntry
  local ent=ae and read(t.GetEntryInfo,cfg,ae.entryID)
  if ent and ent.definitionID then ranks[ent.definitionID]=node.currentRank or node.activeRank or node.ranksPurchased or 0 end
 end
 local total=0
 for n,tr in ipairs(D.memberTrees[cid])do
  local nums={};points[n]=0
  for j,id in ipairs(tr)do nums[j]=ranks[id] or 0;points[n]=points[n]+nums[j] end
  total=total+points[n];parts[n]=table.concat(nums):gsub("0+$","")
 end
 local code
 if total==51 then code=table.concat(parts,"-"):gsub("-+$","")
 else
  local ids={}
  for _,v in ipairs(read(t.GetGroupDisplayInfoByTreeID,tree)or {})do ids[#ids+1]=v.groupID end
  if #ids~=3 then return end
  points={0,0,0}
  for _,v in ipairs(read(t.GetGroupCurrencyInfo,cfg,ids)or {}) do
   for i,id in ipairs(ids) do
    if id==v.traitNodeGroupID then points[i]=v.currencyInfos[1].spent end
   end
  end
 end
 local win=1
 for i=2,3 do if points[i]>points[win]then win=i end end
 if points[win]<21 then return end
 for i=1,3 do if i~=win and points[i]==points[win]then return end end
 local spec=specs[cid][win]
 if spec==20 then
  local role=read(UnitGroupRolesAssigned,unit)
  if role=="TANK" then spec=21 elseif role~="DAMAGER" then return end
 end
 return {spec=spec,points=table.concat(points,"/"),code=code}
end
function D.ownRaidSpec()
 local _,_,cid=UnitClass("player")
 if not cid then return end
 local ok,t=pcall(talentInfo,"player",cid,true)
 if ok and t then return t.spec end
end
local function gear(slots)
 local g,parts={},{}
 for j,n in ipairs(D.inv) do
  local link=plain(slots[n])
  local k=D.linkID(link) or 0
  if k==0 and j~=16 and j~=17 then return end
  if k==0 and j==16 and D.memberHand[g[15]]~=4 then return end
  local e=tonumber(type(link)=="string" and link:match("item:%d+:(%d+)") or "") or 0
  g[j]=k;parts[j]=k..":"..e
 end
 return {ids=g,code=table.concat(parts,",")}
end
local function lflData(u)
 local lib=_G.LFL or _G.GildenLoot
 if not lib or not lib.db or lib.testMode or D.db.readLFL==false then return end
 local name=read(lib.UnitKey,lib,u)
 local v=name and read(lib.GetGear,lib,name)
 if not v or not v.slots or type(v.time)~="number" or v.time>time()+10 or time()-v.time>604800 then return end
 local g=gear(v.slots)
 if g then g.at=v.time;g.lfl=true;return g end
end
local function capture(p,self)
 if read(UnitGUID,p.unit)~=p.guid then return end
 local now=time()
 local slots={}
 for _,s in ipairs(D.inv) do slots[s]=read(GetInventoryItemLink,p.unit,s) end
 local g=gear(slots)
 if g then g.at=now;p.gear=g end
 local talents=read(talentInfo,p.unit,p.cid,self)
 if talents then
  talents.at=now;p.talents=talents
 elseif g and not self then p.talents=nil end
end
local function buildKey(p)
 local g,t=p.gear,p.talents
 if not g or not t or not t.code or not p.race or t.spec==28 then return end
 return t.spec..";"..p.race..";"..t.code..";"..g.code
end
local function fresh(p)
 local now=time()
 return p.online and p.gear and p.talents and now-p.gear.at<=300 and now-p.talents.at<=300
end
local function refreshRequests()
 local keys={}
 for _,p in pairs(M.roster) do
  p.key=buildKey(p)
  if fresh(p) and p.key then keys[#keys+1]=p.key end
 end
 table.sort(keys)
 D.db.raidRequests=enabled() and D.db.autoSim~=false and #keys>0 and #M.wanted>0 and (table.concat(M.wanted,",").."|"..table.concat(keys,"/")) or nil
end
function M.watch(id)
 if not id or not enabled() or not next(M.roster) or not (D.raidItems[id] or D.raidTokens[id]) then return end
 for _,v in ipairs(M.wanted)do if v==id then return end end
 table.insert(M.wanted,1,id);M.wanted[13]=nil;D.db.recentLoot={at=time(),ids=M.wanted};refreshRequests()
end
local function roster()
 if not enabled() or not IsInRaid() then
  D.db.recentLoot=nil;M.roster={};M.pending=nil;M.wanted={};D.db.raidRequests=nil;return
 end
 if suspended() then return end
 local group={}
 for i=1,GetNumGroupMembers()do
  local u="raid"..i
  local guid=read(UnitGUID,u)
  local _,_,cid=UnitClass(u)
  cid=plain(cid)
  if guid and cid and specs[cid] and read(UnitLevel,u)==60 then
   local p=M.roster[guid] or {guid=guid,cid=cid}
   p.unit=u;p.online=read(UnitIsConnected,u)
   p.name=read(GetUnitName,u,true) or read(UnitName,u) or u
   local _,race=UnitRace(u)
   p.race=races[plain(race)]
   p.self=read(UnitIsUnit,u,"player")
   if p.self then capture(p,true) else
    if p.gear and p.gear.lfl and D.db.readLFL==false then p.gear=nil end
    local g=read(lflData,u)
    if g and (not p.gear or g.at>p.gear.at) then p.gear=g end
   end
   group[guid]=p
  end
 end
 M.roster=group;refreshRequests()
end
local function tick()
 if not enabled() or not IsInRaid() then roster();return end
 if suspended() then return end
 local now=GetTime()
 if not M.refreshAt or M.refreshAt<=now then roster();M.refreshAt=now+12 end
 if now<M.nextTry or M.pending and M.pending.untilAt>now then return end
 M.pending=nil
 local lib=_G.LFL or _G.GildenLoot
 if lib and (lib.inspectPending and now-(lib.inspectPending.t or 0)<5 or lib.lastInspect and now-lib.lastInspect<2) then return end
 local target,oldest
 for guid,p in pairs(M.roster)do
  local stamp=M.last[guid] or -999
  local due=not fresh(p) or not p.talents.code or time()-p.talents.at>=150
  if due and p.online and not p.self and now-stamp>20 and (not oldest or stamp<oldest) and read(UnitGUID,p.unit)==guid and read(CanInspect,p.unit)then
   target,oldest=p,stamp
  end
 end
 if target then
  M.nextTry=now+3;M.last[target.guid]=now
  M.pending={guid=target.guid,untilAt=now+5}
  if not pcall(NotifyInspect,target.unit) then M.pending=nil end
 end
end
local function ready(guid)
 if not guid or not enabled() or suspended() then return end
 local p=M.roster[guid]
 if not p or read(UnitGUID,p.unit)~=guid then return end
 local own=M.pending and M.pending.guid==guid
 capture(p,false)
 if own then
  M.pending=nil
  if not (InspectFrame and InspectFrame:IsShown()) and ClearInspectPlayer then pcall(ClearInspectPlayer)end
 end
 refreshRequests()
end
function M.status()
 local n,g,t,a=0,0,0,0
 for _,p in pairs(M.roster)do
  n=n+1;if p.gear then g=g+1 end
  if p.talents and p.talents.code then t=t+1 end
  if fresh(p)then a=a+1 end
 end
 return enabled() and ("Raid 60 · "..n.."   Gear "..g.."   Talentcode "..t.."   Aktuell "..a) or "Raidscan aus"
end
function M.start()
 if not C_Timer or not C_Timer.NewTicker or not UnitGUID then return end
 local recent=D.db.recentLoot
 if recent and time()-recent.at<900 then M.wanted=recent.ids end
 local f=CreateFrame("Frame")
 for _,key in ipairs({"INSPECT_READY","GROUP_ROSTER_UPDATE","PLAYER_ENTERING_WORLD","PLAYER_REGEN_ENABLED","PLAYER_EQUIPMENT_CHANGED","PLAYER_LOGOUT"})do f:RegisterEvent(key) end
 if select(2,UnitClass("player"))~="SHAMAN" then
  for _,key in ipairs({"LOOT_OPENED","START_LOOT_ROLL","CHAT_MSG_LOOT"}) do f:RegisterEvent(key) end
 end
 f:SetScript("OnEvent",function(_,ev,arg)
  if ev=="LOOT_OPENED" then
   for i=1,GetNumLootItems() do M.watch(D.linkID(read(GetLootSlotLink,i))) end
  elseif ev=="START_LOOT_ROLL" then M.watch(D.linkID(read(GetLootRollItemLink,plain(arg))))
  elseif ev=="CHAT_MSG_LOOT" then M.watch(D.linkID(plain(arg))) end
  if ev=="INSPECT_READY" then read(ready,plain(arg))
  elseif ev=="PLAYER_LOGOUT" then refreshRequests()
  else M.refreshAt=0 end
 end)
 C_Timer.NewTicker(1,function()read(tick)end)
 read(tick)
end
local function score(p,k)
 local t,g=p.talents,p.gear
 local spec=t.spec
 for _,v in ipairs(g.ids)do if v==k then return end end
 local hit=p.key and D.memberResults[p.key] and D.memberResults[p.key][k]
 if hit then return hit[1],hit[2] end
 local coeff=D.memberScores[spec]
 local item=coeff and coeff[k]
 if not item then return end
 local best
 for _,slot in ipairs(item[2])do
  local old=g.ids[slot]
  local s=coeff[old]
  local value=s and s[1] or D.equippedScore[spec][old]
  if value and not (slot==16 and D.memberHand[g.ids[15]]==4) then
   local delta=item[1]-value
   if slot==15 and D.memberHand[k]==4 and g.ids[16]~=0 then
    local off=D.equippedScore[spec][g.ids[16]]
    if off then delta=delta-off else delta=nil end
   end
   if delta and (not best or delta>best) then best=delta end
  end
 end
 return best
end
function M.rank(id)
 local rows,old,missing={},0,0
 if not enabled() or not IsInRaid() then return rows,old,missing end
 for guid,p in pairs(M.roster)do
  if read(UnitGUID,p.unit)==guid and read(UnitIsConnected,p.unit) then
   if not p.gear or not p.talents or p.talents.spec==28 then missing=missing+1
   elseif not fresh(p) then old=old+1
   else
    local best
    for _,k in ipairs(D.raidTokens[id] or {id})do
     local gain,value=score(p,k)
     if gain and gain>=.05 and (not best or gain>best.gain) then
      best={p=p,gain=gain,value=value,key=k}
     end
    end
    if best then rows[#rows+1]=best end
   end
  end
 end
 table.sort(rows,function(a,b) if a.gain==b.gain then return a.p.name<b.p.name end return a.gain>b.gain end)
 return rows,old,missing
end
local function rankLine(v)
 local spec=D.raidSpecs[v.p.talents.spec]
 local unit=spec[2]=="tank" and " weniger DTPS" or spec[2]=="heal" and " Roh-HPS" or " DPS"
 return v.p.name.." · "..spec[1].."  +"..D.number(v.gain).."%  "..(v.value and D.number(v.value)..unit.." · Sim" or "Schätzung")..(v.p.gear.lfl and " · LFL" or "")
end
function M.tooltip(tt,id,full)
 if not enabled() or not next(M.roster) or not IsInRaid() then return end
 M.watch(id)
 local rows,old,missing=M.rank(id)
 D.section(tt,"Dein Raid   ·   "..#rows.." Verbesserungen")
 for i=1,math.min(#rows,full and 5 or 3)do
  local v=rows[i]
  D.pair(tt,i..".  "..v.p.name.."   |cff9eb4cc"..D.raidSpecs[v.p.talents.spec][1].."|r",(v.value and "" or "~").."+"..D.number(v.gain).."%")
 end
 if old+missing>0 then tt:AddLine(old.." veraltet   ·   "..missing.." ohne Vergleich",.72,.81,.9,true) end
 return #rows
end
function M.command(s)
 if s=="off" or s=="on" then D.db.scanRaid=s=="on" end
 if s=="lfl" then D.db.readLFL=D.db.readLFL==false;print("RaidLootDPS · LFL "..(D.db.readLFL and "an" or "aus")) end
 if s=="refresh" then
  for _,p in pairs(M.roster)do if not p.self then p.talents=nil end end
  M.last={}
 end
 M.refreshAt=0;read(tick)
 print("|cff52e6bfRaidLootDPS|r  "..M.status())
 local id=D.linkID(s)
 if id then
  M.watch(id)
  for i,v in ipairs(M.rank(id))do print(i..". "..rankLine(v).." · "..D.raidItems[v.key][1]) end
 elseif s=="" then
  for _,p in pairs(M.roster)do
   local t=p.talents
   local g=p.gear
   print(p.name.."  ·  "..(t and D.raidSpecs[t.spec][1].." "..t.points..(t.code and "" or " (nur Baum)") or "Talente fehlen").."  ·  "..(g and (g.lfl and "LFL" or "Inspect").." "..math.max(0,math.floor((time()-g.at)/60)).." min" or "Gear fehlt"))
  end
 end
end
M.tick=tick;M.ready=ready
