local utils = {}
local utf8 = require("utf8")

--table

function utils.deepcopy(orig, copies)
    copies = copies or {}
    if type(orig) ~= "table" then return orig end
    if copies[orig] then return copies[orig] end

    local copy = {}
    copies[orig] = copy

    for k, v in pairs(orig) do
        copy[utils.deepcopy(k, copies)] = utils.deepcopy(v, copies)
    end

    return setmetatable(copy, getmetatable(orig))
end

function utils.length(t)
    local count = 0
    for _ in pairs(t) do
        count = count + 1
    end
    return count
end

function utils.deepCount(t, visited)
    visited = visited or {}
    if visited[t] then
        return 0     -- avoid infinite recursion
    end
    visited[t] = true

    local count = 0
    for k, v in pairs(t) do
        count = count + 1

        if type(v) == "table" then
            count = count + utils.deepCount(v, visited)
        end
    end

    return count
end

--math

function utils.round(n)
    if n >= 0 then
        return math.floor(n + 0.5)
    end
    return math.ceil(n - 0.5)
end

function utils.dampedSpring(x, v, targetx, k, d, dt)
    local dx = targetx - x
    local ax = k * dx - d * v
    v = v + ax * dt
    x = x + v * dt
    return x, v
end

function utils.pickRandom(weights)
    --weights = {obj1 = w1, obj2 = w2, ...}
    --returns obj based on weights
    local total = 0
    for _, w in pairs(weights) do
        total = total + w
    end

    local r = math.random() * total
    local cumulative = 0

    for obj, w in pairs(weights) do
        cumulative = cumulative + w
        if r <= cumulative then
            return obj
        end
    end
end

function utils.randomFloat(x, y)
    return x + (y - x) * math.random()
end

function utils.randomSign()
    return math.random(2) == 1 and 1 or -1
end

function utils.isPointInRect(px, py, rx, ry, width, height)
    if px >= rx - width/2 and
    px <= rx + width/2 and
    py >= ry - height/2 and
    py <= ry + height/2 then
        return true
    end
    return false
end

function utils.rotateGrid(grid)
    local rows = #grid
    local cols = #grid[1]
    local out = {}

    -- Create empty output grid
    for x = 1, cols do
        out[x] = {}
    end

    -- Fill with rotated values
    for y = 1, rows do
        for x = 1, cols do
            out[x][rows - y + 1] = grid[y][x]
        end
    end

    return out
end

function utils.getMiddle(points)
    local sumX, sumY = 0, 0
    local count = 0

    for _, p in ipairs(points) do
        sumX = sumX + p.x
        sumY = sumY + p.y
        count = count + 1
    end

    if count == 0 then
        return nil -- no points
    end

    return { x = sumX / count, y = sumY / count }
end

function utils.setTextAlpha(textObject, alpha)
    if type(textObject) == "string" then
        return textObject
    end

    local newTextObject = utils.deepcopy(textObject)
    for i, part in ipairs(newTextObject) do
        if i % 2 == 1 and part[4] >= 0 then
            part[4] = alpha
        end
    end
    return newTextObject
end

--anim funcs

function utils.easeOutCubic(s, e, progress)
    return s + (e-s)*(1 - (1 - progress)^3);
end

function utils.calculateDelay(minDelay, maxDelay, acc, i)
    return minDelay + (maxDelay - minDelay) * math.exp(-acc * (i-1))
end

--draw
function utils.flattenColoredText(coloredText)
    if type(coloredText) == "string" then
        return coloredText
    end
    -- If it's a table like { {r,g,b,a,text}, {r,g,b,a,text2} }
    local out = {}
    for _, part in ipairs(coloredText) do
        table.insert(out, part[5]) -- the text segment
    end
    return table.concat(out)
end

function utils.drawContainer(x, y, width, height, color, radius)
    color = color or {1,1,1,1}
    radius = radius or SCREEN_WIDTH * 0.01

    love.graphics.setColor(color)
    love.graphics.rectangle("fill", x - width/2, y - height/2, width, height, radius, radius)
    love.graphics.setColor(1,1,1,1)
end

function utils.drawBorderContainer(x, y, width, height, innerColor, borderColor, radius, borderWidth)
    borderWidth = borderWidth or SCREEN_WIDTH * 0.01
    radius = radius or SCREEN_WIDTH * 0.01
    utils.drawContainer(x, y, width + borderWidth*2, height + borderWidth*2, borderColor, radius)
    utils.drawContainer(x, y, width, height, innerColor, radius)
end

function utils.drawBorderContainerWithShadow(x, y, width, height, innerColor, borderColor, radius, borderWidth)
    borderWidth = borderWidth or SCREEN_WIDTH * 0.01
    radius = radius or SCREEN_WIDTH * 0.01
    utils.drawContainer(x + SCREEN_WIDTH * 0.01, y + SCREEN_WIDTH * 0.01, width + borderWidth*2, height + borderWidth*2, {0,0,0,0.5}, radius+borderWidth)
    love.graphics.setColor(1,1,1,1)
    utils.drawContainer(x, y, width + borderWidth*2, height + borderWidth*2, borderColor, radius+borderWidth)
    utils.drawContainer(x, y, width, height, innerColor, radius)
