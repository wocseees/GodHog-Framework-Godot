extends Baseobject
class_name Dashramp

@export var Power: float = 60.0
@export var NoconTime: float = 0.5
@export var BeltSpeed: float = 2.0

var Debounce: int = 0
var BeltUvOffset: float = 0.0
var BeltMats: Array[StandardMaterial3D] = []

func _ready() -> void:
	super._ready()
	for Child in get_children():
		if Child is MeshInstance3D and ("mat_1" in Child.name):
			var Mat = Child.material_override
			if Mat == null:
				Mat = Child.get_active_material(0)
			if Mat and Mat is StandardMaterial3D:
				var Dup: StandardMaterial3D = Mat.duplicate() as StandardMaterial3D
				Dup.resource_local_to_scene = true
				Dup.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
				Child.material_override = Dup
				BeltMats.append(Dup)

func _process(Delta: float) -> void:
	if BeltMats.is_empty():
		return
	BeltUvOffset = fmod(BeltUvOffset + BeltSpeed * Delta, 1.0)
	for Mat in BeltMats:
		Mat.uv1_offset.y = -BeltUvOffset

func _physics_process(_Delta: float) -> void:
	if Debounce > 0:
		Debounce = maxi(Debounce - 1, 0)

func Radius() -> float:
	return 3.0

func Touch(Player) -> void:
	if Debounce <= 0:
		Player.Pos = Root.global_position if is_instance_valid(Root) else global_position
		Player.PrevPos = Player.Pos
		Player.Setangle(Player.Anglefromrbx(global_transform.basis))

		var DashSpd: float = (Power / 60.0) / Player.P.scale
		Player.Spd = Vector3(DashSpd, DashSpd / 1.5, 0.0)

		if Player.has_method("Disengage"):
			Player.Disengage()
		if Player.has_method("Uncurl"):
			Player.Uncurl()
		Player.DashpanelTimer = NoconTime * Constants.Framerate
		Player.State = Constants.State.Airborne
		Player.Flag.grounded = false
		Player.AnimName = "DashRamp"
		Player.ResetAnim = true

		Soundmanager.Sound(Player, "DashRamp")
		Soundmanager.Voice(Player, "Boost")

		if has_node("AnimationPlayer"):
			$AnimationPlayer.play("Touch")

		Debounce = 12
