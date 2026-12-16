local _, EZ = ...
local S, B, A = C_Spell or {}, C_SpellBook or {}, C_UnitAuras or {}
local rageType = Enum and Enum.PowerType and Enum.PowerType.Rage or 1
local function readable(v)
    if issecretvalue and issecretvalue(v) then return false end
    if type(v)=="table" and issecrettable and issecrettable(v) then return false end
    return true
end

local function read(fn, ...)
    if not fn then return nil end
    local ok, a, b, c, d = pcall(fn, ...)
    if ok and readable(a) and readable(b) and readable(c) and readable(d) then return a, b, c, d end
    return nil
end

local function known(id)
    for _, fn in ipairs({B.IsSpellKnownOrInSpellBook or false, B.IsSpellKnown or false,
                          IsPlayerSpell or false, IsSpellKnown or false}) do
        local value = read(fn, id)
        if value==true or value==1 then return true end
        if value==false or value==0 then return false end
    end
end

local function flag(v)
    if v==true or v==1 then return true end
    if v==false or v==0 then return false end
end

local function queryCooldown(id)
    local info = read(S.GetSpellCooldown, id)
    local start, duration, enabled
    if info then
        start, duration, enabled = info.startTime, info.duration, info.isEnabled
    else
        start, duration, enabled = read(GetSpellCooldown, id)
    end
    if not readable(start) or not readable(duration) or not readable(enabled) then return {} end
    if type(start)~="number" then start=nil end
    if type(duration)~="number" then duration=nil end
    return {start = start, duration = duration, enabled = flag(enabled),
            rawEnabled = enabled}
end

local function cooldown(id)
    local ok,result=pcall(queryCooldown,id)
    if ok then return result end
    return {}
end

local function spell(id, detail)
    local s = cooldown(id)
    s.known = known(id)
    s.icon = read(S.GetSpellTexture, id) or read(GetSpellTexture, id)
    s.usable,s.lowPower=read(S.IsSpellUsable or IsUsableSpell,id)
    s.usable=flag(s.usable)
    if detail then
        s.name = read(S.GetSpellName, id) or read(GetSpellInfo, id)
        local costs = read(S.GetSpellPowerCost or GetSpellPowerCost, id)
        for _, cost in ipairs(costs or {}) do
            if readable(cost) and readable(cost.type) and readable(cost.cost) and cost.type == rageType then s.cost = cost.cost end
        end
    end
    return s
end

-- Check only the first return. Never log restricted values or client error text.
local function probe(fn,...)
    if not fn then return nil,"missing" end
    local ok,v=pcall(fn,...)
    if not ok then return nil,"error" end
    if not readable(v) then return nil,"restricted" end
    return v,type(v)
end

local function power(s,detail)
    local p={requested=rageType}
    local function number(key,fn,...)
        local v,t=probe(fn,...)
        p[key]=t
        if t=="number" and v>=0 and v<math.huge then return v end
    end
    s.max=number("maximum",UnitPowerMax,"player",rageType)
    s.rage=number("typed",UnitPower,"player",rageType)
    if s.rage then p.source="typed" end
    if detail or (not s.rage and p.typed~="restricted") then
        p.active=number("primary",UnitPowerType,"player")
        if p.typed~="restricted" then
            p.display=number("explicit",UnitPower,"player",rageType,false)
            if p.active==rageType then p.defaultValue=number("default",UnitPower,"player") end
        end
        s.rawMax=number("rawMaximum",UnitPowerMax,"player",rageType,true)
        if p.typed~="restricted" then s.rawRage=number("raw",UnitPower,"player",rageType,true) end
        if not s.rage and p.typed~="restricted" then
            if p.display then s.rage,p.source=p.display,"explicit"
            elseif p.defaultValue then s.rage,p.source=p.defaultValue,"default" end
        end
        if s.max and s.max>0 and s.rawMax and s.rawMax>=s.max then
            p.ratio=s.rawMax/s.max
            if s.rawRage and s.rawRage<=s.rawMax then
                p.scaled=s.rawRage/p.ratio
                if s.rage then p.agrees=math.abs(s.rage-p.scaled)<1 end
            end
        end
    end
    if s.max and s.rage and s.rage>s.max then s.rage,p.source=nil,"range" end
    s.power=p
