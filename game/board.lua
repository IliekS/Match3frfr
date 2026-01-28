require("core.animation")
require("core.animationManager")
require("core.interactable")
require("ui.uiElements")
local matchTypes = require("matchTypes")
local glyphStrings = require("ui.glyphStrings")

local rows = 5
local columns = 4
local gemData = GemData
local im = IM

local board = {}
board.drawable = Drawable(
    Config.boardRightLimit/2 + Config.boardLeftLimit/2,
    Config.boardBottomLimit/2 + Config.boardTopLimit/2,
    SCREEN_WIDTH * 0.7,
    SCREEN_WIDTH * 0.7 * rows/columns,
    {1, 1, 1, 1}
)

board.cellSize = math.min(
    (Config.boardRightLimit - Config.boardLeftLimit)/columns,
    (Config.boardBottomLimit - Config.boardTopLimit)/rows
)

board.drawable.width = board.cellSize * columns
board.drawable.height = board.cellSize * rows
local drawable = board.drawable

board.transform = Transform(
    drawable.x,
    drawable.y,
    0,
    0,
    drawable.x,
    drawable.y,
    Config.uiMomentum,
    Config.uiSpeed
)

board.left = drawable.x - drawable.width / 2
board.right = drawable.x + drawable.width / 2
board.top = drawable.y - drawable.height / 2
board.bottom = drawable.y + drawable.height / 2
board.grid = {}
board.totalRows = rows
board.totalColumns = columns
for i = 1, columns do
    board.grid[i] = {}
    for j = 0, rows do
        board.grid[i][j] = {
            gem = nil,
            tile = nil
        }
    end
end
board.gemData = gemData
board.cellSelected = nil
board.isSwapping = false
board.isMining = false
board.noActionTimer = 0
board.noActionTime = Config.boardNoActionTime
board.isActive = true
function board:activate()
    self.isActive = true
    self.mineButton:activate()
    if Config.debugMode then
        self.endShiftButton:activate()
    end
    self:moveRight()
    self:clearBoard()
    self.noActionTimer = 0.5
end

function board:deactivate()
    self.isActive = false
    self.mineButton:deactivate()
    self.endShiftButton:deactivate()
    self:moveLeft()
end

board.interactable = Interactable(drawable.x, drawable.y, drawable.width, drawable.height)
local interactable = board.interactable


board.mineButton = TextButtonTransform(
    Config.button.x,
    Config.button.y,
    Config.button.width,
    Config.button.height,
    {1, 209/255, 82/255, 1},
    {{1,1,1,1}, "Mine (-1", {1,1,1,0}, glyphStrings.meat, {1,1,1,1}, ")"}
)


local mineButton = board.mineButton
mineButton.isActive = false


function mineButton:action()
    if board:isBusy() == true then return end
    if #board:findMatches() == 0 then
        if PlayerData.currSwaps < PlayerData.maxSwaps then
            PlayerData.currSwaps = PlayerData.maxSwaps
            PlayerData:useHunger(1)
        end
    elseif PlayerData.currHunger > 0 then
        board:startMineAnimation()
    end
end

function mineButton:activate()
    self:setTargetPosition(Config.button.x, Config.button.y)
    self.isActive = true
end

function mineButton:deactivate()
    self:setTargetPosition(Config.button.x + SCREEN_WIDTH * 0.5, Config.button.y)
    self.isActive = false
end

im:addInteractable("button", mineButton)


local endShiftButton = TextButtonTransform(
    SCREEN_WIDTH * 0.85,
    Config.boardTopLimit - SCREEN_WIDTH * 0.015,
    SCREEN_WIDTH * 0.2,
    SCREEN_WIDTH * 0.075,
    {255/255, 71/255, 71/255, 1},
    {{1,1,1,1}, "End Shift"}
)

endShiftButton.isActive = false
board.endShiftButton = endShiftButton

im:addInteractable("endShiftButton", endShiftButton)

