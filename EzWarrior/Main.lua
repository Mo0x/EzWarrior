local _, EZ = ...
local events = CreateFrame("Frame")
local render, pending, draw, frame
local state = {clocks={},queue="?",trace={}}
local function record(event, now)
    if not state.tracing then return end
    local log = state.trace
    if #log >= 120 then table.remove(log,1) end
    log[#log+1] = {time=now,event=event,queue=state.queue,rage=state.rage,
        mh=EZ.remaining(state.clocks.MH,now),oh=EZ.remaining(state.clocks.OH,now)}
end

local function display(snap)
    frame:SetShown(state.preview or state.unlocked or EzWarriorDB.ooc~=false or state.inCombat==true)
    local now=GetTime()
    if state.preview then
        -- A fresh display-only table. No references to persisted samples.
        snap={rage=68,max=105,stance="Berserker",time=now,items={pot={count=1,enabled=true,duration=0}},spells={}}
        for _,group in ipairs(EZ.groups) do
            for _,id in ipairs(group.ids) do
                local cd=id==12328 and 18 or 0
                snap.spells[id]={known=true,usable=id~=1310222,icon=EZ.texture(id),enabled=true,duration=cd,start=now}
            end
        end
        local demo={clocks={},queue="HS",reaction=350}
        EZ.anchor(demo.clocks,"MH",2.5,now-1)
        EZ.anchor(demo.clocks,"OH",1.7,now-.9)
        draw(demo,now)
    else draw(state,now) end
    render(EZ.model(snap),EZ.burst(snap),state)
end

local function refresh()
    pending = false
    local snap = EZ.snapshot(false,state.segment~=nil)
    local queue = EZ.queueState()
    local changed = queue ~= state.queue or snap.rage ~= state.rage or snap.stance ~= state.stance
    state.queue, state.rage, state.stance = queue, snap.rage, snap.stance
    if changed then record(snap.stance,GetTime()) end
    EZ.observe(state,snap)
    display(snap)
end

local elapsed = 0
local function animate(self, dt)
    elapsed = elapsed + dt
    if elapsed < 0.025 then return end
    elapsed = 0
    local now = GetTime()
    if not state.preview then draw(state,now) end
    if not EZ.remaining(state.clocks.MH,now) and not EZ.remaining(state.clocks.OH,now) then
        self:SetScript("OnUpdate",nil)
    end
end

events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, unit, kind, spellID)
    if event == "PLAYER_LOGIN" then
        local _, class = UnitClass("player")
        if class ~= "WARRIOR" then return end
        render, draw, frame = EZ.createHUD()
        EZ.installDiagnostics(state)
        state.inCombat=EZ.combat()
        state.layout=function()
            EZ.layout(frame,EzWarriorDB,state.unlocked==true)
            refresh()
        end
        state.setRecording=function(on)
            if on==state.recording then return end
            state.recording=on
            if on then
                pcall(self.RegisterEvent,self,"UNIT_COMBAT")
                local ok,v=pcall(self.RegisterEvent,self,"COMBAT_LOG_EVENT_UNFILTERED")
                state.logAvailable=ok and v~=false and EZ.hasOutcomes()
                if not state.logAvailable then pcall(self.UnregisterEvent,self,"COMBAT_LOG_EVENT_UNFILTERED") end
                if state.inCombat or EZ.combat() then EZ.begin(state,"midCombat") end
            else
                pcall(self.UnregisterEvent,self,"UNIT_COMBAT")
                EZ.finish(state,"stop")
                pcall(self.UnregisterEvent,self,"COMBAT_LOG_EVENT_UNFILTERED")
                state.logAvailable=false
            end
            refresh()
        end
        EZ.layout(frame,EzWarriorDB,false)
        state.latency = EZ.worldLatency()
        for _, name in ipairs({
            "PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","PLAYER_LOGOUT","PLAYER_TARGET_CHANGED",
            "PLAYER_ENTERING_WORLD", "UNIT_POWER_UPDATE", "UNIT_POWER_FREQUENT",
            "UNIT_MAXPOWER", "UNIT_AURA", "UPDATE_SHAPESHIFT_FORM", "SPELLS_CHANGED",
            "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE", "PLAYER_SWING",
            "PLAYER_LEAVE_COMBAT", "PLAYER_DEAD", "PLAYER_EQUIPMENT_CHANGED",
            "CURRENT_SPELL_CAST_CHANGED", "ACTIONBAR_UPDATE_STATE",
            "BAG_UPDATE_DELAYED", "BAG_UPDATE_COOLDOWN",
            "SPELL_UPDATE_COOLDOWN", "ACTIONBAR_UPDATE_COOLDOWN", "UNIT_SPELLCAST_SUCCEEDED",
        }) do
            if not pcall(self.RegisterEvent, self, name) then
                print("EzWarrior unsupported event", name)
            end
        end
        refresh()
        C_Timer.NewTicker(5, function() state.latency = EZ.worldLatency() end)
        C_Timer.NewTicker(0.5, function() if not pending then refresh() end end)
        return
    end
    if event:sub(1,5)=="UNIT_" and issecretvalue and issecretvalue(unit) then return end
    if event=="UNIT_COMBAT" then
        if state.segment and not state.segment.truncated then
            local row=EZ.unitResult(unit,kind,spellID)
            if row then EZ.capture(state,row) end
        end
        return
    elseif event=="COMBAT_LOG_EVENT_UNFILTERED" then
        if state.segment and not state.segment.truncated then
            local row=EZ.outcome()
            if row then EZ.capture(state,row) end
        end
        return
    elseif event=="PLAYER_REGEN_DISABLED" then
        state.inCombat=true
        EZ.begin(state,"combat")
        if state.segment then refresh() end
    elseif event=="PLAYER_REGEN_ENABLED" or event=="PLAYER_LOGOUT" then
        if state.segment then refresh() end
        EZ.finish(state,event)
        state.inCombat=false
        state.clocks={}
        if event=="PLAYER_LOGOUT" then return end
    elseif event=="PLAYER_ENTERING_WORLD" then
        EZ.finish(state,"world")
        state.inCombat=EZ.combat()
        if state.inCombat then EZ.begin(state,"world") end
    elseif event=="UNIT_SPELLCAST_SUCCEEDED" and unit=="player" then
        EZ.capture(state,{kind="cast",spell=EZ.safeID(spellID)})
    elseif event=="PLAYER_TARGET_CHANGED" then
        EZ.capture(state,{kind="target"})
    end
    if event == "PLAYER_SWING" then
        local hand, duration = EZ.swingEvent(unit,kind)
        if not hand then return end
        local now = GetTime()
        EZ.anchor(state.clocks,hand,duration,now)
        record(hand,now)
        if state.clocks[hand] then EZ.capture(state,{kind=hand,duration=duration}) end
        frame:SetScript("OnUpdate",animate)
    elseif event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_LEAVE_COMBAT"
        or event == "PLAYER_DEAD" or (event == "PLAYER_EQUIPMENT_CHANGED" and (unit==16 or unit==17)) then
        state.clocks = {}
        if not state.preview then draw(state,GetTime()) end
    elseif event:sub(1,5) == "UNIT_" and unit ~= "player" then return end
    if not pending then
        pending = true
        C_Timer.After(0,refresh)
    end
end)
