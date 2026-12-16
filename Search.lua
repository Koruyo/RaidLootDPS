local _,D=...
local function fold(s)
 return (s:lower():gsub("Ä","ä"):gsub("Ö","ö"):gsub("Ü","ü"):gsub("ä","ae"):gsub("ö","oe"):gsub("ü","ue"):gsub("ß","ss"):gsub("’","'"))
end
function D.query(text)
 local terms={}
 local id=text:match("|Hitem:(%d+)")
 for word in fold(id or text):gmatch("%S+") do terms[#terms+1]=word end
 if #terms==0 then return end
 return function(value)
  local hay=fold(value)
  for _,word in ipairs(terms)do if not hay:find(word,1,true) then return false end end
  return true
 end
end
local short={[729]="AV Alteractal",[889]="WSG Kriegshymnenschlucht",[510]="AB Arathibecken",[2798]="DI Dunkelspeerinseln"}
function D.filterList(rows,matches,role,lookup)
 if not matches then return rows end
 local out={}
 for _,row in ipairs(rows)do
  local e=row.e
  local value
  if e then
   value=table.concat({e[3],e[2],D.slot[e[1]] or "",row.src or "",row.gap==0 and "BiS" or ""}," ")
  else
   local r=D.forRole(row.comparison or D.compare(row.id),role)
   local item=r.item
   local idx=item.tests and item.tests[1] and item.tests[1][1]
   value=table.concat({row.id,r.key,item.name,lookup(row.id) or "",row.id~=r.key and lookup(r.key) or "",item.zone or "",item.boss or "",
    row.slot or "",D.slot[idx] or "",row.owned or row.location or "",row.level or "",short[row.faction] or "",
    row.rank and ("R"..row.rank.." Rang "..row.rank) or "",row.goal and "BiS" or "",row.mark or "",
    row.plan and row.plan.buy or "",row.dv and row.dv>0 and "Upgrade" or ""}," ")
  end
  if matches(value) then out[#out+1]=row end
 end
 return out
end
