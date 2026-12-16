local _, EZ = ...
local events = CreateFrame("Frame")
local render, pending
local function refresh()
    pending = false
    render(EZ.model(EZ.snapshot(false)))
end

events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, unit)
    if event == "PLAYER_LOGIN" then
        local _, class = UnitClass("player")
        if class ~= "WARRIOR" then return end
        render = EZ.createHUD()
        EZ.installDiagnostics()
        for _, name in ipairs({
            "PLAYER_ENTERING_WORLD", "UNIT_POWER_UPDATE", "UNIT_POWER_FREQUENT",
            "UNIT_MAXPOWER", "UNIT_AURA", "UPDATE_SHAPESHIFT_FORM", "SPELLS_CHANGED", "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE",
            "SPELL_UPDATE_COOLDOWN", "ACTIONBAR_UPDATE_COOLDOWN", "UNIT_SPELLCAST_SUCCEEDED",
        }) do
            if not pcall(self.RegisterEvent, self, name) then
                print("EzWarrior unsupported event", name)
            end
        end
        refresh()
        -- Recover even if the client emits no cooldown-expiry notification.
        C_Timer.NewTicker(0.5, function() if not pending then refresh() end end)
        return
    end
    if event:sub(1,5) == "UNIT_" and unit ~= "player" then return end
    if not pending then
        pending = true
        C_Timer.After(0, refresh)
    end
end)
