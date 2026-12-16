local _, EZ = ...
local function label(parent, x, y)
    local text = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetPoint("LEFT", parent, "LEFT", x, y)
    return text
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
    return function(view)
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
end
