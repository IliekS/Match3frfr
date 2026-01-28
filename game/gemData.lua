local gemData = {
    [1] = {
        name = "Stone",
        spawnRate = 5.0,
        worth = 10,
        sprite = Assets.image("assets/sprites/gems/stone.png"),
        audio = Assets.audio("assets/audio/gem.wav"),
        color = {110/255, 110/255, 110/255, 1},
    },
    [2] = {
        name = "Ruby",
        spawnRate = 2.0,
        worth = 100,
        sprite = Assets.image("assets/sprites/gems/ruby.png"),
        audio = Assets.audio("assets/audio/gem.wav"),
        color = {255/255, 34/255, 18/255, 1},
    },
    [3] = {
        name = "Topaz",
        spawnRate = 3.0,
        worth = 30,
        sprite = Assets.image("assets/sprites/gems/topaz.png"),
        audio = Assets.audio("assets/audio/gem.wav"),
        color = {255/255, 242/255, 54/255, 1},
    },
    [4] = {
        name = "Emerald",
        spawnRate = 2.0,
        worth = 100,
        sprite = Assets.image("assets/sprites/gems/emerald.png"),
        audio = Assets.audio("assets/audio/gem.wav"),
        color = {87/255, 255/255, 54/255, 1},
    },
    [5] = {
        name = "Diamond",
        spawnRate = 1.0,
        worth = 500,
        sprite = Assets.image("assets/sprites/gems/diamond.png"),
        audio = Assets.audio("assets/audio/gem.wav"),
        color = {64/255, 255/255, 245/255, 1},
    },
    [6] = {
        name = "Sapphire",
        spawnRate = 3.0,
        worth = 30,
        sprite = Assets.image("assets/sprites/gems/sapphire.png"),
        audio = Assets.audio("assets/audio/gem.wav"),
        color = {38/255, 74/255, 255/255, 1},
    },
    [7] = {
        name = "Amethyst",
        spawnRate = 3.0,
        worth = 30,
        sprite = Assets.image("assets/sprites/gems/amethyst.png"),
        audio = Assets.audio("assets/audio/gem.wav"),
        color = {255/255, 31/255, 248/255, 1},
    }
}

function gemData:getSpawnChance(gemIdx)
    local totalSpawnRate = 0
    for i = 1, 7 do
        totalSpawnRate = totalSpawnRate + gemData[i].spawnRate
    end
    return gemData[gemIdx].spawnRate/totalSpawnRate
end

function gemData:gold(gemIdx)
    gemData[gemIdx].worth = gemData[gemIdx].worth + gemData[gemIdx].baseWorth * 0.5
end

for i = 1, 7 do
    gemData[i].baseSpawnRate = gemData[i].spawnRate
    gemData[i].baseWorth = gemData[i].worth
    gemData[i].goldChance = 0
    gemData[i].tokenChance = 0
    gemData[i].repeatChance = 0
end

return gemData