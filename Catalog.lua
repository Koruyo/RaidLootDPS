local _,D=...
local slot,zone,boss=0,"",""
local labels={"Kopf","Hals","Schulter","Rücken","Brust","Armschienen","Hände","Taille","Beine","Füße","Ringe","Ringe","Schmuck","Schmuck","Waffe","Nebenhand","Totem"}
local function slotOf(item,id)
 local idx=D.casterExtra[id] or item.tests[1] and item.tests[1][1] or D.ele.values[id] and D.ele.values[id][2]
 return idx==12 and 11 or idx==14 and 13 or idx
end
function D.catalogEntry(id,item)
 if not D.skillAllowed(id) then return end
 local idx=slotOf(item,id)
 if item.zone=="Theorie" and zone=="" then return end
 if not idx or slot~=0 and idx~=slot or zone~="" and zone~=item.zone or boss~="" and boss~=item.boss then return end
 return labels[idx]
end
function D.catalog(f,refresh)
 local panel=CreateFrame("Frame",nil,f)
 panel:SetSize(660,23);panel:SetPoint("TOPLEFT",194,-133)
 local menu=D.menu(panel)
 local button=D.button
 local function choose(anchor,options,selectValue)
  local list,active={},nil
  for i,opt in ipairs(options) do
   list[i]=opt[1]
   if opt[2]==(anchor==panel.slot and slot or anchor==panel.zone and zone or boss) then active=i end
  end
  menu:open(anchor,list,active,function(i)selectValue(options[i][2]);refresh()end,215)
 end
 local function options(field)
  local values,seen={},{}
  for id,item in pairs(D.loot) do
   local k=item[field]
   if (field=="zone" or item.zone~="Theorie" or zone=="Theorie") and slotOf(item,id) and k~="" and not seen[k] and (field=="zone" or zone=="" or item.zone==zone) then
    seen[k]=true;values[#values+1]={k,k}
   end
  end
  table.sort(values,function(a,b)return a[1]<b[1] end)
  table.insert(values,1,{field=="zone" and "Alle Raids" or "Alle Bosse",""})
  return values
 end
 panel.slot=button(panel,0,0,144,"",function(self)
  local t={{"Alle Slots",0}}
  for i,s in ipairs(labels)do if i~=12 and i~=14 then t[#t+1]={s,i} end end
  choose(self,t,function(v)slot=v end)
 end)
 panel.zone=button(panel,146,0,121,"",function(self)
  choose(self,options("zone"),function(v)zone=v;boss="" end)
 end)
 panel.boss=button(panel,269,0,286,"",function(self)
  choose(self,options("boss"),function(v)boss=v end)
 end)
 panel.reset=button(panel,557,0,103,"Zurücksetzen",function()
  slot,zone,boss=0,"","";menu:Hide();refresh(true)
 end)
 panel.choices=menu.choices
 panel:SetScript("OnHide",function()menu:Hide()end)
 function panel:draw()
  self.slot:SetText((labels[slot] or "Alle Slots").."  >")
  self.zone:SetText((zone~="" and zone or "Alle Raids").."  >")
  self.boss:SetText((boss~="" and boss or "Alle Bosse").."  >")
 end
 return panel
end
