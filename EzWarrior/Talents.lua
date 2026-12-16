local _, EZ = ...
-- Definition -> rank-one spell from the pinned WoWSims Warrior tree (reference/LICENSE).
-- No positional matching or localized names. Only observed ranks are populated.
local spells = {
    [135489] = 12282, -- Improved Heroic Strike
    [135488] = 16462, -- Deflection
    [135487] = 12286, -- Improved Rend
    [135486] = 12285, -- Improved Charge
    [135485] = 12295, -- Improved Tactical Mastery
    [135483] = 12290, -- Improved Overpower
    [135482] = 12296, -- Anger Management
    [135481] = 12834, -- Deep Wounds
    [135480] = 1310222, -- Spearing Strike
    [135479] = 12163, -- Two-Handed Weapon Specialization
    [135478] = 16493, -- Impale
    [141974] = 1289682, -- Bloodthrill
    [135476] = 12292, -- Sweeping Strikes
    [135475] = 1290261, -- Weaponmaster
    [142604] = 12862, -- Improved Slam
    [135473] = 12289, -- Improved Hamstring
    [135472] = 12294, -- Mortal Strike
    [135469] = 12321, -- Booming Voice
    [135470] = 12320, -- Cruelty
    [142603] = 1323964, -- Lingering Rage
    [135468] = 12322, -- Unbridled Wrath
    [135484] = 1323963, -- Furious Precision
    [135466] = 12323, -- Piercing Howl
    [135465] = 16487, -- Blood Craze
    [135462] = 12317, -- Enrage
    [135464] = 23584, -- Dual Wield Specialization
    [145966] = 1329555, -- Reckless Swings
    [135463] = 20502, -- Improved Execute
    [135509] = 20500, -- Improved Berserker Rage
    [135458] = 12328, -- Death Wish
    [145863] = 1323967, -- Gore Drinker
    [135457] = 20504, -- Improved Intercept
    [135508] = 1310315, -- Improved Whirlwind
    [135459] = 12319, -- Flurry
    [135461] = 23881, -- Bloodthirst
}

function EZ.readTalents()
    local traits = C_Traits or {}
    local config = C_ClassTalents and C_ClassTalents.GetActiveConfigID()
    if not config then return {source="unavailable", ranks={}} end
    local info = traits.GetConfigInfo(config)
    local result = {source="traits", ranks={}, definitions={}}
    for _, tree in ipairs(info.treeIDs) do
        for _, nodeID in ipairs(traits.GetTreeNodes(tree)) do
            local node = traits.GetNodeInfo(config, nodeID)
            local active = node and node.activeEntry
            local rank = active and (active.rank or node.currentRank)
            if rank and rank > 0 then
                local entry = traits.GetEntryInfo(config, active.entryID)
                local def = entry and entry.definitionID
                if def then
                    result.definitions[def] = rank
                    if spells[def] then result.ranks[spells[def]] = rank end
                end
            end
        end
    end
    if not next(result.ranks) then result.source = "unmapped" end
    return result
end
