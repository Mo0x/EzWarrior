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

local function refresh()
    pending = false
    local snap = EZ.snapshot(false)
    local queue = EZ.queueState()
    local changed = queue ~= state.queue or snap.rage ~= state.rage or snap.stance ~= state.stance
    state.queue, state.rage, state.stance = queue, snap.rage, snap.stance
    if changed then record(snap.stance,GetTime()) end
    render(EZ.model(snap), EZ.burst(snap))
end

local elapsed = 0
local function animate(self, dt)
    elapsed = elapsed + dt
    if elapsed < 0.025 then return end
    elapsed = 0
    local now = GetTime()
    draw(state,now)
    if not EZ.remaining(state.clocks.MH,now) and not EZ.remaining(state.clocks.OH,now) then
        self:SetScript("OnUpdate",nil)
    end
end

events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, unit, kind)
    if event == "PLAYER_LOGIN" then
        local _, class = UnitClass("player")
        if class ~= "WARRIOR" then return end
        render, draw, frame = EZ.createHUD()
        EZ.installDiagnostics(state)
        state.latency = EZ.worldLatency()
        for _, name in ipairs({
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
    if event == "PLAYER_SWING" then
        local hand, duration = EZ.swingEvent(unit,kind)
        if not hand then return end
        local now = GetTime()
        EZ.anchor(state.clocks,hand,duration,now)
        record(hand,now)
        frame:SetScript("OnUpdate",animate)
    elseif event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_LEAVE_COMBAT"
        or event == "PLAYER_DEAD" or (event == "PLAYER_EQUIPMENT_CHANGED" and (unit==16 or unit==17)) then
        state.clocks = {}
        draw(state,GetTime())
    elseif event:sub(1,5) == "UNIT_" and unit ~= "player" then return end
    if not pending then
        pending = true
        C_Timer.After(0,refresh)
    end
end)
