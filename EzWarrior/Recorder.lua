local _,EZ=...
-- Each segment starts with a full sample. Later rows contain only changes.
function EZ.capture(s,row)
    local segment=s.segment
    if not segment then return end
    local rows=segment.rows
    if #rows>=600 then segment.truncated=true; return end
    row.t=math.floor((GetTime()-s.origin)*1000+.5)
    rows[#rows+1]=row
end

function EZ.finish(s,reason)
    if s.segment then
        s.segment.reason=reason
        s.segment.elapsed=GetTime()-s.origin
        s.segment,s.previous=nil,nil
    end
end

function EZ.begin(s,reason)
    if not s.recording or s.segment then return end
    local list=EzWarriorDB.sessions
    if #list>=8 then table.remove(list,1) end
    s.segment={start=reason,rows={},outcomes=s.logAvailable}
    s.origin,s.previous=GetTime(),{}
    list[#list+1]=s.segment
end

local function timer(c,origin)
    if not c or not c.enabled or not c.duration then return "?" end
    if c.duration==0 then return 0 end
    if c.start then return c.start+c.duration-origin end
    return "?"
end

function EZ.observe(s,v)
    if not s.segment or s.segment.truncated then return end
    local delta={}
    local function put(k,x)
        if x==nil then x="?" end
        if s.previous[k]~=x then delta[k],s.previous[k]=x,x end
    end
    put("rage",v.rage)
    put("powerRead",v.power.typed)
    put("powerSource",v.power.source)
    put("max",v.max)
    put("stance",v.stance)
    put("mode",EzWarriorDB.mode)
    put("queue",s.queue)
    put("gcd",timer(v.gcd,s.origin))
    local hp,max=EZ.target()
    put("hp",hp)
    put("hpMax",max)
    for id,c in pairs(v.spells) do
        if id~=61304 then
            put("cd"..id,c.known and timer(c,s.origin) or "?")
            put("learned"..id,c.known)
        end
    end
    for _,id in ipairs(EZ.auraIDs) do
        put("aura"..id,v.auras[id])
        local expiry=v.expires[id]
        put("end"..id,expiry and expiry>0 and expiry-s.origin or nil)
    end
    for _,key in ipairs({"pot",13,14}) do put("item"..key,timer(v.items[key],s.origin)) end
    if next(delta) then EZ.capture(s,{kind="sample",changes=delta}) end
end