function endShiftButton:action()
    if board:isBusy() then return end
    SM:setState("results")
end

function endShiftButton:activate()
    self:setTargetPosition(SCREEN_WIDTH * 0.85)
    self.isActive = true
end

function endShiftButton:deactivate()
    self:setTargetPosition(SCREEN_WIDTH * 1.35)
    self.isActive = false
end


function interactable:onPress(mX, mY)
    if board.isActive == false then return end
    if Utils.isPointInRect(mX, mY, self.x, self.y, self.width, self.height) == false then
        board:unselectCell()
    else
        local x, y = board:globalToLocalPos(mX, mY)
        x = Utils.round(x)
        y = Utils.round(y)
        if board.grid[x][y].gem then
            board:selectFirstCell(x, y)
        end
    end
end

function interactable:onHold(mX, mY)
    if board.isActive == false then return end
    if Utils.isPointInRect(mX, mY, self.x, self.y, self.width, self.height) == false then
        return
    end
    local x, y = board:globalToLocalPos(mX, mY)
    x = Utils.round(x)
    y = Utils.round(y)
    board:selectSecondCell(x, y)
end

function interactable:onRelease(mX, mY)
    board:unselectCell()
end

im:addInteractable("board", interactable)

board.am = AnimationManager()

local vibrateAnim = Animation(1, true)

function vibrateAnim:update(dt)
    if board.isMining then return end
    self.timer = self.timer + dt
    if self.timer >= self.time then
        self.timer = 0
    end
    if self.timer ~= 0 then return end
    local matches = board:findMatches()
    local cellsToVibrate = {}
    for x = 1, board.totalColumns do
        cellsToVibrate[x] = {}
    end
    for _, match in pairs(matches) do
        for _, cell in pairs(match) do
            if not cellsToVibrate[cell.x][cell.y] then
                cellsToVibrate[cell.x][cell.y] = true
                board.grid[cell.x][cell.y].gem:smallVibrate()
            end
        end
    end
end
board.am:addAnimation("vibrate", vibrateAnim)

function board:selectFirstCell(boardX, boardY)
    if self.isSwapping then return end
    self.cellSelected = {x = boardX, y = boardY}
    local gem = self.grid[boardX][boardY].gem
    if gem then
        Utils.playAudio(Assets.audio("assets/audio/selectGem.wav"), nil, 0.5)
        gem:select()
    end
end

function board:selectSecondCell(boardX, boardY)
    if self:isBusy() then return end
    if self.cellSelected == nil then return end
    if self.cellSelected.x == boardX and self.cellSelected.y == boardY then return end
    if math.abs(self.cellSelected.x - boardX) + math.abs(self.cellSelected.y - boardY) > 1 then return end
    local cell = self.cellSelected
    self:unselectCell()
    if PlayerData.currHunger > 0 and PlayerData.currSwaps > 0 then
        board:swapGems(cell, {x = boardX, y = boardY})
        PlayerData:useSwap()
    end
end

function board:unselectCell()
    local cell = self.cellSelected
    if cell then
        self.grid[cell.x][cell.y].gem:unselect()
    end
    self.cellSelected = nil
end

function board:swapGems(cell1, cell2)
    if self.grid[cell2.x][cell2.y].gem == nil then
        self.grid[cell2.x][cell2.y].gem = self.grid[cell1.x][cell1.y].gem
        self.grid[cell2.x][cell2.y].gem.boardX = cell2.x
        self.grid[cell2.x][cell2.y].gem.boardY = cell2.y
        self.grid[cell1.x][cell1.y].gem = nil
    else
        Utils.playAudio(Assets.audio("assets/audio/swap.wav"), nil, 0.5)
        local gem1 = Utils.deepcopy(self.grid[cell1.x][cell1.y].gem)
        local gem2 = Utils.deepcopy(self.grid[cell2.x][cell2.y].gem)
        gem1.boardX, gem1.boardY = cell2.x, cell2.y
        gem2.boardX, gem2.boardY = cell1.x, cell1.y
        self.grid[cell2.x][cell2.y].gem = gem1
        self.grid[cell1.x][cell1.y].gem = gem2
    end
