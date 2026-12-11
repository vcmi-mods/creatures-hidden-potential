local Base = require("spells/unitEffect")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

-- Only an actual successful Blind effect unlocks the King's hidden attack.
-- Keep the bonus separate from SPELL_EFFECT so that Dispel removes Blind, not the ability.
function Script:apply(mechanics, server, target)
    local battle = mechanics:getBattle()
    for _, dest in ipairs(target) do
        local unit = dest.unit
        if unit and unit:isAlive() and unit:getCreature():getJsonKey() == "core:cyclopKing" then
            for _, ability in ipairs({"TWO_HEX_ATTACK_BREATH", "NO_MELEE_PENALTY"}) do
                server:addUnitBonus(battle, unit, {
                    type = ability, val = 1,
                    duration = ENUM.BonusDuration.oneBattle,
                    sourceType = ENUM.BonusSource.creatureAbility,
                    sourceID = "core:cyclopKing",
                    stacking = "chpCyclopsFury:" .. ability
                }, false)
            end
        end
    end
end

return Script
