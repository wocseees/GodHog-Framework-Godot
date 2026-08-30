extends BaseObject
class_name DashRamp

@export var power: float = 60.0
@export var nocon_time: float = 0.5
@export var belt_speed: float = 2.0

var debounce: int = 0
var belt_uv_offset: float = 0.0

# ready
func _ready() -> void:
	super._ready()

# physics process
func _physics_process(_delta: float) -> void:
	if debounce > 0:
		debounce = max(debounce - 1, 0)

	_update_belt_animation(_delta)

	if debounce <= 0:
		var player = get_tree().get_first_node_in_group("Player")
		if player:
			_check_collision_with_player(player)

# belt texture animation
func _update_belt_animation(delta: float) -> void:
	belt_uv_offset += belt_speed * delta
	belt_uv_offset = fmod(belt_uv_offset, 1.0)

	for child in get_children():
		if child is MeshInstance3D:
			if not ("mat_1" in child.name):
				continue

			var mat = child.material_override
			if mat == null:
				mat = child.get_active_material(0)

			if mat == null:
				continue

			if not mat.resource_local_to_scene:
				mat = mat.duplicate()
				child.material_override = mat

			mat.uv1_offset.y = -belt_uv_offset

# player touching ramp
func _check_collision_with_player(player) -> void:
	var player_center = player.global_position
	if player.has_method("GetMiddle"):
		player_center = player.GetMiddle()

	var dist = global_position.distance_to(player_center)
	if dist <= 3.0:
		touch_player(player)

# handle dash ramp
func touch_player(player) -> void:
	if debounce <= 0:
		player.pos = root.global_position if root else global_position
		player.SetAngle(player.AngleFromRbx(global_transform.basis))

		var dash_spd = (power / 60.0) / player.p.scale
		player.spd = Vector3(dash_spd, dash_spd / 1.5, 0)

		if player.has_method("ResetObjectState"):
			player.ResetObjectState()
		if player.has_method("ExitBall"):
			player.ExitBall()
		player.dashpanel_timer = nocon_time * Constants.FRAMERATE
		player.state = Constants.State.airborne
		player.flag.grounded = false
		player.animation = "DashRamp"
		player.reset_anim = true

		SoundManager.PlaySound(player, "DashRamp")

		if has_node("AnimationPlayer"):
			$AnimationPlayer.play("Touch")

		debounce = 12
