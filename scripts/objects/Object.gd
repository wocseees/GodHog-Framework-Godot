extends Node3D
class_name Baseobject

@export var HomingTarget: bool = false
@export var RootNodePath: NodePath = "."

@onready var Root: Node3D = get_node_or_null(RootNodePath)

func _ready() -> void:
	add_to_group("DSE_Object")
	if Root == null:
		Root = self
	if Dseobjectmanager.Instance:
		Dseobjectmanager.Instance.Registerobject(self)

func _exit_tree() -> void:
	if Dseobjectmanager.Instance:
		Dseobjectmanager.Instance.Unregisterobject(self)

func Update(_OscTime: float) -> void:
	pass

func Draw(_Dt: float) -> void:
	pass

func Touch(_Player) -> void:
	pass

func Radius() -> float:
	return 2.0

func Center() -> Vector3:
	return Root.global_position if is_instance_valid(Root) else global_position

func Middle() -> Vector3:
	if has_node("Root"):
		return get_node("Root").global_position
	return global_position + Vector3(0.0, 0.5, 0.0)
