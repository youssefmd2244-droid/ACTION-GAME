shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 asphalt_base : source_color = vec4(0.105, 0.12, 0.135, 1.0);
uniform float grain_strength : hint_range(0.0, 0.2) = 0.055;
uniform float wear_strength : hint_range(0.0, 0.15) = 0.035;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 world_uv = UV * 100.0;
	vec2 cell = floor(world_uv * 3.0);
	float grain = hash21(cell);
	float wear = sin(world_uv.x * 0.73 + sin(world_uv.y * 0.19) * 2.0) * 0.5 + 0.5;
	float variation = (grain - 0.5) * grain_strength + (wear - 0.5) * wear_strength;
	ALBEDO = clamp(asphalt_base.rgb + vec3(variation), vec3(0.0), vec3(1.0));
	ROUGHNESS = 0.88 + grain * 0.1;
}
