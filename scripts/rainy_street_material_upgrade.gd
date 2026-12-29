extends Node3D
## High-detail rainy Cairo street surface pass for Godot 4.
## Procedural PBR-style materials; no external texture/license dependency.
## Reflection treatment is a compatibility-renderer approximation, not SSR/planar reflection.

const ASPHALT_SHADER := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 asphalt_tint : source_color = vec3(0.105, 0.125, 0.145);
uniform float texture_scale = 92.0;
uniform float wetness = 0.78;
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
float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < 5; i++) {
        v += noise2(p) * a;
        p = p * 2.03 + vec2(17.1, 9.2);
        a *= 0.48;
    }
    return v;
}
void fragment() {
    vec2 p = UV * texture_scale;
    float aggregate = fbm(p * 0.72);
    float grain = noise2(p * 3.7);
    float micro = noise2(p * 13.0);
    float wear = smoothstep(0.24, 0.78, fbm(p * 0.12 + 8.0));
    float mottling = aggregate * 0.32 + grain * 0.10 + micro * 0.035;
    vec3 color = asphalt_tint * (0.68 + mottling + wear * 0.10);
    float damp_mask = smoothstep(0.30, 0.76, fbm(p * 0.18 + 41.0));
    float rough = mix(0.88, 0.19, damp_mask * wetness);
    ALBEDO = color;
    ROUGHNESS = rough;
    METALLIC = 0.035;
    SPECULAR = mix(0.22, 0.72, damp_mask * wetness);
    float nx = noise2(p + vec2(0.03, 0.0)) - noise2(p - vec2(0.03, 0.0));
    float ny = noise2(p + vec2(0.0, 0.03)) - noise2(p - vec2(0.0, 0.03));
    NORMAL_MAP = normalize(vec3(nx * 1.8, ny * 1.8, 1.0));
    NORMAL_MAP_DEPTH = 0.22;
}
"""

const CONCRETE_SHADER := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 concrete_tint : source_color = vec3(0.29, 0.275, 0.25);
float hash21(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 19.19);
    return fract(p.x * p.y);
}
float noise2(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0,0.0)), f.x),
               mix(hash21(i + vec2(0.0,1.0)), hash21(i + vec2(1.0,1.0)), f.x), f.y);
}
void fragment() {
    vec2 p = UV * 48.0;
    float broad = noise2(p * 0.16);
    float grain = noise2(p * 2.8);
    float pits = noise2(p * 8.0);
    float stains = smoothstep(0.40, 0.82, noise2(p * 0.055 + 13.0));
    float value = 0.72 + broad * 0.20 + grain * 0.11 + pits * 0.035 - stains * 0.12;
    ALBEDO = concrete_tint * value;
    ROUGHNESS = 0.91 - pits * 0.07;
    METALLIC = 0.0;
    SPECULAR = 0.24;
    float nx = noise2(p + vec2(0.04,0.0)) - noise2(p - vec2(0.04,0.0));
    float ny = noise2(p + vec2(0.0,0.04)) - noise2(p - vec2(0.0,0.04));
    NORMAL_MAP = normalize(vec3(nx, ny, 1.0));
    NORMAL_MAP_DEPTH = 0.16;
}
"""

const GLASS_SHADER := """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;
uniform vec4 glass_tint : source_color = vec4(0.035, 0.10, 0.15, 0.78);
uniform vec3 interior_glow : source_color = vec3(0.20, 0.12, 0.055);
uniform float glow_strength = 0.12;
void fragment() {
    vec2 p = UV;
    float reflection_band = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.2);
    float streak = smoothstep(0.93, 0.995, sin((p.x * 2.1 + p.y * 0.35) * 18.0) * 0.5 + 0.5);
    ALBEDO = glass_tint.rgb + vec3(0.035, 0.075, 0.10) * reflection_band + vec3(0.08) * streak;
    ALPHA = glass_tint.a;
    ROUGHNESS = 0.10 + (1.0 - reflection_band) * 0.10;
    METALLIC = 0.08;
    SPECULAR = 0.92;
    EMISSION = interior_glow * glow_strength;
}
"""

