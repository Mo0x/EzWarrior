return function(eq)
    local plan = dofile("experiments/Weave.lua")
    local s = {executePhase=false,queued=false,spearKnown=true,spearReady=true,inRange=true,
        rage=15,cap=25,maxRage=105,gcd=1.5,returnIn=1,buffer=0.1,coreIn=3.1,reserve=20,
        stance="Berserker",canSwap=true,landed=true,rendWorthwhile=true,rendMissing=true,rendCost=10}
    eq(plan(s).first,"Rend","two slots")
    eq(plan(s).second,"Spear","generate after spend")
    eq(plan(s).back,20,"net five")
    s.reserve=25
    eq(plan(s).first,"Spear","protect WW")
    eq(plan(s).lost,5,"return cap")
    s.rage=16
    eq(plan(s),nil,"dedicated entry limit")
    s.stance="Battle"
    eq(plan(s).back,25,"no entry needed")
    s.rage,s.reserve=5,10
    eq(plan(s).first,"Spear","cannot afford Rend yet")
    eq(plan(s).second,"Rend","spend after gain")
    s.coreIn=3.09
    eq(plan(s).second,nil,"one slot")
    s.landed=nil
    eq(plan(s).shortfall,5,"unconfirmed income")
    s.coreIn=1.59
    eq(plan(s),nil,"no slot")
    s.coreIn,s.spearKnown=4,false
    eq(plan(s),nil,"missing talent")
end
