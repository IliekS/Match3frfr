require("core.transform")
require("core.interactable")
require("ui.uiElements")
local glyphStrings = require("ui.glyphStrings")


local map = {}

map.transform = Transform(
    -SCREEN_WIDTH/2,
    SCREEN_HEIGHT/2,
    0,
    0,
    -SCREEN_WIDTH/2,
    SCREEN_HEIGHT/2,
    Config.uiMomentum,
    Config.uiSpeed
)

map.container = Container(
    map.transform.x,
    map.transform.y,
    SCREEN_WIDTH * 0.95,
    SCREEN_WIDTH * 0.95,
    {0,0,0,0}
)
map.container.sprite = Assets.image("assets/sprites/ui/map.png")
map.isActive = false

function map:activate()
    self.isActive = true
    self.transform.targetx = SCREEN_WIDTH/2
end

function map:deactivate()
    self.isActive = false
    self.transform.targetx = -SCREEN_WIDTH/2
end


map.grid = {}
map.columns = 9
map.rows = 9

local mapCellTypes = {
    ["dirt"] = {
        name = "Normal Mine",
        description = {},
    },
    ["stone"] = {
        name = "Stone Mine",
        description = {{1,1,1,-1}, glyphStrings.gems[1], {1,1,1,1}, " are more common in this mine"},
        action = function(self)
            GemData[1].spawnRate = GemData[1].spawnRate + 3
        end,
        sprite = Assets.image("assets/sprites/map/stone.png")
    },
    ["ruby"] = {
        name = "Ruby Mine",
        description = {{1,1,1,-1}, glyphStrings.gems[2], {1,1,1,1}, " are more common in this mine"},
        action = function(self)
            GemData[2].spawnRate = GemData[2].spawnRate + 2
        end,
        sprite = Assets.image("assets/sprites/map/ruby.png")
    },
    ["emerald"] = {
        name = "Emerald Mine",
        description = {{1,1,1,-1}, glyphStrings.gems[4], {1,1,1,1}, " are more common in this mine"},
        action = function(self)
            GemData[4].spawnRate = GemData[4].spawnRate + 2
        end,
        sprite = Assets.image("assets/sprites/map/emerald.png")
    },
    ["diamond"] = {
        name = "Diamond Mine",
        description = {{1,1,1,-1}, glyphStrings.gems[5], {1,1,1,1}, " are more common in this mine"},
        action = function(self)
            GemData[5].spawnRate = GemData[5].spawnRate + 2
        end,
        sprite = Assets.image("assets/sprites/map/diamond.png")
    },
    ["gold"] = {
        name = "Gold Mine",
        description = {{1,1,1,1}, "Gold gems can spawn in this mine"},
        action = function(self)
            for i = 2, 7 do
                GemData[i].goldChance = GemData[i].goldChance + 0.1
            end
        end,
        sprite = Assets.image("assets/sprites/map/gold.png")
    }
}

map.mapCellTypes = mapCellTypes


function map:getStoneSpawnRate(x, y)
    if x == 1 or x == map.columns then return 0 end
    if y <= 2 then return 0 end
    local spawnRate = Config.maxStoneSpawnRate * math.min(y/Config.maxSpawnRateLevel, 1)
    return spawnRate
end

function map:getGoldSpawnRate(x, y)
    if x == 1 or x == map.columns then return 0 end
    if y == 1 then return 0 end
    local spawnRate = Config.maxGoldSpawnRate * math.min(y/Config.maxSpawnRateLevel, 1)
    return spawnRate
end

function map:getGemSpawnRate(x, y)
    if x == 1 or x == map.columns then return 0 end
    if y == 1 then return 0 end
    local spawnRate = Config.maxGemSpawnRate * math.min(y/Config.maxSpawnRateLevel, 1)
    if self.grid[x-1] and self.grid[x-1][y] and self.grid[x-1][y].type == "stone" then
        spawnRate = spawnRate + Config.maxGemSpawnRate
    end
    if self.grid[x+1] and self.grid[x+1][y] and self.grid[x+1][y].type == "stone" then
        spawnRate = spawnRate + Config.maxGemSpawnRate
    end
    if self.grid[x][y-1] and self.grid[x][y-1].type == "stone" then
        spawnRate = spawnRate + Config.maxGemSpawnRate
    end
    return spawnRate
end