end


function board:globalToLocalPos(globalX, globalY)
    local localX = (globalX - self.left)/self.cellSize + 0.5
    local localY = (globalY - self.top)/self.cellSize + 0.5
    return localX, localY
end

function board:localToGlobalPos(localX, localY)
    local globalX = self.left + (localX - 0.5) * self.cellSize
    local globalY = self.top + (localY - 0.5) * self.cellSize
    return globalX, globalY
end


function board:drawCells()
    love.graphics.stencil(function()
        Utils.drawContainer(self.transform.x, self.transform.y, self.drawable.width, self.drawable.height)
    end, "replace", 1)
    love.graphics.setStencilTest("greater", 0)
    for x=1, columns do
        for y=1, rows do
            love.graphics.setColor(84/255, 67/255, 40/255, 0.5)
            if (x+y)%2 == 1 then love.graphics.setColor(64/255, 51/255, 30/255, 0.5) end
            local globalX, globalY = self:localToGlobalPos(x - 0.5, y - 0.5)
            love.graphics.rectangle("fill", globalX, globalY, self.cellSize, self.cellSize)
            love.graphics.setColor(1,1,1,1)
            if self.grid[x][y].drawHighlight then
                love.graphics.setColor(1,1,1,0.15)
                love.graphics.rectangle("fill", globalX, globalY, self.cellSize, self.cellSize)
                love.graphics.setColor(1,1,1,1)
            end
            
            --debug
            if Config.debugMode then
                local gem = self.grid[x][y].gem
                local debugText = ""
                if gem then
                    debugText = gem.transform.rv
                end
                love.graphics.print(debugText, globalX, globalY, 0, 1, 1)
            end
        end
    end
    love.graphics.setStencilTest()
end

function board:drawGems()
    love.graphics.stencil(function()
        board:drawCells()
    end, "replace", 1)
    love.graphics.setStencilTest("greater", 0)
    for x = 1, columns do
        for y = 0, rows do
            local gem = self.grid[x][y].gem
            if gem then
                gem:draw()
            end
        end
    end
    love.graphics.setStencilTest()
end

function board:drawHighlight()
    if self.cellSelected == nil then return end
    local localX, localY = self.cellSelected.x, self.cellSelected.y
    local globalX, globalY = board:localToGlobalPos(localX-0.5, localY-0.5)
    love.graphics.setColor(1,1,1,0.2)
    love.graphics.rectangle("fill", globalX, globalY, self.cellSize, self.cellSize)
    love.graphics.setColor(1,1,1,1)
end

function board:updateNoActionTimer(dt)
--[[         for x, column in ipairs(self.grid) do
        for y, cell in ipairs(column) do
            if cell.gem then
                if cell.gem:isStationary() == false then self.noActionTimer = 0 end
            end
        end
    end ]]
    self.noActionTimer = math.min(self.noActionTimer + dt, self.noActionTime)
    if self.isMining then self.noActionTimer = 0 end
end

function board:isBusy()
    if self.isActive == false then return false end
    if self.noActionTimer >= self.noActionTime then return false end
    return true
end

function board:pickRandomGemIdx()
    local weights = {}
    for gemIdx, data in ipairs(self.gemData) do
        weights[gemIdx] = data.spawnRate
    end
    return Utils.pickRandom(weights)
end

function board:spawnGem(gemIdx, boardX, boardY)
    self.grid[Utils.round(boardX)][Utils.round(boardY)].gem = Gem(gemIdx, boardX, boardY, self)
end

function board:spawnGems()
    for x = 1, self.totalColumns do
        for y = 1, self.totalRows do
            if self.grid[x][y].gem == nil then
                self:spawnGem(self:pickRandomGemIdx(), x, y)
            end
        end
    end
end

