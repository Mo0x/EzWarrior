-- Run from repository root with Lua 5.1 or texlua.
local count = 0
local function eq(actual, expected, what)
    assert(actual == expected, what .. " got " .. tostring(actual))
    count = count + 1
end
local EZ = {}
local function loadModule(file)
    assert(loadfile("EzWarrior/" .. file))("EzWarrior", EZ)
end
loadModule("State.lua")
local function points(tree)
    local sum = 0
    for _, n in pairs(tree) do sum = sum + n end
    return sum
end
for split, build in pairs(dofile("tests/builds.lua")) do
    eq(points(build.arms).."/"..points(build.fury).."/0", split, "fixture points")
    local state = {talents={ranks={}}, spells={}, auras={}, stance="Berserker"}
    for _, tree in ipairs({build.arms,build.fury}) do
        for id, rank in pairs(tree) do state.talents.ranks[id] = rank end
    end
    for _, id in ipairs({11567,20569,18499}) do state.spells[id]={known=true,cost=12} end
    state.spells[1310222]={known=build.spear,enabled=true,duration=0,icon=99}
    eq(EZ.model(state).rows[1][1],build.spear and 99 or nil,"spear HUD")
    for mode, id in pairs({Mono=11567,Cleave=20569}) do
        local c = EZ.capabilities(state,mode)
        eq(c.queue,id,"mode independent")
        eq(c.spearingStrike,build.spear,"learned")
        eq(c.spearInStance,false,"stance restriction")
        eq(c.improvedBerserkerRage,true,"talent present")
        eq(c.goreDrinker,nil,"missing rank")
        eq(c.queueCost,12,"observed cost")
    end
    state.stance="Battle"
    eq(EZ.capabilities(state,"Mono").spearInStance,build.spear,"battle stance")
    state.spells[1310222].known = not build.spear
    eq(EZ.capabilities(state,"Mono").spearingStrike,not build.spear,"spellbook wins")
    state.talents.ranks[20500]=nil
    state.talents.ranks[1323967]=1
    state.auras[1323969]=true
    state.spells[25286]={known=true,cost=11}
    local c = EZ.capabilities(state,"Mono")
    eq(c.improvedBerserkerRage,nil,"unknown rank")
    eq(c.goreDrinker,true,"talent and proc")
    eq(c.queue,25286,"book upgrade")
    eq(c.queueCost,11,"effective cost")
end
local s = {known=true, enabled=true, duration=0, icon=17, usable=false}
eq(EZ.ready(s), true, "low rage")
eq(EZ.ready(nil), false, "missing")
s.known = false
eq(EZ.ready(s), false, "unlearned")
s.known, s.enabled = true, false
eq(EZ.ready(s), false, "disabled")
s.enabled, s.duration = true, nil
eq(EZ.ready(s), false, "no timer")
s.start, s.duration = 1, 1.5
local gcd = {enabled=true, start=1, duration=1.5}
eq(EZ.ready(s, gcd), true, "GCD alone")
s.start = 2
eq(EZ.ready(s, gcd), false, "different start")
s.start, s.duration = 1, 6
eq(EZ.ready(s, gcd), false, "personal timer")
eq(EZ.ready(s), false, "no GCD API")

-- Smoke test actual TOC loading, event loop, rendering and local diagnostics.
local frames, textures, after, tick = {}, {}
local widget = {}
function widget:SetScript(k,fn)
    self.scripts=self.scripts or {}
    self.scripts[k]=fn
    self.handle=fn
end
function widget:SetValue(value) self.value = value end
function widget:SetMinMaxValues(_, max) self.max = max end
function widget:SetTexture(icon) self.icon = icon end
function widget:SetShown(shown) self.shown = shown end
local function make() return setmetatable({}, {__index=widget}) end
function widget:CreateTexture()
    local t = make()
    table.insert(textures,t)
    return t
end
widget.CreateFontString = make
for name in ("RegisterEvent SetAlpha SetDesaturated UnregisterEvent SetMovable SetClampedToScreen RegisterForDrag EnableMouse ClearAllPoints SetScale SetHeight SetClampRectInsets SetSize SetPoint SetStatusBarTexture SetStatusBarColor SetAllPoints SetColorTexture SetTextColor SetText SetTexCoord"):gmatch("%S+") do
    widget[name] = function() end
