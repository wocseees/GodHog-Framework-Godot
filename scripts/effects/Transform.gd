class_name Supertransformfx
extends Node3D

@onready var EmeraldPivot: Node3D = get_node_or_null("EmeraldPivot") as Node3D
@onready var Emeralds: Node3D = get_node_or_null("EmeraldPivot/ChaosEmeralds") as Node3D

var EmAnim: AnimationPlayer = null
var EmSkeleton: Skeleton3D = null
var GemBones: Array[int] = []
var RootRestInv: Transform3D = Transform3D.IDENTITY
var RootBasisInv: Basis = Basis.IDENTITY
var GemRestBases: Dictionary = {}
var PrevQuats: Dictionary = {}

var GatherActive: bool = false
var GatherTime: float = 0.0
var GatherDuration: float = 1.35
var OrbitAngle: float = 0.0
var SpinAngle: float = 0.0


func _ready() -> void:
	Cacheemeralds()
	if Emeralds:
		Emeralds.visible = false
		Emeralds.scale = Vector3.ONE


func Cacheemeralds() -> void:
	if Emeralds == null:
		return
	if EmAnim == null:
		EmAnim = Emeralds.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if EmSkeleton == null:
		EmSkeleton = Emeralds.find_child("Skeleton3D", true, false) as Skeleton3D
	if EmSkeleton != null and GemBones.is_empty():
		var RootRest := EmSkeleton.get_bone_global_rest(0)
		RootRestInv = RootRest.affine_inverse()
		RootBasisInv = RootRest.basis.orthonormalized().inverse()
		for Bi in range(EmSkeleton.get_bone_count()):
			if EmSkeleton.get_bone_parent(Bi) >= 0:
				GemBones.append(Bi)
				GemRestBases[Bi] = EmSkeleton.get_bone_global_rest(Bi).basis.orthonormalized()


func _process(Delta: float) -> void:
	if GatherActive:
		GatherTime += Delta
		var U := clampf(GatherTime / maxf(GatherDuration, 0.01), 0.0, 1.0)
		OrbitAngle += lerpf(3.2, 13.5, U * U) * Delta
		SpinAngle += lerpf(4.5, 16.0, U) * Delta
		Applyemeraldposes(U)


func Applyemeraldposes(U: float) -> void:
	Cacheemeralds()
	if EmSkeleton == null or GemBones.is_empty():
		return

	var R: float
	if U < 0.22:
		var TOut := clampf(U / 0.22, 0.0, 1.0)
		R = lerpf(0.12, 1.42, 1.0 - pow(1.0 - TOut, 3.0))
	elif U <= 0.76:
		R = 1.42
	else:
		var TIn := clampf((U - 0.76) / 0.24, 0.0, 1.0)
		R = lerpf(1.42, 0.0, pow(TIn, 3.0))

	var GemScale: float
	if U < 0.10:
		GemScale = lerpf(0.25, 1.0, clampf(U / 0.10, 0.0, 1.0))
	elif U <= 0.85:
		GemScale = 1.0
	else:
		GemScale = lerpf(1.0, 0.08, clampf((U - 0.85) / 0.15, 0.0, 1.0))

	var Count := GemBones.size()
	for I in range(Count):
		var Bi: int = GemBones[I]
		var Theta := OrbitAngle + float(I) * (TAU / float(Count))
		var WorldPos := Vector3(cos(Theta) * R, 0.22, sin(Theta) * R)
		var LocalPos: Vector3 = RootRestInv * WorldPos
		var WorldRot := Basis(Vector3.UP, SpinAngle + float(I) * 0.9)
		var LocalRot: Quaternion = (RootBasisInv * WorldRot * (GemRestBases[Bi] as Basis)).orthonormalized().get_rotation_quaternion()
		if PrevQuats.has(Bi) and (PrevQuats[Bi] as Quaternion).dot(LocalRot) < 0.0:
			LocalRot = -LocalRot
		PrevQuats[Bi] = LocalRot
		EmSkeleton.set_bone_pose_position(Bi, LocalPos)
		EmSkeleton.set_bone_pose_rotation(Bi, LocalRot)
		EmSkeleton.set_bone_pose_scale(Bi, Vector3.ONE * GemScale)


func Warmupnodes() -> Array:
	if Emeralds != null and is_instance_valid(Emeralds):
		return [Emeralds]
	return []


func Startgather(Duration: float = 1.35) -> void:
	Cacheemeralds()
	GatherDuration = maxf(Duration, 0.2)
	GatherActive = true
	GatherTime = 0.0
	OrbitAngle = 0.0
	SpinAngle = 0.0
	PrevQuats.clear()
	if EmeraldPivot:
		EmeraldPivot.rotation = Vector3.ZERO
	if EmAnim:
		EmAnim.stop()
	if EmSkeleton:
		EmSkeleton.reset_bone_poses()
	if Emeralds:
		Emeralds.scale = Vector3.ONE
		Emeralds.visible = true
	Applyemeraldposes(0.0)


func Triggerburst() -> void:
	Hideemeralds()


func Hideemeralds() -> void:
	GatherActive = false
	if EmAnim:
		EmAnim.stop()
	if Emeralds:
		Emeralds.visible = false
		Emeralds.scale = Vector3.ONE