function board:dropGems()
    for x = 1, self.totalColumns do
        local offset = 0
        for y = self.totalRows, 1, -1 do
            if self.grid[x][y].gem == nil then
                offset = offset + 1
            elseif offset > 0 then
                self:swapGems({x = x, y = y}, {x = x, y = y+offset})
            end
        end
    end
end

function board:updateGemTransforms(dt)
    for x = 1, self.totalColumns do
        for y = 1, self.totalRows do
            if self.grid[x][y].gem then
                self.grid[x][y].gem:update(dt)
            end
        end
    end
end

function board:updateGems(dt)
    for x = 1, self.totalColumns do
        local offset = 0
        for y = self.totalRows, 1, -1 do
            if self.grid[x][y].gem == nil then
                offset = offset + 1
            elseif offset > 0 then
                self:swapGems({x = x, y = y}, {x = x, y = y+offset})
            end
        end
        for y = 1, self.totalRows do
            if self.grid[x][y].gem == nil then
                self:spawnGem(self:pickRandomGemIdx(), x, y)
            else
                self.grid[x][y].gem:update(dt)
            end
        end
    end
end


function board:findMatches()
    local matches = {}
    if self.isSwapping then return matches end
    for _, gemIdx in ipairs(Config.gemRanking) do
        for i, matchType in pairs(matchTypes) do
            for key, pattern in pairs(matchType.patterns) do
                for x = 1, self.totalColumns - #pattern + 1 do
                    for y = 1, self.totalRows - #pattern[1] + 1 do
                        local match = {}
                        for px = 1, #pattern do
                            for py = 1, #pattern[1] do
                                if pattern[px][py] ~= 0 then
                                    if self.grid[x+px-1][y+py-1].gem == nil then goto continue
                                    elseif self.grid[x+px-1][y+py-1].gem:isStationary() == false then goto continue
                                    elseif gemIdx ~= self.grid[x+px-1][y+py-1].gem.gemIdx then
                                        goto continue
                                    else
                                        table.insert(match, {x = x+px-1, y = y+py-1})
                                    end
                                end
                            end
                        end
                        table.insert(matches, match)
                        ::continue::
                    end
                end
            end
        end
    end
    return matches
end

function board:calculateScore(match)
    local score = 0
    for i, cell in ipairs(match) do
        score = score + self.grid[cell.x][cell.y].gem.worth
    end
    return score
end

board.mineAnimation = {}
board.mineAnimation.time = Config.matchTime
board.mineAnimation.queue = {}

function board.mineAnimation:getDelay(actionIndex)
    return Utils.calculateDelay(Config.matchTime * 0.1, Config.matchTime, 0.12, actionIndex)
end

function board.mineAnimation:getPitch(actionIndex)
    local maxPitch = 1.5
    local k = 0.02
    return math.min(maxPitch, 1 + (actionIndex-1) * k)
end

function board:startMineAnimation()
    PlayerData:useHunger(1)
    local matches = self:findMatches()
    local queue = {}
    local actionIndex = 1

    for _, match in pairs(matches) do
        --gold
        --bonus
        --tokens
        --repeat
        local gemCounts = {
            ["gold"] = 0,
            ["bonus"] = 0,
            ["token"] = 0,
            ["repeat"] = 0
        }
        for __, cell in pairs(match) do
            local gem = board.grid[cell.x][cell.y].gem
            if gem.enhancement then
                gemCounts[gem.enhancement] = gemCounts[gem.enhancement] + 1
            end
        end
        for i = 1, gemCounts["repeat"]+1 do
            if i ~= 1 then
                table.insert(queue, self:repeatAnimation(match, actionIndex, i - 1))
                actionIndex = actionIndex + 1
            end
            table.insert(queue, self:normalScoreAnimation(match, actionIndex))
            actionIndex = actionIndex + 1
            if gemCounts["gold"] > 0 then
                table.insert(queue, self:goldAnimation(match, actionIndex))
                actionIndex = actionIndex + 1
            end
            if gemCounts["token"] > 0 then
                table.insert(queue, self:tokenAnimation(match, actionIndex))
                actionIndex = actionIndex + 1
            end
        end
    end
    --table.insert(queue, self:destroyGemsAnimation(matches))
    table.insert(queue, self:endMineAnimation(matches))
    self.mineAnimation.queue = queue
