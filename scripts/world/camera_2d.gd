extends Camera2D

@export var min_zoom := 1.0
@export var max_zoom := 5.0
@export var zoom_step := 1.1          # >1.0. Bigger => faster steps
@export var zoom_lerp_speed := 12.0   # smoothing
@export var pan_speed := 400.0        # pixels per second
@export var pan_sensitivity: float = 2.0   # tune to taste
@export var invert_y: bool = true           # trackpads feel natural with Y inverted
@export var invert_x: bool = true           # trackpads feel natural with X inverted


var _target_zoom := Vector2.ONE

func _ready() -> void:
	_target_zoom = zoom
	limit_left = -100
	limit_top = -100
	limit_right = 3300
	limit_bottom = 2500

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_zoom_at_mouse(1.0 / zoom_step)  # zoom in
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_zoom_at_mouse(zoom_step)        # zoom out
			get_viewport().set_input_as_handled()

	# Optional: trackpad pinch (magnify) gesture on laptops
	if event is InputEventMagnifyGesture:
		_zoom_at_mouse(event.factor)
		
	# 1) Laptop trackpad two-finger swipe (macOS, some Windows/Linux)
	if event is InputEventPanGesture:
		var d : Vector2 = event.delta        # screen pixels since last event
		if invert_y: d.y = -d.y
		if invert_x: d.x = -d.x
		# compensate for zoom (assumes uniform zoom.x == zoom.y)
		global_position = _position_in_bounds(position - Vector2(d.x / zoom.x, d.y / zoom.y) * pan_sensitivity)
		get_viewport().set_input_as_handled()
	
	# 2) Touch screens: drag to pan
	#elif event is InputEventScreenDrag:
		#var d : Vector2 = event.relative     # screen pixels since last event
		#if invert_y: d.y = -d.y
		#if invert_x: d.x = -d.x
		#global_position -= Vector2(d.x / zoom.x, d.y / zoom.y) * pan_sensitivity
		#get_viewport().set_input_as_handled()

	# 3) Desktop fallback: hold MMB and drag to pan
	#elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE):
		#var d : Vector2 = event.relative
		#if invert_y: d.y = -d.y
		#if invert_x: d.x = -d.x
		#global_position -= Vector2(d.x / zoom.x, d.y / zoom.y) * pan_sensitivity
		#get_viewport().set_input_as_handled()

func _zoom_at_mouse(scale_factor: float) -> void:
	var mouse_world_before := get_global_mouse_position()
	
	var old_zoom := zoom
	# compute new target zoom and clamp
	var new_zoom := _target_zoom * scale_factor
	new_zoom.x = clamp(new_zoom.x, min_zoom, max_zoom)
	new_zoom.y = clamp(new_zoom.y, min_zoom, max_zoom)
	_target_zoom = new_zoom
	zoom = new_zoom
	
	# To keep the mouse on the same location
	var ratio := new_zoom.x / old_zoom.x
	var to_mouse := mouse_world_before - position
	position = _position_in_bounds(position + to_mouse * (1.0 - 1.0 / ratio))

func _physics_process(delta: float) -> void:
	# Arrow keys are mapped by default: ui_left/right/up/down
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if dir != Vector2.ZERO:
		# Use global_position if the camera/node has parents with transforms
		position = _position_in_bounds(position + dir * pan_speed * delta)
		print(position)

func _position_in_bounds(pos: Vector2) -> Vector2:
	return Vector2(
		clamp(pos.x, limit_left, limit_right),
		clamp(pos.y, limit_top, limit_bottom)
	)