end

function utils.drawShadow(drawFunc, x, y, color, offsetX, offsetY, scale)
    -- defaults
    local x, y = x or 0, y or 0
    local color = color or {0, 0, 0, 0.5}  -- shadow color
    local scale = scale or 1
    local offsetX = offsetX or SCREEN_WIDTH * 0.01  -- default x offset
    local offsetY = offsetY or offsetX  -- default y offset

    -- save current color and transformations
    love.graphics.push()
    local r, g, b, a = love.graphics.getColor()
    local sx, sy = scale, scale

    -- draw shadow
    love.graphics.setColor(color)
    love.graphics.translate(x, y)
    love.graphics.scale(scale, scale)
    love.graphics.translate(-x, -y)
    love.graphics.translate(offsetX, offsetY)
    drawFunc()   -- call the passed-in draw function

    -- restore transformations and color
    love.graphics.pop()
    love.graphics.setColor(r, g, b, a)
end

function utils.drawWithShadow(drawFunc, x, y, color, offsetX, offsetY, scale)
    utils.drawShadow(drawFunc, x, y, color, offsetX, offsetY, scale)
    drawFunc()
end

function utils.drawOutline(drawFunc, radius, outlineColor, canvas, shader)
    radius = radius or SCREEN_WIDTH * 0.01
    shader = shader or Assets.shader("assets/shaders/outline.glsl")   -- your outline shader
    canvas = canvas or utils.outlineCanvas
    outlineColor = outlineColor or {1,1,1,1}

    -- STEP 1: draw into canvas
    canvas:renderTo(function()
        love.graphics.clear(0,0,0,0)
        love.graphics.push()
        love.graphics.origin()
        drawFunc()
        love.graphics.pop()
    end)

    -- STEP 2: canvas size
    local w, h = canvas:getDimensions()

    -- STEP 3: draw outline
    shader:send("radius", radius)
    shader:send("outlineColor", outlineColor)
    love.graphics.setShader(shader)
    love.graphics.setColor(1,1,1)
    love.graphics.draw(canvas, 0, 0)
    love.graphics.setShader()

    -- STEP 4: draw original content
    love.graphics.push()
    drawFunc()
    love.graphics.pop()
end

local function utf8_sub(str, i, j)
    local chars = {}
    local index = 0
    for _, code in utf8.codes(str) do
        index = index + 1
        if index >= i and index <= j then
            table.insert(chars, utf8.char(code))
        elseif index > j then
            break
        end
    end
    return table.concat(chars)
end

function utils.getTextDims(text, font, fontSize, width)
    local lineWidth, wrappedLines = font:getWrap(text, width / (fontSize / font:getHeight()))
    return lineWidth * (fontSize/font:getHeight()), #wrappedLines * fontSize
end

function utils.drawText(coloredText, font, fontSize, x, y, width, height, alignx, aligny, rotation)
    local glyphs = require("ui.glyphs")

    font = font or Config.uifont
    local scale = fontSize / font:getHeight()
    alignx = alignx or "center"
    aligny = aligny or "center"
    rotation = rotation or 0

    -- wrap lines
    local lineWidth, wrappedLines = font:getWrap(coloredText, width / scale)
    local textHeight = #wrappedLines * fontSize
    lineWidth = lineWidth * scale

    --horizontal alignment
    local xOffset = 0
    if alignx == "left" then
        xOffset = -width/2 + lineWidth/2
    elseif alignx == "right" then
        xOffset = width/2 - lineWidth/2
    end

    -- vertical alignment
    local yOffset = 0
    if aligny == "center" then
        yOffset = height/2 - textHeight/2
    elseif aligny == "bottom" then
        yOffset = height - textHeight
    end

    --------------------------------------------------
    -- Draw glyph sprites (big special characters)
    --------------------------------------------------
    
    local function drawFunc()
        for glyphString, sprite in pairs(glyphs) do
            for lineIndex, line in ipairs(wrappedLines) do
                local pos = 1

                while true do
                    local startPos, endPos = string.find(line, glyphString, pos, true)
                    if not startPos then break end
                    local baseX
                    local before
                    local lineOffset = 0
                    if alignx == "center" then
                        lineOffset = (lineWidth - font:getWidth(line) * scale) * 0.5
                    elseif alignx == "right" then
                        lineOffset = (lineWidth - font:getWidth(line) * scale)
                    end

                    baseX = x - lineWidth/2 + lineOffset
                    before = utf8_sub(line, 1, startPos - 1)
                    baseX = baseX + (font:getWidth(before) + font:getWidth(glyphString)/2) * scale

                    local spriteY = y-height/2 + (lineIndex - 0.5) * fontSize
                    local spriteW = font:getWidth(glyphString) * scale

                    love.graphics.draw(
                        sprite,
                        baseX - spriteW/2 + xOffset,
                        spriteY - spriteW/2 + yOffset,
                        0,
                        spriteW / sprite:getWidth(),
                        spriteW / sprite:getHeight()
                    )

                    pos = endPos + 1
                end
            end
        end

        --------------------------------------------------
        -- Draw normal text
        --------------------------------------------------
        love.graphics.printf(
            coloredText,
            font,
            x,
            y + yOffset,
            width / scale,
            alignx,
            0,
            scale,
            scale,
            width/2 / scale,
            height/2 / scale
        )

        if Config.debugMode then
            love.graphics.rectangle("line", x - lineWidth/2 + xOffset, y - height/2 + yOffset, lineWidth, textHeight)
        end
    end

    Utils.drawRotated(function() drawFunc() end, x, y, rotation)

    return textHeight
