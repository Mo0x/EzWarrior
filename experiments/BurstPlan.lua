-- Offline only. All times are seconds from now, including the proposed hold.
local function plan(kill, cooldown, duration, ready, hold)
    if not (kill and cooldown and duration and ready and hold) then return end
    if kill < 0 or cooldown <= 0 or duration <= 0 or duration > cooldown
        or ready < 0 or hold < 0 then return end
    local function schedule(first)
        local span = math.max(0,kill-first)
        local uses = math.ceil(span/cooldown)
        local tail = uses > 0 and math.min(duration,span-(uses-1)*cooldown) or 0
        local full = uses
        if tail < duration then full = math.max(0,uses-1) end
        return {uses=uses,full=full,uptime=full*duration+(tail<duration and tail or 0)}
    end
    local early = schedule(ready)
    local delayed = schedule(math.max(ready,hold))
    local latest
    if early.full > 0 then latest = kill-duration-(early.full-1)*cooldown end
    return {early=early,delayed=delayed,latestFullStart=latest,
        lostUses=early.uses-delayed.uses,lostSeconds=early.uptime-delayed.uptime}
end
return plan