end

local stances = {[2457]="Battle",[71]="Defensive",[2458]="Berserker"}
local function stance(s)
    s.form=read(GetShapeshiftForm)
    if s.form and s.form>0 then
        local _,active,_,id=read(GetShapeshiftFormInfo,s.form)
        if active~=false and active~=0 then s.formSpell=id end
    end
    local matches=0
    for id in pairs(stances) do
        if read(A.GetPlayerAuraBySpellID,id) then
            matches=matches+1
            s.auraStance=id
        end
    end
    if matches~=1 then s.auraStance=nil end
    s.stance=stances[s.formSpell] or stances[s.auraStance] or "?"
    if s.formSpell and s.auraStance then s.conflict=s.formSpell~=s.auraStance end
end

function EZ.combat()
    return read(UnitAffectingCombat,"player")
end

function EZ.target()
    return read(UnitHealth,"target"),read(UnitHealthMax,"target")
end

local function items()
    local db, api = EzWarriorDB or {}, C_Item or {}
    local result = {}
    local id = db.potion or 13442
    if id > 0 then
        local count = read(api.GetItemCount or GetItemCount,id)
        local pot = {id=id,count=count}
        if count and count > 0 then
            local start,duration,enabled = read(api.GetItemCooldown or (C_Container and C_Container.GetItemCooldown) or GetItemCooldown,id)
            pot.start,pot.duration,pot.enabled = start,duration,flag(enabled)
        end
        result.pot = pot
    end
    for slot=13,14 do
        if db.trinkets == "both" or db.trinkets == tostring(slot) then
            local item = {id=read(GetInventoryItemID,"player",slot)}
            if item.id then
                local start,duration,enabled = read(GetInventoryItemCooldown,"player",slot)
                item.start,item.duration,item.enabled = start,duration,flag(enabled)
            end
            result[slot] = item
        end
    end
    return result
end

EZ.auraIDs={1259813,1282733,1329555,1323969,12328,1719,18499,2687}
function EZ.snapshot(detail,recording)
    local state = {gcd=cooldown(61304),spells={},auras={},expires={}}
    power(state,detail)
    stance(state)
    for _,id in ipairs(EZ.auraIDs) do
        local aura,t
        if not read(C_Secrets and C_Secrets.ShouldSpellAuraBeSecret,id) then
            aura,t=probe(A.GetPlayerAuraBySpellID,id)
        end
        if t=="nil" then state.auras[id]=false
        elseif t=="table" then
            state.auras[id]=true
            state.expires[id]=read(function() return aura.expirationTime end)
        end
    end
    state.eurekaEnd=state.expires[1259813]
    state.time, state.items = GetTime(), items()
    local gcd=state.gcd
    gcd.status="unknown"
    if gcd.enabled and gcd.duration==0 then gcd.status="clear"
    elseif gcd.enabled and gcd.start and gcd.duration and gcd.duration>0
        and gcd.start+gcd.duration>state.time then gcd.status="active" end
    if gcd.status=="unknown" and gcd.enabled then gcd.enabled=nil end
    for _, group in ipairs(EZ.groups) do
        for _, id in ipairs(group.ids) do state.spells[id] = spell(id, detail) end
    end
    if recording and not detail then
        for _,id in ipairs(EZ.probes) do state.spells[id]=spell(id,false) end
    end
    if detail then
        state.talents = read(EZ.readTalents) or {source="error", ranks={}}
        local version, build, _, toc = GetBuildInfo()
        local _, race = UnitRace("player")
        state.client = {version=version, build=build, toc=toc, project=WOW_PROJECT_ID,
                        locale=GetLocale(), race=race, level=UnitLevel("player"), lua=_VERSION}
        state.spearChecks={}
        for key,fn in pairs({book=B.IsSpellKnownOrInSpellBook,known=B.IsSpellKnown,
            player=IsPlayerSpell,legacy=IsSpellKnown}) do
            state.spearChecks[key]=read(fn,1310222)
        end
        for _, id in ipairs(EZ.probes) do state.spells[id] = spell(id, true) end
        state.spearChecks.traitRank=state.talents.ranks[1310222]
        state.spearChecks.usable=state.spells[1310222].usable
        state.modes = {Mono=EZ.capabilities(state, "Mono"), Cleave=EZ.capabilities(state, "Cleave")}
    end
    return state
