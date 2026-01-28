function Interactable(x, y, width, height)
    return {
        isActive = true,
        x = x,
        y = y,
        width = width,
        height = height,
        onPress = function(self, mX, mY) end,
        onHold = function(self, mX, mY) end,
        onRelease = function(self, mX, mY) end
    }
end