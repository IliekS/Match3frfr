local playerUI = {}
local glyphStrings = require("ui.glyphStrings")


playerUI.scoreBoard = BorderContainer(
    SCREEN_WIDTH/2,
    Config.boardTopLimit - SCREEN_WIDTH * 0.3,
    SCREEN_WIDTH * 0.9,
    SCREEN_WIDTH * 0.4,
    Config.containerColor,
    {102/255, 63/255, 21/255, 1}
)

playerUI.margin = SCREEN_WIDTH * 0.04

function playerUI.scoreBoard:drawTokenUI()
    local textHeight = self.height * 0.2
    Utils.drawTextWithShadow(
        {{1,1,1,1}, PlayerData.tokens, {1,1,1,0}, " "..glyphStrings.token},
        Config.uifont,
        textHeight,
        self.x,
        self.y,
        self.width - playerUI.margin* 2,
        self.height - playerUI.margin * 2,
        "right",
        "bottom"
    )
end

function playerUI.scoreBoard:drawScoreUI()
    local textHeight = self.height  * 0.2
    local targetColor = {255/255, 125/255, 131/255, 1}
    if PlayerData.score >= PlayerData:getTarget() then
        targetColor = {125/255, 255/255, 151/255, 1}
    end
    local scoreText = " $"..PlayerData.score
    if PlayerData.scoreToAdd > 0 then
        scoreText = scoreText .. " +$"..PlayerData.scoreToAdd
    end
    Utils.drawTextWithShadow(
        {
            {1,1,1,0}, glyphStrings.target,
            targetColor," $"..PlayerData:getTarget(),
            {1,1,1,1}, "\n",
            {1,1,1,0}, glyphStrings.score,
            Config.scoreTextColor, scoreText
        },
        Config.uifont,
        textHeight,
        self.x,
        self.y,
        self.width - playerUI.margin * 2,
        self.height - playerUI.margin * 2,
        "left",
        "top"
    )
end

function playerUI.scoreBoard:drawLevelUI()
    local textHeight = self.height  * 0.2
    Utils.drawTextWithShadow(
        {
            {1,1,1,1}, "Day ".. PlayerData:getDay(),
            {1,1,1,1}, "\n".. PlayerData:getTime(),
        },
        Config.uifont,
        textHeight,
        self.x,
        self.y,
        self.width - playerUI.margin * 2,
        self.height - playerUI.margin * 2,
        "right",
        "top"
    )
end

function playerUI.scoreBoard:draw()
    self:drawContainer()
    self:drawTokenUI()
    self:drawScoreUI()
    self:drawLevelUI()
end

playerUI.runInfo = require("game.runInfo")

playerUI.runInfo.activateButton.x = playerUI.scoreBoard.x - playerUI.scoreBoard.width/2 + playerUI.margin + playerUI.runInfo.activateButton.width/2
playerUI.runInfo.activateButton.y = playerUI.scoreBoard.y + playerUI.scoreBoard.height/2 - playerUI.margin - playerUI.runInfo.activateButton.height/2


playerUI.tokenUI = Container(
    SCREEN_WIDTH * 0.8,
    SCREEN_HEIGHT * 0.5 - SCREEN_WIDTH * 0.7,
    SCREEN_WIDTH * 0.25,
    SCREEN_WIDTH * 0.15
)

playerUI.tokenUI.tokenText = TextWithShadow(
    nil,
    Config.uifont,
    SCREEN_WIDTH * 0.1,
    playerUI.tokenUI.x,
    playerUI.tokenUI.y,
    playerUI.tokenUI.width,
    playerUI.tokenUI.height,
    "center",
    "center"
)

function playerUI.tokenUI:draw()
    self:drawContainer()
    self.tokenText.coloredText = {{1,1,1,1}, PlayerData.tokens .. " ", {1,1,1,0}, "\u{E002}\u{E001}"}
    self.tokenText:draw()
end

playerUI.scoreUI = Container(
    SCREEN_WIDTH * 0.25,
    SCREEN_HEIGHT * 0.5 - SCREEN_WIDTH * 0.7,
    SCREEN_WIDTH * 0.4,
    SCREEN_WIDTH * 0.15
)

playerUI.scoreUI.scoreText = TextWithShadow(
    nil,
    Config.uifont,
    SCREEN_WIDTH * 0.1,
    playerUI.scoreUI.x,
    playerUI.scoreUI.y,
    playerUI.scoreUI.width - SCREEN_WIDTH * 0.05,
    playerUI.scoreUI.height,
    "left",
    "center"
)

function playerUI.scoreUI:draw()
    self:drawContainer()
    self.scoreText.coloredText = {Config.scoreTextColor, "$" .. PlayerData.score}
    self.scoreText:draw()
end

