-- Synthetic stress grid. Each row is a decision, not a sampled fight.
local forecast=dofile("experiments/Forecast.lua")
local function outcomes(gain,avoid)
    return {{p=avoid,gain=0},{p=.2,gain=gain*.75},{p=.6-avoid,gain=gain},{p=.2,gain=gain*2}}
end
local policies={"40","65","forecast"}
local stats={}
for _,name in ipairs(policies) do stats[name]={n=0,risk=0,extra=0,overflow=0} end
local total=0
local function trial(rage,avoid,oh,nextCost,follow,mh)
    local events={{kind="MH",at=mh,outcomes=outcomes(12,avoid)},
        {kind="OH",at=oh,outcomes=outcomes(6,avoid)},
        {kind="spend",at=1500,cost=nextCost}}
    if follow then
        events[#events+1]={kind="OH",at=oh+1800,outcomes=outcomes(6,avoid)}
        events[#events+1]={kind="spend",at=3000,cost=55-nextCost}
    end
    local horizon=follow and 3000 or 1500
    for i=#events,1,-1 do if events[i].at>horizon then table.remove(events,i) end end
    table.sort(events,function(a,b) return a.at<b.at end)
    local r=assert(forecast{rage=rage,max=105,cost=15,mode="Mono",queued=false,legal=true,
        execute=false,limit=.05,buffer=390,events=events})
    total=total+1
    local take={["40"]=rage>=40,["65"]=rage>65,forecast=r.action=="HS"}
    for _,name in ipairs(policies) do
        local t=stats[name]
        local branch=take[name] and r.queue or r.white
        if take[name] then t.n=t.n+1 end
        t.risk=t.risk+branch.risk
        t.extra=t.extra+branch.risk-r.white.risk
        t.overflow=t.overflow+branch.overflow
    end
end
for rage=30,105 do
    for _,avoid in ipairs({.10,.25}) do
        for _,oh in ipairs({300,900,1700}) do
            for _,cost in ipairs({25,30}) do
                for _,follow in ipairs({false,true}) do
                    for _,mh in ipairs({500,1100}) do trial(rage,avoid,oh,cost,follow,mh) end
                end
            end
        end
    end
end
print("Synthetic cases",total)
for _,name in ipairs(policies) do
    local t=stats[name]
    print(string.format("%s: %d queues, %.3f%% failure, %+.3f pp vs white, %.3f overflow/case",
        name,t.n,100*t.risk/total,100*t.extra/total,t.overflow/total))
end
