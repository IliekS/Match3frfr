local glyphStrings = require("ui.glyphStrings")
require("core.transform")
local drugs = {}

drugs[1] = {
    name = "Ozempic",
    cost = 1,
    description = {{1,1,1,1}, "Increase max ", {1,1,1,-1}, glyphStrings.meat, {1,1,1,1}," by 1"},
    rarity = 1,
    useAction = function(self)
        PlayerData.maxHunger = PlayerData.maxHunger + 1
        PlayerData:addHunger(1)
    end,
}

for i, item in ipairs(drugs) do
    item.index = i
    item.sprite = Assets.image("assets/sprites/drugs/"..i..".png")
    item.type = "consumable"
    item.transform = Transform()
    item.isSelected = false
end

return drugs