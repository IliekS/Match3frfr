require("core.interactable")
local utf8 = require("utf8")

function LoadCanvas()
    Utils.outlineCanvas = love.graphics.newCanvas(SCREEN_WIDTH, SCREEN_HEIGHT)
    Utils.glowCanvasA = love.graphics.newCanvas(SCREEN_WIDTH, SCREEN_HEIGHT)
    Utils.glowCanvasB = love.graphics.newCanvas(SCREEN_WIDTH, SCREEN_HEIGHT)
end

function Container(x, y, width, height, color)
    local container = {}
    container.x = x
    container.y = y
    container.width = width
    container.height = height
    container.color = color or {0,0,0, 0.5}
    container.radius = SCREEN_WIDTH * 0.025
    container.isActive = true
    function container:drawContainer()
        if container.isActive == false then return end
        love.graphics.setColor(self.color)
        love.graphics.rectangle("fill", x - self.width/2, y - self.height/2, self.width, self.height, self.radius)
        love.graphics.setColor(1,1,1,1)
    end

    function container:draw()
        self:drawContainer()
    end
    return container
end

function BorderContainer(x, y, width, height, innerColor, borderColor, drawShadow)
    if drawShadow == nil then drawShadow = true end
    local container = {}
    container.x = x
    container.y = y
    container.width = width
    container.height = height
    container.innerColor = innerColor
    container.borderWidth = SCREEN_WIDTH * 0.01
    container.borderColor = borderColor
    container.radius = SCREEN_WIDTH * 0.01

    function container:drawContainer()
        local width = self.width + self.borderWidth * 2
        local height = self.height + self.borderWidth * 2
        local shadowOffset = SCREEN_WIDTH * 0.01
        love.graphics.setColor(0,0,0,0.5)
        love.graphics.rectangle("fill", self.x - width/2 + shadowOffset, self.y - height/2 + shadowOffset, width, height, self.radius + self.borderWidth)
        love.graphics.setColor(self.borderColor)
        love.graphics.rectangle("fill", self.x - width/2, self.y - height/2, width, height, self.radius + self.borderWidth)
        width = self.width
        height = self.height
        love.graphics.setColor(self.innerColor)
        love.graphics.rectangle("fill", self.x - width/2, self.y - height/2, width, height, self.radius)
        love.graphics.setColor(1,1,1,1)
    end

    function container:draw()
        self:drawContainer()
    end

    return container
end

function Text(coloredText, font, fontSize, x, y, width, height, alignx, aligny, rotation)
    local text = {}
    text.coloredText = coloredText or {}
    text.font = font or Config.uifont
    text.fontSize = fontSize
    text.x = Utils.round(x)
    text.y = Utils.round(y)
    text.width = Utils.round(width)
    text.height = Utils.round(height)
    text.alignx = alignx or "center"
    text.aligny = aligny or "center"
    text.rotation = rotation or 0


    --1 line, no wrapping
    --find middle of text

    --print big font
    --scale printed text down

    function text:draw()
        Utils.drawText(self.coloredText,self.font, self.fontSize, self.x, self.y, self.width, self.height, self.alignx, self.aligny, self.rotation)
    end

    return text
end

function TextWithShadow(coloredText, font, fontSize, x, y, width, height, alignx, aligny, rotation, shadowOffsetX, shadowOffsetY, shadowColor)
    local text = Text(coloredText, font, fontSize, x, y, width, height, alignx, aligny, rotation)
    text.shadowOffsetx = shadowOffsetX or SCREEN_WIDTH * 0.005
    text.shadowOffsety = shadowOffsetY or text.shadowOffsetx
    text.shadowColor = shadowColor or {0,0,0,0.5}

    function text:draw()
        Utils.drawTextWithShadow(self.coloredText, self.font, self.fontSize, self.x, self.y, self.width, self.height, self.alignx, self.aligny, self.rotation, self.shadowOffsetx, self.shadowOffsety, self.shadowColor)
    end

    return text
end

function TextWithOutline(coloredText, font, fontSize, x, y, width, height, alignx, aligny, outlineColor, outlineSize, rotation)
    local text = Text(coloredText, font, fontSize, x, y, width, height, alignx, aligny, rotation)
    text.outlineColor = outlineColor or {1,1,1,1}
    text.outlineSize = outlineSize or text.width * 0.1
    function text:draw()
        Utils.drawOutline(function()
            Utils.drawText(self.coloredText, self.font, self.fontSize, self.x, self.y, self.width, self.height, self.alignx, self.aligny, self.rotation)        
        end, outlineSize, outlineColor)
    end
    return text
end

