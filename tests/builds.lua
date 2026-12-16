-- Fully allocated examples, keyed by talent spell. Never infer a spell from a split.
local function fixture(spear)
    local arms = {[12282]=3,[12286]=3,[12295]=3,[12290]=2,[12296]=1,[12834]=3,[16493]=2}
    if spear then arms[1310222] = 1 end
    local fury = {[12320]=5,[12322]=5,[1323963]=3,[12317]=spear and 3 or 4,[23584]=5,
                  [1329555]=1,[20502]=2,[20500]=2,[12328]=1,[1310315]=2,[12319]=3,[23881]=1}
    return {arms=arms, fury=fury, spear=spear}
end
return {["17/34/0"]=fixture(false), ["18/33/0"]=fixture(true)}
