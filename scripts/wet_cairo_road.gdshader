shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 dry_tint : source_color = vec4(0.105, 0.125, 0.145, 1.0);
uniform vec4 wet_tint : source_color = vec4(0.035, 0.060, 0.075, 1.0);
uniform float wetness : hint_range(0.0, 1.0) = 0.35;
uniform float puddle_scale : hint_range(1.0, 32.0) = 9.0;
uniform float ripple_speed : hint_range(0.0, 3.0) = 0.75;
uniform float detail_scale : hint_range(4.0, 128.0) = 42.0;

varying vec3 world_position;

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float noise2(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    vec2 p = world_position.xz;
    float broad_noise = noise2(p * 0.19) * 0.55 + noise2(p * 0.63 + 17.0) * 0.45;
    float puddle_mask = smoothstep(0.48, 0.76, broad_noise) * wetness;
    float grain = noise2(p * detail_scale) * 0.12;
    float ring_phase = length(fract(p * (0.11 * puddle_scale / 9.0)) - vec2(0.5));
    float ripple = sin(ring_phase * 115.0 - TIME * ripple_speed * 5.0 + broad_noise * 3.0);
    float fine_ripple = sin(p.x * 17.0 + p.y * 11.0 - TIME * ripple_speed * 2.2);

    ALBEDO = mix(dry_tint.rgb * (0.88 + grain), wet_tint.rgb, puddle_mask * 0.78);
    ROUGHNESS = mix(0.91, 0.19 + abs(ripple) * 0.08, puddle_mask);
    METALLIC = mix(0.015, 0.11, puddle_mask);
    SPECULAR = mix(0.22, 0.62, puddle_mask);
    NORMAL_MAP = normalize(vec3((ripple * 0.018 + fine_ripple * 0.006) * puddle_mask, 0.0, 1.0));
    NORMAL_MAP_DEPTH = 0.22 * puddle_mask;
}
