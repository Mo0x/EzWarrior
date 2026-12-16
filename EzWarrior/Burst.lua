local _, EZ = ...

-- Remaining seconds are display estimates. Only a clear API response means ready.
local function remaining(s, gcd, now)
    if not s or not s.enabled then return end
    if s.duration == 0 then return 0 end
    if not s.duration or s.duration <= 0 or not s.start then return end
    if gcd and gcd.enabled and gcd.start == s.start and gcd.duration == s.duration then return 0 end
    local left = s.start + s.duration - now
    if left > 0 then return math.ceil(left) end
end

function EZ.burst(snapshot)
    local spells, items, now = snapshot.spells, snapshot.items, snapshot.time
    local result = {ready=0,total=0,cells={}}
    local function add(name, seconds, major, empty)
        local text = empty and "OUT" or (seconds == 0 and "UP" or tostring(seconds or "?"))
        result.cells[#result.cells+1] = {name=name,text=text}
        if major then
            result.total = result.total + 1
            if seconds == 0 then result.ready = result.ready + 1 end
        end
    end
    local function spell(name,id,major)
        local s = spells[id]
        if s and s.known ~= false then
            local seconds
            if s.known then seconds = remaining(s,snapshot.gcd,now) end
            add(name,seconds,major)
        end
    end
    spell("EU",1259813,true)
    spell("DW",12328,true)
    spell("Reck",1719,true)
    if items.pot then add("Pot",remaining(items.pot,nil,now),true,items.pot.count == 0) end
    for slot=13,14 do
        if items[slot] then add("T"..(slot-12),remaining(items[slot],nil,now),true) end
    end
    spell("BR",18499)
    spell("BT",23894)
    spell("WW",1680)
    result.full = result.total > 0 and result.ready == result.total
    if snapshot.max and snapshot.rage then result.space = snapshot.max - snapshot.rage end
    if snapshot.eurekaEnd and snapshot.eurekaEnd > now then
        result.active = math.ceil(snapshot.eurekaEnd-now)
    end
    return result
end
