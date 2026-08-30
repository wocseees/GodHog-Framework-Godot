extends BaseObject
class_name Ring

var spd: Vector3 = Vector3.ZERO
var attract_force: float = 0.0
var attract_player = null
var collected: bool = false

const distance: float = 2.0

# ready
func _ready():
	super._ready()

# physics process
func _physics_process(_delta: float) -> void:
	update(1.0)

	if collected:
		return

	var player = get_tree().get_first_node_in_group("Player")
	if player:
		_check_collision_with_player(player)

# collision with player
func _check_collision_with_player(player):
	if collected:
		return

	var player_center = player.global_position
	if player.has_method("GetMiddle"):
		player_center = player.GetMiddle()

	var dist = global_position.distance_to(player_center)

	if dist <= distance:
		touch_player(player)
		return

	if attract_player == null:
		if (player.get("shield") == "Magnet" and dist < 10.0):
			attract_player = player

# update ring attraction
func update(_osc_time: float) -> void:
	if collected:
		return

	if attract_player != null:
		var target_pos = attract_player.global_position
		if attract_player.has_method("GetMiddle"):
			target_pos = attract_player.GetMiddle()

		var diff = target_pos - global_position
		var dist = diff.length()

		if dist != 0:
			var direction = diff.normalized()
			var target_spd = direction * clamp(dist * 0.5, 1.0, 12.0)
			spd = spd.lerp(target_spd, attract_force * 0.1)

		attract_force = min(attract_force + 0.015, 1.0)
		global_position += spd

# handle ring collect
func touch_player(player) -> void:
	if collected:
		return

	collected = true

	if "rings" in player:
		player.rings += 1
		if player.get("hud"):
			player.hud.flash_ring_text(player.rings)
	if "score" in player:
		player.score += 10

	SoundManager.PlaySound(player, "Ring")

	if has_node("RingMesh"):
		get_node("RingMesh").visible = false
	if has_node("Effects/RingLight"):
		get_node("Effects/RingLight").visible = false

	if has_node("Effects"):
		for p in get_node("Effects").get_children():
			if p is GPUParticles3D or p is CPUParticles3D:
				p.emitting = true
				if p.has_method("restart"):
					p.restart()

	get_tree().create_timer(1.0).timeout.connect(queue_free)