end

function board:normalScoreAnimation(match, actionIndex)
    local animTime = self.mineAnimation:getDelay(actionIndex)
    local pitch = self.mineAnimation:getPitch(actionIndex)
    local score = self:calculateScore(match)
    local scoreAnim = Animation(animTime)
    local mid = Utils.getMiddle(match)
    local x, y = self:localToGlobalPos(mid.x, mid.y)
    local textSize = self.cellSize * 0.6
    scoreAnim.textObject = TextWithOutline(
        {Config.scoreTextColor, "$" .. score},
        Config.uifont,
        textSize,
        x,
        y,
        self.cellSize * 4,
        self.cellSize * 2,
        "center",
        "center",
        {1, 82/255, 82/255, 1},
        self.cellSize * 0.03
    )
    AddTextObjectTransform(scoreAnim.textObject)
    scoreAnim.textObject.transform:vibrate(Config.uiVibrateRI, Config.uiVibrateSI)

    function scoreAnim:update(dt)
        scoreAnim.textObject.transform:update(dt)
        scoreAnim.textObject.rotation = scoreAnim.textObject.transform.r
        scoreAnim.textObject.fontSize = textSize * scoreAnim.textObject.transform.s
        if self.timer == 0 then
            local gemIdx = board.grid[match[1].x][match[1].y].gem.gemIdx
            Utils.playAudio(gemData[gemIdx].audio, pitch)
            PlayerData:addScore(score)
            for _, cell in pairs(match) do
                board.grid[cell.x][cell.y].gem:triggerVibrate()
            end
        end
        self.timer = math.min(self.timer + dt, self.time)
        for x, column in pairs(board.grid) do
            for y, cell in pairs(column) do
                cell.drawHighlight = false
            end
        end
        for _, cell in pairs(match) do
            board.grid[cell.x][cell.y].drawHighlight = true
        end
    end

    function scoreAnim:draw()
        self.textObject:draw()
    end
    return scoreAnim
end

function board:repeatAnimation(match, actionIndex, repeatIndex)
    local animTime = self.mineAnimation:getDelay(actionIndex)
    local pitch = self.mineAnimation:getPitch(actionIndex)
    local repeatAnim = Animation(animTime)
    local mid = Utils.getMiddle(match)
    local x, y = self:localToGlobalPos(mid.x, mid.y)
    local textSize = self.cellSize * 0.6
    repeatAnim.textObject = TextWithOutline(
        {Config.scoreTextColor, "Again!"},
        Config.uifont,
        textSize,
        x,
        y,
        self.cellSize * 4,
        self.cellSize * 2,
        "center",
        "center",
        {1, 82/255, 82/255, 1},
        self.cellSize * 0.03
    )
    AddTextObjectTransform(repeatAnim.textObject)
    repeatAnim.textObject.transform:vibrate(Config.uiVibrateRI, Config.uiVibrateSI)

    function repeatAnim:update(dt)
        repeatAnim.textObject.transform:update(dt)
        repeatAnim.textObject.rotation = repeatAnim.textObject.transform.r
        repeatAnim.textObject.fontSize = textSize * repeatAnim.textObject.transform.s
        if self.timer == 0 then
            local gemIdx = board.grid[match[1].x][match[1].y].gem.gemIdx
            Utils.playAudio(Assets.audio("assets/audio/repeat.wav"), pitch)
            local repeatGems = {}
            for _, cell in pairs(match) do
                local gem = board.grid[cell.x][cell.y].gem
                if gem.enhancement == "repeat" then
                    table.insert(repeatGems, gem)
                end
            end
            repeatGems[repeatIndex]:triggerVibrate()
        end
        self.timer = math.min(self.timer + dt, self.time)
        for x, column in pairs(board.grid) do
            for y, cell in pairs(column) do
                cell.drawHighlight = false
            end
        end
        for _, cell in pairs(match) do
            board.grid[cell.x][cell.y].drawHighlight = true
        end
    end

    function repeatAnim:draw()
        self.textObject:draw()
    end
    return repeatAnim
