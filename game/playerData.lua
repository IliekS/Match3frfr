local Utils = require("libs.utils")
local GemData = require("game.gemData")
local levels = require("game.levels")
local playerData = {
    level = 1,
    score = 0,
    tokens = 5,
    currHunger = 5,
    maxHunger = 5,
    currSwaps = 5,
    maxSwaps = 5,
    scoreToAdd = 0,
    shopItemSlots = 4,
    shopFoodSlots = 2,
    shopDrugSlots = 1,
    items = {
        false,
        false,
        false,
        false,
        false
    },
    itemIndexSelected = nil,
    currMapPos = {x = 5, y = 0}
}

function playerData:incrementLevel()
    playerData.level = playerData.level + 1
end

function playerData:getTarget()
    return levels[self.level].target
end

function playerData:getDay()
    return math.ceil(self.level/3)
end

function playerData:getTime()
    local times = {[0] = "Morning", [1] = "Afternoon", [2] = "Night"}
    return times[(self.level-1)%3]
end

function playerData:addScore(score)
    self.scoreToAdd = self.scoreToAdd + score
end

function playerData:addHunger(hunger)
    self.currHunger = math.min(self.currHunger + hunger, self.maxHunger)
    --Utils.playAudio(Assets.audio("assets/audio/eat.wav"), 1, 0.9 + math.random() * 0.2)
end

function playerData:useHunger(hunger)
    self.currHunger = self.currHunger - hunger
    self.currSwaps = self.maxSwaps
end

function playerData:useSwap()
    self.currSwaps = self.currSwaps - 1
end

function playerData:addTokens(tokens, isCollect, pitch)
    pitch = pitch or 1
    self.tokens = self.tokens + tokens
    if isCollect then 
        Utils.playAudio(Assets.audio("assets/audio/tokenCollect.wav"), pitch, 0.5)
    else 
        Utils.playAudio(Assets.audio("assets/audio/tokenAdd.wav"), pitch, 0.5)
    end
end

function playerData:useTokens(tokens, playSound)
    if playSound == nil then playSound = true end
    self.tokens = self.tokens - tokens
    if playSound then
        Utils.playAudio(Assets.audio("assets/audio/buy.wav"), nil, 0.5)
    end
end

function playerData:getInterest()
    return math.max(0, math.floor(self.tokens/5))
end

function playerData:getAllowance()
    if self:getTime() == "Morning" then return 3 end
    if self:getTime() == "Afternoon" then return 4 end
    if self:getTime() == "Night" then return 5 end
end

playerData.gemData = Utils.deepcopy(GemData)

return playerData