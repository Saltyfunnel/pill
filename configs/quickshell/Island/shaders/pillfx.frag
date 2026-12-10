#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float radius;
    float pad;
    float energy;
    vec2 size;
    vec4 accent;
};
void main() {
    // Signed distance to the rounded pill (the item is "pad" bigger on every side).
    vec2 p = qt_TexCoord0 * size;
    vec2 q = p - size * 0.5;
    vec2 e = abs(q) - (size * 0.5 - pad) + radius;
    float d = length(max(e, 0.0)) + min(max(e.x, e.y), 0.0) - radius;
    float inside = 1.0 - smoothstep(-1.0, 0.5, d);
    // Light running round the edge while energy fades from 1 to 0.
    float angle = atan(q.y * 2.0, q.x);
    float sweep = pow(0.5 + 0.5 * cos(angle - (1.0 - energy) * 9.0), 5.0);
    float rim = exp(-abs(d) * 0.7) * (0.10 + sweep * energy);
    float halo = exp(-max(d, 0.0) * 0.14) * (1.0 - inside) * energy * 0.35;
    // Ripple spreading from the top centre.
    float r = length(p - vec2(size.x * 0.5, pad + 18.0));
    float ripple = exp(-abs(r - (1.0 - energy) * 420.0) * 0.05) * inside * energy * 0.22;
    // Fade to nothing at the item border so the halo never shows a square edge.
    float edge = 1.0 - smoothstep(pad * 0.6, pad, d);
    float a = clamp((rim + halo + ripple) * edge, 0.0, 1.0);
    fragColor = vec4(accent.rgb * a, a * 0.7) * qt_Opacity;
}