end
function CreateFrame()
    local f = make()
    table.insert(frames,f)
    return f
end
UIParent={GetWidth=function() return 1200 end}
function widget:EnableMouse(v) self.mouse=v end
function widget:StopMovingOrSizing() end
function widget:GetCenter() return 510,220 end
function widget:GetScale() return 1.2 end
C_Timer = {After=function(_,fn) after=fn end, NewTicker=function(_,fn) tick=fn end}
function UnitClass() return "Warrior","WARRIOR" end
function UnitRace() return "Gnome","Gnome" end
function UnitPower() return 0 end
function UnitPowerMax() return 105 end
function UnitLevel() return 60 end
function GetTime() return 100 end
function GetBuildInfo() return "1.60.1", "mock", "", 16001 end
function GetLocale() return "enUS" end
function GetShapeshiftForm() return 3 end
function GetShapeshiftFormInfo() return nil, true, true, 2458 end
SlashCmdList = {}
C_SpellBook = {IsSpellKnown=function(id) return id == 1680 or id == 23894 end}
local cd = 0
C_Spell = {
    GetSpellTexture=function(id) return id end,
    GetSpellPowerCost=function() return {{type=1,cost=27}} end,
    GetSpellCooldown=function(id)
        return {startTime=1,duration=id == 23894 and cd or 0,isEnabled=true}
    end,
}
EZ = {}
for line in io.lines("EzWarrior/EzWarrior.toc") do
    if line:match("%.lua$") then loadModule(line) end
end
local f = frames[1]
f:handle("PLAYER_LOGIN")
eq(frames[3].max,105,"gnome")
eq(frames[3].value,0,"empty")
eq(EZ.snapshot().stance,"Berserker","form")
eq(textures[2].icon,23894,"first slot")
eq(textures[3].icon,1680,"second slot")
eq(textures[4].shown,false,"unlearned talent")
f:handle("UNIT_POWER_UPDATE","target")
eq(after,nil,"ignore target")
cd = 6
function UnitPowerMax() return 110 end
function UnitPower() return 42 end
f:handle("UNIT_POWER_UPDATE","player")
after()
eq(frames[3].max,110,"cap change")
eq(frames[3].value,42,"rage change")
eq(textures[2].shown,false,"spent fixed slot")
eq(textures[3].shown,true,"fixed WW")
cd = 0
tick()
eq(textures[3].shown,true,"expiry")
local log = print
eq(EZ.snapshot(true).talents.source,"unavailable","no talent API")
C_ClassTalents = {GetActiveConfigID=function() return 7 end}
eq(EZ.snapshot(true).talents.source,"error","incomplete API")
C_Traits = {
    GetConfigInfo=function() return {treeIDs={1}} end,
    GetTreeNodes=function() return {11,12} end,
    GetNodeInfo=function(_,id) return {activeEntry={entryID=id,rank=3}} end,
    GetEntryInfo=function(_,id) return {definitionID=id==11 and 135462 or 999999} end,
}
local tal = EZ.snapshot(true).talents
eq(tal.ranks[12317],3,"mapped Enrage")
eq(tal.definitions[999999],3,"preserve unknown definition")
print = function() end
for i=1,21 do SlashCmdList.EZWARRIOR("diag test"..i) end
print = log
local samples = EzWarriorDB.samples
eq(#samples,20,"bounded")
eq(samples[1].label,"test2","oldest removed")
eq(samples[20].spells[23894].cost,27,"observed cost")
dofile("tests/burst.lua")(eq,EZ)
dofile("tests/swing.lua")(eq,EZ,frames,function() after() end)
dofile("tests/live.lua")(eq,EZ,frames,function() after() end,loadModule)
C_Spell, C_SpellBook = nil, nil
-- Reload the adapter to exercise legacy globals.
function GetSpellCooldown() return 0,0,1 end
function IsSpellKnown() return true end
function GetSpellTexture() return 42 end
loadModule("API.lua")
eq(EZ.model(EZ.snapshot()).rows[1][1],42,"tuple fallback")
dofile("tests/cycle.lua")(eq)
dofile("tests/weave.lua")(eq)
dofile("tests/plan.lua")(eq)
dofile("tests/forecast.lua")(eq)
print(_VERSION, count .. " checks passed")
