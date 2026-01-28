function Animation(time, isLooping)
    local animation = {
        time = time,
        timer = 0,
        isLooping = isLooping,
        update = function(self, dt)
            self.timer = self.timer + dt
            if self.timer >= self.time then
                self.onComplete()
                self.timer = self.time
            end
        end,
        removeCondition = function(self)
            if self.timer >= self.time and not self.isLooping then
                return true
            end
            return false
        end,
        onComplete = function(self)
        end
    }
    return animation
end