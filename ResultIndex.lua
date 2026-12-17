local _,D=...
-- WoW loads the atomic export at login or reload. Keep the original catalogue
-- for unfinished profiles and for the model-only druid specialization.
local roles={[26]=1,[25]=2,[27]=3}
local index={}
local classIDs={WARRIOR=1,PALADIN=2,HUNTER=3,ROGUE=4,PRIEST=5,SHAMAN=7,MAGE=8,WARLOCK=9,DRUID=11}
function D.classProfiles()
 local _,name,cid=UnitClass("player")
 return D.memberSpecs[cid or classIDs[name]] or {}
end
function D.defaultResearchSpec()
 local specs=D.classProfiles()
 local detected=D.ownRaidSpec()
 if detected then return detected end
 if specs[1]==25 then return 26 end
 return specs[1] or 26
end
local function remember(id,slot,personal)
 local meta=D.trinketItems[id] or (D.nightItems or {})[id] or {}
 local item=D.raidItems[id]
 if not item then
  item={meta[1] or D.itemName(id),meta[2] or "",meta[3] or "",meta[4] or "",{}}
  D.raidItems[id]=item
 end
 if D.trinketItems[id] then
  item[4]="Schmuck"
  if item[2]=="" then item[2]=meta[2] end
  if item[3]=="" then item[3]=meta[3] end
 elseif item[4]=="" then item[4]=D.slot[slot] or "" end
 if personal and not D.loot[id] then
  local stats=D.stats[id]
  D.loot[id]={name=item[1],zone=item[2],boss=item[3],hit=stats and stats[5][17] or 0,tests={}}
  D.casterExtra[id]=slot
 end
end
local function usable(r)
 return r and type(r.base)=="number" and r.base>0 and type(r.goal)=="table" and #r.goal==17 and type(r.upgrades)=="table"
end
-- Import only deltas from the same reference run. Do not mix these with a
-- different character, scenario or a later simulation of an updated profile.
local function indexTrinkets(spec,entry)
 local data=D.trinketProfiles[spec]
 local r=entry.r
 if not data or r.legacy or r.code~=data.code or math.abs(r.base-data.base)>.0001 then return end
 entry.trinkets=data.items
 for id,v in pairs(data.items) do
  local slot=v[1] and (not v[2] or v[1]>=v[2]) and 13 or 14
  entry.swap[id]={v[slot-12],slot}
  remember(id,slot,roles[spec])
 end
end
function D.trinketComparisons(spec)
 return index[spec] and index[spec].trinkets
end
function D.trinketDelta(spec,id)
 local e=index[spec]
 local v=e and e.trinkets and e.trinkets[id] and e.swap[id]
 if v then return v[1],v[1]*100/e.r.base,v[2] end
end
function D.instanceSet(spec,zone)
 local profile=D.instanceSets[spec]
 local r=index[spec] and index[spec].r
 if r and profile and not r.legacy and math.abs(profile.base-r.base)<.0001 and profile.code==r.code then
  return profile[zone]
 end
end
function D.personalTrinkets(spec)
 local role=roles[spec]
 if not role or select(2,UnitClass("player"))~="SHAMAN" or not D.roleGear(role) then return end
 local sim=D.sim(role)
 if sim then return sim,role end
