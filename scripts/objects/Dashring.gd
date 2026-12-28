extends Baseobject
class_name Dashring

@export var Power: float = 80.0
@export var NoconTime: float = 0.5

var Debounce: int = 0

func _ready() -> void:
	super._ready()

func _physics_process(_Delta: float) -> void:
	if Debounce > 0:
		Debounce = maxi(Debounce - 1, 0)

func Radius() -> float:
	return 2.5

func Center() -> Vector3:
	return global_position

func Touch(Player) -> void:
	if Debounce <= 0:
		Player.Setangle(Player.Anglefromrbx(global_basis))
		Player.Pos = global_position - (Player.Upvec() * (Player.P.height * Player.P.scale))
		Player.PrevPos = Player.Pos

		Player.Spd = Vector3((Power / 60.0) / Player.P.scale, 0.0, 0.0)

		Player.State = Constants.State.Airborne
		Player.Flag.grounded = false
		if Player.has_method("Uncurl"):
			Player.Uncurl()
		if Player.has_method("Disengage"):
			Player.Disengage()
		Player.DashringTimer = NoconTime * Constants.Framerate
		Player.AnimName = "DashRing"
		Player.ResetAnim = true

		Soundmanager.Sound(Player, "DashRing")
		Soundmanager.Voice(Player, "Boost")

		if has_node("AnimationPlayer"):
			$AnimationPlayer.play("Dash")

		Debounce = 6
