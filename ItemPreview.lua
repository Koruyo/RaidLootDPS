local _,D=...
local hover
local function linkFor(row)
 if row.previewLink and D.linkID(row.previewLink)==row.previewID then return row.previewLink end
 local lookup=C_Item and C_Item.GetItemInfo or GetItemInfo
 if lookup then
  local _,link=lookup(row.previewID)
  if link then return link end
 end
 return "item:"..row.previewID
end

-- Keep our own item hook from adding the same analysis twice.
function D.ownsPreview(tt)
 if not hover or tt~=GameTooltip then return false end
 return not tt.GetOwner or tt:GetOwner()==hover.row
end
function D.leaveItem(row)
 if hover and hover.row==row then
  if D.ownsPreview(GameTooltip) then GameTooltip:Hide() end
  hover=nil
 end
end
local function render(state)
 local row=state.row
 local tt=GameTooltip
 tt:SetOwner(row,"ANCHOR_RIGHT")
 if tt.ClearLines then tt:ClearLines() end
 local ok
 if not row.previewLink and tt.SetItemByID then
  ok=pcall(tt.SetItemByID,tt,row.previewID)
 end
 if not ok and tt.SetHyperlink then ok=pcall(tt.SetHyperlink,tt,linkFor(row)) end
 if not ok or tt.NumLines and tt:NumLines()==0 then
  tt:AddLine(D.itemName(row.previewID),1,.86,.54)
 end
 tt:AddLine("Strg + Linksklick zum Anprobieren",.42,.97,.78)
 if row.previewExtra then row.previewExtra(row,tt) end
 tt:Show()
end
function D.showItem(row)
 if not row.previewID then return end
 local state={row=row}
 hover=state
 render(state)
 if Item and Item.CreateFromItemID then
  local item=Item:CreateFromItemID(row.previewID)
  if item and item.IsItemDataCached and not item:IsItemDataCached() then
   item:ContinueOnItemLoad(function()
    if hover==state and row:IsShown() and D.ownsPreview(GameTooltip) then render(state) end
   end)
  end
 end
end
function D.bindItem(row,id,link)
 local changed=row.previewID~=id or row.previewLink~=link
 row.previewID,row.previewLink=id,link
 if changed and hover and hover.row==row then
  if id and D.ownsPreview(GameTooltip) then D.showItem(row) else D.leaveItem(row) end
 end
end
function D.tryItem(row,button)
 if not row.previewID or button and button~="LeftButton" then return false end
 if not (IsControlKeyDown and IsControlKeyDown() or IsModifiedClick and IsModifiedClick("DRESSUP")) then return false end
 local link=linkFor(row)
 D.leaveItem(row)
 local open=DressUpItemLink or HandleModifiedItemClick
 if open then
  local ok,result=pcall(open,link)
  if ok and result~=false then
   -- The lists use DIALOG strata. Keep the dressing room accessible.
   local frame=DressUpFrame
   if frame and frame.IsShown and frame:IsShown() and frame.Raise then frame:Raise() end
   return true
  end
 end
 print("|cff44decaRaidLootDPS|r  Für dieses Item ist keine Vorschau verfügbar.")
 return true
end
