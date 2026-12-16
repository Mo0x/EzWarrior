local _, EZ = ...
local function show(v)
    if v == nil then return "?" end
    return tostring(v)
end

function EZ.installDiagnostics(swing)
    EzWarriorDB = EzWarriorDB or {}
    local db = EzWarriorDB
    db.samples = db.samples or {}
    db.sessions=db.sessions or {}
    db.mode=db.mode=="Cleave" and "Cleave" or "Mono"
    swing.reaction = db.reaction or 350
    SLASH_EZWARRIOR1 = "/ezw"
    SlashCmdList.EZWARRIOR = function(msg)
        local command, arg = msg:match("^%s*(%S*)%s*(.-)%s*$")
        if command=="record" then
            if arg=="on" or arg=="off" then swing.setRecording(arg=="on") end
            print("EzWarrior recording",swing.recording and "on" or "off",
                #db.sessions,"segments",swing.segment and #swing.segment.rows or 0,"current rows",
                swing.logAvailable and "outcome probe enabled" or "no outcome probe")
            return
        elseif command=="unlock" or command=="lock" then
            swing.unlocked=command=="unlock"
        elseif command=="scale" then
            local n=tonumber(arg)
            if not n or n<.6 or n>2 then print("Scale 0.6 - 2") return end
            db.scale=n
        elseif command=="resetpos" then
            db.x,db.y,db.scale=nil,nil,nil
        elseif command=="mono" or command=="cleave" then
            db.mode=command=="mono" and "Mono" or "Cleave"
        elseif command=="ooc" or command=="utility" or command=="preview" then
            if arg~="on" and arg~="off" then print("Use on/off") return end
            if command=="preview" then swing.preview=arg=="on"
            else db[command]=arg=="on" end
        else
            if command=="help" or command=="" then
                print("EzWarrior 0.4.0 /ezw unlock | lock | resetpos | scale 1.2 | mono | cleave")
                print("/ezw preview on/off | utility on/off | ooc on/off | record on/off/status")
                print("/ezw diag [label] | spell ID | reaction ms | trace on/off | pot ID | trinkets 13/14/both/off")
                return
            end
            return swing.legacy(msg)
        end
        swing.layout()
    end
    swing.legacy=function(msg)
        local command,arg=msg:match("^%s*(%S*)%s*(.-)%s*$")
        if command == "pot" then
            if arg:match("^%d+$") and tonumber(arg) < 10000000 then db.potion = tonumber(arg) end
            print("EzWarrior potion item ID (0 disables)",db.potion or 13442)
            return
        elseif command == "trinkets" then
            if arg=="13" or arg=="14" or arg=="both" or arg=="off" then db.trinkets=arg end
            print("EzWarrior on-use slots (13/14/both/off)",db.trinkets or "off")
            return
        elseif command == "reaction" then
            local ms = tonumber(arg)
            if ms and ms >= 100 and ms <= 1500 then
                db.reaction = math.floor(ms)
                swing.reaction = db.reaction
            end
            print("EzWarrior reaction (100-1500 ms)",swing.reaction,"world ms",show(swing.latency))
            return
        elseif command == "trace" then
            if arg == "on" then
                swing.trace = {}
                db.trace = swing.trace
                swing.tracing = true
            elseif arg == "off" then swing.tracing = false end
            print("EzWarrior trace",swing.tracing and "on" or "off",#swing.trace)
            return
        end
        if command ~= "diag" and command ~= "spell" then
            print("/ezw pot <itemID> | /ezw trinkets 13/14/both/off")
            print("EzWarrior 0.4.0 | /ezw reaction [ms] | /ezw trace on/off | /ezw diag [label] | /ezw spell <id>")
            return
        end
        local state = EZ.snapshot(true)
        if command == "spell" then
            local s = state.spells[tonumber(arg)]
            if not s then print("Use a tracked ID, e.g. /ezw spell 1680") return end
            print(arg, show(s.name), "known", show(s.known), "enabled", show(s.rawEnabled),
                  "start/duration", show(s.start), show(s.duration), "usable", show(s.usable),
                  "rage cost", show(s.cost))
            return
        end
        print("Power",state.power.typed,show(state.power.source),"raw",show(state.rawRage),
            "form",show(state.form),show(state.formSpell),"GCD",state.gcd.status)
        print("Talents", state.talents.source, "Enrage", show(state.talents.ranks[12317]),
              "Spearing Strike learned", show(state.spells[1310222].known),
              "Improved Tactical Mastery", show(state.talents.ranks[12295]))
        state.swing = {mh=EZ.remaining(swing.clocks.MH,state.time),
            oh=EZ.remaining(swing.clocks.OH,state.time),queue=EZ.queueState(),
            reaction=swing.reaction,worldMs=swing.latency}
        print("Swing MH/OH",show(state.swing.mh),show(state.swing.oh),"queue",state.swing.queue)
        state.burst = EZ.burst(state)
        state.label = arg:sub(1, 32)
        table.insert(db.samples, state)
        while #db.samples > 20 do table.remove(db.samples, 1) end
        print("EzWarrior saved", state.label, "build", show(state.client.build),
              "TOC", show(state.client.toc), state.stance, show(state.rage), "/", show(state.max))
        for _, id in ipairs({23894, 1680, 11567, 20569, 20662, 11597}) do
            local s = state.spells[id]
            print(id, show(s.name), "known", show(s.known), "cost", show(s.cost),
                  "duration", show(s.duration))
        end
    end
end
