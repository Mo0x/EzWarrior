return function(eq,EZ,frames,flush,loadModule)
    local fixture=dofile("tests/build71427.lua")
    eq(EZ.model(fixture).rage,nil,"absent current")
    eq(EZ.model(fixture).max,105,"known cap")
    eq(EZ.model(fixture).slots[1][3],nil,"unlearned despite usable")
    eq(EZ.capabilities(fixture,"Mono").queue,11567,"observed rank")
    eq(EZ.capabilities(fixture,"Mono").queueCost,15,"observed cost")
    eq(EZ.capabilities(fixture,"Cleave").queueCost,20,"cleave cost")
    local token={}
    function issecretvalue(v) return v==token end
    function UnitPowerType() return 1 end
    function UnitPowerMax(_,_,raw) return raw and 1050 or 105 end
    function UnitPower() return nil end
    local v=EZ.snapshot(true)
    eq(v.rage,nil,"nil preserved")
    eq(v.power.typed,"nil","reason")
    eq(v.power.ratio,10,"observed scale")
    function UnitPower(_,id,raw)
        if raw then return 427 end
        if id==nil then return 42 end
        error("no typed response")
    end
    v=EZ.snapshot(true)
    eq(v.power.typed,"error","protected call")
    eq(v.rage,42,"verified primary")
    eq(v.power.agrees,true,"fractional raw")
    function UnitPower(_,_,raw) if raw==false then return 0 end end
    eq(EZ.snapshot().rage,0,"explicit zero")
    function UnitPower() return token end
    v=EZ.snapshot(true)
    eq(v.rage,nil,"restricted")
    eq(v.power.typed,"restricted","restriction reason")
    function UnitPower() return 0,token end
    eq(EZ.snapshot().rage,0,"ignore additional returns")
    C_UnitAuras={GetPlayerAuraBySpellID=function(id)
        if id==2457 then return {} end
        if id==1259813 then return token end
    end}
    loadModule("API.lua")
    v=EZ.snapshot(true)
    eq(v.stance,"Berserker","form before stale aura")
    eq(v.conflict,true,"stance conflict")
    eq(v.auras[1259813],nil,"restricted aura")
    local old=C_Spell.GetSpellCooldown
    C_Spell.GetSpellCooldown=function(id)
        if id==61304 then return {startTime=99,duration=1.5,isEnabled=true} end
        if id==1680 then return {startTime=token,duration=0,isEnabled=true} end
        return old(id)
    end
    v=EZ.snapshot(true)
    eq(v.gcd.duration,1.5,"unlearned GCD independent")
    eq(EZ.ready(v.spells[1680]),false,"restricted timer")
    C_Spell.GetSpellCooldown=old
    local log=print
    print=function() end
    local cmd=SlashCmdList.EZWARRIOR
    local db=EzWarriorDB
    local f,hud=frames[1],frames[2]
    cmd("help")
    cmd("unlock")
    eq(hud.mouse,true,"drag enabled")
    cmd("scale 1.2")
    eq(db.scale,1.2,"scale")
    cmd("scale 9")
    eq(db.scale,1.2,"bounds")
    hud.scripts.OnDragStop(hud)
    eq(db.x,10,"drag offset")
    eq(db.y,220,"drag height")
    cmd("resetpos")
    eq(db.scale,nil,"reset scale")
    eq(db.x,nil,"reset x")
    cmd("lock")
    eq(hud.mouse,false,"click through")
    cmd("ooc off")
    eq(hud.shown,false,"out of combat")
    cmd("cleave")
    eq(db.mode,"Cleave","manual")
    cmd("utility on")
    cmd("preview on")
    eq(hud.shown,true,"preview overrides hidden")
    eq(frames[3].value,68,"preview bar")
    cmd("diag preview")
    eq(db.samples[#db.samples].rage,0,"real diag during preview")
    function UnitGUID() return "source" end
    function UnitHealth() return token end
    function UnitHealthMax() return 100 end
    function CombatLogGetCurrentEventInfo()
        return 0,"SWING_DAMAGE",false,"source","private",0,0,"dest","name",0,0,20,0,1,0,0,0,true
    end
    cmd("record on")
    cmd("record status")
    eq(#db.sessions,0,"wait for combat")
    f:handle("PLAYER_REGEN_DISABLED")
    flush()
    local rows=db.sessions[1].rows
    eq(rows[1].changes.rage,0,"real recording in preview")
    eq(rows[1].changes.hp,"?","restricted health")
    eq(rows[1].changes.hpMax,100,"readable max")
    f:handle("COMBAT_LOG_EVENT_UNFILTERED")
    eq(rows[2].result,"crit","observed crit")
    eq(rows[2].source,nil,"no source")
    function CombatLogGetCurrentEventInfo()
        return 0,"SPELL_MISSED",false,"source","private",0,0,"dest","name",0,0,11567,"name",1,"DODGE"
    end
    f:handle("COMBAT_LOG_EVENT_UNFILTERED")
    eq(rows[3].result,"DODGE","observed dodge")
    eq(rows[3].spell,11567,"spell ID")
    function CombatLogGetCurrentEventInfo() error("restricted") end
    f:handle("COMBAT_LOG_EVENT_UNFILTERED")
    eq(#rows,3,"denied")
    f:handle("UNIT_COMBAT","target","MISS","")
    eq(rows[4].recipient,"target","unattributed")
    f:handle("PLAYER_SWING",2,0)
    eq(rows[5].kind,"MH","swing")
    eq(rows[5].result,nil,"no invented result")
    f:handle("UNIT_SPELLCAST_SUCCEEDED","player","private",1680)
    eq(rows[6].spell,1680,"cast")
    cmd("preview off")
    eq(frames[3].value,0,"live again")
    for i=1,610 do f:handle("PLAYER_TARGET_CHANGED") end
    eq(#rows,600,"record cap")
    eq(db.sessions[1].truncated,true,"truncation")
    for i=1,9 do
        f:handle("PLAYER_REGEN_ENABLED")
        f:handle("PLAYER_REGEN_DISABLED")
        flush()
    end
    eq(#db.sessions,8,"segment cap")
    cmd("record off")
    eq(db.sessions[8].reason,"stop","stopped")
    cmd("mono")
    print=log
end
