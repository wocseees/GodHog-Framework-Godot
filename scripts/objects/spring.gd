extends BaseObject
class_name Spring

@export var power: float = 50.0
@export var nocon_time: float = 0.5

var scripted: bool = false
var debounce: int = 0

# ready
func _ready() -> void:
	super._ready()
	if power < 0:
		power *= -1
		scripted = true

# physics process
func _physics_process(_delta: float) -> void:
	if debounce > 0:
		debounce = max(debounce - 1, 0)

	if debounce <= 0:
		var player = get_tree().get_first_node_in_group("Player")
		if player:
			_check_collision_with_player(player)

# collision with player
func _check_collision_with_player(player) -> void:
	var player_center = player.global_position
	if player.has_method("GetMiddle"):
		player_center = player.GetMiddle()

	var dist = global_position.distance_to(player_center)
	if dist <= 2.0:
		touch_player(player)

# handle spring touch
func touch_player(player) -> void:
	if debounce <= 0:
		var up_vec = global_basis.y.normalized()

		player.SetAngle(CFrameHelpers.FromToRotation(player.GetUp(), up_vec) * player.ang)
		player.pos = global_position
		player.spd = Vector3(0, (power / Constants.FRAMERATE) / player.p.scale, 0)

		player.state = Constants.State.airborne
		player.flag.grounded = false
		player.EnterBall()
		if player.has_method("ExitBall"):
			player.ExitBall()
		if player.has_method("ResetObjectState"):
			player.ResetObjectState()
		player.flag.air_kick = true
		player.spring_timer = nocon_time * Constants.FRAMERATE
		player.flag.scripted_spring = scripted
		player.animation = "SpringStart"
		player.reset_anim = true

		SoundManager.PlaySound(player, "Spring")

		if has_node("AnimationPlayer"):
			$AnimationPlayer.play("Bounce")

		debounce = 6
