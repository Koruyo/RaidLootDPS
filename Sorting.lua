local _,D=...
local function gold(id,vendor)
 if vendor then
  local info=C_Item and C_Item.GetItemInfo or GetItemInfo
  if info then
   local value=D.safe(select(11,info(id)))
   if type(value)=="number" and value>0 then return value end
  end
 else
  local api=Auctionator and Auctionator.API and Auctionator.API.v1
  if api and api.GetAuctionPriceByItemID then
   local ok,value=pcall(api.GetAuctionPriceByItemID,"RaidLootDPS",id)
   if ok and D.safe(value) and type(value)=="number" and value>0 then return value end
  end
 end
end
function D.sortChoices(tab,role)
 local metric=role==3 and "HPS" or "DPS"
 local names={tab==1 and "Neueste zuerst" or tab==2 and "Slot" or tab==8 and "Gewinn in %" or "Standard",
 metric.."-Gewinn ↓",metric.."-Gewinn ↑","AH günstig zuerst","AH teuer zuerst","Händlerwert absteigend","Händlerwert aufsteigend","Name A–Z","Name Z–A","Boss A–Z","Hit absteigend",metric.." pro Gold"}
 if tab==8 then
  names[13]="HPS absteigend";names[14]="HPS aufsteigend";names[15]="DTPS gespart"
 elseif tab==3 then names[1]="DPS-Gewinn ↓";if role==3 then names[1]="HPS-Gewinn ↓" end
 elseif tab==9 then names[1]="Slot"
 elseif tab==7 then names[2]="Einzelitem DPS ↓";names[3]="Einzelitem DPS ↑" end
 if role==3 and (tab==1 or tab==2 or tab==3 or tab==9) then
  names[13]="Langfristig "..metric.." ↓";names[14]="Langfristig "..metric.." ↑"
 end
 return names
end
function D.priceSort(n)return n>=4 and n<=7 or n==12 end
function D.sortRows(rows,n,role,raid)
 if n==1 then return rows end
 local sorted,cache={},{}
 for i,row in ipairs(rows)do
  local id=raid and row[1] or row.id
  local meta=raid and D.raidItems[id] or D.loot[id]
  if not raid and D.tokens[id] then id=D.forRole(D.compare(id),role).key;meta=D.loot[id] end
  local value,price,comparison
  if n==2 or n==3 or n>=12 then
   if raid then
    local x=row[2]
    local kind=n==15 and "tank" or n>=13 and "heal" or "dps"
    if not row.bisOnly and D.raidSpecs[x[1]][2]==kind and (not row[3] or row[3].value) then value=x[2] end
   else
    comparison=row.comparison or D.compare(row.id)
    if n==13 or n==14 then value=D.setImpact(comparison,role) else value=select(2,D.rating(comparison,role)) end
   end
  end
  if D.priceSort(n) then
   local vendor=n==6 or n==7
   if cache[id]==nil then cache[id]=gold(id,vendor) or false end
   local p=cache[id]
   price=(vendor and "Händler " or "AH ")..(p and (("%.2f G"):format(p/10000):gsub("%.",",")) or "–")
   if n==12 then
    value=p and value and value*10000/p or nil
    if value then price=price.."   ·   "..D.number(value).."/G" end
   else value=p or nil end
  elseif n==8 or n==9 then
   local lookup=C_Item and C_Item.GetItemNameByID
   value=(raid and row[3] and row[3].p.name or lookup and lookup(id) or meta.name or meta[1] or ""):lower()
  elseif n==10 then value=(meta.boss or meta[3] or ""):lower()
  elseif n==11 then
   local stat=D.stats[id]
   value=stat and (stat[5][17] or 0) or nil
   price=value and (value.." Hit") or "Hit –"
  end
  sorted[i]={row=row,value=value,index=i,price=price,comparison=comparison}
 end
 local asc=n==3 or n==4 or n==7 or n==8 or n==10 or n==14
 table.sort(sorted,function(a,b)
  if a.value==b.value then return a.index<b.index end
  if a.value==nil then return false end
  if b.value==nil then return true end
  if asc then return a.value<b.value end
  return a.value>b.value
 end)
 local out={}
 for i,x in ipairs(sorted)do
  local obj={}
  for k,v in pairs(x.row)do obj[k]=v end
  if x.comparison then obj.comparison=x.comparison end
  obj.sortText=x.price;out[i]=obj
 end
 return out
end
