local Assets = {
    images = {},
    sounds = {},
    fonts = {},
    sheets = {},
    quads = {},
    shaders = {},
    animations = {},
}

function Assets.image(path)
    if not Assets.images[path] then
        Assets.images[path] = love.graphics.newImage(path)
    end
    return Assets.images[path]
end

function Assets.audio(path)
    if not Assets.sounds[path] then
        Assets.sounds[path] = love.audio.newSource(path, "static")
    end
    return Assets.sounds[path]
end

function Assets.font(path, size)
    local key = path .. tostring(size)
    if not Assets.fonts[key] then
        Assets.fonts[key] = love.graphics.newFont(path, size)
    end
    return Assets.fonts[key]
end

function Assets.shader(path)
    if not Assets.shaders[path] then
        Assets.shaders[path] = love.graphics.newShader(path)
    end
    return Assets.shaders[path]
end

return Assets