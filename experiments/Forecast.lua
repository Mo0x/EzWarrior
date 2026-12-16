-- Offline only. Compare one main-hand replacement against keeping the white swing.
-- All times relative to the decision in ms. Stop paths at first unfunded action.
local function valid(n)
    return type(n)=="number" and n>=0 and n<math.huge
end
local function distribution(t)
    if type(t)~="table" then return false end
    local sum=0
    for _,v in ipairs(t) do
        if not valid(v.p) or not valid(v.gain) then return false end
        sum=sum+v.p
    end
    return math.abs(sum-1)<1e-9
end
local function validate(s)
    if not valid(s.max) or s.max==0 or not valid(s.rage) or s.rage>s.max
        or not valid(s.cost) or not valid(s.buffer) or not valid(s.limit) or s.limit>1
        or s.legal~=true or s.execute~=false or type(s.events)~="table"
        or (s.mode~="Mono" and s.mode~="Cleave") then return end
    local name=s.mode=="Mono" and "HS" or "Cleave"
    if s.queued~=false and s.queued~=name then return end
    local mh,last,core
    for _,e in ipairs(s.events) do
        if not valid(e.at) or (last and e.at<=last) then return end
        last=e.at
        if e.kind=="MH" or e.kind=="OH" or e.kind=="gain" then
            if not distribution(e.outcomes) then return end
            if e.queuedOutcomes and not distribution(e.queuedOutcomes) then return end
            if e.kind=="MH" and not mh then mh=e.at end
        elseif e.kind=="spend" then
            if not valid(e.cost) then return end
            if mh then core=true end
        elseif e.kind=="swap" then
            if not valid(e.cap) or e.cap>s.max then return end
        else return end
    end
    if core then return mh,name end
end
local function simulate(s,queued)
    local mass={[s.rage]=1}
    local result={risk=0,overflow=0,stanceLoss=0,queueFail=0,failures={}}
    for i,e in ipairs(s.events) do
        local nextMass={}
        local function add(r,p) nextMass[r]=(nextMass[r] or 0)+p end
        local replace=queued and e.kind=="MH"
        for rage,p in pairs(mass) do
            if replace or e.kind=="spend" then
                local cost=replace and s.cost or e.cost
                if rage>=cost then add(rage-cost,p)
                else
                    result.risk=result.risk+p
                    result.failures[i]=(result.failures[i] or 0)+p
                    if replace then result.queueFail=result.queueFail+p end
                end
            elseif e.kind=="swap" then
                local kept=math.min(rage,e.cap)
                result.stanceLoss=result.stanceLoss+p*(rage-kept)
                add(kept,p)
            else
                for _,v in ipairs(queued and e.queuedOutcomes or e.outcomes) do
                    local raw=rage+v.gain
                    local kept=math.min(raw,s.max)
                    result.overflow=result.overflow+p*v.p*(raw-kept)
                    add(kept,p*v.p)
                end
            end
        end
        if replace then queued=false end
        mass=nextMass
    end
    result.remaining=mass
    return result
end
return function(s)
    local mh,name=validate(s)
    if not mh then return end
    local white,queue=simulate(s,false),simulate(s,true)
    local out={white=white,queue=queue}
    if mh<=s.buffer then out.action="late"
    elseif s.queued then
        out.action=queue.risk>s.limit+1e-9 and queue.risk>white.risk+1e-9 and "review" or "keep"
    elseif s.rage>=s.cost and queue.risk<=s.limit+1e-9 then out.action=name
    else out.action="pool" end
    return out
end
