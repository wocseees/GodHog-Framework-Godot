extends BaseObject
class_name RainbowRing

@export var power: float = 80.0
@export var nocon_time: float = 0.5
@export var belt_speed: float = 2.0

var debounce: int = 0
var og_basis: Basis
var belt_uv_offset: float = 0.0
# ready
func _ready() -> void:
	super._ready()
	og_basis = global_basis

# physics process
func _physics_process(_delta: float) -> void:
	_update_belt_animation(_delta)
	if debounce > 0:
		debounce = max(debounce - 1, 0)
	else:
		var player = get_tree().get_first_node_in_group("Player")
		if player:
			_check_collision_with_player(player)

# collision with player
func _check_collision_with_player(player) -> void:
	var player_center = player.global_position
	if player.has_method("GetMiddle"):
		player_center = player.GetMiddle()

	var dist = global_position.distance_to(player_center)
	if dist <= 3.0:
		touch_player(player)

# handle rainbow ring
func touch_player(player) -> void:
	if debounce <= 0:
		player.SetAngle(player.AngleFromRbx(og_basis))
		player.pos = global_position - (player.GetUp() * (player.p.height * player.p.scale))

		player.spd = Vector3((power / 60.0) / player.p.scale, 0, 0)

		player.state = Constants.State.airborne
		player.flag.grounded = false
		if player.has_method("ExitBall"):
			player.ExitBall()
		if player.has_method("ResetObjectState"):
			player.ResetObjectState()
		player.dashring_timer = nocon_time * Constants.FRAMERATE
		player.animation = "RainbowRing"
		player.reset_anim = true

		SoundManager.PlaySound(player, "RainbowRing")

		if has_node("AnimationPlayer"):
			$AnimationPlayer.play("Touch")

		debounce = 6

# belt texture animation
func _update_belt_animation(delta: float) -> void:
	belt_uv_offset += belt_speed * delta
	belt_uv_offset = fmod(belt_uv_offset, 1.0)
	var mesh_node = get_node_or_null("DashPanel")
	if mesh_node and mesh_node is MeshInstance3D:
		var mat = mesh_node.get_active_material(0)
		if mat:
			if not mat.resource_local_to_scene:
				mat = mat.duplicate()
				mesh_node.set_surface_override_material(0, mat)
			mat.uv1_offset.y = belt_uv_offset
