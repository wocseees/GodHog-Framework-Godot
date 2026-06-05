extends BaseObject
class_name SpikeTrap

var debounce: int = 0
var active: bool = true

# ready
func _ready() -> void:
	super._ready()

# physics process
func _physics_process(_delta: float) -> void:
	if debounce > 0:
		debounce = max(debounce - 1, 0)

	if active and debounce <= 0:
		var player = get_tree().get_first_node_in_group("Player")
		if player:
			_check_collision_with_player(player)

# collision with player
func _check_collision_with_player(player) -> void:
	if player.get("invulnerability_time") != null and player.invulnerability_time > 0:
		return
	if player.get("invincibility_time") != null and player.invincibility_time > 0:
		return

	var player_center = player.global_position
	if player.has_method("GetMiddle"):
		player_center = player.GetMiddle()

	var spike_center = root.global_position if root else global_position

	var dist = spike_center.distance_to(player_center)
	if dist <= 1.5:
		touch_player(player)

# handle spike damage
func touch_player(player) -> void:
	if active and debounce <= 0:
		if player.get("invulnerability_time") != null and player.invulnerability_time > 0:
			return
		if player.get("invincibility_time") != null and player.invincibility_time > 0:
			return

		var spike_center = root.global_position if root else global_position
		if player.has_method("Damage"):
			if player.Damage(spike_center):
				debounce = 180