end

local glyphStrings = require("ui.glyphStrings")

function board:goldAnimation(match, actionIndex)
    local animTime = self.mineAnimation:getDelay(actionIndex)
    local pitch = self.mineAnimation:getPitch(actionIndex)
    local goldAnim = Animation(animTime)
    local mid = Utils.getMiddle(match)
    local x, y = self:localToGlobalPos(mid.x, mid.y)
    local worthIncrease = 0
    local goldGems = {}
    for _, cell in pairs(match) do
        local gem = self.grid[cell.x][cell.y].gem
        if gem.enhancement == "gold" then
            worthIncrease = worthIncrease + GemData[gem.gemIdx].baseWorth * 0.5
            table.insert(goldGems, gem)
        end
    end
    goldAnim.textObject = TextWithOutline(
        {{1,1,1,0}, glyphStrings.gems[goldGems[1].gemIdx], {1,1,1,1}, " +$" .. worthIncrease},
        Config.uifont,
        self.cellSize * 0.5,
        x,
        y,
        self.cellSize * 4,
        self.cellSize * 2,
        "center",
        "center",
        {1, 82/255, 82/255, 1},
        self.cellSize * 0.03
    )

    function goldAnim:update(dt)
        if self.timer == 0 then
            Utils.playAudio(Assets.audio("assets/audio/gold.wav"), pitch)
            for _, gem in ipairs(goldGems) do
                GemData:gold(gem.gemIdx)
                gem:triggerVibrate()
            end
        end
        self.timer = math.min(self.timer + dt, self.time)
    end

    function goldAnim:draw()
        self.textObject:draw()
    end

    return goldAnim
end

function board:tokenAnimation(match, actionIndex)
    local animTime = self.mineAnimation:getDelay(actionIndex)
    local pitch = self.mineAnimation:getPitch(actionIndex)
    local tokenAnim = Animation(animTime)
    local mid = Utils.getMiddle(match)
    local x, y = self:localToGlobalPos(mid.x, mid.y)
    local tokens = 0
    local tokenGems = {}
    for _, cell in pairs(match) do
        local gem = self.grid[cell.x][cell.y].gem
        if gem.enhancement == "token" then
            tokens = tokens + 1
            table.insert(tokenGems, gem)
        end
    end
    tokenAnim.textObject = TextWithOutline(
        {{1,1,1,1}, " +" .. tokens, {1,1,1,0}, glyphStrings.token},
        Config.uifont,
        self.cellSize * 0.5,
        x,
        y,
        self.cellSize * 4,
        self.cellSize * 2,
        "center",
        "center",
        Config.colors.token,
        self.cellSize * 0.03
    )

    function tokenAnim:update(dt)
        if self.timer == 0 then
            PlayerData:addTokens(tokens, true, pitch)
            for _, gem in ipairs(tokenGems) do
                GemData:gold(gem.gemIdx)
                gem:triggerVibrate()
            end
        end
        self.timer = math.min(self.timer + dt, self.time)
    end

    function tokenAnim:draw()
        self.textObject:draw()
    end

    return tokenAnim
end

function board:destroyGemsAnimation(matches)
    local destroyAnim = Animation(self.mineAnimation.time)
    function destroyAnim:update(dt)
        if self.timer == 0 then
            board:destroyMatchedGems(matches)
            Config.gameSpeed = Config.originalGameSpeed
        end
        self.timer = self.timer + dt
    end
    return destroyAnim
end