function map:generateRow()
    for x = 1, map.columns do
        local cell = {
            isExplored = false,
            type = "dirt"
        }
        table.insert(map.grid[x], cell)
    end
    local y = #self.grid[1]
    for x = 2, map.columns-1 do
        if math.random() < self:getStoneSpawnRate(x, y) then
            self.grid[x][y].type = "stone"
        end
    end
    for x = 2, map.columns-1 do
        if self.grid[x][y].type == "dirt" then
            if math.random() < self:getGemSpawnRate(x, y) then
                if math.random() < 0.25 then
                    self.grid[x][y].type = "diamond"
                else
                    if math.random() < 0.5 then
                        self.grid[x][y].type = "ruby"
                    else
                        self.grid[x][y].type = "emerald"
                    end
                end
            end
        end
    end
    for x = 2, map.columns-1 do
        if self.grid[x][y].type == "dirt" then
            if math.random() < self:getGoldSpawnRate(x, y) then
                self.grid[x][y].type = "gold"
            end
        end
    end
end

function map:generate()
    for x = 1, map.columns do
        map.grid[x] = {}
    end
    for y = 1, map.rows do
        self:generateRow()
    end
end

map:generate()


map.grid.width = 0.7 * map.container.width
map.grid.cellSize = map.grid.width / map.columns
map.grid.height = map.grid.width
map.grid.offset = -2
map.grid.helperArrowAnim = {}
map.grid.helperArrowAnim.timer = 0
map.grid.helperArrowAnim.time = 1

function map:localToGlobalPos(x, y)
    local cellSize = self.grid.cellSize
    local globalX = self.container.x - self.grid.width/2 + (x - 0.5) * cellSize
    local globalY = self.container.y - self.grid.width/2 + (y - 0.5) * cellSize
    return globalX, globalY
end

function map:globalToLocalPos(globalX, globalY)
    local cellSize = self.grid.cellSize
    local localX = (globalX - (self.container.x - self.grid.width/2)) / cellSize + 0.5
    local localY = (globalY - (self.container.y - self.grid.width/2)) / cellSize + 0.5
    return localX, localY
end


map.interactable = Interactable(map.container.x - map.grid.width/2, map.container.y - map.grid.height/2, map.grid.width, map.grid.height)

IM:addInteractable("mapInteractable", map.interactable)

function map.interactable:update(dt)
    self.x = map.container.x - map.grid.width/2
    self.y = map.container.y - map.grid.height/2
    self.width = map.grid.width
    self.height = map.grid.height
end

function map.interactable:onPress(mX, mY)
    local localX, localY = map:globalToLocalPos(mX, mY)
    localX = Utils.round(localX)
    localY = Utils.round(localY)
    if localX < 1 or localX > map.columns or localY < 1 or localY > map.rows then return end
    map.grid:selectCell(localX, localY)
end

function map.grid:selectCell(x, y)
    self.cellSelected = nil
    if y + self.offset < 1 then return end
    if y < 1 then return end
    if y + self.offset > map.rows then return end
    if y > map.rows then return end
    if x < 2 then return end
    if x > map.columns - 1 then return end
    self.cellSelected = {x = x, y = y + self.offset}
end

function map.grid:isCellSelectedValid()
    if self.cellSelected == nil then return false end
    if math.abs(PlayerData.currMapPos.x - self.cellSelected.x) + math.abs(PlayerData.currMapPos.y - self.cellSelected.y) > 1 then return false end
    return true
end

map.selectMineButton = TextButton(
    Config.button.x,
    Config.button.y,
    Config.button.width,
    Config.button.height,
    Config.colors.gold,
    "Start Mining",
    Config.uifont
)

IM:addInteractable("selectMineButton", map.selectMineButton)


function map.selectMineButton:update(dt)
    if map.grid.cellSelected == nil then
        self.textObject.coloredText = {{0.7, 0.7, 0.7, 1}, "Select a Mine"}
        self.isActive = false
        self.color = {0.3, 0.3, 0.3, 1}
        self.textObject.fontSize = self.height * 0.4
        return
    end
    if map.grid:isCellSelectedValid() then
        self.isActive = true
        self.color = Config.colors.gold
        if map.grid[map.grid.cellSelected.x][map.grid.cellSelected.y].isExplored then
            self.textObject.fontSize = self.height * 0.4
            self.textObject.coloredText = {{1,1,1,1}, "Go Here (-1", {1,1,1,-1}, glyphStrings.meat, {1,1,1,1}, ")"}
        else
            self.textObject.fontSize = self.height * 0.5
            self.textObject.coloredText = {{1,1,1,1}, "Start Mining"}
        end
    else
        self.isActive = false
        self.color = {0.3, 0.3, 0.3, 1}
        self.textObject.coloredText = {{0.7, 0.7, 0.7, 1}, "Too Far"}
        self.textObject.fontSize = self.height * 0.5
    end
end

