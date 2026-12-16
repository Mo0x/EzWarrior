local _, EZ = ...
-- Ordered by display group, not by cast priority. IDs are candidates until tested.
EZ.groups = {
    { label = "ROT", ids = {23894, 1680, 1310222} },
    { label = "OFF", ids = {12328, 1719, 1329555, 1259813} },
    { label = "UTIL", ids = {2687, 18499, 6554, 20617, 20589} },
}
EZ.probes = {11585, 20662, 11567, 25286, 20569, 11597, 2457, 71, 2458, 61304}

-- Only ordinary cooldowns in M1. Never guess readiness from a missing response.
function EZ.ready(spell, gcd)
    if not spell or not spell.known or not spell.icon or not spell.enabled then return false end
    if spell.duration == 0 then return true end
    if not spell.start or not gcd or not gcd.enabled or not gcd.duration or gcd.duration <= 0 then return false end
    return spell.start == gcd.start and spell.duration == gcd.duration
end

function EZ.model(snapshot)
    local view = {rage = snapshot.rage, max = snapshot.max, stance = snapshot.stance, rows = {}, slots = {}, usable = {}}
    for i, group in ipairs(EZ.groups) do
        local row = {}
        view.slots[i]={}
        for j, id in ipairs(group.ids) do
            local spell = snapshot.spells[id]
            if EZ.ready(spell,snapshot.gcd) then
                row[#row+1]=spell.icon
                view.slots[i][j]=spell.icon
                view.usable[id]=spell.usable
            end
        end
        view.rows[i] = row
    end
    return view
end

-- Inputs for future rules, never recommendations. Absent talent data is unknown.
function EZ.capabilities(state, mode)
    local spells, ranks = state.spells, state.talents.ranks
    local function learned(id)
        if spells[id] then return spells[id].known end
    end
    local queue
    if mode == "Mono" then
        if learned(25286) then queue = 25286 elseif learned(11567) then queue = 11567 end
    elseif mode == "Cleave" and learned(20569) then
        queue = 20569
    end
    local spear = learned(1310222)
    local inBattle
    if state.stance and state.stance~="?" then inBattle=state.stance=="Battle" end
    local improved,proc
    if ranks[20500] then improved=ranks[20500]>0 end
    if ranks[1323967] then proc=ranks[1323967]>0 and state.auras[1323969] end
    return {
        queue = queue, queueCost = queue and spells[queue].cost,
        spearingStrike = spear,
        spearInStance = spear and inBattle,
        improvedBerserkerRage = learned(18499) and improved,
        goreDrinker = proc,
        tacticalMasteryRank = ranks[12295],
    }
end
