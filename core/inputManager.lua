local IM = {}
IM.interactables = {}
IM.activeKeys = {}

function IM:addInteractable(key, interactable)
    if self.interactables[key] == nil then
        self.interactables[key] = interactable
    end
end

function IM:removeInteractable(key)
    self.interactables[key] = nil
end

function IM:setActive(key, isActive)
    if self.interactables[key] then
        self.interactables[key].isActive = isActive
    end
end

function IM:setAllActiveExcept(iKey, isActive)
    for key, interactable in pairs(self.interactables) do
        if key ~= iKey then
            self:setActive(key, isActive)
        end
    end
end

function IM:recordActiveKeys()
    local keys = {}
    for key, interactable in pairs(self.interactables) do
        if interactable.isActive then
            table.insert(keys, key)
        end
    end
    self.activeKeys = keys
end

function IM:setActiveKeys()
    self:setAllActiveExcept("", false)
    for i, key in ipairs(self.activeKeys) do
        self.interactables[key].isActive = true
    end
end

function IM:activateOnPress(mX, mY)
    for _, interactable in pairs(self.interactables) do
        if interactable.isActive then
            interactable:onPress(mX, mY)
        end
    end
end

function IM:activateOnHold(mX, mY)
    for _, interactable in pairs(self.interactables) do
        if interactable.isActive then
            interactable:onHold(mX, mY)
        end
    end
end

function IM:activateOnRelease(mX, mY)
    for _, interactable in pairs(self.interactables) do
        if interactable.isActive then
            interactable:onRelease(mX, mY)
        end
    end
end

return IM