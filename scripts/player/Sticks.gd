extends Control
class_name Mobilejoystick

@export var JoystickRadius: float = 120.0
@onready var Knob = $Knob

var Dragging = false
var JoystickCenter = Vector2.ZERO
var TouchIndex: int = -1

func _ready():
	JoystickCenter = global_position + size / 2

func _input(Event):
	if Event is InputEventScreenTouch:
		var Pos = Event.position
		var Dist = Pos.distance_to(JoystickCenter)

		if Event.pressed and TouchIndex == -1 and Dist < JoystickRadius:
			Dragging = true
			TouchIndex = Event.index
		elif not Event.pressed and Event.index == TouchIndex:
			Dragging = false
			TouchIndex = -1
			Resetjoystick()
	elif Event is InputEventMouseButton:
		var Pos = Event.position
		var Dist = Pos.distance_to(JoystickCenter)
		if Event.pressed and Dist < JoystickRadius:
			Dragging = true
		elif not Event.pressed:
			Dragging = false
			Resetjoystick()

	if Dragging and Event is InputEventScreenDrag and Event.index == TouchIndex:
		var Diff = (Event.position - JoystickCenter).limit_length(JoystickRadius)
		Knob.position = (size / 2) + Diff - (Knob.size / 2)

		var Move = Diff / JoystickRadius
		Simulateaction("move_right", Move.x > 0.3)
		Simulateaction("move_left", Move.x < -0.3)
		Simulateaction("move_down", Move.y > 0.3)
		Simulateaction("move_up", Move.y < -0.3)
	elif Dragging and Event is InputEventMouseMotion:
		var Diff = (Event.position - JoystickCenter).limit_length(JoystickRadius)
		Knob.position = (size / 2) + Diff - (Knob.size / 2)

		var Move = Diff / JoystickRadius
		Simulateaction("move_right", Move.x > 0.3)
		Simulateaction("move_left", Move.x < -0.3)
		Simulateaction("move_down", Move.y > 0.3)
		Simulateaction("move_up", Move.y < -0.3)

func Resetjoystick():
	Knob.position = (size / 2) - (Knob.size / 2)
	Input.action_release("move_right")
	Input.action_release("move_left")
	Input.action_release("move_up")
	Input.action_release("move_down")

func Simulateaction(ActionName, Pressed):
	if Pressed:
		Input.action_press(ActionName)
	else:
		Input.action_release(ActionName)
