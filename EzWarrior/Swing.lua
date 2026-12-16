local _, EZ = ...

-- Both hands are anchored exclusively by observed events, never by target changes.
function EZ.anchor(clocks, hand, duration, now)
    if hand ~= "MH" and hand ~= "OH" then return end
    if type(duration) ~= "number" or not (duration > 0 and duration < 60) then
        clocks[hand] = nil
        return
    end
    clocks[hand] = {duration=duration, finish=now+duration}
end

function EZ.remaining(clock, now)
    if clock and clock.finish > now then return clock.finish-now end
end

-- A new manual input needs lead time. An existing queue is a separate observation.
function EZ.hasTime(left, reactionMs, worldMs)
    return left ~= nil and left*1000 > reactionMs + (worldMs or 0)
end

-- One future white swing only. Outcome probabilities are unconditional per attempt.
-- Supply calibrated per-hand values. No fallback to paper-doll hit or crit.
function EZ.whiteRisk(rage, cap, need, outcomes)
    if not outcomes then return end
    local total, short, lost, mean = 0, 0, 0, 0
    for _, outcome in ipairs(outcomes) do
        local p, gain = outcome.p, outcome.gain
        if not p or not gain or p < 0 or p > 1 or gain < 0 then return end
        local kept = math.min(cap, rage+gain)
        total = total+p
        if kept < need then short = short+p end
        lost = lost+p*(rage+gain-kept)
        mean = mean+p*kept
    end
    if math.abs(total-1) < 0.000001 then
        return {shortfallChance=short, expectedLoss=lost, expectedKept=mean}
    end
end
