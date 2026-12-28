extends Baseobject
class_name Spring

@export var Power: float = 50.0
@export var NoconTime: float = 0.5

var Scripted: bool = false
var Debounce: int = 0

func _ready() -> void:
	super._ready()
	if Power < 0.0:
		Power *= -1.0
		Scripted = true

func _physics_process(_Delta: float) -> void:
	if Debounce > 0:
		Debounce = maxi(Debounce - 1, 0)

func Radius() -> float:
	return 2.1

func Center() -> Vector3:
	return global_position

func Touch(Player) -> void:
	if Debounce <= 0:
		var UpVec: Vector3 = global_basis.y.normalized()

		Player.Setangle(Cframehelpers.Fromtorotation(Player.Upvec(), UpVec) * Player.Ang)
		Player.Pos = global_position
		Player.PrevPos = Player.Pos
		Player.Spd = Vector3(0.0, (Power / Constants.Framerate) / Player.P.scale, 0.0)

		Player.State = Constants.State.Airborne
		Player.Flag.grounded = false
		Player.Curl()
		if Player.has_method("Uncurl"):
			Player.Uncurl()
		if Player.has_method("Disengage"):
			Player.Disengage()
		Player.Flag.air_kick = true
		Player.SpringTimer = NoconTime * Constants.Framerate
		Player.Flag.scripted_spring = Scripted
		Player.AnimName = "SpringStart"
		Player.ResetAnim = true

		Soundmanager.Sound(Player, "Spring")

		if has_node("AnimationPlayer"):
			$AnimationPlayer.play("Bounce")

		Debounce = 6