playerUI.hungerUI = {}
playerUI.hungerUI.y = Config.boardBottomLimit + SCREEN_WIDTH * 0.04
playerUI.hungerUI.height = SCREEN_WIDTH * 0.06
playerUI.hungerUI.spriteOffset = playerUI.hungerUI.height * 0.2

function playerUI.hungerUI:draw()
    playerUI.hungerUI.x = SCREEN_WIDTH * 0.1 + PlayerData.maxHunger * (playerUI.hungerUI.height - playerUI.hungerUI.spriteOffset) * 0.5
    for i = 1, PlayerData.maxHunger do
        local x = self.x - (PlayerData.maxHunger - 1) * (self.height - self.spriteOffset) * 0.5 + (i-1) * (self.height - self.spriteOffset)
        if i <= PlayerData.currHunger then
            Utils.drawWithShadow(function()
                local sprite = Assets.image("assets/sprites/ui/meat.png")
                love.graphics.draw(sprite, x - self.height/2, self.y - self.height/2, 0, self.height/sprite:getHeight(), self.height/sprite:getHeight())
            end, x, self.y)
        else
            Utils.drawWithShadow(function()
                local sprite = Assets.image("assets/sprites/ui/emptyMeat.png")
                love.graphics.draw(sprite, x - self.height/2, self.y - self.height/2, 0, self.height/sprite:getHeight(), self.height/sprite:getHeight())
            end, x,self.y)
        end
    end
end

playerUI.swapUI = {}
playerUI.swapUI.y = Config.boardBottomLimit + SCREEN_WIDTH * 0.12
playerUI.swapUI.height = SCREEN_WIDTH * 0.06
playerUI.swapUI.spriteOffset = playerUI.swapUI.height * 0.2

function playerUI.swapUI:draw()
    playerUI.swapUI.x = SCREEN_WIDTH * 0.1 + PlayerData.maxSwaps * (playerUI.swapUI.height - playerUI.swapUI.spriteOffset) * 0.5
    for i = 1, PlayerData.maxSwaps do
        local x = self.x - (PlayerData.maxSwaps - 1) * (self.height - self.spriteOffset) * 0.5 + (i-1) * (self.height - self.spriteOffset)
        if i <= PlayerData.currSwaps then
            Utils.drawWithShadow(function()
                local sprite = Assets.image("assets/sprites/ui/hand.png")
                love.graphics.draw(sprite, x - self.height/2, self.y - self.height/2, 0, self.height/sprite:getHeight(), self.height/sprite:getHeight())
            end, x, self.y)
        else
            Utils.drawWithShadow(function()
                local sprite = Assets.image("assets/sprites/ui/emptyHand.png")
                love.graphics.draw(sprite, x - self.height/2, self.y - self.height/2, 0, self.height/sprite:getHeight(), self.height/sprite:getHeight())
            end, x,self.y)
        end
    end
end

playerUI.itemUI = {}
playerUI.itemUI.x = SCREEN_WIDTH * 0.5
playerUI.itemUI.y = Config.boardBottomLimit + SCREEN_WIDTH * 0.2 + Config.itemWidth * 1
playerUI.itemUI.cellSize = Config.itemWidth * 1.5
playerUI.itemUI.color = Config.colors[1]

function playerUI.itemUI:getCells()
    local cells = {}
    for i = 1, #PlayerData.items do
        cells[i] = {}
        local cell = cells[i]
        cell.x = self.x - 0.5*(self.cellSize * (#PlayerData.items-1)) + (i-1) * self.cellSize
        cell.y = self.y
        cell.width = self.cellSize
        cell.height = self.cellSize
    end
    return cells
end

function playerUI.itemUI:draw()
    Utils.drawBorderContainerWithShadow(
        self.x,
        self.y,
        self.cellSize * #PlayerData.items,
        self.cellSize,
        {0.2, 0.2, 0.2, 1},
        self.color
    )
    love.graphics.stencil(function()
        Utils.drawContainer(self.x, self.y, self.cellSize * #PlayerData.items, self.cellSize)
    end, "replace", 1)
    love.graphics.setStencilTest("greater", 0)

    for i = 1, #PlayerData.items do
        local cells = self:getCells()
        local color = {self.color[1] * 0.2, self.color[2] * 0.2, self.color[3] * 0.2, 1}
        if i % 2 == 0 then color = {self.color[1] * 0.3, self.color[2] * 0.3, self.color[3] * 0.3, 1} end
        Utils.drawContainer(cells[i].x, cells[i].y, cells[i].width, cells[i].height, color, 0)
    end
    love.graphics.setStencilTest()
end

function playerUI:draw()
    self.scoreBoard:draw()
    self.hungerUI:draw()
    self.swapUI:draw()
    self.itemUI:draw()
end

function playerUI:update(dt)
    self.runInfo:update(dt)
end

function playerUI:playTokenSound()
    Assets.playSound("assets/sounds/token1.wav", 0.5)
end

return playerUI