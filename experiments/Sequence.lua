-- Offline adapter. Never combine a forecast with a different assumed GCD.
local fury=dofile("experiments/Fury.lua")
local forecast=dofile("experiments/Forecast.lua")
return function(s,rules,window)
    local choice=fury(s,rules)
    local out={gcd=choice.gcd,stance=choice.stance,swing=nil}
    if not choice.stance and s.stance and s.stance~="?" and s.executePhase~=nil and s.rage then
        out.stance="stay"
    end
    if not window or window.gcd~=choice.gcd or choice.stance or choice.gcd=="Spearing Strike" then return out end
    local a=s.mode=="Mono" and s.hs or s.cleave
    if not a or not a.known or a.readyIn~=0 or type(window.events)~="table" then return out end
    local first=window.events[1]
    if choice.gcd and (not first or first.kind~="spend" or first.at~=0
        or first.cost~=s[choice.gcd].cost) then return out end
    out.risk=forecast{mode=s.mode,rage=s.rage,max=s.max,cost=a.cost,queued=s.queued,
        legal=a.legal,execute=s.executePhase,limit=window.limit,buffer=window.buffer,events=window.events}
    if out.risk then out.swing=out.risk.action end
    return out
end
