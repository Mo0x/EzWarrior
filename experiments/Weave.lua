-- Compare a short Battle window at a free GCD, after resolving higher priorities.
-- All times relative to now. No income except the post-hotfix landed spear.
return function(s)
    if s.executePhase ~= false or s.queued ~= false or not s.spearKnown
        or not s.spearReady or not s.inRange or not s.rage or not s.cap
        or not s.gcd or not s.returnIn or not s.buffer or not s.coreIn
        or not s.reserve or not s.maxRage then return end
    local swap = s.stance == "Berserker"
    if swap and (not s.canSwap or s.rage > 15 or s.rage > s.cap) then return end
    if not swap and s.stance ~= "Battle" then return end
    local function fits(n)
        return math.max(n*s.gcd, s.returnIn) + s.buffer <= s.coreIn
    end
    if not fits(1) then return end
    local gain = s.landed == true and 15 or 0
    local after = math.min(s.maxRage, s.rage + gain)
    local first, second = "Spear", nil
    if s.rendWorthwhile and s.rendMissing and s.rendCost and fits(2) then
        local rendFirst = s.rage >= s.rendCost
        local both = rendFirst and math.min(s.maxRage, s.rage-s.rendCost+gain)
            or after-s.rendCost
        if both >= 0 and math.min(s.cap,both) >= s.reserve then
            first, second = rendFirst and "Rend" or "Spear", rendFirst and "Spear" or "Rend"
            after = both
        end
    end
    return {first=first,second=second,back=math.min(s.cap,after),
        lost=math.max(0,after-s.cap),shortfall=math.max(0,s.reserve-math.min(s.cap,after))}
end