function map.selectMineButton:action()
    if not map.grid:isCellSelectedValid() then return end
    if map.grid[map.grid.cellSelected.x][map.grid.cellSelected.y].isExplored then
        if PlayerData.currHunger < 1 then return end
        PlayerData:useHunger(1)
        PlayerData.currMapPos = map.grid.cellSelected
    else
        if map.grid[map.grid.cellSelected.x][map.grid.cellSelected.y].mineAction then
            map.grid[map.grid.cellSelected.x][map.grid.cellSelected.y]:mineAction()
        end
        PlayerData.currMapPos = map.grid.cellSelected
        map.grid[map.grid.cellSelected.x][map.grid.cellSelected.y].isExplored = true
        SM:setState("mine")
    end
    map.grid.cellSelected = nil
end

function map:update(dt)
    self.transform:update(dt)
    self.container.x = self.transform.x
    self.container.y = self.transform.y
    self.grid.helperArrowAnim.timer = self.grid.helperArrowAnim.timer + dt
    if self.grid.helperArrowAnim.timer >= self.grid.helperArrowAnim.time then
        self.grid.helperArrowAnim.timer = 0
    end
    map.selectMineButton:update(dt)
end

local fadeCanvas = love.graphics.newCanvas(map.grid.width, map.grid.height)
local shader = love.graphics.newShader("assets/shaders/fade.glsl")

function map.grid:drawCells()
    local cellSize = self.cellSize
    
    local canvasOffsetX = map.container.x - self.width/2
    local canvasOffsetY = map.container.y - self.height/2
    love.graphics.setCanvas(fadeCanvas)
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.setColor(194/255, 234/255, 255/255, 1)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    love.graphics.setColor(1, 1, 1, 1)
    --draw cells
    for x = 1, map.columns do
        for y = 1 + self.offset, map.rows + self.offset do
            local globalX, globalY = map:localToGlobalPos(x, y - self.offset)
            globalX = globalX - canvasOffsetX
            globalY = globalY - canvasOffsetY
            if x == 1 or x == map.columns then
                if y == 1 then
                    love.graphics.draw(
                        Assets.image("assets/sprites/map/grass.png"),
                        globalX - cellSize/2,
                        globalY - cellSize/2,
                        0,
                        cellSize / Assets.image("assets/sprites/map/grass.png"):getWidth(),
                        cellSize / Assets.image("assets/sprites/map/grass.png"):getHeight()
                    )
                else
                    if y > 1 then
                        love.graphics.draw(
                            Assets.image("assets/sprites/map/dirt.png"),
                            globalX - cellSize/2,
                            globalY - cellSize/2,
                            0,
                            cellSize / Assets.image("assets/sprites/map/dirt.png"):getWidth(),
                            cellSize / Assets.image("assets/sprites/map/dirt.png"):getHeight()
                        )
                    end
                end
                if y >= 1 then
                    love.graphics.draw(
                        Assets.image("assets/sprites/map/fence.png"),
                        globalX - cellSize/2,
                        globalY - cellSize/2,
                        0,
                        cellSize / Assets.image("assets/sprites/map/fence.png"):getWidth(),
                        cellSize / Assets.image("assets/sprites/map/fence.png"):getHeight()
                    )
                end
            else
                if y == 1 then
                    love.graphics.draw(
                        Assets.image("assets/sprites/map/grass.png"),
                        globalX - cellSize/2,
                        globalY - cellSize/2,
                        0,
                        cellSize / Assets.image("assets/sprites/map/grass.png"):getWidth(),
                        cellSize / Assets.image("assets/sprites/map/grass.png"):getHeight()
                    )
                else
                    if y > 1 then
                        love.graphics.draw(
                            Assets.image("assets/sprites/map/dirt.png"),
                            globalX - cellSize/2,
                            globalY - cellSize/2,
                            0,
                            cellSize / Assets.image("assets/sprites/map/dirt.png"):getWidth(),
                            cellSize / Assets.image("assets/sprites/map/dirt.png"):getHeight()
                        )
                    end
                end
                if self[x] and self[x][y] and self[x][y].isExplored then
                    love.graphics.setColor(0,0,0,0.5)
                    love.graphics.rectangle(
                        "fill",
                        globalX - self.cellSize/2,
                        globalY - self.cellSize/2,
                        self.cellSize,
                        self.cellSize
                    )
                    love.graphics.setColor(1,1,1,1)
                end
            end
            if self[x][y] and not self[x][y].isExplored then
                if self[x][y].type ~= "dirt" then
                    local sprite = map.mapCellTypes[self[x][y].type].sprite
                    love.graphics.draw(
                        sprite,
                        globalX - cellSize/2,
                        globalY - cellSize/2,
                        0,
                        cellSize / sprite:getWidth(),
                        cellSize / sprite:getHeight()
                    )
                end
            end
        end
    end

    local fogSize = self.cellSize * 3
    local fogImage = Assets.image("assets/sprites/map/fog.png")
    for x = 1, map.columns do
        for y = 1 + self.offset, map.rows + self.offset do
            if y > 1 and self[x] and self[x][y] and (not self[x][y].isExplored) and
            (not (self[x][y+1] and self[x][y+1].isExplored)) and
            (not (self[x][y-1] and self[x][y-1].isExplored)) and
            (not (self[x+1] and self[x+1][y] and self[x+1][y].isExplored)) and
            (not (self[x+1] and self[x+1][y+1] and self[x+1][y+1].isExplored)) and
            (not (self[x+1] and self[x+1][y-1] and self[x+1][y-1].isExplored)) and
            (not (self[x-1] and self[x-1][y] and self[x-1][y].isExplored)) and
            (not (self[x-1] and self[x-1][y-1] and self[x-1][y-1].isExplored)) and
            (not (self[x-1] and self[x-1][y+1] and self[x-1][y+1].isExplored)) then
                local globalX, globalY = map:localToGlobalPos(x, y - self.offset)
                globalX = globalX - canvasOffsetX
                globalY = globalY - canvasOffsetY
                if Config.debugMode then love.graphics.setColor(1,1,1,0.2) end
                love.graphics.draw(
                    fogImage,
                    globalX - fogSize/2,
                    globalY - fogSize/2,
                    0,
                    fogSize/fogImage:getWidth(),
                    fogSize/fogImage:getWidth()
                )
                love.graphics.setColor(1,1,1,1)
            end
        end
    end

    local playerImage = Assets.image("assets/sprites/map/player.png")
    local playerSize = self.cellSize * 0.8
    local globalX, globalY = map:localToGlobalPos(PlayerData.currMapPos.x, PlayerData.currMapPos.y - self.offset)
    globalX = globalX - canvasOffsetX
    globalY = globalY - canvasOffsetY
    love.graphics.draw(
        playerImage,
        globalX - playerSize/2,
        globalY - playerSize/2,
        0,
        playerSize/playerImage:getWidth(),
        playerSize/playerImage:getWidth()
    )


    love.graphics.setCanvas()
    shader:send("fadeWidth", self.cellSize * 0.5)
    shader:send("cornerRadius", self.cellSize * 0.5)
    shader:send("canvasSize", {self.width, self.height})
    love.graphics.setShader(shader)
    love.graphics.draw(fadeCanvas, canvasOffsetX, canvasOffsetY)
    love.graphics.setShader()
    
