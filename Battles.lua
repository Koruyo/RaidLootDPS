local _,D=...
-- Planning assumptions, not guaranteed rewards. Order: play minutes, queue minutes, honor, RP, marks, reputation.
local defaults={AB={20,5,300,62.5,2,200},WSG={20,5,300,62.5,2,100},DI={20,5,300,62.5,2,200},AV={30,5,400,0,2,400}}
local keys={"AB","WSG","DI","AV"}
local factions={AB=510,WSG=889,DI=2798,AV=729}
local marks={AB=20559,WSG=20558,DI=274895,AV=20560}
local function rates(k)
 local base=(D.db.bgRates or {})[k]
 if base then return base,"manuell" end
 local hist=(D.db.bgHistory or {})[k] or {}
 local r={}
 for i,v in ipairs(defaults[k]) do
  local n,sum=0,0
  for _,sample in ipairs(hist) do
   if sample[i] then n=n+1;sum=sum+sample[i] end
  end
  -- Two prior games prevent a single unlucky match from dominating.
  r[i]=(sum+2*v)/(n+2)
 end
 return r,#hist==0 and "Startwerte" or #hist.." BG + Startwerte"
end
local function duration(m)
 m=math.ceil(m)
 if m<60 then return m.." min" end
 return math.floor(m/60).." h"..(m%60>0 and (" "..m%60 .." min") or "")
end
function D.battleRates()
 local values,basis={},{}
 for _,k in ipairs(keys) do values[k],basis[k]=rates(k) end
 return {values=values,basis=basis}
