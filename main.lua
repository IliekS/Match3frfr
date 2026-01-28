Assets = require("assets")
Utils = require("libs.utils")
GemData = require("game.gemData")
IM = require("core.inputManager")
SM = require("core.stateManager")
AM = require("core.animationManager")
--local tick = require("libs.tick")
require("game.gameState")
require("core.drawable")
require("core.interactable")
require("game.gem")

function love.load()
    math.randomseed(os.time())
    local monitorWidth, monitorHeight = love.window.getDesktopDimensions() --test
    local scale = 1
    love.window.setMode(monitorHeight * 0.4 * scale, monitorHeight*0.9 * scale) -- test
    --love.window.setMode(1000,2200, {borderless = true})
    SCREEN_WIDTH, SCREEN_HEIGHT = love.graphics.getWidth(), love.graphics.getHeight()
    Config = require("config")
    Items = require("items.items")
    Food = require("items.food")
    Drugs = require("items.drugs")
    
    PlayerData = require("game.playerData")
    GameBoard = require("game.board")
    Results = require("game.results")
    Shop = require("game.shop")
    Map = require("game.map")
    Screens = {
        GameBoard,
        Results,
        Shop,
        Map,
    }
    UM = require("ui.uiManager")
    LoadCanvas()
    ItemManager = require("core.itemManager")

    SM:setState("map")
end

function love.draw()
    UM:drawBackground()
    for i, screen in ipairs(Screens) do
        screen:draw()
    end
    UM:drawForeground()
    UM.playerUI.runInfo:draw()
    ItemManager:draw()

    if Config.debugMode then
        love.graphics.print(tostring(GameBoard:isBusy()), 10, 10)
        love.graphics.print("Mem: " .. collectgarbage("count") .. " KB", 10, 30)
    end
end

function love.mousepressed(x, y)
    IM:activateOnPress(x, y)
end

function love.mousereleased(x, y)
    IM:activateOnRelease(x, y)
end

local FIXED_DT = 1 / 60
local accumulator = 0

function love.update(dt)
    accumulator = accumulator + dt
    while accumulator >= FIXED_DT do
        updateGame(FIXED_DT)  -- ALL game logic here
        accumulator = accumulator - FIXED_DT
    end
end

function updateGame(dt)
    dt = dt * Config.gameSpeed
    if love.mouse.isDown(1) then
        local x, y = love.mouse.getPosition()
        IM:activateOnHold(x, y)
    end
    for i, screen in ipairs(Screens) do
        screen:update(dt)
    end
    SM:update(dt)
    UM:update(dt)
    ItemManager:update(dt)
end
