return function(eq, EZ, frames, flush)
    local f, parent, mh, oh = frames[1], frames[2], frames[4], frames[5]
    local now = 100
    function GetTime() return now end
    eq(EZ.hasTime(.1,350,40),false,"too late for new press")
    eq(EZ.hasTime(.39,350,40),false,"exact boundary")
    eq(EZ.hasTime(.391,350,40),true,"time left")
    eq(EZ.hasTime(nil,350,40),false,"unknown")
    eq(EZ.queueState(),"?","no queue reader")
    C_Spell.IsCurrentSpell=function(id) return id==11567 end
    eq(EZ.queueState(),"HS","queued HS")
    local log = print
    print=function() end
    SlashCmdList.EZWARRIOR("reaction 420")
    SlashCmdList.EZWARRIOR("trace on")
    eq(EzWarriorDB.reaction,420,"persist lead")
    f:handle("PLAYER_SWING",3,0)
    f:handle("PLAYER_SWING",2,1)
    flush()
    now=101
    parent:handle(.03)
    eq(mh.value,2/3,"MH independent")
    eq(oh.value,.5,"OH independent")
    f:handle("PLAYER_SWING",4,2)
    now=102.9
    parent:handle(.03)
    eq(oh.shown,false,"expired OH")
    eq(mh.shown,true,"live MH")
    now=103
    parent:handle(.03)
    eq(mh.shown,false,"no synthetic swings")
    for i=1,130 do f:handle("PLAYER_SWING",2,1) end
    eq(#EzWarriorDB.trace,120,"trace cap")
    SlashCmdList.EZWARRIOR("trace off")
    print=log
    f:handle("PLAYER_EQUIPMENT_CHANGED",17)
    eq(oh.shown,false,"equipment reset")
    local dist = {{p=.25,gain=0},{p=.5,gain=5},{p=.25,gain=10}}
    local risk = EZ.whiteRisk(20,25,25,dist)
    eq(risk.shortfallChance,.25,"miss risk")
    eq(risk.expectedLoss,1.25,"crit overflow")
    eq(risk.expectedKept,23.75,"cap before averaging")
    local safer = EZ.whiteRisk(20,25,25,{{p=.1,gain=0},{p=.65,gain=5},{p=.25,gain=10}})
    eq(safer.shortfallChance,.1,"higher hit chance")
    eq(safer.expectedLoss,1.25,"unchanged crit overflow")
    eq(EZ.whiteRisk(20,25,25,{{p=.5,gain=5}}),nil,"incomplete distribution")
    eq(EZ.whiteRisk(20,25,25,nil),nil,"unknown chances")
end