end
function D.battlePlan(c,calendar,profile)
 if c.owned then return end
 profile=profile or D.battleRates()
 local plan={calendar=calendar or D.weekly(),n=0,time=0,queue=0,route={},counts={},rates=profile.values,basis=profile.basis}
 local h,rp=c.honor or 0,c.rp or 0
 local function add(k,n)
  if n<=0 then return end
  local v=plan.rates[k]
  if not plan.counts[k] then plan.route[#plan.route+1]=k end
  plan.counts[k]=(plan.counts[k] or 0)+n
  plan.n=plan.n+n
  plan.time=plan.time+n*(v[1]+v[2])
  plan.queue=plan.queue+n*v[2]
  h=math.max(0,h-n*v[3]);rp=math.max(0,rp-n*v[4])
 end
 local function cover(k,amount,i)
  if not amount then plan.partial=true
  elseif amount>0 then
   if not k or plan.rates[k][i]<=0 then plan.partial=true
   else add(k,math.ceil(amount/plan.rates[k][i])) end
  end
 end
 local function fastest(i)
  local best,speed=nil,0
  for _,k in ipairs(keys)do
   local v=plan.rates[k]
   local s=v[i]/(v[1]+v[2])
   if s>speed then best,speed=k,s end
  end
  return best
 end
 if c.faction then
  for k,id in pairs(factions) do if id==c.faction then cover(k,c.rep,6) end end
 else
  local games=D.rankStages(c,plan,fastest(4),add)
  if not c.price or not c.tokens then plan.partial=true
  elseif games and plan.rates[c.mark] and plan.rates[c.mark][5]>0 then add(c.mark,games)
  else cover(c.mark,c.tokens,5) end
  if not c.rp or not c.honor then plan.partial=true end
  if not games then cover(fastest(4),rp,4) end
  cover(fastest(3),h,3)
 end
 if plan.n==0 then plan.label=plan.partial and "Daten fehlen" or "Ziel erreicht"
 else plan.label=(plan.partial and "Teil: " or "~")..plan.n.." BG · "..D.number(plan.time/60).." h" end
 D.purchaseDate(c,plan)
 return plan
end
function D.battleTip(tt,c)
 local p=D.battlePlan(c)
 if not p then return end
 D.purchaseTip(tt,c,p)
 if p.n>0 then
  D.pair(tt,p.partial and "Teilschätzung" or "Grob geschätzt",p.n.." BG · "..duration(p.time))
  D.pair(tt,"Spielzeit + Warteschlange",duration(p.time-p.queue).." + "..duration(p.queue))
  for _,k in ipairs(p.route)do
   local v=p.rates[k]
   D.pair(tt,p.counts[k].." × "..k.." · "..p.basis[k],D.number(v[1]).." + "..D.number(v[2]).." min")
   D.pair(tt,"Je Partie",c.faction and D.number(v[6]).." Ruf" or D.number(v[3]).." Ehre · "..D.number(v[4]).." RP · "..D.number(v[5]).." Marken")
  end
  if c.rp and c.rp>0 then tt:AddLine("Prognose ohne RP-Übertrag. Wochenlimits können sich ändern.",1,.78,.39,true) end
 end
 if p.partial then tt:AddLine("Unbekannte Kosten oder Fortschritte fehlen in der Schätzung.",1,.78,.39,true) end
end

function D.bgCommand(text,say)
 local args={}
 for s in text:gmatch("%S+") do args[#args+1]=s end
 local k=(args[1] or ""):upper()
 if not defaults[k] then
  say("/rld bg AB|WSG|DI|AV Spielmin Wartemin Ehre RP Marken Ruf")
  say("Beispiel /rld bg AB 20 5 300 62.5 2 200  ·  /rld bg AB auto")
  return
 end
 D.db.bgRates=D.db.bgRates or {}
 if args[2]=="auto" then D.db.bgRates[k]=nil
 elseif args[2] then
  local values={}
  for i=1,6 do
   local n=tonumber((args[i+1] or ""):gsub(",","."):match("^[%d.]+$") or "")
   if not n or n>100000 or (i==1 and n<1) then say("Erwartet: Spielmin Wartemin Ehre RP Marken Ruf");return end
   values[i]=n
  end
  D.db.bgRates[k]=values
 end
 local v,b=rates(k)
 say(k.." ("..b..") · "..D.number(v[1]).." + "..D.number(v[2]).." min · "..D.number(v[3]).." Ehre · "..D.number(v[4]).." RP · "..D.number(v[5]).." Marken · "..D.number(v[6]).." Ruf")
 D.refreshWindow()
end

local function zone(name)
 if type(name)~="string" then return end
 if name:find("Arathi") then return "AB" end
 if name:find("Warsong") or name:find("Kriegshymnen") then return "WSG" end
 if name:find("Darkspear") or name:find("Dunkelspeer") then return "DI" end
 if name:find("Alterac") then return "AV" end
end
local current,waits=nil,{}
local function snapshot(k)
 D.readPvP()
 local rank,rp,h=D.pvpProgress()
 return {at=GetTime(),rank=rank,rp=rp,h=h,rep=D.repLeft(factions[k],8),marks=D.ownedCount(marks[k])}
end
local function gain(a,b)
 if a and b and b>=a then return b-a end
end
local function finish(game)
 if current~=game or game.done then return end
 local k=game.key
 local s=snapshot(k)
 local minutes=((game.stop or s.at)-game.at)/60
 game.done=true
 if minutes<1 or minutes>180 then return end
 local sample={minutes,game.wait,gain(game.h,s.h),gain(game.rp,s.rp),gain(game.marks,s.marks),gain(s.rep,game.rep)}
 if game.rank==14 or sample[4]==0 then sample[4]=nil end
 if game.rep==0 then sample[6]=nil end
 if sample[5]==0 then sample[5]=nil end
 D.db.bgHistory=D.db.bgHistory or {}
 local hist=D.db.bgHistory[k] or {}
 D.db.bgHistory[k]=hist
 hist[#hist+1]=sample
 if #hist>10 then table.remove(hist,1) end
 D.refreshWindow()
end
function D.bgEvent(ev,initial)
 if ev=="UPDATE_BATTLEFIELD_STATUS" and GetBattlefieldStatus and GetBattlefieldTimeWaited then
  for i=1,3 do
   local ok,status,name=pcall(GetBattlefieldStatus,i)
   if ok and (D.safe(status)=="queued" or D.safe(status)=="confirm") then
    local k=zone(D.safe(name))
    local valid,ms=pcall(GetBattlefieldTimeWaited,i)
    if k then
     local now=GetTime()
     local w=waits[k]
     if status=="queued" then
      local elapsed=valid and type((D.safe(ms)))=="number" and ms>0 and ms/1000 or 0
      waits[k]={at=now,start=now-elapsed,min=elapsed>0 and elapsed/60 or nil}
     elseif valid and type((D.safe(ms)))=="number" and ms>0 then
      waits[k]={at=now,min=ms/60000}
     elseif w and w.start and now>w.start then
      waits[k]={at=now,min=(now-w.start)/60}
     end
    end
   end
  end
 end
 if ev=="PLAYER_ENTERING_WORLD" and GetInstanceInfo then
  local name,kind=GetInstanceInfo()
  local k=D.safe(kind)=="pvp" and zone(D.safe(name))
  if current and current.key~=k then
   if current.stop then finish(current) end
   current=nil
  end
  if k and not current and not initial then
   current=snapshot(k);current.key=k
   local w=waits[k]
   if w and current.at-w.at<180 then current.wait=w.min end
   waits[k]=nil
  end
 end
 if not current or current.stop then return end
 local ok,winner=pcall(GetBattlefieldWinner)
 if ev=="PVP_MATCH_COMPLETE" or (ok and type((D.safe(winner)))=="number") then
  local game=current
  game.stop=GetTime()
  C_Timer.After(3,function()finish(game)end)
 end
end