const PUDDLE_SHADER := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec3 deep_tint : source_color = vec3(0.012, 0.035, 0.055);
uniform vec3 cyan_reflection : source_color = vec3(0.035, 0.34, 0.52);
uniform vec3 amber_reflection : source_color = vec3(0.52, 0.20, 0.065);
uniform float ripple_speed = 1.0;
void fragment() {
    vec2 p = UV - vec2(0.5);
    float edge = 1.0 - smoothstep(0.30, 0.50, length(p * vec2(1.0, 0.72)));
    float rings = sin(length(p) * 115.0 - TIME * 2.4 * ripple_speed);
    float ripple = 0.5 + 0.5 * rings;
    float neon = smoothstep(0.72, 0.98, sin(UV.x * 17.0 + UV.y * 5.0 + TIME * 0.08));
    vec3 reflection = mix(cyan_reflection, amber_reflection, neon);
    ALBEDO = deep_tint + reflection * (0.12 + ripple * 0.16);
    EMISSION = reflection * (0.035 + ripple * 0.025);
    ROUGHNESS = 0.105 + ripple * 0.045;
    METALLIC = 0.32;
    SPECULAR = 0.95;
    ALPHA = edge * (0.54 + ripple * 0.12);
}
"""

var rain: CPUParticles3D
var camera: Camera3D

func _ready() -> void:
    name = "RainyStreetMaterialUpgrade"
    _make_shared_materials()
    _upgrade_existing_surfaces(get_parent())
    _add_puddle_field()
    _add_neon_bounce_lights()
    _upgrade_existing_rain()
    camera = get_parent().get_node_or_null("Player/CameraPivot/Camera3D") as Camera3D
    if camera == null:
        camera = _find_camera(get_parent())

func _make_shared_materials() -> void:
    var asphalt := ShaderMaterial.new()
    asphalt.shader = Shader.new()
    asphalt.shader.code = ASPHALT_SHADER
    asphalt.set_shader_parameter("asphalt_tint", Color(0.105, 0.125, 0.145))
    asphalt.set_shader_parameter("texture_scale", 92.0)
    asphalt.set_shader_parameter("wetness", 0.82)
    set_meta("asphalt_material", asphalt)

    var concrete := ShaderMaterial.new()
    concrete.shader = Shader.new()
    concrete.shader.code = CONCRETE_SHADER
    concrete.set_shader_parameter("concrete_tint", Color(0.30, 0.285, 0.26))
    set_meta("concrete_material", concrete)

    var glass := ShaderMaterial.new()
    glass.shader = Shader.new()
    glass.shader.code = GLASS_SHADER
    glass.set_shader_parameter("glass_tint", Color(0.035, 0.095, 0.14, 0.80))
    glass.set_shader_parameter("interior_glow", Color(0.34, 0.18, 0.075))
    glass.set_shader_parameter("glow_strength", 0.16)
    set_meta("glass_material", glass)

func _upgrade_existing_surfaces(root: Node) -> void:
    var asphalt: Material = get_meta("asphalt_material")
    var concrete: Material = get_meta("concrete_material")
    var glass: Material = get_meta("glass_material")
    _visit_surfaces(root, asphalt, concrete, glass)

func _visit_surfaces(node: Node, asphalt: Material, concrete: Material, glass: Material) -> void:
    if node is MeshInstance3D:
        var mesh_node := node as MeshInstance3D
        var n := mesh_node.name.to_lower()
        if mesh_node.mesh is PlaneMesh and not n.contains("water") and not n.contains("puddle"):
            mesh_node.material_override = asphalt
        elif n.begins_with("shopwindow") or n.begins_with("window_"):
            mesh_node.material_override = glass
        elif n.contains("sidewalk") or n.contains("kerb") or n.contains("concrete") or n.contains("facade") or n.contains("cafefloor") or n.contains("wall"):
            mesh_node.material_override = concrete
    for child in node.get_children():
        _visit_surfaces(child, asphalt, concrete, glass)

func _add_puddle_field() -> void:
    var shader := Shader.new()
    shader.code = PUDDLE_SHADER
    var rng := RandomNumberGenerator.new()
    rng.seed = 29122026
    var positions := [
        Vector3(-3.8, 0.034, 5.2), Vector3(2.8, 0.036, -2.5),
        Vector3(-1.8, 0.035, -10.0), Vector3(4.1, 0.037, -17.0),
        Vector3(-4.0, 0.035, -24.0), Vector3(1.2, 0.036, -31.0),
        Vector3(-2.5, 0.036, -39.0), Vector3(3.8, 0.036, -45.0),
        Vector3(0.0, 0.036, -51.0)
    ]
    for i in range(positions.size()):
        var material := ShaderMaterial.new()
        material.shader = shader
        material.set_shader_parameter("ripple_speed", rng.randf_range(0.72, 1.28))
        var puddle := MeshInstance3D.new()
        puddle.name = "WetAsphaltPuddle_%02d" % i
        var plane := PlaneMesh.new()
        plane.size = Vector2(1.0, 1.0)
        puddle.mesh = plane
        puddle.material_override = material
        puddle.position = positions[i]
        puddle.scale = Vector3(rng.randf_range(1.4, 3.4), 1.0, rng.randf_range(0.75, 1.7))
        puddle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(puddle)

func _add_neon_bounce_lights() -> void:
    _add_neon_light("NeonCyanRoadBounce", Vector3(4.4, 1.15, -30.0), Color(0.08, 0.48, 0.95), 0.78, 8.5)
    _add_neon_light("NeonRedCafeBounce", Vector3(-4.0, 1.65, -47.0), Color(1.0, 0.12, 0.055), 0.62, 7.0)
    _add_neon_light("WarmShopBounce", Vector3(4.8, 1.4, -13.0), Color(1.0, 0.48, 0.18), 0.55, 6.5)

func _add_neon_light(light_name: String, at: Vector3, tint: Color, energy: float, reach: float) -> void:
    var light := OmniLight3D.new()
    light.name = light_name
    light.position = at
    light.light_color = tint
    light.light_energy = energy
    light.omni_range = reach
    light.shadow_enabled = false
    add_child(light)

func _upgrade_existing_rain() -> void:
    var cinematic := get_parent().get_node_or_null("CinematicCairoPass")
    if cinematic == null:
        return
    rain = cinematic.get_node_or_null("CairoRainParticles") as CPUParticles3D
    if rain == null:
        return
    rain.amount = 520
    rain.lifetime = 1.35
    rain.initial_velocity_min = 17.0
    rain.initial_velocity_max = 23.0
    rain.emission_box_extents = Vector3(12.0, 0.1, 16.0)
    rain.visibility_aabb = AABB(Vector3(-14.0, -2.0, -18.0), Vector3(28.0, 22.0, 36.0))

func _find_camera(root: Node) -> Camera3D:
    for child in root.get_children():
        if child is Camera3D:
            return child as Camera3D
        var found := _find_camera(child)
        if found != null:
            return found
    return null

func _process(_delta: float) -> void:
    if is_instance_valid(rain) and is_instance_valid(camera):
        rain.global_position = camera.global_position + Vector3(0.0, 7.0, -4.0)
