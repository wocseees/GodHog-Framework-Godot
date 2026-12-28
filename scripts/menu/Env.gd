class_name Menuenvironment
extends Node3D

@export var CameraParallaxStrength: Vector2 = Vector2(0.4, 0.25)

@onready var Camera: Camera3D = $Camera3D

var BaseCameraPos: Vector3

func _ready() -> void:
	BaseCameraPos = Camera.position

func _process(Delta: float) -> void:
	var VpSize = get_viewport().get_visible_rect().size
	var MouseNorm = (get_viewport().get_mouse_position() / VpSize) - Vector2(0.5, 0.5)
	var Target = BaseCameraPos + Vector3(MouseNorm.x * CameraParallaxStrength.x, -MouseNorm.y * CameraParallaxStrength.y, 0.0)
	Camera.position = Camera.position.lerp(Target, 1.0 - exp(-5.0 * Delta))
