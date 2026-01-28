function AnimationManager()
    local AM = {}
    AM.animations = {}

    function AM:addAnimation(key, anim)
        if self.animations[key] == nil then
            self.animations[key] = anim
        end
    end

    function AM:removeAnimation(key)
        self.animations[key] = nil

    end

    function AM:update(dt)
        for key, anim in pairs(self.animations) do
            anim:update(dt)
            if anim:removeCondition() then
                self:removeAnimation(key)
            end
        end
    end

    function AM:draw()
        for key, anim in pairs(self.animations) do
            if anim.draw then
                anim:draw()
            end
        end
    end

    return AM
end