local bgSprite = Assets.image("assets/sprites/mineBackground.png")
local background = Drawable(
    SCREEN_WIDTH / 2,
    SCREEN_HEIGHT / 2,
    SCREEN_HEIGHT,
    SCREEN_HEIGHT,
    {1, 1, 1, 1},
    bgSprite
)

return background