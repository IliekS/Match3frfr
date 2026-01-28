require("core.transform")
local glyphStrings = require("ui.glyphStrings")
local food = {}

food[1] = {
    name = "Stale Bread",
    cost = 1,
    description = {{1,1,1,1}, "+1 ", {1,1,1,0}, glyphStrings.meat},
    rarity = 1,
    useAction = function(self)
        PlayerData:addHunger(1)
    end,
}

food[2] = {
    name = "Moldy Banana",
    cost = 1,
    description = {{1,1,1,1}, "+1 ", {1,1,1,0}, glyphStrings.meat},
    rarity = 1,
    useAction = function(self)
        PlayerData:addHunger(1)
    end,
}

food[3] = {
    name = "Cabbage Soup",
    cost = 3,
    description = {{1,1,1,1}, "+2 ", {1,1,1,0}, glyphStrings.meat},
    rarity = 1,
    useAction = function(self)
        PlayerData:addHunger(2)
    end,
}

food[4] = {
    name = "Expired Beans",
    cost = 3,
    description = {{1,1,1,1}, "+2 ", {1,1,1,0}, glyphStrings.meat},
    rarity = 1,
    useAction = function(self)
        PlayerData:addHunger(2)
    end,
}

food[5] = {
    name = "Food Scraps",
    cost = 1,
    description = {{1,1,1,1}, "+1 ", {1,1,1,0}, glyphStrings.meat},
    rarity = 1,
    useAction = function(self)
        PlayerData:addHunger(1)
    end,
}

food[6] = {
    name = "Beef Jerky",
    cost = 5,
    description = {{1,1,1,1}, "+3 ", {1,1,1,0}, glyphStrings.meat},
    rarity = 2,
    useAction = function(self)
        PlayerData:addHunger(3)
    end,
}

food[7] = {
    name = "MRE",
    cost = 5,
    description = {{1,1,1,1}, "+3 ", {1,1,1,0}, glyphStrings.meat},
    rarity = 2,
    useAction = function(self)
        PlayerData:addHunger(3)
    end,
}


for i, item in ipairs(food) do
    item.index = i
    item.sprite = Assets.image("assets/sprites/food/"..i..".png")
    item.type = "consumable"
    item.transform = Transform()
    item.isSelected = false
end

return food