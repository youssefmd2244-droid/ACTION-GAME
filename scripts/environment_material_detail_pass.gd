extends Node3D
## Shared, reversible PBR roughness detail for environment meshes.
## Hero reference models are intentionally excluded to protect their locked appearance.

const DETAIL_SEED := 28122026
const TEXTURE_SIZE := 128

var detail_texture: NoiseTexture2D
var original_materials: Dictionary = {}
var detailed_materials: Dictionary = {}
var processed_mesh_count := 0
var current_quality_level := 0

func _ready() -> void:
	name = "EnvironmentMaterialDetailPass"
	_build_detail_texture()
	_apply_to_environment(get_parent())
	set_quality_level(0)

func _build_detail_texture() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = DETAIL_SEED
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.12
	noise.fractal_octaves = 3
	detail_texture = NoiseTexture2D.new()
	detail_texture.width = TEXTURE_SIZE
	detail_texture.height = TEXTURE_SIZE
	detail_texture.seamless = true
	detail_texture.noise = noise

func _is_protected_branch(node: Node) -> bool:
	var node_name := str(node.name).to_lower()
	return node_name in ["player", "togeet", "youssef_reference_model", "togeet_reference_model", "cairovisualqualitydirector", "environmentmaterialdetailpass"]

func _apply_to_environment(root_node: Node) -> void:
	for child in root_node.get_children():
		if _is_protected_branch(child):
			continue
		_collect_meshes(child)

func _collect_meshes(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		var original := mesh_instance.material_override as StandardMaterial3D
		if original != null:
			var key := str(original.get_instance_id())
			if not detailed_materials.has(key):
				var detailed := original.duplicate() as StandardMaterial3D
				detailed.roughness_texture = detail_texture
				detailed.uv1_scale = Vector3(3.0, 3.0, 3.0)
				detailed_materials[key] = detailed
				original_materials[key] = original
			mesh_instance.set_meta("pbr_detail_material_key", key)
			processed_mesh_count += 1
	for child in node.get_children():
		if _is_protected_branch(child):
			continue
		_collect_meshes(child)

func set_quality_level(level: int) -> void:
	current_quality_level = clampi(level, 0, 9)
	var enabled := current_quality_level >= 2
	_apply_material_state(get_parent(), enabled)

func _apply_material_state(node: Node, enabled: bool) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.has_meta("pbr_detail_material_key"):
			var key := str(mesh_instance.get_meta("pbr_detail_material_key"))
			var material: Material = detailed_materials.get(key) if enabled else original_materials.get(key)
			mesh_instance.material_override = material
	for child in node.get_children():
		if _is_protected_branch(child):
			continue
		_apply_material_state(child, enabled)
