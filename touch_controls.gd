extends Control

const JOYSTICK_RADIUS := 110.0
const KNOB_RADIUS := 42.0
const RUN_BUTTON_RADIUS := 58.0
const MARGIN := 56.0
const DEADZONE := 0.15

var _joystick_touch := -1
var _joystick_origin := Vector2.ZERO
var _joystick_vector := Vector2.ZERO
var _run_touch := -1
var _mouse_joystick := false
var _mouse_run := false

func _ready():
	visible = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	resized.connect(queue_redraw)

func _joystick_home() -> Vector2:
	return Vector2(MARGIN + JOYSTICK_RADIUS, size.y - MARGIN - JOYSTICK_RADIUS)

func _run_button_center() -> Vector2:
	return Vector2(size.x - MARGIN - RUN_BUTTON_RADIUS, size.y - 110.0 - RUN_BUTTON_RADIUS)

func _input(event):
	if not visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if _joystick_touch == -1 and event.position.x < size.x * 0.5:
				_joystick_touch = event.index
				_joystick_origin = event.position
				_update_joystick(event.position)
			elif _run_touch == -1 and event.position.distance_to(_run_button_center()) <= RUN_BUTTON_RADIUS * 1.5:
				_run_touch = event.index
				_set_run(true)
		else:
			if event.index == _joystick_touch:
				_joystick_touch = -1
				_reset_joystick()
			elif event.index == _run_touch:
				_run_touch = -1
				_set_run(false)
	elif event is InputEventScreenDrag:
		if event.index == _joystick_touch:
			_update_joystick(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not DisplayServer.is_touchscreen_available():
		if event.pressed:
			if not _mouse_joystick and event.position.x < size.x * 0.5:
				_mouse_joystick = true
				_joystick_origin = event.position
				_update_joystick(event.position)
			elif not _mouse_run and event.position.distance_to(_run_button_center()) <= RUN_BUTTON_RADIUS * 1.5:
				_mouse_run = true
				_set_run(true)
		else:
			if _mouse_joystick:
				_mouse_joystick = false
				_reset_joystick()
			if _mouse_run:
				_mouse_run = false
				_set_run(false)
	elif event is InputEventMouseMotion and _mouse_joystick:
		_update_joystick(event.position)

func _update_joystick(touch_position: Vector2):
	var offset = touch_position - _joystick_origin
	if offset.length() > JOYSTICK_RADIUS:
		offset = offset.normalized() * JOYSTICK_RADIUS
	_joystick_vector = offset / JOYSTICK_RADIUS
	var input_vector = _joystick_vector if _joystick_vector.length() >= DEADZONE else Vector2.ZERO
	_set_action("move_left", maxf(-input_vector.x, 0.0))
	_set_action("move_right", maxf(input_vector.x, 0.0))
	_set_action("move_forward", maxf(-input_vector.y, 0.0))
	_set_action("move_back", maxf(input_vector.y, 0.0))
	queue_redraw()

func _reset_joystick():
	_joystick_vector = Vector2.ZERO
	for action in ["move_left", "move_right", "move_forward", "move_back"]:
		_set_action(action, 0.0)
	queue_redraw()

func _set_action(action: String, strength: float):
	if strength > 0.0:
		Input.action_press(action, strength)
	elif Input.is_action_pressed(action):
		Input.action_release(action)

func _set_run(enabled: bool):
	if enabled:
		Input.action_press("run")
	else:
		Input.action_release("run")
	queue_redraw()

func _draw():
	var joystick_center = _joystick_origin if _joystick_touch != -1 or _mouse_joystick else _joystick_home()
	draw_circle(joystick_center, JOYSTICK_RADIUS, Color(1, 1, 1, 0.15))
	draw_arc(joystick_center, JOYSTICK_RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.5), 3.0, true)
	draw_circle(joystick_center + _joystick_vector * JOYSTICK_RADIUS, KNOB_RADIUS, Color(1, 1, 1, 0.45))

	var run_center = _run_button_center()
	var run_pressed = _run_touch != -1 or _mouse_run
	var run_color = Color(1.0, 0.55, 0.1, 0.75) if run_pressed else Color(1, 1, 1, 0.2)
	draw_circle(run_center, RUN_BUTTON_RADIUS, run_color)
	draw_arc(run_center, RUN_BUTTON_RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.6), 3.0, true)

	var font = ThemeDB.fallback_font
	var font_size = 18
	var text = "CORRER"
	var text_size = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	draw_string(font, run_center + Vector2(-text_size.x * 0.5, font_size * 0.35), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(1, 1, 1, 0.9))
