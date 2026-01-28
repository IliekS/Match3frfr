require("core.transform")
local glyphStrings = require("ui.glyphStrings")

local results = {}

results.transform = Transform(
    -SCREEN_WIDTH/2,
    SCREEN_HEIGHT/2,
    0,
    0,
    -SCREEN_WIDTH/2,
    SCREEN_HEIGHT/2,
    Config.uiMomentum,
    Config.uiSpeed
)

results.container = BorderContainer(
    results.transform.x,
    results.transform.y,
    SCREEN_WIDTH * 0.8,
    SCREEN_WIDTH * 0.7,
    Config.containerColor,
    Config.scoreTextColor
)

results.isActive = false
results.timer = 0
results.time = 1
results.leftColoredText = {}
results.rightColoredText = {}
results.xMargin = SCREEN_WIDTH * 0.1
results.yMargin = SCREEN_WIDTH * 0.08
results.yOffset = SCREEN_WIDTH * 0.07
results.tokenResults = {}
results.titleTextHeight = SCREEN_WIDTH * 0.1

results.nextButton = TextButtonTransform(
    Config.button.x,
    Config.button.y,
    Config.button.width,
    Config.button.height,
    {1, 209/255, 82/255, 1},
    {{1,1,1,1}, "Next"}
)

IM:addInteractable("resultsNextButton", results.nextButton)

IM:setActive("resultsNextButton", true)

function results.nextButton:action()
    PlayerData:incrementLevel()
    SM:setState("shop")
    PlayerData:addTokens(results:getTotalEarnings())
end

function results.nextButton:activate()
    self.isActive = true
end

function results.nextButton:deactivate()
    self.isActive = false
end

function results:activate()
    self.isActive = true
    self.nextButton:activate()
    self.transform.x = -SCREEN_WIDTH * 0.5
    self.transform.targetx = SCREEN_WIDTH/2
    self.tokenResults = {
        {
            description = "Allowance",
            tokens = PlayerData:getAllowance()
        }
    }
    if PlayerData:getInterest() > 0 then
        local t = {
            description = "Interest",
            tokens = PlayerData:getInterest()
        }
        table.insert(self.tokenResults, t)
    end

    self:startResultsAnimation()
end

function results:deactivate()
    self.isActive = false
    self.timer = 0
    self.transform.targetx = -SCREEN_WIDTH/2
    self.nextButton:deactivate()
end

function results:startResultsAnimation()
    self.timer = 0
    self.time = (#self.tokenResults + 1) * Config.resultsTime
end

function results:getTotalEarnings()
    local res = 0
    for i, result in ipairs(self.tokenResults) do
        res = res + result.tokens
    end
    return res
end


function results:drawTitle()
    Utils.drawTextWithShadow(
        "Shift Ended",
        Config.uiFont,
        self.titleTextHeight,
        self.container.x,
        self.container.y + self.yMargin,
        self.container.width,
        self.container.height,
        "center",
        "top"
    )
end

function results:drawResults()
    local resultsFontSize = SCREEN_WIDTH * 0.05
    for i = 1, math.min(math.floor(self.timer/Config.resultsTime), #self.tokenResults) do
        local y = self.container.y + (i-1) * self.yOffset + self.yMargin * 1.5 + self.titleTextHeight
        Utils.drawTextWithShadow(
            self.tokenResults[i].description,
            Config.uiFont,
            resultsFontSize,
            self.container.x,
            y,
            self.container.width - self.xMargin * 2,
            self.container.height,
            "left",
            "top"
        )
        Utils.drawTextWithShadow(
            {
                {1,1,1,1}, self.tokenResults[i].tokens,
                {1,1,1,0}, " "..glyphStrings.token
            },
            Config.uiFont,
            resultsFontSize,
            self.container.x,
            y,
            self.container.width - self.xMargin * 2,
            self.container.height,
            "right",
            "top"
        )
    end
    if self.timer >= self.time then
        love.graphics.setLineWidth(SCREEN_WIDTH * 0.002)
        love.graphics.setColor(1,1,1,1)
        love.graphics.line(
            self.container.x - (self.container.width * 0.8)/2,
            self.container.y + self.container.height/2 - self.yMargin*1.5 - SCREEN_WIDTH * 0.07,
            self.container.x + (self.container.width * 0.8)/2,
            self.container.y + self.container.height/2 - self.yMargin*1.5 - SCREEN_WIDTH * 0.07

        )
        Utils.drawTextWithShadow(
            "TOTAL EARNED",
            Config.uiFont,
            SCREEN_WIDTH * 0.07,
            self.container.x,
            self.container.y - self.yMargin * 0.8,
            self.container.width - self.xMargin * 2,
            self.container.height,
            "left",
            "bottom"
        )
        Utils.drawTextWithShadow(
            {
                {1,1,1,1}, self:getTotalEarnings(),
                {1,1,1,0}, " "..glyphStrings.token
            },
            Config.uiFont,
            SCREEN_WIDTH * 0.07,
            self.container.x,
            self.container.y - self.yMargin * 0.8,
            self.container.width - self.xMargin * 2,
            self.container.height,
            "right",
            "bottom"
        )
    end
end

function results:update(dt)
    self.transform:update(dt)
    self.nextButton:update(dt)
    self.container.x = self.transform.x
    self.container.y = self.transform.y
    if self.isActive then
        if math.floor((self.timer + dt)/Config.resultsTime) - math.floor(self.timer/Config.resultsTime) == 1 then
            Utils.playAudio(Assets.audio("assets/audio/tokenCollect.wav"), nil, 0.5)
        end
        self.timer = math.min(self.timer + dt, self.time)
    end
    if self.timer >= self.time then
        self.nextButton.x = Config.button.x
    else
        self.nextButton.x = -SCREEN_WIDTH
    end
end

function results:draw()
    self.container:draw()
    self:drawTitle()
    self:drawResults()
    if self.isActive and self.timer >= self.time then
        self.nextButton:draw()
    end
end

return results
