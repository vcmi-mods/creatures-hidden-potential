local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script
local ENCHANT = "chpSiegeBindEnchant"
local CHARGE = "chpSiegeBindCharge"
local BLOCK = "chpSiegeBindBlock"
local function own(unit, kind, key)
    return unit:getBonuses({type = kind}):filter(function(b) return b:getStacking() == key end)
end
function Script:onBattleStart(server, battle, unit)
    if not unit:isAlive() or unit:isClone() or not battle:hasFortifications() or unit:getSide() ~= ENUM.BattleSide.defender then return end
    if unit:getCreature():getJsonKey() ~= "core:dendroidSoldier" then return end
    local catapults = battle:getUnitsIf(function(other)
        return other:isAlive() and other:getSide() ~= unit:getSide() and other:getCreature():getJsonKey() == "core:catapult"
    end)
    if #catapults == 0 then return end
    -- One casting stack per defending side. An existing own block means another stack already claimed it.
    for _, catapult in ipairs(catapults) do
        if own(catapult, "NOT_ACTIVE", BLOCK):size() > 0 then return end
    end
    for _, catapult in ipairs(catapults) do
        server:addUnitBonus(battle, catapult, {type="NOT_ACTIVE", val=0, duration=ENUM.BonusDuration.nTurns, turns=1,
            sourceType=ENUM.BonusSource.creatureAbility, sourceID="core:dendroidSoldier", stacking=BLOCK,
            description="Siege Bind: catapult cannot act in round one"}, false)
    end
    server:addUnitBonus(battle, unit, {type="ENCHANTER", subtype=self.spell, val=1, addInfo={cooldown=0, weight=1},
        duration=ENUM.BonusDuration.oneBattle, sourceType=ENUM.BonusSource.creatureAbility,
        sourceID="core:dendroidSoldier", stacking=ENCHANT, hidden=true}, false)
    server:addUnitBonus(battle, unit, {type="CASTS", val=1, duration=ENUM.BonusDuration.oneBattle,
        sourceType=ENUM.BonusSource.creatureAbility, sourceID="core:dendroidSoldier", stacking=CHARGE, hidden=true}, false)
end
function Script:onSpellHit(server, battle, unit, other, payload)
    if other ~= unit or not payload.spell or payload.spell:getJsonKey() ~= self.spell then return end
    server:removeUnitBonuses(battle, unit, own(unit,"ENCHANTER",ENCHANT))
end
function Script:onRoundStart(server, battle, unit)
    local pending = own(unit,"ENCHANTER",ENCHANT)
    if pending:size() > 0 then server:removeUnitBonuses(battle,unit,pending) end
    local charge = own(unit,"CASTS",CHARGE)
    if charge:size() > 0 then server:removeUnitBonuses(battle,unit,charge) end
end
return Script
