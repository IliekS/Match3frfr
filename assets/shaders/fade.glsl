extern float fadeWidth;    // in pixels
extern vec2 canvasSize;    // canvas width, height
extern float cornerRadius; // radius of corners in pixels

vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc)
{
    vec4 pixel = Texel(tex, tc);

    // Convert UV to pixel coords
    vec2 pos = tc * canvasSize;

    // Compute distance from rectangle edges
    vec2 halfSize = canvasSize * 0.5;

    // Center pixel coordinates
    vec2 center = halfSize;

    // Relative position to center
    vec2 rel = abs(pos - center);

    // Subtract half-size minus corner radius
    vec2 d = rel - (halfSize - vec2(cornerRadius));

    // Clamp negative distances (inside flat sides) to 0
    d = max(d, vec2(0.0));

    // Distance to corner curve (Euclidean)
    float dist = length(d);

    // Smooth fade: fully opaque inside rectangle,
    // fadeWidth pixels outside edges
    float fade = smoothstep(fadeWidth, 0.0, dist);

    pixel.a *= fade;

    return pixel;
}