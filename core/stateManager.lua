require("core.animationManager")
local stateManager = {
    currState = ""
}

stateManager.am = AnimationManager()

function stateManager:checkGameOver()
    if self.currState == "mine" and
        PlayerData.currHunger == 0 and
        PlayerData:getTime() == "Night" and
        GameBoard:isBusy() == false and
        PlayerData.score + PlayerData.scoreToAdd < PlayerData:getTarget() then
        self:setState("gameOver")
        return true
    end
    return false
end

function stateManager:checkShiftEnd()
    if self.currState == "mine" and
        PlayerData.currHunger == 0 and
        GameBoard:isBusy() == false then
        self:setState("results")
    end
end

function stateManager:setState(state)
    if state == self.currState then return end

    self:deactivateAll()
    local anim = Animation(0.5)

    function anim:onComplete()
        if state == "mine" then
            GameBoard:activate()
        elseif state == "results" then
            Results:activate()
        elseif state == "shop" then
            Shop:activate()
        elseif state == "map" then
            Map:activate()
        end
        stateManager.currState = state
    end

    self.am:addAnimation(state, anim)
end

function stateManager:deactivateAll()
    for i, screen in ipairs(Screens) do
        screen:deactivate()
    end
end


function stateManager:update(dt)
    self.am:update(dt)
    self:checkGameOver()
end

function stateManager:draw()
    self.am:draw()
end

return stateManager