local _,EZ=...
local function label(parent,x,y,font,anchor)
    local f=parent:CreateFontString(nil,"OVERLAY",font or "GameFontNormalSmall")
    f:SetPoint("LEFT",parent,anchor or "LEFT",x,y)
    f:SetTextColor(1,1,1)
    return f
end

local function background(f)
    local t=f:CreateTexture(nil,"BACKGROUND")
    t:SetAllPoints()
    t:SetColorTexture(.025,.034,.055,.89)
end

local function position(f,db)
    f:ClearAllPoints()
    f:SetScale(db.scale or 1)
    f:SetPoint("CENTER",UIParent,"BOTTOM",db.x or 0,db.y or 225)
end

function EZ.layout(f,db,unlocked)
    f:EnableMouse(unlocked)
    position(f,db)
end

function EZ.createHUD()
    local frame=CreateFrame("Frame",nil,UIParent)
    frame:SetSize(308,118)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart",function(f) f:StartMoving() end)
    frame:SetScript("OnDragStop",function(f)
        f:StopMovingOrSizing()
        local x,y=f:GetCenter()
        local db=EzWarriorDB
        db.x=x-UIParent:GetWidth()/(2*f:GetScale())
        db.y=y
        position(f,db)
    end)
    local bar=CreateFrame("StatusBar",nil,frame)
    bar:SetSize(300,30)
    bar:SetPoint("TOP",0,-21)
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    bar:SetStatusBarColor(.73,.09,.13)
    background(bar)
    local stance=label(bar,7,0,"GameFontNormal")
    local rage=label(bar,102,0,"GameFontNormalLarge")
    local mode=label(bar,241,0,"GameFontNormal")
    local title=label(frame,6,-10,"GameFontNormal","TOPLEFT")
    local status=label(frame,105,-10,nil,"TOPLEFT")
    local flag=label(frame,245,-10,nil,"TOPLEFT")
    local rows={}
    for i,group in ipairs(EZ.groups) do
        rows[i]={}
        for j=1,#group.ids do
            local icon=frame:CreateTexture(nil,"ARTWORK")
            icon:SetSize(26,26)
            local x=i==1 and 5 or (i==2 and 104 or 5)
            icon:SetPoint("TOPLEFT",frame,"TOPLEFT",x+(j-1)*30,i==3 and -118 or -55)
            icon:SetTexCoord(.07,.93,.07,.93)
            rows[i][j]=icon
        end
    end
    background(frame)
    local timers=label(frame,228,-68,nil,"TOPLEFT")
    local function draw(v,b,state)
        local db=EzWarriorDB
        local valid=v.max and v.max>0 and v.rage
        bar:SetMinMaxValues(0,v.max or 1)
        bar:SetValue(valid and v.rage or 0)
        bar:SetStatusBarColor(.73,.09,.13,valid and 1 or 0)
        rage:SetText((v.rage or "?").." / "..(v.max or "?"))
        stance:SetText(v.stance)
        mode:SetText(db.mode)
        title:SetText(b.full and "FULL CDs" or ("CDs "..b.ready.."/"..b.total))
        if b.full then title:SetTextColor(.28,1,.62) else title:SetTextColor(1,.8,.42) end
        local nextCD,items={},{}
        for _,c in ipairs(b.cells) do
            if c.name=="Pot" or c.name=="T1" or c.name=="T2" then
                items[#items+1]=c.name.." "..c.text
            elseif c.text~="UP" and c.name~="BR" and c.name~="BT" and c.name~="WW" then
                nextCD[#nextCD+1]=c.name.." "..c.text
            end
        end
        status:SetText(state.preview and "Gore Drinker 4s" or b.active and ("Eureka "..b.active.."s") or table.concat(nextCD," "))
        timers:SetText(table.concat(items,"\n"))
        flag:SetText(state.preview and "PREVIEW" or (state.unlocked and "MOVE" or (state.recording and "REC" or "")))
        frame:SetHeight(db.utility and 148 or 118)
        for i,row in ipairs(rows) do
            for j,icon in ipairs(row) do
                local tex=v.slots[i][j]
                if tex then
                    icon:SetTexture(tex)
                    local usable=v.usable[EZ.groups[i].ids[j]]
                    icon:SetDesaturated(usable==false)
                    icon:SetAlpha(usable==nil and .72 or 1)
                end
                icon:SetShown(tex~=nil and (i~=3 or db.utility==true))
            end
        end
    end
    return draw,EZ.createSwingHUD(frame),frame
end

function EZ.createSwingHUD(parent)
    local bars = {}
    for i, hand in ipairs({"MH","OH"}) do
        local bar = CreateFrame("StatusBar", nil, parent)
        bar:SetSize(300, 14)
        bar:SetPoint("TOP", parent, "TOP", 0, -84-(i-1)*16)
        bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
        bar:SetMinMaxValues(0,1)
        local bg = bar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0.04,0.04,0.05,0.85)
        local name, status, timer = label(bar,5,0), label(bar,42,0), label(bar,252,0)
        name:SetText(hand)
        status:SetTextColor(1,1,1)
        timer:SetTextColor(1,1,1)
        bar:SetShown(false)
        bars[hand] = {bar=bar,status=status,timer=timer}
    end
    return function(state, now)
        for hand, row in pairs(bars) do
            local clock = state.clocks[hand]
            local left = EZ.remaining(clock,now)
            row.bar:SetShown(left ~= nil)
            if left then
                local late = hand == "MH" and not EZ.hasTime(left,state.reaction,state.latency)
                if late then row.bar:SetStatusBarColor(.32,.31,.32)
                elseif hand == "MH" then row.bar:SetStatusBarColor(.04,.44,.47)
                else row.bar:SetStatusBarColor(.25,.29,.55) end
                row.bar:SetValue(left/clock.duration)
                row.timer:SetText(string.format("%.2f",left))
                row.status:SetText(hand == "MH" and (state.queue .. (late and "  LATE" or "")) or "")
            end
        end
    end
end
