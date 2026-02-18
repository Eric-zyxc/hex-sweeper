extends PanelContainer
class_name CardView

var dragging := false
var drag_offset := Vector2.ZERO
var home_pos := Vector2.ZERO
var has_home := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func set_home_position(p: Vector2) -> void:
	home_pos = p
	has_home = true
	if !dragging:
		global_position = p

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			drag_offset = global_position - get_global_mouse_position()
			z_index = 1000
			accept_event()
		else:
			dragging = false
			z_index = 0
			accept_event()
			if has_home:
				_snap_back()

func _process(_delta: float) -> void:
	if dragging:
		global_position = get_global_mouse_position() + drag_offset

func _snap_back() -> void:
	var t = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "global_position", home_pos, 0.12)
