extends CanvasLayer

var player = null
var joystick_pos = Vector2(300, 800)
var joystick_radius = 120
var dragging = false
var joystick_touch_index: int = -1

# ready
func _ready():
	var joy_bg = ColorRect.new()
	joy_bg.name = "JoystickBG"
	joy_bg.size = Vector2(joystick_radius * 2, joystick_radius * 2)
	joy_bg.position = joystick_pos - Vector2(joystick_radius, joystick_radius)
	joy_bg.color = Color(0.05, 0.05, 0.05, 0.4)
	add_child(joy_bg)

	var joy_style = StyleBoxFlat.new()
	joy_style.bg_color = Color(0.1, 0.1, 0.1, 0.6)
	joy_style.set_corner_radius_all(joystick_radius)
	joy_style.set_border_width_all(2)
	joy_style.border_color = Color(0.3, 0.3, 0.3, 0.5)

	var joy_panel = Panel.new()
	joy_panel.size = joy_bg.size
	joy_panel.add_theme_stylebox_override("panel", joy_style)
	joy_bg.add_child(joy_panel)

	var knob = Panel.new()
	knob.name = "JoystickKnob"
	knob.size = Vector2(80, 80)
	knob.position = Vector2(joystick_radius - 40, joystick_radius - 40)

	var knob_style = StyleBoxFlat.new()
	knob_style.bg_color = Color(0.3, 0.3, 0.3, 0.9)
	knob_style.set_corner_radius_all(40)
	knob_style.set_border_width_all(3)
	knob_style.border_color = Color(0.5, 0.5, 0.5, 0.8)

	knob.add_theme_stylebox_override("panel", knob_style)
	joy_bg.add_child(knob)

	_create_button("JUMP", "jump", Vector2(get_viewport().size.x - 270, get_viewport().size.y - 230), Color(0.15, 0.15, 0.15))
	_create_button("ROLL", "roll", Vector2(get_viewport().size.x - 140, get_viewport().size.y - 360), Color(0.15, 0.15, 0.15))
	_create_button("BOOST", "secondary_action", Vector2(get_viewport().size.x - 400, get_viewport().size.y - 400), Color(0.15, 0.15, 0.15))

# create button
func _create_button(text, action, pos, color):
	var btn = Button.new()
	btn.name = text
	btn.text = text
	btn.custom_minimum_size = Vector2(130, 130)
	btn.position = pos - Vector2(65, 65)

	var style_normal = StyleBoxFlat.new()
	style_normal.bg_color = color
	style_normal.set_corner_radius_all(65)
	style_normal.set_border_width_all(4)
	style_normal.border_color = Color(0.3, 0.3, 0.3)

	var style_pressed = style_normal.duplicate()
	style_pressed.bg_color = Color(0.25, 0.25, 0.25)
	style_pressed.border_color = Color(0.6, 0.6, 0.6)

	btn.add_theme_stylebox_override("normal", style_normal)
	btn.add_theme_stylebox_override("pressed", style_pressed)
	btn.add_theme_stylebox_override("hover", style_normal)
	btn.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))

	btn.gui_input.connect(_on_button_input.bind(action))
	add_child(btn)

# on button input
func _on_button_input(event, action):
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		if event.pressed:
			Input.action_press(action)
		else:
			Input.action_release(action)

# input
func _input(event):
	if event is InputEventScreenTouch:
		var pos = event.position
		var dist = pos.distance_to(joystick_pos)

		if event.pressed and joystick_touch_index == -1 and dist < joystick_radius:
			dragging = true
			joystick_touch_index = event.index
		elif not event.pressed and event.index == joystick_touch_index:
			dragging = false
			joystick_touch_index = -1
			Input.action_release("move_right")
			Input.action_release("move_left")
			Input.action_release("move_up")
			Input.action_release("move_down")
			$JoystickBG/JoystickKnob.position = Vector2(joystick_radius - 40, joystick_radius - 40)
	elif event is InputEventMouseButton:
		var pos = event.position
		var dist = pos.distance_to(joystick_pos)
		if event.pressed and dist < joystick_radius:
			dragging = true
		elif not event.pressed:
			dragging = false
			Input.action_release("move_right")
			Input.action_release("move_left")
			Input.action_release("move_up")
			Input.action_release("move_down")
			$JoystickBG/JoystickKnob.position = Vector2(joystick_radius - 40, joystick_radius - 40)

	if dragging and event is InputEventScreenDrag and event.index == joystick_touch_index:
		var pos = event.position
		var diff = (pos - joystick_pos).limit_length(joystick_radius)
		$JoystickBG/JoystickKnob.position = Vector2(joystick_radius - 40, joystick_radius - 40) + diff

		var move = diff / joystick_radius
		_simulate_action("move_right", move.x > 0.3, abs(move.x))
		_simulate_action("move_left", move.x < -0.3, abs(move.x))
		_simulate_action("move_down", move.y > 0.3, abs(move.y))
		_simulate_action("move_up", move.y < -0.3, abs(move.y))
	elif dragging and event is InputEventMouseMotion:
		var pos = event.position
		var diff = (pos - joystick_pos).limit_length(joystick_radius)
		$JoystickBG/JoystickKnob.position = Vector2(joystick_radius - 40, joystick_radius - 40) + diff

		var move = diff / joystick_radius
		_simulate_action("move_right", move.x > 0.3, abs(move.x))
		_simulate_action("move_left", move.x < -0.3, abs(move.x))
		_simulate_action("move_down", move.y > 0.3, abs(move.y))
		_simulate_action("move_up", move.y < -0.3, abs(move.y))

# simulate action
func _simulate_action(action, pressed, _strength):
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)