function board:endMineAnimation(matches)
    local endAnim = Animation(0.1)
    function endAnim:update(dt)
        if self.timer == 0 then
            board:destroyMatchedGems(matches)
            Config.gameSpeed = Config.originalGameSpeed
        end
        self.timer = self.timer + dt
        if self.timer >= self.time then
            board:startScoreScrollAnimation()
        end
    end
    return endAnim
end

function board:updateMineAnimation(dt)
    if #self.mineAnimation.queue == 0 then self.isMining = false return end
    self.isMining = true
    local anim = self.mineAnimation.queue[1]
    anim:update(dt)
    if anim.timer >= anim.time then
        table.remove(self.mineAnimation.queue, 1)
    end
end

function board:drawMineAnimation()
    if #self.mineAnimation.queue == 0 then self.isMining = false return end
    if self.mineAnimation.queue[1].draw then
        self.mineAnimation.queue[1]:draw()
    end
end


function board:destroyMatchedGems(matches)
    for x, column in pairs(board.grid) do
        for y, cell in pairs(column) do
            cell.drawHighlight = false
        end
    end
    Utils.playAudio(Assets.audio("assets/audio/stone.wav"))
    local destroyedGems = {}
    for i, match in pairs(matches) do
        for j, cell in pairs(match) do
            if self.grid[cell.x][cell.y].gem ~= nil then
                table.insert(destroyedGems, self.grid[cell.x][cell.y].gem)
            end
            self:startDestroyGemAnimation(cell)
        end
    end
    ItemManager:triggerGemDestroyItems(destroyedGems)
end

function board:startDestroyGemAnimation(cell)
    local anim = Animation(Config.destroyGemDecayTime)
    local gem = self.grid[cell.x][cell.y].gem
    if gem == nil then return end
    anim.sprite = gemData[gem.gemIdx].sprite
    anim.x = gem.transform.x
    anim.y = gem.transform.y
    anim.r = 0
    anim.rv = Utils.randomFloat(-Config.destroyGemRV, Config.destroyGemRV)
    anim.vx = math.cos(Utils.randomFloat(-math.pi,0)) * Config.destroyGemSpeed * self.cellSize
    anim.vy = math.sin(Utils.randomFloat(-math.pi,0)) * Config.destroyGemSpeed * self.cellSize
    anim.ay = Config.destroyGemAcc * self.cellSize
    anim.width = self.cellSize * Config.gemSize
    self.grid[cell.x][cell.y].gem = nil

    function anim:update(dt)
        self.timer = math.min(self.timer + dt, self.time)
        self.vy = self.vy + self.ay * dt
        self.x = self.x + self.vx * dt
        self.y = self.y + self.vy * dt
        self.r = self.r + self.rv * dt
    end

    function anim:draw()
        love.graphics.setColor(1,1,1,1-self.timer/self.time)
        love.graphics.draw(
            self.sprite,
            self.x - self.width/2,
            self.y - self.width/2,
            self.r,
            self.width/self.sprite:getWidth(),
            self.width/self.sprite:getHeight()
        )
        love.graphics.setColor(1,1,1,1)
    end

    self.am:addAnimation(cell, anim)
end

function board:startScoringAnimation(match, matchNumber)
    local score = self:calculateScore(match)
    local scoreAnim = Animation(Config.matchTime)
    local mid = Utils.getMiddle(match)
    local x, y = self:localToGlobalPos(mid.x, mid.y)
    scoreAnim.textObject = TextWithOutline(
        {Config.scoreTextColor, "$" .. score},
        Config.uifont,
        self.cellSize * 0.6,
        x,
        y,
        self.cellSize * 4,
        self.cellSize * 2,
        "center",
        "center",
        {1, 82/255, 82/255, 1},
        self.cellSize * 0.03
    )
    for i, cell in ipairs(match) do
        board.grid[cell.x][cell.y].gem:scoreAction()
    end
    PlayerData:addScore(score)
    local gemIdx = self.grid[match[1].x][match[1].y].gem.gemIdx
    Utils.playAudio(gemData[gemIdx].audio, 1 + (matchNumber-1) * 0.1)

    function scoreAnim:update(dt)
        self.timer = math.min(self.timer + dt, self.time)
        if self.timer >= self.time then
            self:onComplete()
        end
        for x, column in pairs(board.grid) do
            for y, cell in pairs(column) do
                cell.drawHighlight = false
            end
        end
        for _, cell in pairs(match) do
            board.grid[cell.x][cell.y].drawHighlight = true
        end
    end

    function scoreAnim:draw()
        for _, cell in pairs(match) do
            --board:drawCellHighlight(cell, {1,1,1, 0.2})
        end
        self.textObject:draw()
    end
    self.am:addAnimation(match, scoreAnim)
    return Config.matchTime
