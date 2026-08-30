extends Node3D
class_name BaseObject

@export var homing_target: bool = false
@export var root_node_path: NodePath = "."

@onready var root: Node3D = get_node(root_node_path)

# ready
func _ready():
	add_to_group("DSE_Object")

	if DSEObjectManager.instance:
		DSEObjectManager.instance.register_object(self)

# exit tree
func _exit_tree():
	if DSEObjectManager.instance:
		DSEObjectManager.instance.unregister_object(self)

# update object logic
func update(_osc_time: float) -> void:
	pass

# update visual effects
func draw(_dt: float) -> void:
	pass

# handle player touch
func touch_player(_player) -> void:
	pass

# middle position
func GetMiddle() -> Vector3:
	if has_node("Root"):
		return get_node("Root").global_position
	return global_position + Vector3(0, 0.5, 0)
