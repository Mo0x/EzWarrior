return function(eq)
    local forecast=dofile("experiments/Forecast.lua")
    local sequence=dofile("experiments/Sequence.lua")
    local function fixed(n) return {{p=1,gain=n}} end
    local function scenario()
        return {rage=43,max=105,cost=15,mode="Mono",queued=false,legal=true,
            execute=false,limit=.05,buffer=390,events={
                {kind="MH",at=500,outcomes=fixed(10)},
                {kind="OH",at=800,outcomes={{p=.25,gain=0},{p=.75,gain=6}}},
                {kind="spend",at=1500,cost=30}}}
    end
    local function skill(cost) return {known=true,legal=true,cost=cost,readyIn=0} end
    for split,build in pairs(dofile("tests/builds.lua")) do
        for _,mode in ipairs({"Mono","Cleave"}) do
            local s=scenario()
            s.mode=mode
            s.cost=mode=="Mono" and 15 or 20
            s.rage=28+s.cost
            local label=split.." "..mode
            local r=forecast(s)
            eq(r.white.risk,0,label.." white safe")
            eq(r.queue.risk,.25,label.." miss")
            eq(r.action,"pool",label.." unsafe")
            eq(r.queue.remaining[4],.75,label.." successful mass")
            s.rage=s.rage+2
            eq(forecast(s).action,mode=="Mono" and "HS" or "Cleave",label.." exact cost")
            s.legal=false
            eq(forecast(s),nil,label.." unavailable")
            local combat={rage=75,max=105,queued=false,executePhase=false,mode=mode,stance="Berserker",
                bt=skill(30),ww=skill(25),spear={known=build.spear},hs=skill(15),cleave=skill(20)}
            table.insert(s.events,1,{kind="spend",cost=25,at=0})
            s.gcd="ww"
            local out=sequence(combat,{},s)
            eq(out.gcd,"ww",label.." gcd")
            eq(out.stance,"stay",label.." stance")
            eq(out.swing,mode=="Mono" and "HS" or "Cleave",label.." swing")
            s.events[1].cost=0
            eq(sequence(combat,{},s).swing,nil,label.." mismatched cost")
        end
    end
    local s=scenario()
    s.limit=.25
    eq(forecast(s).action,"HS","inclusive tolerance")
    s.limit=.05
    s.queued="HS"
    eq(forecast(s).action,"review","existing queue raises risk")
    s.events[1].at=390
    eq(forecast(s).action,"late","no last moment review")
    s.events[1].at=100
    s.queued=false
    eq(forecast(s).action,"late","no last moment queue")
    s=scenario()
    s.rage=55
    eq(forecast(s).action,"HS","one core")
    s.events[4]={kind="spend",at=3000,cost=25}
    eq(forecast(s).action,"pool","two cores")
    s.events[2].outcomes={{p=.5,gain=6},{p=.5,gain=18}}
    eq(forecast(s).queue.failures[4],.5,"crit saves second")
    s.events[5]={kind="MH",at=3100,outcomes=fixed(10)}
    eq(forecast(s).queue.remaining[13],.5,"only first MH replaced")
    s=scenario()
    s.events[1],s.events[2]=s.events[2],s.events[1]
    s.events[1].at=200
    s.events[1].queuedOutcomes=fixed(2)
    eq(forecast(s).queue.risk,0,"optional pre-MH distribution")
    s.events[1].at=500
    eq(forecast(s),nil,"ambiguous ordering")
    s=scenario()
    s.rage=100
    s.events[2].outcomes=fixed(0)
    eq(forecast(s).white.overflow,5,"cap on hit")
    eq(forecast(s).queue.overflow,0,"avoided overflow")
    table.insert(s.events,3,{kind="swap",at=900,cap=25})
    table.insert(s.events,4,{kind="gain",at=1000,outcomes=fixed(15)})
    table.insert(s.events,5,{kind="swap",at=1100,cap=25})
    eq(forecast(s).queue.stanceLoss,75,"two swaps")
    eq(forecast(s).queue.risk,1,"return short")
    s=scenario()
    table.insert(s.events,1,{kind="spend",at=10,cost=30})
    eq(forecast(s).queue.queueFail,1,"immediate GCD consumes reserve")
    s.events[2].outcomes={{p=.8,gain=10}}
    eq(forecast(s),nil,"incomplete table")
    s=scenario()
    s.execute=true
    eq(forecast(s),nil,"no Execute assumption")
    s=scenario()
    s.queued=nil
    eq(forecast(s),nil,"unknown queue")
    s=scenario()
    s.events[3]=nil
    eq(forecast(s),nil,"no protected spend")
end
