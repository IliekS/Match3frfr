extern number radius;

vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {
    vec4 sum = vec4(0.0);
    number blurSize = radius / love_ScreenSize.y;

    sum += Texel(tex, tc + vec2(0.0, -4.0*blurSize)) * 0.05;
    sum += Texel(tex, tc + vec2(0.0, -2.0*blurSize)) * 0.09;
    sum += Texel(tex, tc                             ) * 0.62;
    sum += Texel(tex, tc + vec2(0.0,  2.0*blurSize)) * 0.09;
    sum += Texel(tex, tc + vec2(0.0,  4.0*blurSize)) * 0.05;

    return sum * color;
}
