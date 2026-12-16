-- Offline comparisons only. Evaluate at a free GCD, after assigned maintenance.
-- Inputs and deliberate deviations are described in docs/CYCLE.md.
local function available(ability, rage)
    return ability and ability.known == true and ability.readyIn == 0
        and ability.legal == true and ability.cost and ability.cost <= rage
end

local function spearWindow(s, policy)
    local sp = s.spear
    if policy == "off" or s.executePhase ~= false or s.queued ~= false then return end
    if not sp or not sp.known or sp.readyIn ~= 0 or not sp.legalInBattle then return end
    local swap = s.stance == "Berserker"
    if swap and (policy ~= "dance" or not sp.canSwap) then return end
    if not swap and s.stance ~= "Battle" then return end
    if not (sp.retained and sp.cost and sp.returnIn and sp.lock and sp.buffer) then return end
    local loss = swap and math.max(0, s.rage - sp.retained) or 0
    local remaining = s.rage - loss - sp.cost
    if loss > 0 or remaining < 0 then return end
    if not (s.ww.readyIn and s.bt.readyIn and s.ww.cost and s.bt.cost) then return end
    if math.min(s.ww.readyIn, s.bt.readyIn) < math.max(sp.returnIn, sp.lock) + sp.buffer then return end
    -- Credit only a supplied minimum gain that lands before the return swap.
    remaining = remaining + (sp.guaranteedGain or 0)
    local reserve = s.ww.readyIn <= s.bt.readyIn and s.ww.cost or s.bt.cost
    if math.min(remaining, sp.retained) < reserve then return end
    return {gcd="Spearing Strike", stance=swap and "Battle" or nil, loss=loss}
end

return function(s, rules)
    local mono = s.mode == "Mono"
    assert(mono or s.mode == "Cleave")
    local out = {}
    if not s.rage or s.executePhase == nil then return out end
    local execute = s.executePhase and (mono or s.priorityTarget == true)
    local order = mono and rules.btFirst and {"execute","bt","ww"} or {"execute","ww","bt"}
    if not mono then order = {"ww","execute","bt"} end
    local spent = 0
    for _, key in ipairs(order) do
        if (key ~= "execute" or execute) and available(s[key],s.rage) then
            out.gcd, spent = key, s[key].cost
            break
        end
    end
    if not out.gcd and rules.spear then
        local plan = spearWindow(s, rules.spear)
        if plan then return plan end
    end

    local soon = s.bt.readyIn and s.ww.readyIn and math.min(s.bt.readyIn,s.ww.readyIn) <= 1.5
    if s.queued == "HS" and mono and s.rage < 35 and soon then
        out.swing = "review HS"
        return out
    end
    if s.queued ~= false or execute or not s.reserve then return out end
    local swing = mono and s.hs or s.cleave
    local threshold = mono and 65 or 60
    local enough = s.rage > threshold or (rules.earlyQueue and s.rage >= 40)
    if enough and available(swing,s.rage-spent) and s.rage-spent-swing.cost >= s.reserve then
        out.swing = mono and "HS" or "Cleave"
    end
    return out
end
