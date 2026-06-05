extends Control
class_name MobileJoystick

@export var joystick_radius: float = 120.0
@onready var knob = $Knob

var dragging = false
var joystick_center = Vector2.ZERO
var touch_index: int = -1

# ready
func _ready():
	joystick_center = global_position + size / 2

# input
func _input(event):
	if event is InputEventScreenTouch:
		var pos = event.position
		var dist = pos.distance_to(joystick_center)

		if event.pressed and touch_index == -1 and dist < joystick_radius:
			dragging = true
			touch_index = event.index
		elif not event.pressed and event.index == touch_index:
			dragging = false
			touch_index = -1
			_reset_joystick()
	elif event is InputEventMouseButton:
		var pos = event.position
		var dist = pos.distance_to(joystick_center)
		if event.pressed and dist < joystick_radius:
			dragging = true
		elif not event.pressed:
			dragging = false
			_reset_joystick()

	if dragging and event is InputEventScreenDrag and event.index == touch_index:
		var diff = (event.position - joystick_center).limit_length(joystick_radius)
		knob.position = (size / 2) + diff - (knob.size / 2)

		var move = diff / joystick_radius
		_simulate_action("move_right", move.x > 0.3)
		_simulate_action("move_left", move.x < -0.3)
		_simulate_action("move_down", move.y > 0.3)
		_simulate_action("move_up", move.y < -0.3)
	elif dragging and event is InputEventMouseMotion:
		var diff = (event.position - joystick_center).limit_length(joystick_radius)
		knob.position = (size / 2) + diff - (knob.size / 2)

		var move = diff / joystick_radius
		_simulate_action("move_right", move.x > 0.3)
		_simulate_action("move_left", move.x < -0.3)
		_simulate_action("move_down", move.y > 0.3)
		_simulate_action("move_up", move.y < -0.3)

# reset joystick
func _reset_joystick():
	knob.position = (size / 2) - (knob.size / 2)
	Input.action_release("move_right")
	Input.action_release("move_left")
	Input.action_release("move_up")
	Input.action_release("move_down")

# simulate action
func _simulate_action(action_name, pressed):
	if pressed:
		Input.action_press(action_name)
	else:
		Input.action_release(action_name)
