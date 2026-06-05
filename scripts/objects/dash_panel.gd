extends BaseObject
class_name DashPanel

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

	var mesh_node = get_node_or_null("DashPanel")
	if mesh_node and mesh_node is MeshInstance3D:
		var mat = mesh_node.get_active_material(0)
		if mat:
			if not mat.resource_local_to_scene:
				mat = mat.duplicate()
				mesh_node.set_surface_override_material(0, mat)
			mat.uv1_offset.y = belt_uv_offset

# player touching panel
func _check_collision_with_player(player) -> void:
	if not player.flag.grounded:
		return

	var dist = global_position.distance_to(player.global_position)
	if dist <= 2.5:
		touch_player(player)

# handle dash panel
func touch_player(player) -> void:
	if debounce <= 0 and player.flag.grounded:
		player.pos = global_position
		player.SetAngle(global_basis)

		player.spd.x = (power / 60.0) / player.p.scale

		if player.has_method("ResetObjectState"):
			player.ResetObjectState()

		player.dashpanel_timer = nocon_time * Constants.FRAMERATE

		SoundManager.PlaySound(player, "DashPanel")

		if has_node("AnimationPlayer"):
			$AnimationPlayer.play("Touch")

		debounce = 6
