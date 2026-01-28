function Drawable(x, y, width, height, color, sprite, rotation)
    return {
        x = x,
        y = y,
        width = width,
        height = height,
        color = color,
        sprite = sprite,
        rotation = rotation or 0,
        draw = function(self) 
            love.graphics.setColor(self.color)
            love.graphics.draw(
                self.sprite,
                self.x - self.width / 2,
                self.y - self.height / 2,
                0,
                self.width / self.sprite:getWidth(),
                self.height / self.sprite:getHeight()
            )
            love.graphics.setColor(1, 1, 1, 1)
        end
    }
end
