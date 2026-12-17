local _,D=...
-- WoWSims Forever 1.0.71. Only replace the tested baseline; later full runs win.
local previous={278488,278475,280956,278539,278935,279494,278496,278308,278414,280953,278311,278921,22321,278304,278217,0,272432}
local profile=D.nightSpecs[26]
if profile and not profile.legacy and profile.best==D.metaCodes[2] and
   math.abs(profile.value-1091.51707)<.01 and D.same(profile.goal,previous) then
 local updated={}
 for key,value in pairs(profile) do updated[key]=value end
 updated.goal={unpack(previous)}
 updated.goal[14]=260205
 updated.best=D.metaCodes[6]
 updated.value=1119.76
 updated.single=true
 updated.talents=866
 D.nightSpecs[26]=updated
end

function D.singleBuild(key)
 local s=D.singleSnapshot
 if not s or not key or not D.gearSets or D.gearSets[1] and D.gearSets[1].hasUnknown then return end
 if D.skillKey and D.skillKey~="" and D.skillKey~="165:252,393:300" then return end
 local code,gear=key:match("^1;1;([%d%-]+);(.+)$")
 if gear==s.gear then return s.builds[code] end
end
function D.singleAdvice()
 if not D.singleBuild(D.adviceKey) then return end
 local builds=D.singleSnapshot.builds
 return {single=true,count=866,ranked={builds[D.guardBuild],builds[D.metaCodes[6]]}}
end

-- Match the character's local export, including all enchants. The profile
-- picker changes the preview build but must never change the equipment key.
function D.manaSample(mode)
 local data=D.manaSnapshot
 local key=D.simKey(1)
 if not data or not key or not D.gearSets[1] or D.gearSets[1].hasUnknown then return end
 if D.skillKey and D.skillKey~="" and D.skillKey~=data.skills then return end
 local m,gear=key:match("^1;(%d);[%d%-]+;(.+)$")
 if tonumber(m)==mode and gear==data.gear then return data.modes[mode] end
end

function D.manaSwap(code,id)
 local sample=D.manaSample(D.db.mode)
 local swaps=sample and sample.swaps[code]
 return swaps and swaps[id]
end
