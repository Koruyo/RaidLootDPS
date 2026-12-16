local _,D=...
local bankOpen,revision=false,0
local cached
local function read(fn,...)
 if not fn then return end
 local ok,value=pcall(fn,...)
 if ok then return D.safe(value) end
end
-- Syndicator is optional. Only read the current character, never guild or alt stock.
local function savedStock()
 local api=Syndicator and Syndicator.API
 if not api then return {} end
 local key=read(api.GetCurrentCharacter)
 local c=key and read(api.GetCharacter,key)
 if not c then return {} end
 local stock={}
 local function scan(items,label)
  for _,item in pairs(items or {})do
   local id=type(item)=="table" and D.safe(item.itemID)
   if id then stock[id]=label end
  end
 end
 for _,bag in pairs(c.bank or {}) do scan(bag,"Bank") end
 for _,tab in pairs(c.bankTabs or {}) do scan(tab.slots,"Bank") end
 scan(c.mail,"Post")
 stock.checked=next(c.bank or {})~=nil or next(c.bankTabs or {})~=nil
 return stock
end
local function inventory(id)
 local fn=C_Item and C_Item.GetItemCount or GetItemCount
 local bags=read(fn,id,false)
 if read(IsEquippedItem,id) then return "Angelegt" end
 if type(bags)~="number" then return end
 if bags>0 then return "Tasche" end
 local all=read(fn,id,true)
 if type(all)~="number" then return end
 if all>0 then return "Bank" end
 if not cached then
  local ok,data=pcall(savedStock)
  cached=ok and data or {}
 end
 if cached[id]=="Post" then return "Post" end
 if bankOpen then return nil,true end
 if cached[id] then return "Bank*" end
 local snapshot=D.db.rewardBank
 if snapshot and snapshot[id] then return "Bank*" end
 return nil,cached.checked or snapshot and snapshot[id]==false
end
function D.rewardStatus(id)
 local sources=D.rewardQuests[id]
 if not sources then return end
 local faction=read(UnitFactionGroup,"player")
 local side=faction=="Horde" and 2 or faction=="Alliance" and 1
 local fn=C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted
 local quest,done=nil,true
 for _,q in ipairs(sources) do
  if q[2]==0 or not side or q[2]==side then
   quest=q
   if read(fn,q[1])~=true then done=false end
  end
 end
 if not quest then return end
 local place,checked=inventory(id)
 if place then return place,false,quest,done end
 if done then
  if checked then return "Quest erledigt",true,quest,true end
  return "Bank prüfen",false,quest,true
 end
 return nil,false,quest,false
end
function D.rewardTip(tt,id)
 local state,dim,q,done=D.rewardStatus(id)
 if not q then return end
 D.pair(tt,q[3].." (#"..q[1]..")",done and "Abgeschlossen" or "Questbelohnung")
 if dim then tt:AddLine("Nicht im erfassten Bestand. Die Quest ist bereits abgeschlossen.",.8,.8,.8,true)
 elseif state then D.pair(tt,"Besitz",state=="Bank*" and "Bank (gespeichert)" or state) end
end
function D.rewardMark(id)
 local state,dim=D.rewardStatus(id)
 if dim then return "|cff969da6Quest erledigt|r  ",true end
 return state and ("|cff80d5ed"..state.."|r  ") or "",false
end
local events=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_ENTERING_WORLD","QUEST_TURNED_IN","BANKFRAME_OPENED","BANKFRAME_CLOSED","PLAYERBANKSLOTS_CHANGED","BAG_UPDATE_DELAYED","MAIL_INBOX_UPDATE"}) do
 pcall(events.RegisterEvent,events,event)
end
events:SetScript("OnEvent",function(_,event)
 if event=="BANKFRAME_OPENED" then bankOpen=true end
 if event=="BANKFRAME_CLOSED" then bankOpen=false end
 cached=nil
 revision=revision+1
 local stamp=revision
 C_Timer.After(.5,function()
  if stamp~=revision or not D.db then return end
  cached=nil
  if bankOpen then
   local fn=C_Item and C_Item.GetItemCount or GetItemCount
   local bank=D.db.rewardBank or {}
   for id in pairs(D.rewardQuests)do
    local bags,all=read(fn,id,false),read(fn,id,true)
    if type(bags)=="number" and type(all)=="number" and all>=bags then bank[id]=all>bags end
   end
   D.db.rewardBank=bank
  end
  if D.refreshResearch then D.refreshResearch() end
  if RaidLootDPSFrame and RaidLootDPSFrame:IsShown() then D.refreshWindow() end
 end)
end)
