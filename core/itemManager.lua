require("core.interactable")
local glyphStrings = require("ui.glyphStrings")
local itemManager = {}

function itemManager:getItems()
    return Shop.items
end

function itemManager:getFood()
    return Shop.food
end

function itemManager:getDrugs()
    return Shop.drugs
end

function itemManager:getInventoryItems()
    return PlayerData.items
end

function itemManager:getItemLocations()
    return {
        [1] = PlayerData.items,
        [2] = Shop.items,
        [3] = Shop.food,
        [4] = Shop.drugs
    }
end

itemManager.isHolding = false
itemManager.buyPulseTimer = 0
itemManager.buyPulseTime = Config.buyPulseTime


itemManager.interactable = Interactable(
    SCREEN_WIDTH/2,
    SCREEN_HEIGHT/2,
    SCREEN_WIDTH,
    SCREEN_HEIGHT
)

IM:addInteractable("items", itemManager.interactable)

function itemManager:getAllItems()
    local allItems = {}
    for i, item in ipairs(self:getItems()) do
        table.insert(allItems, item)
    end
    for i, item in ipairs(self:getFood()) do
        table.insert(allItems, item)
    end
    for i, item in ipairs(self:getDrugs()) do
        table.insert(allItems, item)
    end
    for i, item in ipairs(self:getInventoryItems()) do
        table.insert(allItems, item)
    end
    return allItems
end

function itemManager:getShopItems()
    local shopItems = {}
    for i, item in ipairs(self:getItems()) do
        table.insert(shopItems, item)
    end
    for i, item in ipairs(self:getFood()) do
        table.insert(shopItems, item)
    end
    for i, item in ipairs(self:getDrugs()) do
        table.insert(shopItems, item)
    end

    return shopItems
end

itemManager.itemOriginalTargetX = 0
itemManager.itemOriginalTargetY = 0

function itemManager.interactable:onPress(mx, my)
    itemManager:deselectItem()
    for i, location in ipairs(itemManager:getItemLocations()) do
        for idx, item in ipairs(location) do
            if item and Utils.isPointInRect(mx, my, item.transform.x, item.transform.y, Config.itemWidth, Config.itemWidth) then
                itemManager:selectItem(i, idx)
                itemManager.drawDescription = false
                itemManager.isHolding = true
                return
            end
        end
    end
end

function itemManager.interactable:onHold(mx, my)
    local item = itemManager:getSelectedItem()
    if item then
        item.transform.targetx = mx
        item.transform.targety = my
        itemManager.drawDescription = false
    end
end

function itemManager.interactable:onRelease(mx, my)
    itemManager.drawDescription = true
    itemManager:handleDropItem(mx, my)
end

function itemManager:getSelectedItem()
    if PlayerData.itemIndexSelected == nil then return nil end
    return self:getItemLocations()[PlayerData.itemIndexSelected[1]][PlayerData.itemIndexSelected[2]]
end

function itemManager:selectItem(itemLocation, itemIdx)
    local item = self:getItemLocations()[itemLocation][itemIdx]
    item.transform:bulge()
    PlayerData.itemIndexSelected = {itemLocation, itemIdx}
    item.isSelected = true
end

function itemManager:deselectItem()
    local item = self:getSelectedItem()
    if not item then return end
    item.isSelected = false
    PlayerData.itemIndexSelected = nil
end

itemManager.sellArea = {}
itemManager.sellArea.x = SCREEN_WIDTH/2
itemManager.sellArea.y = UM.playerUI.itemUI.y + SCREEN_WIDTH * 0.3
itemManager.sellArea.width = SCREEN_WIDTH * 0.8
itemManager.sellArea.height = SCREEN_WIDTH * 0.2

itemManager.buyAndUseArea = {}
itemManager.buyAndUseArea.x = SCREEN_WIDTH/2
itemManager.buyAndUseArea.y = UM.playerUI.itemUI.y
itemManager.buyAndUseArea.width = SCREEN_WIDTH * 0.8
itemManager.buyAndUseArea.height = SCREEN_WIDTH * 0.2

