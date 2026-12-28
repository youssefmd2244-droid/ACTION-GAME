shader_type canvas_item;

uniform int style_index : hint_range(0, 9) = 0;
uniform float style_strength : hint_range(0.0, 1.0) = 0.72;
uniform float pixel_size : hint_range(1.0, 32.0) = 5.0;
uniform float time_scale : hint_range(0.0, 2.0) = 0.25;

float noise2(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash21(i);
    float b = hash21(i + vec2(1.0, 0.0));
    float c = hash21(i + vec2(0.0, 1.0));
    float d = hash21(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

void fragment() {
    vec2 uv = UV;
    vec2 texel = TEXTURE_PIXEL_SIZE;
    vec4 base = texture(TEXTURE, uv);
    vec3 color = base.rgb;
    float luma = dot(color, vec3(0.299, 0.587, 0.114));
    float grain = hash21(floor(uv / max(texel * pixel_size, vec2(0.001))) + floor(TIME * time_scale));
    vec3 result = color;

    if (style_index == 0) { // clay / soft matte
        result = mix(color, floor(color * 7.0 + 0.5) / 7.0, 0.18);
        result *= 0.92 + grain * 0.08;
    } else if (style_index == 1) { // anime cel
        result = floor(color * 4.0 + 0.5) / 4.0;
        result = mix(result, vec3(1.0, 0.82, 0.78), smoothstep(0.72, 0.96, luma) * 0.16);
    } else if (style_index == 2) { // liquid glass tint
        result = mix(color, vec3(color.b, color.g, color.r) * vec3(0.8, 1.05, 1.2), 0.24);
        result += vec3(0.08, 0.12, 0.2) * (1.0 - luma) * 0.18;
    } else if (style_index == 3) { // pixel art
        vec2 snapped = floor(uv / (texel * pixel_size)) * (texel * pixel_size);
        result = floor(texture(TEXTURE, snapped).rgb * 5.0 + 0.5) / 5.0;
    } else if (style_index == 4) { // watercolor paper
        float wash = noise2(uv * 85.0);
        result = mix(vec3(luma), color, 0.72) * (0.9 + wash * 0.16);
        result = mix(vec3(0.96, 0.92, 0.84), result, 0.88);
    } else if (style_index == 5) { // pencil hatch
        float hatch = step(0.48, fract((uv.x + uv.y) * 180.0 + grain * 0.12));
        result = mix(vec3(0.93), vec3(0.16), (1.0 - luma) * hatch * 0.58);
    } else if (style_index == 6) { // neon hologram
        result = vec3(0.04, 0.08, 0.15) + color * vec3(0.35, 0.85, 1.25);
        result += vec3(0.08, 0.75, 1.0) * smoothstep(0.48, 0.9, luma) * 0.28;
    } else if (style_index == 7) { // paper cutout
        result = floor(color * 3.0 + 0.5) / 3.0;
        result *= mix(0.78, 1.08, step(0.5, grain));
    } else if (style_index == 8) { // toy bricks
        vec2 cell = floor(uv / (texel * pixel_size));
        float seam = step(0.91, max(fract(uv.x / (texel.x * pixel_size)), fract(uv.y / (texel.y * pixel_size))));
        result = floor(color * 4.0 + 0.5) / 4.0;
        result *= 1.0 - seam * 0.16;
    } else { // oil brush breakup
        float brush = sin((uv.x * 0.7 + uv.y) * 220.0 + grain * 2.0) * 0.045;
        result = clamp(color + vec3(brush, brush * 0.7, -brush * 0.35), 0.0, 1.0);
    }

    COLOR = vec4(mix(color, result, style_strength), base.a);
}
