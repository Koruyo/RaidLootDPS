local _,D=...
-- Season 1 projections from https://wowhonor.com/guides/pvp-ranks/
-- EU players reported R11 on Dec 9, NA schedule projects R11 on Dec 15.
local week=604800
local caps={3,5,6,7,8,9,11,12,13,14}
local function read(fn)
 if not fn then return end
 local ok,v=pcall(fn)
 if ok and type((D.safe(v)))=="number" then return v end
end
local function stamp(t,short)
 return date(short and "%d.%m." or "%d.%m.%Y %H:%M",math.ceil(t))
end
function D.weekly()
 local now=read(GetServerTime)
 if not now or not date then return end
 local region=read(GetCurrentRegion) or 3
 local w={now=now,region=region==3 and "EU" or region==1 and "NA" or nil}
 if not w.region then return w end
 local ref=region==3 and 1796799600 or 1796799600+6*86400+8*3600
 local left=read(C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset)
 if not left or left<=0 or left>week then left=week-(now-ref)%week end
 w.reset=now+left
 local index=6+math.floor((w.reset-ref)/week+.5)
 if index<1 then return w end
 local custom=D.db.capOverride
 if custom and custom.region==w.region then
  index=custom.index+math.floor((w.reset-custom.reset)/week+.5)
  w.custom=true
 end
 local rank,rp=D.pvpProgress()
 w.index=math.min(#caps,math.max(1,index))
 while w.index<#caps and ((rank or 0)>caps[w.index] or (rp or 0)>D.rankPoints[caps[w.index]]) do
  w.index=w.index+1
 end
 w.cap=caps[w.index]
 w.room=rp and math.max(0,D.rankPoints[w.cap]-rp)
 return w
end
function D.capCommand(arg,say)
 local w=D.weekly()
 if not w or not w.cap then say("Kein Saisonkalender verfügbar.");return end
 if arg=="auto" then D.db.capOverride=nil
 elseif arg~="" then
  local index
  for i,v in ipairs(caps)do if v==tonumber(arg) then index=i end end
  if not index then say("/rld cap 3|5|6|7|8|9|11|12|13|14 oder /rld cap auto");return end
  D.db.capOverride={region=w.region,reset=w.reset,index=index}
 end
 say(D.weeklySummary().." · /rld cap auto")
 D.refreshWindow()
end
function D.weeklySummary()
 local w=D.weekly()
 if not w or not w.cap then return "Wochenlimit unbekannt · Spielzeit inkl. Warteschlange" end
 return w.region..(w.custom and " angepasst" or " Prognose").." · Limit R"..w.cap.." · "..(w.room or "?").." RP frei · Reset "..stamp(w.reset,true).." · Kauf bei Dauerspiel"
end

-- Farm to each cap separately. Excess RP do not carry over. Other rewards
-- can be collected during reset waits. Keep only actual BG minutes in p.time.
function D.rankStages(c,p,fast,add)
 local w=p.calendar
 if not w or not w.cap or not c.rank or c.rp==0 then return end
 local target=D.rankPoints[c.rank]
 if not target then return end
 local index=w.index
 local unlock=index
 while unlock<#caps and caps[unlock]<c.rank do unlock=unlock+1 end
 if unlock>index then p.unlock=w.reset+(unlock-index-1)*week end
 if not fast or not c.rp then return end
 local have=target-c.rp
 local mark=c.mark and p.rates[c.mark]
 local games=mark and mark[5]>0 and math.ceil((c.tokens or 0)/mark[5]) or 0
 local at=w.now
 local reset=w.reset
 p.stages={}
 while have<target do
  local upper=math.min(target,D.rankPoints[caps[index]])
  local start=at
  local before=p.n
  while have<upper and (index==#caps or at<reset) do
   local use=games>0 and mark[4]>0
   local key=use and c.mark or fast
   local v=p.rates[key]
   local secs=(v[1]+v[2])*60
   local n=math.ceil((upper-have)/v[4])
   if use then n=math.min(n,games) end
   if index<#caps then n=math.min(n,math.ceil((reset-at)/secs)) end
   if use then games=games-n end
   add(key,n)
   at=at+n*secs
   have=math.min(at>=reset and index<#caps and D.rankPoints[caps[index+1]] or upper,have+n*v[4])
  end
  if p.n>before then p.stages[#p.stages+1]={start=start,n=p.n-before,cap=caps[index]} end
  if have<target then
   at=math.max(at,reset)
   reset=reset+week
   index=index+1
  end
 end
 p.rankFinish=at
 return games
end
function D.purchaseDate(c,p)
 local w=p.calendar
 if p.partial then p.buy=p.unlock and ("R"..c.rank.." ab ~"..stamp(p.unlock,true)) or "Kauf offen";return end
 if p.n==0 then p.buy="Jetzt";p.eta=0;return end
 if not w or (c.rp and c.rp>0 and not w.cap) then p.buy="Datum offen";return end
 p.eta=math.max(w.now+p.time*60,p.rankFinish or 0)
 p.buy="~"..stamp(p.eta,true)
end
function D.purchaseTip(tt,c,p)
 if p.unlock then D.pair(tt,"Rang "..c.rank.." frühestens (Prognose)",stamp(p.unlock)) end
 if p.eta then D.pair(tt,"Kauf bei Dauerspiel, ca.",p.eta==0 and "Jetzt" or stamp(p.eta)) end
 if p.stages and #p.stages>1 then
  for _,s in ipairs(p.stages) do
   D.pair(tt,"Ab "..stamp(s.start,true).." · Limit R"..s.cap,s.n.." BG für RP")
  end
 end
end
