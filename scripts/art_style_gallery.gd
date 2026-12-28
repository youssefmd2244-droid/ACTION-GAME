extends TextureRect
## Optional ten-style preview for UI artwork only. Never attach to hero reference meshes.

const STYLE_NAMES := [
	"Clay", "Anime", "Liquid Glass", "Pixel Art", "Watercolor",
	"Pencil", "Neon Hologram", "Paper Cutout", "Toy Bricks", "Oil Paint"
]

var style_material: ShaderMaterial

func _ready() -> void:
	style_material = ShaderMaterial.new()
	style_material.shader = load("res://scripts/art_style_gallery.gdshader") as Shader
	material = style_material
	set_art_style(0)

func set_art_style(index: int) -> void:
	var safe_index := clampi(index, 0, STYLE_NAMES.size() - 1)
	if style_material == null:
		style_material = material as ShaderMaterial
	if style_material != null:
		style_material.set_shader_parameter("style_index", safe_index)

func get_style_name(index: int) -> String:
	return STYLE_NAMES[clampi(index, 0, STYLE_NAMES.size() - 1)]