end

function board:startScoreScrollAnimation()
    if self.am.animations["scoreScroll"] then
        self.am.animation["scoreScroll"].timer = self.am.animation["scoreScroll"].time
    end
    local anim = Animation(Config.scorePauseTime + Config.scoreScrollTime)
    local initialScoreToAdd = PlayerData.scoreToAdd
    local initialScore = PlayerData.score
    function anim:update(dt)
        self.timer = math.min(self.timer + dt, self.time)
        if self.timer > Config.scorePauseTime then
            PlayerData.score = Utils.round(initialScore + initialScoreToAdd * (self.timer-Config.scorePauseTime)/Config.scoreScrollTime)
            PlayerData.scoreToAdd = Utils.round(initialScoreToAdd * (1 - (self.timer-Config.scorePauseTime)/Config.scoreScrollTime))
        end
        if self.timer >= self.time then
            self:onComplete()
        end
    end

    self.am:addAnimation("scoreScroll", anim)
end

function board:clearBoard()
    for i, column in ipairs(self.grid) do
        for j, cell in ipairs(column) do
            cell.gem = nil
        end
    end
end

function board:moveLeft()
    self.transform.targetx = -SCREEN_WIDTH/2
end

function board:moveRight()
    self.transform.targetx = SCREEN_WIDTH/2
end

function board:drawCellOutline(cell, color, thickness)
    color = color or {1,1,1,1}
    love.graphics.setColor(color)
    local thickness = thickness or self.cellSize * 0.07
    local radius = self.cellSize * 0.1
    local size = self.cellSize * 0.9
    local x, y = self:localToGlobalPos(cell.x, cell.y)
    love.graphics.setLineWidth(thickness)
    love.graphics.rectangle("line", x-size/2, y-size/2, size, size, radius)
    love.graphics.setColor(1,1,1,1)
end

function board:drawCellHighlight(cell, color)
    color = color or {1,1,1,1}
    love.graphics.setColor(color)
    local size = self.cellSize * 1
    local x, y = self:localToGlobalPos(cell.x, cell.y)
    love.graphics.rectangle("fill", x-size/2, y-size/2, size, size)
    love.graphics.setColor(1,1,1,1)
end

function board:draw()
    self:drawCells()
    self:drawGems()
    if Config.debugMode then
        self:drawHighlight()
    end
    self:drawMineAnimation()
    self.mineButton:draw()
    self.endShiftButton:draw()
    self.am:draw()
end

function board:updateLeft()
    self.left = self.transform.x - self.cellSize * self.totalColumns/2
end

function board:update(dt)
    self.am:update(dt)
    self:updateLeft()
    self.transform:update(dt)
    self.mineButton:update(dt)
    self.endShiftButton:update(dt)
    self:updateGemTransforms(dt)
    self:updateMineAnimation(dt)
    if self:isBusy() == false then
        self:dropGems()
        self:spawnGems()
    end
    self:updateNoActionTimer(dt)

    if PlayerData.score >= PlayerData:getTarget() and self.isActive then
        self.endShiftButton:activate()
        if self:isBusy() then
            self.endShiftButton.isActive = false
        else
            self.endShiftButton.isActive = true
        end
    end
end

return board