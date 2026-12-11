local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

-- The bearer is the CURSED target, not the retaliating unit.
function Script:onBeforeAttacked(server, battle, unit, other, payload)
    if not payload.isCounter or not unit:isAlive() or not other or not other:isAlive() then return end
    local primary = payload.targets and payload.targets[1]
    if not primary or not primary.unit or primary.unit:unitID() ~= unit:unitID() then return end
    if not battle:isHostile(unit, other) then return end
    server:addUnitBonus(battle, other, {
        type = "DOUBLE_DAMAGE_CHANCE", val = self.val,
        duration = ENUM.BonusDuration.untilAttack,
        sourceType = ENUM.BonusSource.creatureAbility,
        sourceID = "core:harpyHag", stacking = "chpKarmaImpact"
    }, false)
end

return Script
