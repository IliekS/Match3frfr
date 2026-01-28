extern number radius;
extern vec3 outlineColor;

vec4 effect(vec4 color, Image tex, vec2 uv, vec2 px)
{
    float maxAlpha = 0.0;

    // Sample alpha around current pixel
    for (float x = -radius; x <= radius; x++) {
        for (float y = -radius; y <= radius; y++) {
            maxAlpha = max(maxAlpha,
                Texel(tex, uv + vec2(x, y) / love_ScreenSize.xy).a);
        }
    }

    // RGB from outlineColor, Alpha from maxAlpha
    return vec4(outlineColor, maxAlpha);
}