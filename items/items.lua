require("core.transform")
local items = {}
local glyphStrings = require("ui.glyphStrings")
local colors = {}
colors.gold = {255/255, 213/255, 97/255, 1}

items[1] = {
    name = "Gold Ruby",
    cost = 6,
    description = {{1,1,1,1}, "+15% chance for\n", {1,1,1,0}, " " .. glyphStrings.gems[2] .. " ", {1,1,1,1}, "to be ", colors.gold, "golden"},
    rarity = 2,
    buyAction = function(self)
        GemData[2].goldChance = GemData[2].goldChance + 0.15
    end,
    sellAction = function(self)
        GemData[2].goldChance = GemData[2].goldChance - 0.15
    end
}

items[2] = {
    name = "Gold Topaz",
    cost = 5,
    description = {{1,1,1,1}, "+10% chance for\n", {1,1,1,0}, " " .. glyphStrings.gems[3] .. " ", {1,1,1,1}, "to be ", colors.gold, "golden"},
    rarity = 2,
    buyAction = function(self)
        GemData[3].goldChance = GemData[3].goldChance + 0.1
    end,
    sellAction = function(self)
        GemData[3].goldChance = GemData[3].goldChance - 0.1
    end
}

items[3] = {
    name = "Gold Emerald",
    cost = 6,
    description = {{1,1,1,1}, "+15% chance for\n", {1,1,1,0}, " " .. glyphStrings.gems[4] .. " ", {1,1,1,1}, "to be ", colors.gold, "golden"},
    rarity = 2,
    buyAction = function(self)
        GemData[4].goldChance = GemData[4].goldChance + 0.15
    end,
    sellAction = function(self)
        GemData[4].goldChance = GemData[4].goldChance - 0.15
    end
}

items[4] = {
    name = "Gold Diamond",
    cost = 7,
    description = {{1,1,1,1}, "+20% chance for\n", {1,1,1,0}, " " .. glyphStrings.gems[5] .. " ", {1,1,1,1}, "to be ", colors.gold, "golden"},
    rarity = 2,
    buyAction = function(self)
        GemData[5].goldChance = GemData[5].goldChance + 0.2
    end,
    sellAction = function(self)
        GemData[5].goldChance = GemData[5].goldChance - 0.2
    end
}

items[5] = {
    name = "Gold Sapphire",
    cost = 6,
    description = {{1,1,1,1}, "+10% chance for\n", {1,1,1,0}, " " .. glyphStrings.gems[6] .. " ", {1,1,1,1}, "to be ", colors.gold, "golden"},
    rarity = 2,
    buyAction = function(self)
        GemData[6].goldChance = GemData[6].goldChance + 0.1
    end,
    sellAction = function(self)
        GemData[6].goldChance = GemData[6].goldChance - 0.1
    end
}

items[6] = {
    name = "Gold Amethyst",
    cost = 5,
    description = {{1,1,1,1}, "+10% chance for\n", {1,1,1,0}, " " .. glyphStrings.gems[7] .. " ", {1,1,1,1}, "to be ", colors.gold, "golden"},
    rarity = 2,
    buyAction = function(self)
        GemData[7].goldChance = GemData[7].goldChance + 0.1
    end,
    sellAction = function(self)
        GemData[7].goldChance = GemData[7].goldChance - 0.1
    end
}

items[7] = {
    name = "Ruby Pickaxe",
    cost = 4,
    description = {{1,1,1,1}, "+$100 for each \nmined ", {1,1,1,0}, glyphStrings.gems[2]},
    rarity = 1,
    gemDestroyAction = function(self, destroyedGems)
        local totalScore = 0
        for i, gem in ipairs(destroyedGems) do
            if gem.gemIdx == 2 then
                totalScore = totalScore + 100
            end
        end
        if totalScore > 0 then
            PlayerData:addScore(totalScore)
            self.transform:vibrate(Config.triggerVibrateRI, Config.triggerVibrateSI)
            table.insert(self.textAnims, {
                text = {Config.colors.score, "+" .. totalScore},
                time = 0,
            })
        end
    end,
}