function itemManager:handleDropItem(mx, my)
    self.isHolding = false
    local item = self:getSelectedItem()
    if not item then return end
    if PlayerData.itemIndexSelected[1] == 1 then
        if Utils.isPointInRect(mx, my, self.sellArea.x, self.sellArea.y, self.sellArea.width, self.sellArea.height) then
            self:sellItem()
            return
        end
    end
    if item.type == "consumable" then
        if Utils.isPointInRect(mx, my, self.buyAndUseArea.x, self.buyAndUseArea.y, self.buyAndUseArea.width, self.buyAndUseArea.height) then
            self:buyAndUseItem()
            return
        end
    else
        for i, cell in ipairs(UM.playerUI.itemUI:getCells()) do
            if Utils.isPointInRect(mx, my, cell.x, cell.y, cell.width, cell.height) then
                self:buyItem(i)
                self:swapItem(i)
                return
            end
        end
    end

end

function itemManager:buyItem(idx)
    local item = self:getSelectedItem()
    if not item then return end
    if PlayerData.itemIndexSelected[1] == 1 then return end
    if PlayerData.tokens < item.cost then return end
    if PlayerData.items[idx] then return end
    PlayerData.items[idx] = item
    if item.buyAction then item:buyAction() end
    local cell = UM.playerUI.itemUI:getCells()[idx]
    PlayerData:useTokens(item.cost)
    self:getItemLocations()[PlayerData.itemIndexSelected[1]][PlayerData.itemIndexSelected[2]] = false
    PlayerData.itemIndexSelected = {1, idx}
    item.transform.targetx = cell.x
    item.transform.targety = cell.y
end

function itemManager:swapItem(idx)
    local item = self:getSelectedItem()
    if not item then return end
    if PlayerData.itemIndexSelected[1] ~= 1 then return end
    if PlayerData.itemIndexSelected[2] == idx then return end
    local otherItem = PlayerData.items[idx]
    PlayerData.items[PlayerData.itemIndexSelected[2]] = otherItem
    PlayerData.items[idx] = item
    PlayerData.itemIndexSelected[2] = idx
    local cell = UM.playerUI.itemUI:getCells()[idx]
    item.transform.targetx = cell.x
    item.transform.targety = cell.y
end

function itemManager:buyAndUseItem()
    local item = self:getSelectedItem()
    if not item then return end
    if PlayerData.tokens < item.cost then return end
    if item.type ~= "consumable" then return end
    if item.useAction then item:useAction() end
    PlayerData:useTokens(item.cost)
    Utils.playAudio(Assets.audio("assets/audio/eat.wav"), 1, 0.9 + math.random() * 0.2)
    self:getItemLocations()[PlayerData.itemIndexSelected[1]][PlayerData.itemIndexSelected[2]] = false
    PlayerData.itemIndexSelected = nil
end

function itemManager:sellItem()
    local item =  self:getSelectedItem()
    if not item then return end
    if PlayerData.itemIndexSelected[1] ~= 1 then return end
    if item.sellAction then item:sellAction() end
    PlayerData:addTokens(math.floor(item.cost / 2))
    self:getItemLocations()[PlayerData.itemIndexSelected[1]][PlayerData.itemIndexSelected[2]] = false
end

function itemManager:triggerGemDestroyItems(destroyedGems)
    for i, item in ipairs(PlayerData.items) do
        if item and item.gemDestroyAction then
            item:gemDestroyAction(destroyedGems)
        end
    end
end

function itemManager:updateShopItems(dt)
    for i, item in ipairs(self:getItems()) do
        if item then
            item.transform.targetx, item.transform.targety = Shop:getItemPos(i)
        end
    end
    for i, item in ipairs(self:getFood()) do
        if item then
            item.transform.targetx, item.transform.targety = Shop:getFoodPos(i)
        end
    end
    for i, item in ipairs(self:getDrugs()) do
        if item then
            item.transform.targetx, item.transform.targety = Shop:getDrugPos(i)
        end
    end
end

function itemManager:updateInventoryItems(dt)
    local inventoryCells = UM.playerUI.itemUI:getCells()
    for i, item in ipairs(PlayerData.items) do
        if item then
            local x, y = inventoryCells[i].x, inventoryCells[i].y
            item.transform.targetx, item.transform.targety = x, y
        end
    end
end


function itemManager:updateItemTransforms(dt)
    for i, item in ipairs(self:getAllItems()) do
        if item then item.transform:update(dt) end
    end
end

function itemManager:updateItemTexts(dt)
    for i, item in ipairs(self:getAllItems()) do
        if item and item.textAnims then
            local animIdxToRemove = {}
            for j, textAnim in ipairs(item.textAnims) do
                textAnim.time = textAnim.time + dt
                if textAnim.time >= Config.itemTextAnimTime then
                    table.insert(animIdxToRemove, j)
                end
            end
            for j, idx in ipairs(animIdxToRemove) do
                table.remove(item.textAnims, idx)
            end
        end
    end