end

function utils.drawTextWithShadow(
    coloredText, font, fontSize, x, y, width, height,
    alignx, aligny, rotation,
    shadowOffsetX, shadowOffsetY, shadowColor
)

    shadowOffsetX = shadowOffsetX or SCREEN_WIDTH * 0.005
    shadowOffsetY = shadowOffsetY or shadowOffsetX
    shadowColor = shadowColor or {0, 0, 0, 0.5}

    -- draw shadow first
    utils.drawShadow(
        function()
            utils.drawText(coloredText, font, fontSize, x, y, width, height, alignx, aligny, rotation)
        end,
        x, y,
        shadowColor,
        shadowOffsetX,
        shadowOffsetY
    )

    -- draw real text
    return utils.drawText(coloredText, font, fontSize, x, y, width, height, alignx, aligny, rotation)
end

utils.blurH = love.graphics.newShader("assets/shaders/blurh.glsl")
utils.blurV = love.graphics.newShader("assets/shaders/blurv.glsl")

function utils.drawGlow(drawFunc, x, y, params)
    params = params or {}
    local radius    = params.radius or 4
    local glowScale = params.glowScale or 1.4
    local alpha     = params.alpha or 0.6

    local A = utils.glowCanvasA
    local B = utils.glowCanvasB

    --------------------------------------------------------
    -- PASS 1: drawFunc draws directly to the canvas
    --------------------------------------------------------
    love.graphics.setCanvas(A)
    love.graphics.clear(0,0,0,0)
    love.graphics.setColor(1,1,1,1)

    -- draw at world coordinates inside the canvas
    drawFunc()   -- <<< NO x,y HERE
    love.graphics.setCanvas()

    --------------------------------------------------------
    -- PASS 2: horizontal blur → B
    --------------------------------------------------------
    utils.blurH:send("radius", radius)
    love.graphics.setShader(utils.blurH)
    love.graphics.setCanvas(B)
    love.graphics.clear(0,0,0,0)
    love.graphics.draw(A, 0, 0)
    love.graphics.setCanvas()

    --------------------------------------------------------
    -- PASS 3: vertical blur → A
    --------------------------------------------------------
    utils.blurV:send("radius", radius)
    love.graphics.setShader(utils.blurV)
    love.graphics.setCanvas(A)
    love.graphics.clear(0,0,0,0)
    love.graphics.draw(B, 0, 0)
    love.graphics.setCanvas()

    love.graphics.setShader()

    --------------------------------------------------------
    -- PASS 4: draw blurred glow OVER screen at original position(s)
    --------------------------------------------------------
    love.graphics.setColor(1,1,1,alpha)
    love.graphics.draw(A, 0, 0, 0)
    love.graphics.setColor(1,1,1,1)
end


function utils.drawGlowCircle(x, y, radius, color)
    local glowSprite = Assets.image("assets/sprites/ui/roundGlow.png")
    glowSprite:setFilter("linear", "linear")
    love.graphics.setBlendMode("add")
    love.graphics.setColor(color)

    local sx = radius / (glowSprite:getWidth()/2)
    local sy = radius / (glowSprite:getHeight()/2)

    love.graphics.draw(glowSprite, x, y, 0, sx, sy, glowSprite:getWidth()/2, glowSprite:getHeight()/2)

    love.graphics.setBlendMode("alpha")
    love.graphics.setColor(1,1,1,1)
end

function utils.drawRotated(drawFunc, ox, oy, angle)
    love.graphics.push()
    love.graphics.translate(ox, oy)
    love.graphics.rotate(angle)
    love.graphics.translate(-ox, -oy)

    drawFunc()

    love.graphics.pop()
end


--audio
function utils.playAudio(audio, pitch, volume)
    volume = volume or 1
    pitch = pitch or 1
    local a = audio:clone()
    a:setVolume(volume)
    a:setPitch(pitch)
    a:play()
end

return utils