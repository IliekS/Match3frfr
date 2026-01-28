function Transform(x, y, vx, vy, targetx, targety, momentum, speed)
    local transform = {
        x = x,
        y = y,
        targetx = targetx,
        targety = targety,
        vx = vx or 0,
        vy = vy or 0,
        r = 0,
        targetr = 0,
        rv = 0,
        s = 1,
        targets = 1,
        sv = 0,
        momentum = momentum,
        speed = speed,
        rm = 0,
        rs = 0,
        sm = 0,
        ss = 0,
        updateX = function(self, dt)
            self.vx = self.momentum * self.vx + (1-self.momentum) * (self.targetx - self.x) * self.speed * dt
            self.x = self.x + self.vx * dt
        end,
        updateY = function(self, dt)
            self.vy = self.momentum * self.vy + (1-self.momentum) * (self.targety - self.y) * self.speed * dt
            self.y = self.y + self.vy * dt
        end,
        updateR = function(self, dt)
            self.r, self.rv = Utils.dampedSpring(
                self.r,
                self.rv,
                self.targetr,
                Config.gemRK,
                Config.gemRD,
                dt
            )
        end,
        updateS = function(self, dt)
            self.sv = self.sm * self.sv + (1-self.sm) * (self.targets - self.s) * self.ss * dt
            self.s = self.s + self.sv * dt
        end,
        update = function(self, dt)
            --if (self.x == self.targetx and self.y == self.targety and self.vx == 0 and self.vy == 0) then return end
            self:updateX(dt)
            self:updateY(dt)
            self:updateR(dt)
            self:updateS(dt)
        end,
        freeze = function(self, dt)
            self.vx = 0
            self.vy = 0
        end,
    }

    function transform:vibrate(rotationIntensity, scaleIntensity)
        rotationIntensity = rotationIntensity or 1
        scaleIntensity = scaleIntensity or rotationIntensity
        self.r = self.targetr
        self.rv = self.rs * rotationIntensity * 0.1
        self.s = self.targets
        self.sv = self.ss * scaleIntensity * 0.5
    end

    function transform:bulge()
        self.sv = self.ss
    end

    return transform
end