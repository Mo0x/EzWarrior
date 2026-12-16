local _, EZ = ...
local function label(parent, x, y)
    local text = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetPoint("LEFT", parent, "LEFT", x, y)
    return text
end

local function burstPanel(parent)
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetSize(306,54)
    panel:SetPoint("BOTTOM",parent,"TOP",0,4)
    local bg = panel:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(.025,.03,.05,.88)
    local title, active, room = label(panel,6,17),label(panel,111,17),label(panel,208,17)
    active:SetTextColor(.3,.88,1)
    room:SetTextColor(1,1,1)
    local slots = {}
    for i=1,9 do
        slots[i] = {label(panel,6,-1),label(panel,6,-17)}
    end
    return function(b)
        title:SetText(b.full and "FULL CDs" or ("CDs  "..b.ready.."/"..b.total))
        if b.full then title:SetTextColor(.35,1,.55) else title:SetTextColor(1,.8,.36) end
        active:SetText(b.active and ("Eureka "..b.active.."s") or "")
        room:SetText("Rage room "..(b.space or "?"))
        for i,pair in ipairs(slots) do
            local c = b.cells[i]
            pair[1]:SetShown(c ~= nil)
            pair[2]:SetShown(c ~= nil)
            if c then
                local x = 6 + (9-#b.cells)*17 + (i-1)*34
                pair[1]:SetPoint("LEFT",panel,"LEFT",x,-1)
                pair[2]:SetPoint("LEFT",panel,"LEFT",x,-17)
                pair[1]:SetText(c.name)
                pair[2]:SetText(c.text)
                if c.text=="UP" then pair[2]:SetTextColor(.35,1,.55)
                elseif tonumber(c.text) then pair[2]:SetTextColor(1,1,1)
                else pair[2]:SetTextColor(1,.48,.35) end
            end
        end
    end
end

function EZ.createHUD()
    local frame = CreateFrame("Frame", nil, UIParent)
    frame:SetSize(216, 126)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, -160)
    local bar = CreateFrame("StatusBar", nil, frame)
    bar:SetSize(216, 22)
    bar:SetPoint("TOP")
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    bar:SetStatusBarColor(0.74, 0.07, 0.12)
    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.05, 0.04, 0.06, 0.86)
    local stance, rage = label(bar, 8, 0), label(bar, 132, 0)
    rage:SetTextColor(1, 1, 1)
    local rows = {}
    for i, group in ipairs(EZ.groups) do
        local y = 57 - 34 * i
        local row = {title = label(frame, 0, y)}
        row.title:SetText(group.label)
        for j = 1, #group.ids do
            local icon = frame:CreateTexture(nil, "ARTWORK")
            icon:SetSize(30, 30)
            icon:SetPoint("LEFT", frame, "LEFT", 42 + (j-1)*34, y)
            icon:SetTexCoord(.07, .93, .07, .93)
            row[j] = icon
        end
        rows[i] = row
    end
    local swing = EZ.createSwingHUD(frame)
    local burst = burstPanel(frame)
    local function draw(view, status)
        burst(status)
        local valid = view.max and view.max > 0 and view.rage
        bar:SetMinMaxValues(0, valid and view.max or 1)
        bar:SetValue(valid and view.rage or 0)
        rage:SetText(valid and (view.rage .. " / " .. view.max) or "? / ?")
        stance:SetText(view.stance)
        for i, icons in ipairs(view.rows) do
            local row = rows[i]
            row.title:SetShown(#icons > 0)
            for j, icon in ipairs(row) do
                if icons[j] then icon:SetTexture(icons[j]) end
                icon:SetShown(icons[j] ~= nil)
            end
        end
    end
    return draw, swing, frame
end


function EZ.createSwingHUD(parent)
    local bars = {}
    for i, hand in ipairs({"MH","OH"}) do
        local bar = CreateFrame("StatusBar", nil, parent)
        bar:SetSize(216, 16)
        bar:SetPoint("TOP", parent, "BOTTOM", 0, -4-(i-1)*18)
        bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
        bar:SetMinMaxValues(0,1)
        local bg = bar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0.04,0.04,0.05,0.85)
        local name, status, timer = label(bar,5,0), label(bar,42,0), label(bar,175,0)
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
