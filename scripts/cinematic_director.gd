extends CanvasLayer
## Plays only explicitly approved Ogg Theora cinematics listed in the manifest.
## Gameplay, AI, physics and combat remain in the Godot world.

const MANIFEST_PATH := "res://assets/wan22/cinematics/approved_manifest.json"
const APPROVED_PREFIX := "res://assets/wan22/cinematics/approved/"

var video_player: VideoStreamPlayer
var status_label: Label


func _ready() -> void:
	name = "CinematicDirector"
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_player()


func _build_player() -> void:
	var background := ColorRect.new()
	background.name = "CinematicBackground"
	background.color = Color.BLACK
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.visible = false
	add_child(background)

	video_player = VideoStreamPlayer.new()
	video_player.name = "ApprovedCinematicPlayer"
	video_player.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	video_player.expand = true
	video_player.autoplay = false
	video_player.visible = false
	video_player.finished.connect(_on_video_finished)
	add_child(video_player)

	status_label = Label.new()
	status_label.text = ""
	status_label.visible = false
	status_label.position = Vector2(24, 20)
	add_child(status_label)
	background.set_meta("video_background", true)
	video_player.set_meta("background_node", background)


func play_approved(scene_id: String) -> bool:
	var id_regex := RegEx.new()
	id_regex.compile("^[a-z][a-z0-9_-]{1,47}$")
	if id_regex.search(scene_id) == null:
		push_warning("Invalid cinematic scene id: " + scene_id)
		return false
	if not FileAccess.file_exists(MANIFEST_PATH):
		push_warning("No approved cinematic manifest exists yet.")
		return false

	var file := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_warning("Cinematic manifest is invalid JSON.")
		return false
	var scenes: Dictionary = parsed.get("scenes", {})
	if not scenes.has(scene_id):
		push_warning("Cinematic is not approved: " + scene_id)
		return false

	var entry: Dictionary = scenes[scene_id]
	var path := str(entry.get("file", ""))
	if not path.begins_with(APPROVED_PREFIX) or not path.ends_with(".ogv"):
		push_warning("Rejected cinematic path outside approved OGV directory.")
		return false
	var stream := load(path) as VideoStream
	if stream == null:
		push_warning("Could not load approved cinematic: " + path)
		return false

	video_player.stream = stream
	video_player.visible = true
	var background := video_player.get_meta("background_node") as ColorRect
	background.visible = true
	video_player.play()
	return true


func stop_cinematic() -> void:
	if video_player != null:
		video_player.stop()
		_on_video_finished()


func _on_video_finished() -> void:
	if video_player == null:
		return
	video_player.visible = false
	var background := video_player.get_meta("background_node") as ColorRect
	if background != null:
		background.visible = false
