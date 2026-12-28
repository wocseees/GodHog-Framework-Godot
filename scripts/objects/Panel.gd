extends Baseobject
class_name Dashpanel

@export var Power: float = 60.0
@export var NoconTime: float = 0.5
@export var BeltSpeed: float = 2.0

var Debounce: int = 0
var BeltUvOffset: float = 0.0
var BeltMat: StandardMaterial3D = null

func _ready() -> void:
	super._ready()
	var M := get_node_or_null("DashPanel")
	if M and M is MeshInstance3D:
		var Mat = M.get_active_material(0)
		if Mat and Mat is StandardMaterial3D:
			var Dup: StandardMaterial3D = Mat.duplicate() as StandardMaterial3D
			Dup.resource_local_to_scene = true
			Dup.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			M.set_surface_override_material(0, Dup)
			BeltMat = Dup

func _process(Delta: float) -> void:
	if BeltMat:
		BeltUvOffset = fmod(BeltUvOffset + BeltSpeed * Delta, 1.0)
		BeltMat.uv1_offset.y = BeltUvOffset

func _physics_process(_Delta: float) -> void:
	if Debounce > 0:
		Debounce = maxi(Debounce - 1, 0)

func Radius() -> float:
	return 2.2

func Touch(Player) -> void:
	if Debounce <= 0 and Player.Flag.grounded:
		Player.Pos = global_position
		Player.PrevPos = Player.Pos
		Player.Setangle(global_basis)

		Player.Spd.x = (Power / 60.0) / Player.P.scale

		if Player.has_method("Disengage"):
			Player.Disengage()

		Player.DashpanelTimer = NoconTime * Constants.Framerate

		Soundmanager.Sound(Player, "DashPanel")
		Soundmanager.Voice(Player, "Boost")

		if has_node("AnimationPlayer"):
			$AnimationPlayer.play("Touch")

		Debounce = 6
