local plan = dofile("experiments/BurstPlan.lua")
local kill, hold, margin = tonumber(arg[1]), tonumber(arg[2]), tonumber(arg[3] or "0")
assert(kill and hold and margin and kill>0 and hold>=0 and margin>=0 and margin<kill,
    "Usage: texlua experiments/compare.lua killSeconds holdUntilSeconds [earlyKillMargin]")
local function compare(seconds)
    print(string.format("Kill %gs | both ready now | hold until %gs",seconds,hold))
    for _,cd in ipairs({{"Eureka",120,8},{"Death Wish",180,30}}) do
        local p = plan(seconds,cd[2],cd[3],0,hold)
        local deadline = p.latestFullStart and (p.latestFullStart.."s") or "none"
        print(string.format("%-10s now %d uses/%gs | held %d uses/%gs | latest first start for %d full windows: %s",
            cd[1],p.early.uses,p.early.uptime,p.delayed.uses,p.delayed.uptime,p.early.full,deadline))
    end
end
compare(kill)
if margin>0 then compare(kill-margin) end