end
function D.indexResults()
 index={}
 for spec=1,27 do
  local r=D.researchProfile(spec)
  if usable(r) then
   local entry={r=r,goal={},swap={}}
   index[spec]=entry
   local src=D.raidPriority[spec]
   if src and not r.legacy and src.code==r.best and D.same(src.gear,r.goal) then
    entry.priority=src.items
   end
   for slot,id in ipairs(r.goal)do
    if id>0 then
     entry.goal[id]=true
     remember(id,slot,roles[spec] and not r.legacy)
    end
   end
   for _,v in ipairs(r.upgrades)do
    local id=v[3]
    if id>0 then
     entry.swap[id]={v[1],v[2]+1}
     remember(id,v[2]+1,roles[spec] and not r.legacy)
    end
   end
   indexTrinkets(spec,entry)
  end
 end
 for k,it in pairs(D.raidItems)do
  -- Never treat a starting-set delta or a player estimate as a BiS comparison.
  local rows={}
  for spec,e in pairs(index) do
   local v=e.priority and e.priority[k]
   if v then rows[#rows+1]={spec,v[1],v[2],1,0,v[3]} end
  end
  it[5]=rows
 end
end
function D.resultBis(spec,id)
 local e=index[spec]
 return e and e.goal[id]
end
function D.resultName(i)
 return D.raidSpecs[i][1]..(index[i] and index[i].r.legacy and " (alt)" or "")
end
function D.referenceScenario(i)
 local kind=D.raidSpecs[i][2]
 if kind=="model" then return "Guide" end
 return kind=="heal" and "4 Heilziele" or "Einzelziel"
end
function D.resultLabels(id)
 local a,seen={},{}
 for _,k in ipairs(D.raidTokens[id] or {id})do
  for i=1,27 do
   if D.resultBis(i,k) and not seen[i] then
    seen[i]=true;a[#a+1]=D.resultName(i).." ("..D.referenceScenario(i)..")"
   end
  end
 end
 if #a>0 then return table.concat(a," · ") end
end
-- The long run uses one boss for DPS and four healing targets for 180s.
-- Never reuse this result for a different encounter or an explicit other build.
function D.resultGoal(spec,code,unfiltered)
 local e=index[spec]
 if not e or e.r.legacy then return end
 local r=e.r
 if not r.single and D.nightSkills and D.nightSkills~=D.skillKey then return end
 if code and code~=r.best and not (r.single and code==D.guardBuild) and (D.db.profile or 1)~=1 then return end
 local hit,sets=0,0
 for slot,id in ipairs(r.goal)do
  if id>0 then
   if not D.skillAllowed(id) or not unfiltered and not D.pvpAllowed(id) then return end
   local m=(D.nightItems or {})[id]
   if D.db.mailOnly and (D.metaLight[id] or m and (m[6]==1 or m[6]==2) and slot~=4) then return end
   local stats=D.stats[id]
   if not stats and spec==26 then return end
   if stats then
    hit=hit+(stats[5][17] or 0)
    if stats[3]==2111 then sets=sets+1 end
   end
  end
 end
 if sets>=2 then hit=hit+10 end
 local cap=80-10*tonumber(r.best:match("^[^-]*%-[^-]*%-%d(%d)") or 0)
 local guard=r.single and code==D.guardBuild
 return {single=r.single,gear=r.goal,code=guard and code or r.best,dps=guard and 1119.4 or r.value,power=r.value,hit=hit,cap=guard and 50 or cap,ench={},tested=r.tested,night=true}
end
function D.resultSwap(role,id,gear,code)
 local e=index[({26,25,27})[role]]
 if not e or e.r.legacy or e.r.code~=code or not D.same(gear,e.r.basegear) then return end
 if D.nightSkills and D.nightSkills~=D.skillKey then return end
 local _,ench=D.roleGear(role)
 if not e.r.baseench or not ench then return end
 for j=1,17 do if gear[j]~=e.r.basegear[j] or (ench[j] or 0)~=e.r.baseench[j] then return end end
 if role==1 and D.db.mode~=1 or role>1 and D.casterJobMode(role)~=1 then return end
 return e.swap[id]
end
function D.resultLoot(id)
 local found={}
 for _,k in ipairs(D.raidTokens[id] or {id})do
  if D.skillAllowed(k) and not (IsEquippedItem and IsEquippedItem(k)) then
   for _,spec in ipairs(D.classProfiles())do
    local e=index[spec]
    local bis=e and e.goal[k]
    local v=e and e.priority and e.priority[k]
    local gain=v and v[2] or 0
    local prev=found[spec]
    if (bis or not D.db.onlyBis and gain>=.05) and (not prev or bis and not prev.bis or (not not bis)==(not not prev.bis) and gain>prev.gain) then
     found[spec]={spec=spec,key=k,bis=bis,gain=gain}
    end
   end
  end
 end
 local parts,first={},nil
 for _,spec in ipairs(D.classProfiles())do
  local v=found[spec]
  if v then
   if not first or v.bis and not first.bis then first=v end
   parts[#parts+1]=D.resultName(spec).."  "..(v.bis and "|cffffd66bBiS · "..D.referenceScenario(spec).."|r" or "|cff65f5cb+"..D.number(v.gain).."%|r")
  end
 end
 if first then return table.concat(parts,"\n"),first end
end

-- Keep every drop from a multi-item boss until dismissed. No secure UI changes in combat.
local pending,last={},{}
local panel
local function nextDrop()
 if panel and panel:IsShown() or InCombatLockdown() then return end
 if D.db.popup==false then pending={};return end
 local entry=table.remove(pending,1)
 if not entry then return end
 if not panel then
  local p=CreateFrame("Frame","RaidLootDPSDrop",UIParent,"BackdropTemplate")
  panel=p
  p:SetPoint("RIGHT",UIParent,"RIGHT",-38,80);p:SetFrameStrata("DIALOG")
  p:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
  p:SetBackdropColor(.025,.054,.083,.98);p:SetBackdropBorderColor(.19,.62,.62,.9)
  local function label(y,font)
   local t=p:CreateFontString(nil,"OVERLAY",font)
   t:SetPoint("TOPLEFT",14,y);t:SetWidth(338);t:SetJustifyH("LEFT");t:SetWordWrap(true)
   return t
  end
  p.title=label(-12,"GameFontNormalLarge")
  p.text=label(-56,"GameFontHighlight")
  p.open=D.button(p,14,-130,184,"Raidvergleich",function()
   local id=p.item
   p:Hide();D.openRaid(tostring(id),true)
  end)
  p.skip=D.button(p,208,-130,139,"Schließen",function()p:Hide()end)
  p:SetScript("OnHide",function() if #pending>0 then C_Timer.After(.1,nextDrop) end end)
  table.insert(UISpecialFrames,"RaidLootDPSDrop")
 end
 panel.item=entry.id
 panel.title:SetText(D.itemName(entry.id))
 panel.text:SetText("|cff7bdcd0Referenzsets · "..entry.scope.."|r\n"..entry.text)
 local h=math.max(76,panel.text.GetStringHeight and panel.text:GetStringHeight()+12 or 110)
 panel:SetSize(364,h+102)
 for i,b in ipairs({panel.open,panel.skip})do
  b:ClearAllPoints();b:SetPoint("TOPLEFT",i==1 and 14 or 208,-56-h)
 end
 panel.skip:SetText(#pending>0 and "Weiter ("..#pending..")" or "Schließen")
 panel:Show()
end
function D.dropSummary(id)
 if D.db.popup==false or not id then return end
 local now=GetTime()
 if last[id] and now-last[id]<15 then return end
 local text,scope
 if D.db.allRaidDrops~=false and IsInRaid and IsInRaid() then
  local bis=D.resultLabels(id)
  local upgrades={}
  if not D.db.onlyBis then
   for _,row in ipairs(D.raidRank(id))do
    if index[row[1]] then upgrades[#upgrades+1]=D.resultName(row[1]).." +"..D.number(row[3]).."%" end
   end
  end
  local parts={}
  if bis then parts[#parts+1]="|cffffd66bBiS|r · "..bis end
  if #upgrades>0 then parts[#parts+1]="|cff65f5cbUpgrades|r · "..table.concat(upgrades,", ") end
  if #parts>0 then text=table.concat(parts,"\n") end
  scope="BiS-Referenzsets"
 elseif select(2,UnitClass("player"))~="SHAMAN" then
  text=D.resultLoot(id);scope="deine Klasse"
 end
 if not text then return end
 last[id]=now
 pending[#pending+1]={id=id,text=text,scope=scope}
 if panel and panel:IsShown() then panel.skip:SetText("Weiter ("..#pending..")") end
 nextDrop()
end
D.flushDrops=nextDrop
