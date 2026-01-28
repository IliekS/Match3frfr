local Config = {}

--debug
Config.debugMode = true

Config.gameSpeed = 1
Config.originalGameSpeed = 1
Config.targetFPS = 60


--gem physics
Config.gemMomentum = 0.2
Config.gemSpeed = 800
Config.gemRM = 0.03
Config.gemRS = 200
Config.gemSM = 0.02
Config.gemSS = 300
Config.gemRK = 3000
Config.gemRD = 10
Config.gemVibrateRV = 10
Config.gemEnlarge = 1.1
Config.gemDropAcc = 10000
Config.maxGemSpeed = 9999999
Config.gemNoMoveTime = 0.2
Config.boardNoActionTime = 1
Config.gemSize = 0.8
Config.swapTime = 0.2
Config.mineTime = 0.5
Config.matchTime = 0.8

--gem destroy
Config.destroyGemDecayTime = 2
Config.destroyGemAcc = 20
Config.destroyGemSpeed = 1.5
Config.destroyGemRV = 0.5

--gem scoring
Config.scoreDecayTime = 0.2
Config.scoreTextColor = {1, 231/255, 0, 1}
Config.scoreOutlineColor = {1, 231/255, 0, 1}
Config.scoreScrollTime = 0.5
Config.scorePauseTime = 1
Config.gemRanking = {1,2,3,7,4,6,5}

--map
Config.maxStoneSpawnRate = 0.4
Config.maxGemSpawnRate = 0.2
Config.maxGoldSpawnRate = 0.2
Config.stoneGemSpawnRate = 0.2
Config.maxSpawnRateLevel = 10


--UI
Config.boardTopLimit = SCREEN_HEIGHT * 0.5 - (SCREEN_WIDTH * 0.7 * 1.2) * 0.5
Config.boardBottomLimit = SCREEN_HEIGHT * 0.5 + (SCREEN_WIDTH * 0.7 * 1.2) * 0.5
Config.boardLeftLimit = SCREEN_WIDTH * 0.2
Config.boardRightLimit = SCREEN_WIDTH * 0.8
Config.button = {}
Config.button.x = SCREEN_WIDTH * 0.75
Config.button.y = Config.boardBottomLimit + SCREEN_WIDTH*0.1
Config.button.width = SCREEN_WIDTH*0.3
Config.button.height = SCREEN_WIDTH*0.12
Config.containerColor = {0.3, 0.3, 0.3, 0.9}
Config.tokenColor = {120/255, 191/255, 50/255, 1}
Config.resultsTime = 0.5
Config.uifont = love.graphics.newFont("assets/fonts/MotionControl.otf", 96)
Config.uiMomentum = 0.6
Config.uiSpeed = 600
Config.uiRM = 0.4
Config.uiRS = 200
Config.uiSM = 0.6
Config.uiSS = 100
Config.uiRK = 3000
Config.uiRD = 10
Config.uiVibrateRI = 0.4
Config.uiVibrateSI = 0.9

Config.itemSpeed = 1000
Config.itemWidth = SCREEN_WIDTH * 0.1
Config.descriptionWidth = SCREEN_WIDTH * 0.28
Config.descriptionFontSize = SCREEN_WIDTH * 0.035
Config.buyPulseTime = 1
Config.triggerVibrateRI = 0.4
Config.triggerVibrateSI = 7
Config.itemTextAnimTime = 1

Config.colors = {
    [1] = {87/255, 182/255, 255/255, 1},
    [2] = {99/255, 255/255, 102/255},
    [3] = {255/255, 87/255, 87/255},
    --gold = {1, 231/255, 0, 1},
    gold = {252/255, 212/255, 78/255, 1},
    uiGrey = {0.3, 0.3, 0.3, 1},
    token = {120/255, 191/255, 50/255, 1},
    score = {1, 231/255, 0, 1},
}

Config.goldColor = {255/255, 213/255, 97/255, 1}

return Config