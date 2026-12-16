local _,D=...
function D.tint(parent,x,y,w,h,r,g,b)
 local t=parent:CreateTexture(nil,"BACKGROUND")
 t:SetPoint("TOPLEFT",x,y);t:SetSize(w,h);t:SetColorTexture(r,g,b,1)
 return t
end
function D.button(f,x,y,w,name,fn,h,left)
 local b=CreateFrame("Button",nil,f)
 b:SetSize(w,h or 26);b:SetPoint("TOPLEFT",x,y)
 local bg=b:CreateTexture(nil,"BACKGROUND");bg:SetAllPoints()
 local text=b:CreateFontString(nil,"OVERLAY","GameFontHighlight")
 text:SetPoint(left and "LEFT" or "CENTER",left and 12 or 0,0)
 text:SetJustifyH(left and "LEFT" or "CENTER");text:SetWidth(w-(left and 16 or 6));text:SetWordWrap(false)
 local function paint(self)
  if self.chosen then bg:SetColorTexture(.04,.31,.32,1)
  elseif self.over then bg:SetColorTexture(.13,.25,.32,1)
  else bg:SetColorTexture(.075,.145,.20,left and .45 or 1) end
 end
 function b:SetText(s) text:SetText(s) end
 function b:Fit(width) text:SetWidth(width-16) end
 function b:GetText() return text:GetText() end
 function b:LockHighlight() self.chosen=true;paint(self) end
 function b:UnlockHighlight() self.chosen=false;paint(self) end
 b:SetScript("OnEnter",function(self) self.over=true;paint(self) end)
 b:SetScript("OnLeave",function(self) self.over=false;paint(self) end)
 b:SetScript("OnClick",fn);b:SetText(name);paint(b)
 return b
end
function D.menu(parent)
 local shield=CreateFrame("Button",nil,parent)
 shield:SetFrameStrata("FULLSCREEN_DIALOG");shield:SetAllPoints(UIParent);shield:Hide()
 local panel=CreateFrame("Frame",nil,shield,"BackdropTemplate")
 panel:SetClampedToScreen(true);panel:EnableMouse(true)
 panel:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 panel:SetBackdropColor(.03,.07,.12,1);panel:SetBackdropBorderColor(.19,.62,.62,1)
 shield.choices={}
 shield:SetScript("OnClick",function(self) self:Hide() end)
 function shield:open(anchor,items,active,selectValue,width)
  for _,b in ipairs(self.choices) do b:Hide() end
  local rows=items==D.farmSorts and 11 or 10
  local cols=math.ceil(#items/rows)
  local w=width or math.floor(660/cols)
  panel:ClearAllPoints();panel:SetPoint("TOPLEFT",anchor,"BOTTOMLEFT",0,-2)
  panel:SetSize(w*cols+8,math.min(rows,#items)*28+8)
  for i,s in ipairs(items) do
   local idx=i
   local b=self.choices[i] or D.button(panel,0,0,w-2,"",nil,26,true)
   self.choices[i]=b;b:ClearAllPoints();b:SetSize(w-2,26);b:Fit(w-2)
   b:SetPoint("TOPLEFT",5+math.floor((i-1)/rows)*w,-5-((i-1)%rows)*28)
   b:SetText(s)
   if i==active then b:LockHighlight() else b:UnlockHighlight() end
   b:SetScript("OnClick",function()self:Hide();selectValue(idx)end);b:Show()
  end
  self:Show()
 end
 return shield
end
function D.pair(tt,left,right)
 if tt.AddDoubleLine then tt:AddDoubleLine(left,right,.89,.93,1,.49,.95,.82)
 else tt:AddLine(left.."   "..right,.89,.93,1,true) end
end
function D.section(tt,s)
 tt:AddLine(" ");tt:AddLine(s,1,.81,.39)
end
