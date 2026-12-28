@tool
extends Node3D
class_name Automation

@export var Size: Vector3 = Vector3(8.0, 4.0, 20.0):
	set(Val):
		Size = Vector3(maxf(Val.x, 0.5), maxf(Val.y, 0.5), maxf(Val.z, 0.5))
		Updatepreview()

@export var DriveSpeed: float = 3.2
@export var AllowBoost: bool = true
@export var AllowJump: bool = true
@export var LockInput: bool = true

var PreviewMesh: MeshInstance3D = null
var ArrowMesh: MeshInstance3D = null

func _ready() -> void:
	if not is_in_group("Automation"):
		add_to_group("Automation")
	PreviewMesh = get_node_or_null("EditorPreview") as MeshInstance3D
	ArrowMesh = get_node_or_null("EditorArrow") as MeshInstance3D
	Updatepreview()

func Updatepreview() -> void:
	var Show: bool = Engine.is_editor_hint()
	if PreviewMesh != null:
		PreviewMesh.visible = Show
		var Box := PreviewMesh.mesh as BoxMesh
		if Box != null:
			Box.size = Size
	if ArrowMesh != null:
		ArrowMesh.visible = Show
		ArrowMesh.position = Vector3(0.0, 0.0, -Size.z * 0.5 - 0.8)

func Forward() -> Vector3:
	return (-global_basis.z).normalized()

func Targetbasis() -> Basis:
	var Fwd: Vector3 = Forward()
	var Up: Vector3 = global_basis.y.normalized()
	var Right: Vector3 = Fwd.cross(Up).normalized()
	Up = Right.cross(Fwd).normalized()
	return Basis(Fwd, Up, Right)

func Contains(WorldPos: Vector3) -> bool:
	var LocalPos: Vector3 = global_transform.affine_inverse() * WorldPos
	var Half: Vector3 = Size * 0.5
	return absf(LocalPos.x) <= Half.x and absf(LocalPos.y) <= Half.y and absf(LocalPos.z) <= Half.z
