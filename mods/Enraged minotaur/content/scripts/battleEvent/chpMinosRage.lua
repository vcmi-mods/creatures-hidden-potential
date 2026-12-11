local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

local ENCHANT = "chpMinosRageEnchant"
local CHARGE = "chpMinosRageCharge"

local function ownBonuses(unit, kind, key)
    return unit:getBonuses({type = kind}):filter(function(b)
        return b:getStacking() == key
    end)
end

function Script:onBattleStart(server, battle, unit)
    if not unit:isAlive() or unit:isClone() or unit:getMorale() ~= 0 then return end
    server:addUnitBonus(battle, unit, {
        type = "ENCHANTER", subtype = self.spell, val = 2,
        addInfo = {cooldown = 0, weight = 1},
        duration = ENUM.BonusDuration.oneBattle,
        sourceType = ENUM.BonusSource.creatureAbility,
        sourceID = unit:getCreature():getJsonKey(),
        stacking = ENCHANT, hidden = true
    }, false)
    server:addUnitBonus(battle, unit, {
        type = "CASTS", val = 1,
        duration = ENUM.BonusDuration.oneBattle,
        sourceType = ENUM.BonusSource.creatureAbility,
        sourceID = unit:getCreature():getJsonKey(),
        stacking = CHARGE, hidden = true
    }, false)
end

function Script:onSpellHit(server, battle, unit, other, payload)
    if other ~= unit or not payload.spell then return end
    if payload.spell:getJsonKey() ~= self.spell then return end
    server:removeUnitBonuses(battle, unit, ownBonuses(unit, "ENCHANTER", ENCHANT))
end

function Script:onRoundStart(server, battle, unit)
    -- Expire unspent opportunity after round one; never cast late in the battle.
    local pending = ownBonuses(unit, "ENCHANTER", ENCHANT)
    if pending:size() == 0 then return end
    server:removeUnitBonuses(battle, unit, pending)
    server:removeUnitBonuses(battle, unit, ownBonuses(unit, "CASTS", CHARGE))
end

return Script