end

function itemManager:updateBuyPulseTimer(dt)
    self.buyPulseTimer = self.buyPulseTimer + dt
    if self.buyPulseTimer >= self.buyPulseTime then
        self.buyPulseTimer = 0
    end
end

function itemManager:update(dt)
    self:updateItemTransforms(dt)
    self:updateItemTexts(dt)
    self:updateShopItems(dt)
    self:updateInventoryItems(dt)
    self:updateBuyPulseTimer(dt)
end

function itemManager:drawItem(item)
    Utils.drawWithShadow(function()
        love.graphics.draw(
            item.sprite,
            item.transform.x,
            item.transform.y,
            item.transform.r,
            Config.itemWidth / item.sprite:getWidth() * item.transform.s,
            Config.itemWidth / item.sprite:getHeight() * item.transform.s,
            item.sprite:getWidth() / 2,
            item.sprite:getHeight() / 2
        )
    end, item.transform.x, item.transform.y)
    self:drawItemText(item)
end

function itemManager:drawItemText(item)
    if item.textAnims then
        for i, anim in ipairs(item.textAnims) do
            local alpha = 1 - (anim.time / Config.itemTextAnimTime)
            local x = item.transform.x
            local y = item.transform.y - Config.itemWidth * 0.6 - (anim.time/Config.itemTextAnimTime) * Config.itemWidth
            local fontSize = Config.itemWidth * 0.7
            local textObject = Utils.setTextAlpha(anim.text, alpha)
            Utils.drawTextWithShadow(
                textObject,
                Config.uifont,
                fontSize,
                x,
                y,
                Config.itemWidth * 2,
                Config.itemWidth,
                "center",
                "center",
                0
            )
        end
    end
end

function itemManager:drawCost(item)
    local glyphStrings = require("ui.glyphStrings")
    local textHeight = Config.itemWidth * 0.5
    local text = {{1,1,1,1}, item.cost, {1,1,1,0}, glyphStrings.token}
    Utils.drawTextWithShadow(
        text,
        Config.uifont,
        textHeight,
        item.transform.x,
        item.transform.y - textHeight,
        Config.itemWidth,
        Config.itemWidth,
        "center",
        "top"
    )
end

function itemManager:drawItems()
    local drawCost = false
    for i, item in ipairs(self:getShopItems()) do
        if item then
            if item.isSelected == false then
                self:drawItem(item)
                self:drawCost(item)
            else
                drawCost = true
            end
        end
    end
    for i, item in ipairs(self:getInventoryItems()) do
        if item and item.isSelected == false then
            self:drawItem(item)
        end
    end
    local selectedItem = self:getSelectedItem()
    if selectedItem then
        self:drawItem(selectedItem)
        if drawCost then
            self:drawCost(selectedItem)
        end
    end
end

function itemManager:drawItemDescription()
    if self.drawDescription == false then return end
    local item = self:getSelectedItem()
    if not item then return end
    local textSpacing = Config.descriptionFontSize * 1
    local nameTextHeight = Config.descriptionFontSize * 1.2
    local _, descHeight = Utils.getTextDims(item.description, Config.uifont, Config.descriptionFontSize, Config.descriptionWidth)
    local height = descHeight + 1.5 * textSpacing + nameTextHeight
    local margin = SCREEN_WIDTH * 0.01
    local x = item.transform.x
    local y = item.transform.y + Config.itemWidth + height/2
    local color = Config.colors[item.rarity]

    --drawContainer
    Utils.drawBorderContainerWithShadow(
        x,
        y,
        Config.descriptionWidth + margin*2,
        height + margin * 2,
        {0.2, 0.2, 0.2, 1},
        color,
        nil,
        SCREEN_WIDTH * 0.005
    )

    local nameWidth = Utils.getTextDims(item.name, Config.uifont, nameTextHeight, Config.descriptionWidth)
    local nameContainerx = x

    local topOffset = SCREEN_WIDTH * 0.01
    local nameContainery = item.transform.y + Config.itemWidth + nameTextHeight/2 + topOffset

    Utils.drawBorderContainer(nameContainerx, nameContainery, nameWidth, nameTextHeight * 0.8, color, color)


    Utils.drawTextWithShadow(
        {{1,1,1,1}, item.name},
        Config.uifont,
        nameTextHeight,
        x,
        nameContainery,
        Config.descriptionWidth,
        height,
        "center",
        "center"
    )

    --draw desc
    Utils.drawTextWithShadow(
        item.description,
        Config.uifont,
        Config.descriptionFontSize,
        x,
        y - textSpacing/2,
        Config.descriptionWidth,
        height,
        "center",
        "bottom"
    )
