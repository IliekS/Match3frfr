extern number fadeWidth;  // 0.0–0.5 (fraction of screen)

vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc)
{
    vec4 pixel = Texel(tex, tc);

    // distance to nearest vertical edge
    float edgeDist = min(tc.x, 1.0 - tc.x);

    // fade factor
    float fade = smoothstep(0.0, fadeWidth, edgeDist);

    pixel.a *= fade;
    return pixel;
}