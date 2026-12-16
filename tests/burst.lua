return function(eq,EZ)
    local old = C_SpellBook.IsSpellKnown
    C_SpellBook.IsSpellKnown=function() return true end
    local count, cd = 1, 0
    C_Item = {GetItemCount=function(id) if id==13442 then return count end end,
        GetItemCooldown=function() return 90,cd,1 end}
    local function check() return EZ.burst(EZ.snapshot()) end
    eq(check().full,true,"major CDs clear")
    eq(check().total,4,"default stack")
    eq(check().space,68,"dynamic rage room")
    cd=120
    eq(check().cells[4].text,"110","potion lockout")
    eq(check().full,false,"pot blocks stack")
    count=0
    eq(check().cells[4].text,"OUT","empty bags")
    local log=print
    print=function() end
    SlashCmdList.EZWARRIOR("pot 0")
    SlashCmdList.EZWARRIOR("trinkets both")
    print=log
    eq(check().full,false,"unknown trinkets")
    function GetInventoryItemID(_,slot) return slot end
    function GetInventoryItemCooldown(_,slot) return 98,slot==13 and 0 or 20,true end
    eq(check().cells[5].text,"18","shared lockout")
    eq(check().total,5,"two trinkets no potion")
    local s=EZ.snapshot()
    s.items[14].duration=0
    s.eurekaEnd=103.2
    s.spells[18499].duration=30
    s.spells[18499].start=98
    eq(EZ.burst(s).full,true,"BR independent")
    eq(EZ.burst(s).active,4,"round aura up")
    s.spells[1719].known=nil
    eq(EZ.burst(s).full,false,"unknown major blocks full")
    s.spells[1719].known=false
    eq(EZ.burst(s).total,4,"unlearned omitted")
    s.spells[12328].duration=1.5
    s.spells[12328].start=99
    s.gcd={enabled=true,start=99,duration=1.5}
    eq(EZ.burst(s).full,true,"GCD alone")
    s.items[13].duration=1.5
    s.items[13].start=99
    eq(EZ.burst(s).full,false,"items never strip GCD")
    s.time=105
    eq(EZ.burst(s).cells[3].text,"?","stale cooldown")
    C_SpellBook.IsSpellKnown=old
    EzWarriorDB.trinkets,EzWarriorDB.potion=nil,nil
end
