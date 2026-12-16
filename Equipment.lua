local _,D=...
local function call(fn,...)
 if not fn then return end
 local ok,v=pcall(fn,...)
 if ok then return D.safe(v) end
end
local terms={
 {"enh","enha","enhancer","enhance","enhancement","verst","verstär","verstaer","melee","zweihand","2h"},
 {"ele","element","caster dps"},
 {"heal","heil","resto","restaur","wiederher","heiler"}
}
local function match(name)
 local s=name:lower()
 local found
 for i,words in ipairs(terms)do
  for _,word in ipairs(words)do
   if s:find("%f[%a]"..word) then
    if found and found~=i then return end
    found=i;break
   end
  end
 end
 return found
end
local function readLink(location)
 if not location then return end
 local data=call(EquipmentManager_GetLocationData,location)
 if not data and EquipmentManager_UnpackLocation then
  local ok,player,bank,bags,a,b,c=pcall(EquipmentManager_UnpackLocation,location)
  if ok then data={isBags=bags,slot=c and b or a,bag=c or b} end
 end
 if data and data.isBags and data.bag and data.slot then
  return call(C_Container and C_Container.GetContainerItemLink or GetContainerItemLink,data.bag,data.slot)
 end
end
local function readSet(api,entry,previous,g)
 local ids=call(api.GetItemIDs,entry.id)
 if type(ids)~="table" then return end
 local locations=call(api.GetItemLocations,entry.id)
 if type(locations)~="table" then locations={} end
 local saved={gear={},worn={},unknown={},links={},name=entry.name,setID=entry.id}
 for j,slot in ipairs(D.inv) do
  local id=D.safe(ids[slot]) or 0
  if type(id)~="number" or id<=1 then id=0 end
  saved.gear[j]=id
  local link=id>0 and readLink(D.safe(locations[slot]))
  if not link or D.linkID(link)~=id then link=nil end
  if not link and id>0 and g[j]==id then link=call(GetInventoryItemLink,"player",slot) end
  if link and D.linkID(link)==id then
   saved.links[j]=link
   saved.worn[j]=tonumber(link:match("item:%d+:(%d+)")) or 0
  elseif id>0 and previous and previous.gear[j]==id and not (previous.unknown and previous.unknown[j]) then
   saved.worn[j]=previous.worn[j]
   saved.links[j]=previous.links and previous.links[j]
  else
   saved.worn[j]=0
   if id>0 then saved.unknown[j]=true;saved.hasUnknown=true end
  end
 end
 return saved
end
function D.readSets(g,e,sets,complete)
 local db=D.db
 db.setChoice=db.setChoice or {}
 db.wowCache=db.wowCache or {}
 local api=C_EquipmentSet
 local ids=call(api and api.GetEquipmentSetIDs)
 local list,byID,counts={},{},{}
 D.wowList=list
 D.wowPreview={}
 for _,id in ipairs(type(ids)=="table" and ids or {})do
  local name=call(api.GetEquipmentSetInfo,id)
  if type(name)=="string" then
   local role=match(name)
   local entry={id=id,name=name,role=role}
   list[#list+1]=entry;byID[id]=entry
   if role then counts[role]=(counts[role] or 0)+1 end
  end
 end
 table.sort(list,function(a,b)return a.name<b.name end)
 local effective={}
 for i=1,3 do
  local choice=db.setChoice[i]
  local entry=byID[choice]
  if choice==nil and counts[i]==1 then
   for _,v in ipairs(list)do if v.role==i then entry=v end end
  end
  local cache=db.wowCache[i]
  if entry and cache and cache.setID~=entry.id then cache=nil end
  if i==1 and cache and D.healShield(cache.gear) then cache=nil end
  local data=entry and readSet(api,entry,cache or sets[i],g)
  if data then
   D.wowPreview[i]=data
   if complete(data.gear,data.worn) and not (i==1 and D.healShield(data.gear)) then
    db.wowCache[i]=data;effective[i]=data
   else data.incomplete=true end
  elseif choice~=-1 and cache and (not ids or entry) then
   effective[i]=cache
  end
  effective[i]=effective[i] or sets[i]
 end
 return effective
end
function D.chooseSet(role,id)
 D.db.setChoice[role]=id
 D.db.wowCache[role]=nil
 D.refreshGear()
 D.refreshReady()
 D.refreshWindow()
end
