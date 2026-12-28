extends Baseobject
class_name Rainbowring

@export var Power: float = 80.0
@export var NoconTime: float = 0.5
@export var BeltSpeed: float = 2.0

var Debounce: int = 0
var OgBasis: Basis

func _ready() -> void:
	super._ready()
	OgBasis = global_basis

func _physics_process(_Delta: float) -> void:
	if Debounce > 0:
		Debounce = maxi(Debounce - 1, 0)

func Radius() -> float:
	return 3.0

func Touch(Player) -> void:
	if Debounce <= 0:
		Player.Setangle(Player.Anglefromrbx(OgBasis))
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
		Player.AnimName = "RainbowRing"
		Player.ResetAnim = true

		Soundmanager.Sound(Player, "RainbowRing")

		if has_node("AnimationPlayer"):
			$AnimationPlayer.play("Touch")

		Debounce = 6