items[8] = {
    name = "Topaz Pickaxe",
    cost = 3,
    description = {{1,1,1,1}, "+$30 for each \nmined ", {1,1,1,0}, glyphStrings.gems[3]},
    rarity = 1,
    gemDestroyAction = function(self, destroyedGems)
        local totalScore = 0
        for i, gem in ipairs(destroyedGems) do
            if gem.gemIdx == 3 then
                totalScore = totalScore + 30
            end
        end
        if totalScore > 0 then
            PlayerData:addScore(totalScore)
            self.transform:vibrate(Config.triggerVibrateRI, Config.triggerVibrateSI)
            table.insert(self.textAnims, {
                text = {Config.colors.score, "+" .. totalScore},
                time = 0,
            })
        end
    end,
}

items[9] = {
    name = "Emerald Pickaxe",
    cost = 4,
    description = {{1,1,1,1}, "+$100 for each \nmined ", {1,1,1,0}, glyphStrings.gems[4]},
    rarity = 1,
    gemDestroyAction = function(self, destroyedGems)
        local totalScore = 0
        for i, gem in ipairs(destroyedGems) do
            if gem.gemIdx == 4 then
                totalScore = totalScore + 100
            end
        end
        if totalScore > 0 then
            PlayerData:addScore(totalScore)
            self.transform:vibrate(Config.triggerVibrateRI, Config.triggerVibrateSI)
            table.insert(self.textAnims, {
                text = {Config.colors.score, "+" .. totalScore},
                time = 0,
            })
        end
    end,
}

items[10] = {
    name = "Diamond Pickaxe",
    cost = 5,
    description = {{1,1,1,1}, "+$500 for each \nmined ", {1,1,1,0}, glyphStrings.gems[5]},
    rarity = 1,
    gemDestroyAction = function(self, destroyedGems)
        local totalScore = 0
        for i, gem in ipairs(destroyedGems) do
            if gem.gemIdx == 5 then
                totalScore = totalScore + 500
            end
        end
        if totalScore > 0 then
            PlayerData:addScore(totalScore)
            self.transform:vibrate(Config.triggerVibrateRI, Config.triggerVibrateSI)
            table.insert(self.textAnims, {
                text = {Config.colors.score, "+" .. totalScore},
                time = 0,
            })
        end
    end,
}

items[11] = {
    name = "Sapphire Pickaxe",
    cost = 4,
    description = {{1,1,1,1}, "+$30 for each \nmined ", {1,1,1,0}, glyphStrings.gems[6]},
    rarity = 1,
    gemDestroyAction = function(self, destroyedGems)
        local totalScore = 0
        for i, gem in ipairs(destroyedGems) do
            if gem.gemIdx == 6 then
                totalScore = totalScore + 30
            end
        end
        if totalScore > 0 then
            PlayerData:addScore(totalScore)
            self.transform:vibrate(Config.triggerVibrateRI, Config.triggerVibrateSI)
            table.insert(self.textAnims, {
                text = {Config.colors.score, "+" .. totalScore},
                time = 0,
            })
        end
    end,
}

items[12] = {
    name = "Amethyst Pickaxe",
    cost = 3,
    description = {{1,1,1,1}, "+$30 for each \nmined ", {1,1,1,0}, glyphStrings.gems[7]},
    rarity = 1,
    gemDestroyAction = function(self, destroyedGems)
        local totalScore = 0
        for i, gem in ipairs(destroyedGems) do
            if gem.gemIdx == 7 then
                totalScore = totalScore + 30
            end
        end
        if totalScore > 0 then
            PlayerData:addScore(totalScore)
            self.transform:vibrate(Config.triggerVibrateRI, Config.triggerVibrateSI)
            table.insert(self.textAnims, {
                text = {Config.colors.score, "+" .. totalScore},
                time = 0,
            })
        end
    end,
}

for i, item in ipairs(items) do
    item.index = i
    item.sprite = Assets.image("assets/sprites/items/"..i..".png")
    item.type = "item"
    item.transform = Transform()
    local transform = item.transform
    transform.rm = Config.gemRM
    transform.rs = Config.gemRS
    transform.sm = Config.gemSM
    transform.ss = Config.gemSS
    item.isSelected = false
    item.update = function(self, dt)
        if self.updateAction then
            self:updateAction(dt)
        end
    end
    item.textAnims = {}
end

return items