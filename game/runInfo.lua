require("core.transform")
require("core.interactable")

local runInfo = {}
runInfo.transform = Transform(
    SCREEN_WIDTH/2,
    -SCREEN_HEIGHT/2,
    0,
    0,
    SCREEN_WIDTH/2,
    -SCREEN_HEIGHT/2,
    Config.uiMomentum,
    Config.uiSpeed
)

runInfo.container = {}
runInfo.container.width = SCREEN_WIDTH * 0.9
runInfo.container.height = SCREEN_WIDTH * 1.2
runInfo.isActive = false

runInfo.activateButton = TextButton(
    SCREEN_WIDTH * 0.8,
    SCREEN_HEIGHT * 0.05,
    SCREEN_WIDTH * 0.2,
    SCREEN_WIDTH * 0.1,
    Config.colors[1],
    {{1,1,1,1}, "Run Info"}
)

IM:addInteractable("activateRunInfo", runInfo.activateButton)

function runInfo.activateButton:action()
    runInfo:activate()
end

runInfo.deactivateButton = TextButton(
    SCREEN_WIDTH /2,
    SCREEN_HEIGHT/2,
    runInfo.container.width - SCREEN_WIDTH * 0.05,
    SCREEN_WIDTH * 0.08,
    Config.colors.gold,
    {{1,1,1,1}, "Back"}
)

IM:addInteractable("deactivateRunInfo", runInfo.deactivateButton)

function runInfo.deactivateButton:action()
    runInfo:deactivate()
end

function runInfo.deactivateButton:update(dt)
    self.x = runInfo.transform.x
    self.y = runInfo.transform.y + runInfo.container.height/2 - self.height/2 - SCREEN_WIDTH * 0.02
end

function runInfo:activate()
    self.isActive = true
    IM:recordActiveKeys()
    IM:setAllActiveExcept("deactivateRunInfo", false)
    self.transform.targety = SCREEN_HEIGHT/2
end

function runInfo:deactivate()
    self.isActive = false
    IM:setActiveKeys()
    self.transform.targety = -SCREEN_HEIGHT/2
end

function runInfo:drawOverlay()
    local alpha = 0.5 * (1 -(SCREEN_HEIGHT/2 - self.transform.y)/SCREEN_HEIGHT)
    love.graphics.setColor(0,0,0,alpha)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    love.graphics.setColor(1,1,1,1)
end

function runInfo:drawContainer()
    Utils.drawBorderContainerWithShadow(
        self.transform.x,
        self.transform.y,
        self.container.width,
        self.container.height,
        Config.containerColor,
        Config.colors[1],
        SCREEN_WIDTH * 0.01
    )
end

runInfo.statsTextHeight = SCREEN_WIDTH  * 0.05
runInfo.gemHeight = SCREEN_WIDTH * 0.1
runInfo.statsSpacing = SCREEN_WIDTH * 0.12
runInfo.gemsX = SCREEN_WIDTH * 0.3
runInfo.worthX = SCREEN_WIDTH * 0.5
runInfo.chanceX = SCREEN_WIDTH * 0.7

local glyphStrings = require("ui.glyphStrings")

local gemRanking = Config.gemRanking

function runInfo:drawStats()
    local y = self.transform.y - self.statsSpacing * 8/2
    --heading
    Utils.drawTextWithShadow({{1,1,1,0}, glyphStrings.score}, Config.uifont, self.gemHeight*1.2, self.worthX, y, SCREEN_WIDTH * 0.2, self.statsTextHeight*2, "center", "center")
    Utils.drawTextWithShadow({{1,1,1,1}, "%"}, Config.uifont, self.gemHeight*1.2, self.chanceX, y, SCREEN_WIDTH * 0.2, self.statsTextHeight*2, "center", "center")
    for _, i in ipairs(gemRanking) do
        y = y + self.statsSpacing
        local color = {1, 1, 1, 0.2}
        if _%2 == 0 then
            color = {1, 1, 1, 0.3}
        end

        --Utils.drawContainer(self.transform.x, y, self.container.width * 0.9, self.statsSpacing, color, 0)
        Utils.drawTextWithShadow({{1,1,1,0}, glyphStrings.gems[i]}, Config.uifont, self.gemHeight, self.gemsX, y, SCREEN_WIDTH * 0.2, self.statsTextHeight, "center", "center")
        Utils.drawTextWithShadow({{1,1,1,1}, "$"..GemData[i].worth}, Config.uifont, self.statsTextHeight, self.worthX, y, SCREEN_WIDTH * 0.2, self.statsTextHeight, "center", "center")
        Utils.drawTextWithShadow({{1,1,1,1}, math.floor(GemData:getSpawnChance(i)*1000)/10 .. "%"}, Config.uifont, self.statsTextHeight, self.chanceX, y, SCREEN_WIDTH * 0.2, self.statsTextHeight, "center", "center")
    end
end

function runInfo:update(dt)
    self.transform:update(dt)
    self.deactivateButton:update(dt)
end

function runInfo:draw()
    self.activateButton:draw()
    self:drawOverlay()
    self:drawContainer()
    self:drawStats()
    self.deactivateButton:draw()
end

return runInfo