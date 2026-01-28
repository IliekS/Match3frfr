require("core.transform")
require("core.interactable")

local shop = {}

shop.transform = Transform(
    -SCREEN_WIDTH/2,
    SCREEN_HEIGHT/2,
    0,
    0,
    -SCREEN_WIDTH/2,
    SCREEN_HEIGHT/2,
    Config.uiMomentum,
    Config.uiSpeed
)

shop.container = BorderContainer(
    shop.transform.x,
    shop.transform.y,
    SCREEN_WIDTH * 0.8,
    Config.boardBottomLimit - Config.boardTopLimit,
    {Config.tokenColor[1] * 0.3, Config.tokenColor[2] * 0.3, Config.tokenColor[3] * 0.3, 1},
    Config.tokenColor
)
shop.shopWidth = shop.container.width * 0.7

shop.container.sprite = Assets.image("assets/sprites/ui/shop.png")

function shop.container:draw()
--[[     Utils.drawOutline(function()
        love.graphics.draw(
            self.sprite,
            self.x - self.width/2,
            self.y - self.width/2,
            0,
            self.width/self.sprite:getWidth(),
            self.width/self.sprite:getWidth()
        )
    end, self.x, self.y, SCREEN_WIDTH * 0.005, {0,0,0,1}) ]]
    --self:drawContainer()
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

shop.isActive = false

shop.xMargin = SCREEN_WIDTH * 0.1
shop.yMargin = SCREEN_WIDTH * 0.075


function shop:getItemPos(index)
    local x = self.transform.x - self.shopWidth/2 + (index-0.5) * (self.shopWidth/PlayerData.shopItemSlots)
    local y = self.transform.y - self.container.width * 0.03
    return x,y
end

shop.foodShop = {}
shop.foodShop.width = shop.container.width * 0.4
shop.drugShop = {}
shop.drugShop.width = shop.container.width * 0.25


function shop:getFoodPos(index)
    local foodShopX = shop.transform.x + shop.container.width * 0.17
    local x = foodShopX - shop.foodShop.width/2 + (index-0.5) * (shop.foodShop.width/PlayerData.shopFoodSlots)
    local y = self.transform.y + self.container.width * 0.3

    return x, y
end

function shop:getDrugPos(index)
    local drugShopX = shop.transform.x - shop.container.width * 0.24
    local x = drugShopX - shop.drugShop.width/2 + (index-0.5) * (shop.drugShop.width/PlayerData.shopDrugSlots)
    local y = self.transform.y + self.container.width * 0.3

    return x, y
end

shop.itemTypes = {
    [1] = Items,
    [2] = Food,
    [3] = Drugs
}

function shop:instantiateItem(itemType, itemIdx, shopIdx)
    local itemTypes = self.itemTypes
    local x, y
    if itemType == 1 then
        x, y = self:getItemPos(shopIdx)
    elseif itemType == 2 then
        x, y = self:getFoodPos(shopIdx)
    elseif itemType == 3 then
        x, y = self:getDrugPos(shopIdx)
    end
    local item = Utils.deepcopy(itemTypes[itemType][itemIdx])
    item.transform.targetx = x
    item.transform.targety = y
    item.transform.x = x
    item.transform.y = y
    item.transform.momentum = 0.2
    item.transform.speed = Config.itemSpeed
    item.transform.sm = Config.gemSM
    item.transform.ss = Config.gemSS
    item.transform.rm = Config.gemRM
    item.transform.rs = Config.gemRS

    return item
end

shop.items = {
}

shop.food = {
    shop:instantiateItem(2, 1, 1),
}
shop.drugs = {
    shop:instantiateItem(3, 1, 1)
}

function shop:buyItem()
    ItemManager:buyItem()
end


function shop:activate()
    self.isActive = true
    self.transform.targetx = SCREEN_WIDTH/2
    self.nextShiftButton:activate()
    self:restockShop()
end

