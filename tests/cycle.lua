return function(eq)
    local decide = dofile("experiments/Fury.lua")
    local function skill(cost)
        return {known=true, readyIn=0, legal=true, cost=cost}
    end
    for _, build in pairs(dofile("tests/builds.lua")) do
        for _, mode in ipairs({"Mono","Cleave"}) do
            local mono = mode == "Mono"
            local s = {mode=mode, rage=80, queued=false, reserve=30, stance="Berserker",
                executePhase=false, priorityTarget=true, bt=skill(30), ww=skill(25),
                execute=skill(15), hs=skill(12), cleave=skill(20)}
            local function pick(opts) return decide(s,opts or {}) end
            eq(pick().gcd,"ww","WW tie")
            eq(pick({btFirst=true}).gcd,mono and "bt" or "ww","alternate tie")
            s.executePhase=true
            eq(pick().gcd,mono and "execute" or "ww","execute order")
            eq(pick().swing,nil,"protect Execute")
            s.ww.readyIn=3
            s.priorityTarget=false
            eq(pick().gcd,mono and "execute" or "bt","priority target")
            s.executePhase=false
            s.rage=66
            eq(pick().swing,nil,"protect core after BT")
            s.bt.readyIn=2
            s.rage=mono and 65 or 60
            eq(pick().swing,nil,"strict threshold")
            s.rage=s.rage+1
            eq(pick().swing,mono and "HS" or "Cleave","above threshold")
            s.rage,s.reserve=40,20
            eq(pick({earlyQueue=true}).swing,mono and "HS" or "Cleave","early exact")
            s.rage=39
            eq(pick({earlyQueue=true}).swing,nil,"early below")
            s.queued,s.rage,s.bt.readyIn="HS",34,1.5
            eq(pick().swing,mono and "review HS" or nil,"review boundary")
            s.rage=35
            eq(pick().swing,nil,"no review")
            s.queued,s.rage,s.bt.readyIn=false,25,3
            s.spear={known=build.spear,readyIn=0,legalInBattle=true,canSwap=true,
                retained=25,cost=0,lock=1.5,returnIn=1,buffer=0.1}
            local dance={spear="dance"}
            eq(pick({spear="battle"}).gcd,nil,"no dedicated swap")
            eq(pick(dance).stance,build.spear and "Battle" or nil,"dance")
            s.rage=26
            eq(pick(dance).gcd,nil,"loss veto")
            s.rage=25
            s.stance="Battle"
            s.ww.legal=false
            eq(pick({spear="battle"}).gcd,build.spear and "Spearing Strike" or nil,"opportunistic")
            s.spear.cost=15
            eq(pick(dance).gcd,nil,"reserve veto")
            s.spear.guaranteedGain=15
            eq(pick(dance).gcd,build.spear and "Spearing Strike" or nil,"gain scenario")
            s.rage=14
            eq(pick(dance).gcd,nil,"must pay before gain")
            s.rage,s.spear.guaranteedGain=25,nil
            s.spear.cost=nil
            eq(pick(dance).gcd,nil,"unknown cost")
            s.spear.cost=0
            s.ww.readyIn=1.59
            eq(pick(dance).gcd,nil,"timing veto")
            s.ww.readyIn=1.6
            eq(pick(dance).gcd,build.spear and "Spearing Strike" or nil,"safe edge")
        end
    end
end
