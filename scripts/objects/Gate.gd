@tool
extends Node3D
class_name Gate

@export var Size: Vector3 = Vector3(12.0, 10.0, 12.0):
	set(Val):
		Size = Vector3(maxf(Val.x, 1.0), maxf(Val.y, 1.0), maxf(Val.z, 0.5))
		Updatepreview()

@export var CamDist: float = 18.0
@export var CamPitch: float = -0.06
@export var InvertSide: bool = false
@export var ShowInGame: bool = true:
	set(Val):
		ShowInGame = Val
		Updatepreview()

var PreviewMesh: MeshInstance3D = null
var PlayerInside: bool = false

func _ready() -> void:
	if not is_in_group("SectionGate"):
		add_to_group("SectionGate")
	PreviewMesh = get_node_or_null("EditorGate") as MeshInstance3D
	Updatepreview()

func _process(_Delta: float) -> void:
	if Engine.is_editor_hint():
		Updatepreview()

func Setinside(Inside: bool) -> void:
	if PlayerInside == Inside:
		return
	PlayerInside = Inside
	Updatepreview()

func Updatepreview() -> void:
	if PreviewMesh == null:
		return
	PreviewMesh.visible = Engine.is_editor_hint() or (ShowInGame and not PlayerInside)
	var Box := PreviewMesh.mesh as BoxMesh
	if Box != null:
		Box.size = Size
	var Mat := PreviewMesh.material_override as StandardMaterial3D
	if Mat != null:
		Mat.albedo_color = Color(0.18, 0.72, 1.0, 0.22)

func Axisdir() -> Vector3:
	var Dir: Vector3 = global_basis.x
	Dir.y = 0.0
	if Dir.length_squared() < 0.0001:
		return Vector3.RIGHT
	return Dir.normalized()

func Sidedir() -> Vector3:
	var Dir: Vector3 = global_basis.z
	Dir.y = 0.0
	if Dir.length_squared() < 0.0001:
		Dir = Vector3.BACK
	Dir = Dir.normalized()
	return -Dir if InvertSide else Dir

func Contains(WorldPos: Vector3) -> bool:
	var LocalPos: Vector3 = global_transform.affine_inverse() * WorldPos
	var Half: Vector3 = Size * 0.5
	return absf(LocalPos.x) <= Half.x and absf(LocalPos.y) <= Half.y and absf(LocalPos.z) <= Half.z
