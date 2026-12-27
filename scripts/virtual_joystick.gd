extends Control
## Touch joystick for the left thumb. Emits a normalized vector in the range [-1, 1].
signal vector_changed(value: Vector2)

const DEADZONE := 0.08
const EDGE_PADDING := 14.0

var finger_index := -1
var value := Vector2.ZERO
var knob_position := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(160, 160)
	knob_position = size * 0.5
	queue_redraw()

## Releases any active pointer and emits a neutral movement vector.
## Call this whenever the joystick is hidden or the control mode changes.
func reset_input() -> void:
	finger_index = -1
	_set_value(Vector2.ZERO)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and finger_index == -1:
			finger_index = event.index
			_update_from_position(event.position)
			accept_event()
		elif not event.pressed and event.index == finger_index:
			reset_input()
			accept_event()
	elif event is InputEventScreenDrag and event.index == finger_index:
		_update_from_position(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and finger_index == -1:
			finger_index = -2
			_update_from_position(get_local_mouse_position())
			accept_event()
		elif not event.pressed and finger_index == -2:
			reset_input()
			accept_event()
	elif event is InputEventMouseMotion and finger_index == -2:
		_update_from_position(get_local_mouse_position())
		accept_event()

func _update_from_position(point: Vector2) -> void:
	var center := size * 0.5
	var radius := maxf(1.0, minf(size.x, size.y) * 0.5 - EDGE_PADDING)
	var offset := point - center
	if offset.length() > radius:
		offset = offset.normalized() * radius
	knob_position = center + offset
	_set_value(offset / radius)

func _set_value(next_value: Vector2) -> void:
	value = next_value.limit_length(1.0)
	if value.length() < DEADZONE:
		value = Vector2.ZERO
		knob_position = size * 0.5
	vector_changed.emit(value)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, minf(size.x, size.y) * 0.48, Color(0.025, 0.035, 0.05, 0.48))
	draw_arc(center, minf(size.x, size.y) * 0.48, 0.0, TAU, 48, Color(0.8, 0.82, 0.88, 0.7), 2.0)
	draw_circle(knob_position, minf(size.x, size.y) * 0.22, Color(0.72, 0.12, 0.16, 0.88))
	draw_arc(knob_position, minf(size.x, size.y) * 0.22, 0.0, TAU, 36, Color(1.0, 0.82, 0.72, 0.95), 2.0)
