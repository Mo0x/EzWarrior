local _, EZ = ...
local S, B, A = C_Spell or {}, C_SpellBook or {}, C_UnitAuras or {}
local rageType = Enum and Enum.PowerType and Enum.PowerType.Rage or 1
local function read(fn, ...)
    if not fn then return nil end
    local ok, a, b, c, d = pcall(fn, ...)
    if ok then return a, b, c, d end
    return nil
end

local function known(id)
    for _, fn in ipairs({B.IsSpellKnownOrInSpellBook or false, B.IsSpellKnown or false,
                          IsPlayerSpell or false, IsSpellKnown or false}) do
        local value = read(fn, id)
        if value ~= nil then return value end
    end
end

local function cooldown(id)
    local info = read(S.GetSpellCooldown, id)
    local start, duration, enabled
    if info then
        start, duration, enabled = info.startTime, info.duration, info.isEnabled
    else
        start, duration, enabled = read(GetSpellCooldown, id)
    end
    return {start = start, duration = duration, enabled = enabled == true or enabled == 1,
            rawEnabled = enabled}
end

local function spell(id, detail)
    local s = cooldown(id)
    s.known = known(id)
    s.icon = read(S.GetSpellTexture, id) or read(GetSpellTexture, id)
    if detail then
        s.name = read(S.GetSpellName, id) or read(GetSpellInfo, id)
        s.usable, s.lowPower = read(S.IsSpellUsable or IsUsableSpell, id)
        local costs = read(S.GetSpellPowerCost or GetSpellPowerCost, id)
        for _, cost in ipairs(costs or {}) do
            if cost.type == rageType then s.cost = cost.cost end
        end
    end
    return s
end

local stances = {[2457]="Battle", [71]="Defensive", [2458]="Berserker"}
local function stance()
    for id, label in pairs(stances) do
        if read(A.GetPlayerAuraBySpellID, id) then return label end
    end
    local index = read(GetShapeshiftForm)
    if index and index > 0 then
        local _, _, _, id = read(GetShapeshiftFormInfo, index)
        return stances[id] or ("Form " .. index)
    end
    return "?"
end

function EZ.snapshot(detail)
    local state = {
        rage = read(UnitPower, "player", rageType),
        max = read(UnitPowerMax, "player", rageType),
        stance = stance(), gcd = cooldown(61304), spells = {},
    }
    for _, group in ipairs(EZ.groups) do
        for _, id in ipairs(group.ids) do state.spells[id] = spell(id, detail) end
    end
    if detail then
        state.talents = read(EZ.readTalents) or {source="error", ranks={}}
        local version, build, _, toc = GetBuildInfo()
        local _, race = UnitRace("player")
        state.client = {version=version, build=build, toc=toc, project=WOW_PROJECT_ID,
                        locale=GetLocale(), race=race, level=UnitLevel("player"), lua=_VERSION}
        state.form = read(GetShapeshiftForm)
        state.rawRage = read(UnitPower, "player", rageType, true)
        state.rawMax = read(UnitPowerMax, "player", rageType, true)
        state.time = GetTime()
        state.auras = {}
        for _, id in ipairs({1259813, 1282733, 1329555, 1323969}) do
            if A.GetPlayerAuraBySpellID then
                state.auras[id] = read(A.GetPlayerAuraBySpellID, id) ~= nil
            end
        end
        for _, id in ipairs(EZ.probes) do state.spells[id] = spell(id, true) end
        state.modes = {Mono=EZ.capabilities(state, "Mono"), Cleave=EZ.capabilities(state, "Cleave")}
    end
    return state
end