function AddTextObjectTransform(textObject)
    textObject.transform = Transform(
        textObject.x,
        textObject.y,
        0,
        0,
        textObject.x,
        textObject.y,
        Config.uiMomentum,
        Config.uiSpeed
    )
    textObject.transform.rm = Config.uiRM
    textObject.transform.rs = Config.uiRS
    textObject.transform.sm = Config.uiSM
    textObject.transform.ss = Config.uiSS
    function textObject.transform:updateR(dt)
        self.r, self.rv = Utils.dampedSpring(
            self.r,
            self.rv,
            self.targetr,
            Config.gemRK,
            Config.gemRD,
            dt
        )
    end
end

function Button(x, y, width, height, color)
    local button = Interactable(x, y, width, height)
    button.color = color
    button.radius = SCREEN_WIDTH * 0.025
    button.isActive = true
    button.isPressed = false
    button.offset = SCREEN_WIDTH * 0.01
    button.dim = 0.8


    function button:onPress(mX, mY)
        if self.isActive == false then return end
        if Utils.isPointInRect(mX, mY, self.x, self.y, self.width, self.height) then
            self.isPressed = true
        end
    end

    function button:onRelease(mX, mY)
        if self.isActive == false or self.isPressed == false then return end
        self.isPressed = false
        if Utils.isPointInRect(mX, mY, self.x, self.y, self.width, self.height) then
            self:action()
        end
    end

    function button:action()
    end

    function button:drawButton()
        love.graphics.setColor(self.color[1] * self.dim, self.color[2] * self.dim, self.color[3] * self.dim, 1)
        love.graphics.rectangle("fill", self.x-self.width/2, self.y-self.height/2, self.width, self.height, self.radius)
        love.graphics.setColor(self.dim, self.dim, self.dim, 1)
        --love.graphics.draw(self.textObject, self.x-self.textObject:getWidth()/2, self.y-self.textObject:getHeight()/2)
        if self.isPressed == false and self.isActive == true then
            love.graphics.setColor(self.color[1], self.color[2], self.color[3], 1)
            love.graphics.rectangle("fill", self.x-self.width/2, self.y-self.height/2-self.offset, self.width, self.height, self.radius)
            love.graphics.setColor(1,1,1,1)
            --love.graphics.draw(self.textObject, self.x-self.textObject:getWidth()/2, self.y-self.textObject:getHeight()/2-self.offset)
        end
        love.graphics.setColor(1,1,1,1)
    end

    function button:draw()
        self:drawButton()
    end

    return button
end

function TextButton(x, y, width, height, color, coloredText, font, fontSize)
    local button = Button(x, y, width, height, color)
    local fontSize = fontSize or height * 0.5
    button.textObject = TextWithShadow(coloredText, font, fontSize, button.x, button.y, button.width, button.height, "center", "center")

    function button:draw()
        self:drawButton()
        if self.isPressed or self.isActive == false then
            self.textObject.y = self.y
            self.textObject.x = self.x
            self.textObject.color = {self.dim, self.dim, self.dim, 1}
            self.textObject:draw()
        else
            self.textObject.y = self.y - self.offset
            self.textObject.x = self.x
            self.textObject.color = {1,1,1,1}
            self.textObject:draw()
        end
    end

    return button
end

function TextButtonTransform(x, y, width, height, color, coloredText, font, fontSize, speed, momentum)
    local button = TextButton(x, y, width, height, color, coloredText, font, fontSize)
    button.transform = Transform(
        x,
        y,
        0,
        0,
        x,
        y,
        momentum or Config.uiMomentum,
        (speed or Config.uiSpeed)
    )

    function button:setTargetPosition(targetx, targety)
        if targetx then self.transform.targetx = targetx end
        if targety then self.transform.targety = targety end
    end


    function button:update(dt)
        self.transform:update(dt)
        self.x = self.transform.x
        self.y = self.transform.y
        self.textObject.x = self.x
        self.textObject.y = self.y
    end
    return button
end

function UIScreen(borderColor)
    local uiScreen = {}
    uiScreen.transform = Transform(
        -SCREEN_WIDTH/2,
        SCREEN_HEIGHT/2,
        0,
        0,
        -SCREEN_WIDTH/2,
        SCREEN_HEIGHT/2,
        Config.uiMomentum,
        Config.uiSpeed
    )

    uiScreen.container = BorderContainer(
        uiScreen.transform.x,
        uiScreen.transform.y,
        SCREEN_WIDTH * 0.9,
        GameBoard.bottomLimit - GameBoard.topLimit,
        Config.containerColor,
        borderColor
    )
    return uiScreen
end