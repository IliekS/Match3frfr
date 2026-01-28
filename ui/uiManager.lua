local um = {}
um.playerUI = require("ui.playerUI")
um.background = require("ui.background")

function um:drawForeground()
    um.playerUI:draw()
end

function um:drawBackground()
    um.background:draw()
end

function um:update(dt)
    um.playerUI:update(dt)
end

return um