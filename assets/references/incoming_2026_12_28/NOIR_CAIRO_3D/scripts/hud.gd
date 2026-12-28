extends CanvasLayer
var label: Label
func _ready() -> void:
    var panel := PanelContainer.new(); panel.position = Vector2(24,22); panel.custom_minimum_size = Vector2(330,92); add_child(panel)
    var box := VBoxContainer.new(); panel.add_child(box)
    label = Label.new(); label.text = "NOIR CAIRO  |  NIGHT DISTRICT"; label.add_theme_font_size_override("font_size", 18); box.add_child(label)
    var hint := Label.new(); hint.text = "WASD Move   •   SHIFT Sprint   •   Mouse Look   •   ESC Release Cursor"; hint.add_theme_font_size_override("font_size", 12); box.add_child(hint)
    var center := Label.new(); center.text = "+"; center.position = Vector2(632,345); center.add_theme_font_size_override("font_size", 20); add_child(center)
