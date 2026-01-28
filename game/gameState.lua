local function GameState()
    return {
        state = nil,
    }
end

function MainMenuState()
    local state = GameState()
    state.state = "MainMenu"
end

function InGameState()
    local state = GameState()
    state.state = "InGame"
    state.isPaused = false
end

function LevelEndState()
    local state = GameState()
    state.state = "LevelEnd"
end

function ShopState()
    local state = GameState()
    state.state = "Shop"
    state.isPaused = false
end