end

function map.grid:drawCellHighlight()
    if self.cellSelected == nil then return end
    local lineWidth = self.cellSize * 0.1
    local globalX, globalY = map:localToGlobalPos(self.cellSelected.x, self.cellSelected.y - self.offset)
    if self:isCellSelectedValid() then
        love.graphics.setColor(0,1,0,1)
    else
        love.graphics.setColor(1,0,0,1)
    end
    love.graphics.rectangle(
        "line",
        globalX - self.cellSize/2,
        globalY - self.cellSize/2,
        self.cellSize,
        self.cellSize,
        lineWidth
    )
    love.graphics.setColor(1,1,1,1)
end

function map.grid:drawHelperArrow()
    if PlayerData.level ~= 1 then return end
    if self.cellSelected then return end
    local offset = math.sin(self.helperArrowAnim.timer/self.helperArrowAnim.time * 2 * math.pi) * 0.1
    local x, y = map:localToGlobalPos(PlayerData.currMapPos.x, PlayerData.currMapPos.y + 2 + offset - self.offset)
    local spriteWidth = self.cellSize
    local sprite = Assets.image("assets/sprites/map/arrow.png")
    love.graphics.draw(
        sprite,
        x - spriteWidth/2,
        y - spriteWidth/2,
        0,
        spriteWidth/sprite:getWidth(),
        spriteWidth/sprite:getWidth()
    )
end

function map.grid:draw()
    self:drawCells()
    self:drawCellHighlight()
    self:drawHelperArrow()
end

function map.container:draw()
    Utils.drawShadow(function()
        love.graphics.draw(
            self.sprite,
            self.x - self.width/2,
            self.y - self.width/2,
            0,
            self.width/self.sprite:getWidth(),
            self.width/self.sprite:getWidth()
        )
    end, self.x, self.y)
    love.graphics.draw(
        self.sprite,
        self.x - self.width/2,
        self.y - self.width/2,
        0,
        self.width/self.sprite:getWidth(),
        self.width/self.sprite:getWidth()
    )
end

function map:draw()
    self.container:draw()
    self.grid:draw()
    if self.isActive then
        self.selectMineButton:draw()
    end
end

return map