extends BaseObject
class_name HomingTest

var debounce: int = 0

# ready
func _ready() -> void:
	super._ready()
	self.name = "HomingTest_" + str(get_instance_id())
	homing_target = true

# physics process
func _physics_process(_delta: float) -> void:
	var player = get_tree().get_first_node_in_group("Player")
	if player:
		var dist = global_position.distance_to(player.pos)

		if not homing_target and dist > 10.0:
			homing_target = true
			debounce = 0

		if debounce > 0:
			debounce = max(debounce - 1, 0)

		if homing_target and debounce <= 0:
			_check_collision_with_player(player)

# collision with player
func _check_collision_with_player(player) -> void:
	var player_center = player.global_position
	if player.has_method("GetMiddle"):
		player_center = player.GetMiddle()

	var dist = global_position.distance_to(player_center)
	if dist <= 0.8:
		touch_player(player)

# handle homing test
func touch_player(player) -> void:
	if debounce <= 0:
		if not player.flag.grounded and player.has_method("BallActive") and player.BallActive():
			if player.has_method("GetMiddle"):
				player.pos += global_position - player.GetMiddle()
			else:
				player.pos += global_position - player.pos

			if player.has_method("ObjectBounce"):
				player.ObjectBounce()

			if has_node("AnimationPlayer"):
				$AnimationPlayer.play("Touch")

			debounce = 30
			homing_target = false