function shop:deactivate()
    self.isActive = false
    self.transform.targetx = -SCREEN_WIDTH/2
    self.nextShiftButton:deactivate()
end

local interactable = Interactable(
    shop.transform.x,
    shop.transform.y,
    shop.container.width,
    shop.container.height
)

shop.interactable = interactable

local nextShiftButton = TextButtonTransform(
    SCREEN_WIDTH * 1.35,
    Config.boardTopLimit - SCREEN_WIDTH * 0.015,
    SCREEN_WIDTH * 0.2,
    SCREEN_WIDTH * 0.075,
    Config.scoreTextColor,
    {{1,1,1,1}, "Next Shift"}
)

shop.nextShiftButton = nextShiftButton

IM:addInteractable("nextShiftButton", nextShiftButton)

function nextShiftButton:action()
    SM:setState("map")
end

function nextShiftButton:activate()
    self.isActive = true
    self.transform.targetx = SCREEN_WIDTH * 0.85
end

function nextShiftButton:deactivate()
    self.isActive = false
    self.transform.targetx = SCREEN_WIDTH * 1.35
end

function shop:getRarityWeight(rarity)
    if rarity == 1 then return 100 end
    if rarity == 2 then return 30 + PlayerData.level end
    if rarity == 3 then return 10 + PlayerData.level * 0.5 end
end

function shop:pickItem(items)
    local totalWeight = 0
    for _, item in ipairs(items) do
        totalWeight = totalWeight + self:getRarityWeight(item.rarity)
    end

    local roll = math.random() * totalWeight
    local acc = 0

    for i, item in ipairs(items) do
        acc = acc + self:getRarityWeight(item.rarity)
        if roll <= acc then
            table.remove(items, i)
            return item
        end
    end
end

function shop:restockItems()
    local pool = Utils.deepcopy(Items)
    local shopSlots = {}

    --remove player items
    local itemIdxToRemove = {}
    for i = 1, #pool do
        for _, item in ipairs(PlayerData.items) do
            if item and pool[i].index == item.index then
                table.insert(itemIdxToRemove, i)
            end
        end
    end
    for i = #itemIdxToRemove, 1, -1 do
        table.remove(pool, itemIdxToRemove[i])
    end
    print(#pool)

    --restock shop
    for i = 1, math.min(PlayerData.shopItemSlots, #pool) do
        local item = self:pickItem(pool)
        shopSlots[i] = self:instantiateItem(1, item.index, i)
    end

    shop.items = shopSlots
    ItemManager.items = shopSlots
end

function shop:restockFood()
    local pool = Utils.deepcopy(Food)
    local foodSlots = {}

    --restock shop
    for i = 1, math.min(PlayerData.shopFoodSlots, #pool) do
        local item = self:pickItem(pool)
        foodSlots[i] = self:instantiateItem(2, item.index, i)
    end

    self.food = foodSlots
end

function shop:restockDrugs()
    local pool = Utils.deepcopy(Drugs)
    local drugSlots = {}

    --restock shop
    for i = 1, math.min(PlayerData.shopDrugSlots, #pool) do
        local item = self:pickItem(pool)
        drugSlots[i] = self:instantiateItem(3, item.index, i)
    end

    self.drugs = drugSlots
end

function shop:restockShop()
    self:restockItems()
    self:restockFood()
    if PlayerData:getTime() == "Morning" then 
        self:restockDrugs()
    end
end

function shop:update(dt)
    self.transform:update(dt)
    self.nextShiftButton:update(dt)
    self.container.x = self.transform.x
    self.container.y = self.transform.y
end

function shop:drawScreenOverlay()
    local alpha = 0.5 * (1 - (math.abs(self.transform.x - SCREEN_WIDTH/2) / SCREEN_WIDTH))
    love.graphics.setColor(0,0,0,alpha)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    love.graphics.setColor(1,1,1,1)
end

function shop:draw()
    --self:drawScreenOverlay()
    self.container:draw()
    self.nextShiftButton:draw()
end

return shop