end

function itemManager:drawBuyArea()
    if self.isHolding == false or PlayerData.itemIndexSelected[1] == 1 then return end
    local item = self:getSelectedItem()
    if item.type == "consumable" then return end
    local cells = UM.playerUI.itemUI:getCells()

    if PlayerData.tokens >= item.cost then

        local alpha = 0.2 + math.sin(self.buyPulseTimer/self.buyPulseTime * 2*math.pi) * 0.1
        local color = {39/255, 255/255, 36/255, alpha}

        for i, item in ipairs(PlayerData.items) do
            if item == false then
                local cell = cells[i]
                Utils.drawContainer(cell.x, cell.y, cell.width, cell.height, color)
                Utils.drawTextWithShadow(
                    {{1,1,1,1}, "Buy"},
                    Config.uifont,
                    cell.height * 0.3,
                    cell.x,
                    cell.y,
                    cell.width,
                    cell.height,
                    "center",
                    "center"
                )
            end
        end
    else
        local x, y = (cells[1].x + cells[#cells].x)/2, cells[1].y
        local width, height = #cells * UM.playerUI.itemUI.cellSize, UM.playerUI.itemUI.cellSize
        Utils.drawContainer(x, y, width, height, {0,0,0,0.5})
        Utils.drawTextWithShadow(
            {{1,1,1,1}, "Not enough ", {1,1,1,0}, glyphStrings.token},
            Config.uifont,
            SCREEN_WIDTH * 0.05,
            x, y, width, height, "center", "center"
        )
    end
end

function itemManager:drawSellArea()
    if self.isHolding == false or PlayerData.itemIndexSelected[1] ~= 1 then return end
    local alpha = 0.2 + math.sin(self.buyPulseTimer/self.buyPulseTime * 2*math.pi) * 0.1
    local color = {255/255, 94/255, 79/255, alpha}
    local sellCost = math.floor(self:getSelectedItem().cost)

    Utils.drawContainer(
        self.sellArea.x,
        self.sellArea.y,
        self.sellArea.width,
        self.sellArea.height,
        color
    )
    Utils.drawTextWithShadow(
        {{1,1,1,1}, "Sell (" .. math.floor(sellCost/2), {1,1,1,0}, glyphStrings.token, {1,1,1,1}, ")"},
        Config.uifont,
        SCREEN_WIDTH * 0.05,
        self.sellArea.x,
        self.sellArea.y,
        self.sellArea.width,
        self.sellArea.height,
        "center",
        "center"
    )
end

function itemManager:drawBuyAndUseArea()
    if self.isHolding == false or PlayerData.itemIndexSelected[1] == 1 then return end
    local item = self:getSelectedItem()
    if item.type ~= "consumable" then return end

    if PlayerData.tokens >= item.cost then
        local alpha = 0.2 + math.sin(self.buyPulseTimer/self.buyPulseTime * 2*math.pi) * 0.1
        local color = {39/255, 255/255, 36/255, alpha}
        Utils.drawContainer(
            self.buyAndUseArea.x,
            self.buyAndUseArea.y,
            self.buyAndUseArea.width,
            self.buyAndUseArea.height,
            color
        )
        Utils.drawTextWithShadow(
            {{1,1,1,1}, "Eat"},
            Config.uifont,
            SCREEN_WIDTH * 0.05,
            self.buyAndUseArea.x,
            self.buyAndUseArea.y,
            self.buyAndUseArea.width,
            self.buyAndUseArea.height,
            "center",
            "center"
        )
    else
        Utils.drawContainer(self.buyAndUseArea.x, self.buyAndUseArea.y, self.buyAndUseArea.width, self.buyAndUseArea.height, {0,0,0,0.5})
        Utils.drawTextWithShadow(
            {{1,1,1,1}, "Not enough ", {1,1,1,0}, glyphStrings.token},
            Config.uifont,
            SCREEN_WIDTH * 0.05,
            self.buyAndUseArea.x, self.buyAndUseArea.y, self.buyAndUseArea.width, self.buyAndUseArea.height, "center", "center"
        )
    end
end

function itemManager:draw()
    self:drawBuyAndUseArea()
    self:drawBuyArea()
    self:drawSellArea()
    self:drawItems()
    self:drawItemDescription()
end

return itemManager