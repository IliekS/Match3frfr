require("core.transform")


function Gem(gemIdx, localX, localY, gameBoard)
    local drawable = Drawable()
    drawable.width, drawable.height = gameBoard.cellSize * Config.gemSize, gameBoard.cellSize * Config.gemSize
    drawable.color = {1,1,1,1}
    drawable.sprite = GemData[gemIdx].sprite

    local globalX, globalY = gameBoard:localToGlobalPos(localX, localY)
    local transform = Transform(
        globalX,
        globalY - (gameBoard.bottom - gameBoard.top),
        0,
        0,
        globalX,
        globalY,
        Config.gemMomentum,
        Config.gemSpeed
    )
    transform.rm = Config.gemRM
    transform.rs = Config.gemRS
    transform.sm = Config.gemSM
    transform.ss = Config.gemSS

    local gem = {
        drawable = drawable,
        transform = transform,
        gemIdx = gemIdx,
        worth = GemData[gemIdx].worth,
        noMoveTime = Config.gemNoMoveTime,
        noMoveTimer = 0.05,
        isDrawn = true,
        isSwappable = true,
        boardX = Utils.round(localX),
        boardY = Utils.round(localY)
    }

    local gemData = GemData[gemIdx]

    local enhancementChance = gemData.goldChance + gemData.tokenChance + gemData.repeatChance

    enhancementChance = math.min(0.8, enhancementChance) + 1

    local chances = {
        ["gold"] = gemData.goldChance + 0.5,
        ["token"] = gemData.tokenChance + 0.5,
        ["repeat"] = gemData.repeatChance + 0.5
    }

    if math.random() <= enhancementChance then
        gem.enhancement = Utils.pickRandom(chances)
    end

    function gem:getLocalPos()
        return gameBoard:globalToLocalPos(self.transform.x, self.transform.y)
    end

    function gem:isStationary()
        return math.abs(self.transform.x - self.transform.targetx) < gameBoard.cellSize * 0.1 and
            math.abs(self.transform.y - self.transform.targety) < gameBoard.cellSize * 0.1
    end

    function gem:triggerVibrate()
        self.transform:vibrate(Config.triggerVibrateRI, Config.triggerVibrateSI)
    end

    function gem:smallVibrate()
        self.transform:vibrate(0.5)
    end

    function gem:select()
        self.transform.s = 1
        self.transform.targets = Config.gemEnlarge
        self.transform.sv = Config.gemSS
    end

    function gem:unselect()
        self.transform.targets = 1
    end

    function gem:bulge()
        self.transform:bulge()
    end

    function gem:update(dt)
        --self.transform.vx = math.min(self.transform.vx, Config.maxGemSpeed)
        --self.transform.vy = math.min(self.transform.vy, Config.maxGemSpeed)
        local globalX, globalY = gameBoard:localToGlobalPos(self.boardX, self.boardY)
        self.transform.targetx, self.transform.targety = globalX, globalY
        self.transform:update(dt)
    end


    function gem:drawFunction()
        love.graphics.draw(
            self.drawable.sprite,
            self.transform.x,
            self.transform.y,
            self.transform.r,
            self.drawable.width / self.drawable.sprite:getWidth() * self.transform.s,
            self.drawable.height / self.drawable.sprite:getHeight() * self.transform.s,
            self.drawable.sprite:getWidth() / 2,
            self.drawable.sprite:getHeight() / 2
        )
    end

    function gem:drawNormal()
        Utils.drawShadow(function() self:drawFunction() end, self.transform.x, self.transform.y, {0,0,0,0.3}, self.drawable.width * 0.075, nil, 1)
        self:drawFunction()
        if self.gemIdx ~= 1 then
            local color = GemData[self.gemIdx].color
            Utils.drawGlowCircle(self.transform.x, self.transform.y, self.drawable.width * 0.5, {color[1], color[2], color[3], 0.5})
        end
    end

    function gem:drawGold()
        Utils.drawShadow(function() self:drawFunction() end, self.transform.x, self.transform.y, {0,0,0,0.3}, self.drawable.width * 0.075, nil, 1)
        Utils.drawOutline(function() self:drawFunction() end, self.drawable.width * 0.04, Config.colors.gold)
        if self.gemIdx ~= 1 then
            local color = Config.colors.gold
            color[4] = 0.8
            Utils.drawGlowCircle(self.transform.x, self.transform.y, self.drawable.width * 0.5, color)
        end
    end

    function gem:drawToken()
        Utils.drawShadow(function() self:drawFunction() end, self.transform.x, self.transform.y, {0,0,0,0.3}, self.drawable.width * 0.075, nil, 1)
        Utils.drawOutline(function() self:drawFunction() end, self.drawable.width * 0.04, Config.colors.token)
        if self.gemIdx ~= 1 then
            local color = Config.colors.token
            color[4] = 0.8
            Utils.drawGlowCircle(self.transform.x, self.transform.y, self.drawable.width * 0.5, color)
        end
    end

    function gem:drawRepeat()
        Utils.drawShadow(function() self:drawFunction() end, self.transform.x, self.transform.y, {0,0,0,0.3}, self.drawable.width * 0.075, nil, 1)
        Utils.drawOutline(function() self:drawFunction() end, self.drawable.width * 0.04, Config.colors[3])
        if self.gemIdx ~= 1 then
            local color = Config.colors[3]
            color[4] = 0.8
            Utils.drawGlowCircle(self.transform.x, self.transform.y, self.drawable.width * 0.5, color)
        end
    end

    local drawFunctions = {
        ["gold"] = gem.drawGold,
        ["token"] = gem.drawToken,
        ["repeat"] = gem.drawRepeat
    }

    function gem:draw()
        if self.isDrawn == false then return end
        if self.enhancement == nil then self:drawNormal() return end
        drawFunctions[self.enhancement](self)
    end

    return gem
end