end

function EZ.swingEvent(duration, kind)
    if not readable(duration) or not readable(kind) then return end
    local types = Enum and Enum.PlayerSwingType or {MainHand=0, OffHand=1}
    if kind == types.MainHand then return "MH", duration end
    if kind == types.OffHand then return "OH", duration end
end

function EZ.worldLatency()
    local _, _, _, ms = read(GetNetStats)
    if readable(ms) and type(ms) == "number" and ms >= 0 then return ms end
end

function EZ.queueState()
    local unknown = false
    if not (S.IsCurrentSpell or IsCurrentSpell) then return "?" end
    for _, id in ipairs({11567,25286,20569}) do
        local value = read(S.IsCurrentSpell or IsCurrentSpell, id)
        if not readable(value) or value == nil then
            if known(id)~=false then unknown = true end
        elseif value == true or value == 1 then
            return id == 20569 and "Cleave" or "HS"
        end
    end
    return unknown and "?" or "-"
end

-- Decode only the conventional player-source layout when the client exposes it.
-- Never persist GUIDs, names, raw payloads or error strings.
local misses={MISS=true,DODGE=true,PARRY=true,BLOCK=true,IMMUNE=true,
    EVADE=true,ABSORB=true,RESIST=true,DEFLECT=true,REFLECT=true}
local function decode(_,event,_,source,_,_,_,_,_,_,_,...)
    if not readable(event) or not readable(source) or not source or source~=read(UnitGUID,"player") then return end
    local swing=event=="SWING_DAMAGE" or event=="SWING_MISSED"
    if not swing and event~="SPELL_DAMAGE" and event~="SPELL_MISSED" then return end
    local offset=swing and 0 or 3
    local id=select(1,...)
    if not swing and (not readable(id) or type(id)~="number") then return end
    local row={kind=event}
    if not swing then row.spell=id end
    if event:find("MISSED") then
        local reason=select(offset+1,...)
        if readable(reason) and misses[reason] then row.result=reason end
    else
        local crit=select(offset+7,...)
        if readable(crit) and type(crit)=="boolean" then row.result=crit and "crit" or "hit" end
    end
    return row
end

function EZ.outcome()
    if not CombatLogGetCurrentEventInfo then return end
    local ok,row=pcall(function() return decode(CombatLogGetCurrentEventInfo()) end)
    if ok then return row end
end
function EZ.safeID(id)
    if readable(id) and type(id)=="number" then return id end
end

function EZ.texture(id)
    return read(S.GetSpellTexture,id) or read(GetSpellTexture,id) or 134400
end
function EZ.hasOutcomes()
    return type(CombatLogGetCurrentEventInfo)=="function"
end

-- UNIT_COMBAT identifies a recipient only. A target result is never credited to us.
local actions={WOUND=true,MISS=true,DODGE=true,PARRY=true,BLOCK=true,
    RESIST=true,IMMUNE=true,ABSORB=true,EVADE=true}
function EZ.unitResult(unit,action,modifier)
    if not readable(unit) or not readable(action) or not readable(modifier) then return end
    if (unit~="player" and unit~="target") or not actions[action] then return end
    local row={kind="unit",recipient=unit,result=action}
    if modifier=="CRITICAL" or modifier=="CRIT" or modifier=="GLANCING" then
        row.modifier=modifier
    end
    return row
end
