extends BaseObject
class_name ItemBox

var debounce: int = 0
@onready var icon = $Icon
@onready var model = $Model
@onready var explosion = $Effects
@export var value: String
@export var air: bool
var broken: bool = false

var static_body: StaticBody3D

# ready
func _ready() -> void:
	super._ready()
	self.name = "ItemBox_" + str(get_instance_id())
	self.visible = true
	explosion.visible = false

	var air_bottom = model.find_child("AirBottom", true, false)
	if air_bottom:
		air_bottom.visible = air
	var bottom = model.find_child("Bottom", true, false)
	if bottom:
		bottom.visible = not air

	match value:
		"5Rings": icon.frame = 0
		"10Rings": icon.frame = 1
		"20Rings": icon.frame = 2
		"Shield": icon.frame = 3
		"MagnetShield": icon.frame = 4
		"SpeedShoes": icon.frame = 5
		"1Up": icon.frame = 6
		"Invincibility":icon.frame = 7

	homing_target = true

	static_body = model.get_node_or_null("StaticBody3D")

	if static_body:
		if air:
			var col = static_body.get_node_or_null("CollisionShape3D")
			if col:
				col.queue_free()
	else:
		if not air:
			static_body = StaticBody3D.new()
			static_body.collision_layer = 1
			static_body.collision_mask = 0
			var col_shape = CollisionShape3D.new()
			var cylinder = CylinderShape3D.new()
			cylinder.height = 1.2
			cylinder.radius = 0.6
			col_shape.shape = cylinder
			col_shape.position = Vector3(0, 0.6, 0)
			static_body.add_child(col_shape)
			add_child(static_body)

# physics process
func _physics_process(_delta: float) -> void:
	var player = get_tree().get_first_node_in_group("Player")
	if player:
		if debounce > 0:
			debounce = max(debounce - 1, 0)

		if homing_target and debounce <= 0:
			if _is_player_standing_on_box(player):
				touch_player(player, true)
			else:
				_check_collision_with_player(player)

# player standing on box
func _is_player_standing_on_box(player) -> bool:
	if static_body == null or not is_instance_valid(static_body):
		return false
	if player.get("floor_node") == null:
		return false
	return player.floor_node == static_body

# collision with player
func _check_collision_with_player(player) -> void:
	var player_center = player.global_position
	if player.has_method("GetMiddle"):
		player_center = player.GetMiddle()

	var dist = global_position.distance_to(player_center)
	if air:
		if dist <= 1.2:
			touch_player(player)
	else:
		if dist <= 1.2:
			touch_player(player)

# handle item box break
func touch_player(player, landed_on_top: bool = false) -> void:
	if debounce <= 0 and homing_target:
		if not air:
			var can_break = false
			if landed_on_top:
				can_break = true
			elif player.has_method("BallActive") and player.BallActive():
				can_break = true
			elif player.get("state") != null and player.state in [
				Constants.State.homing, Constants.State.bounce,
				Constants.State.roll, Constants.State.air_kick,
				Constants.State.airborne
			]:
				can_break = true
			if not can_break:
				return

		if player.has_method("GiveItem"):
			player.GiveItem(value)
			player.DisplayCard(icon.frame)

		if player.has_method("GiveScore"):
			player.GiveScore(100)

		if landed_on_top:
			if player.has_method("ObjectBounce"):
				player.flag.grounded = false
				player.floor_node = null
				player.ObjectBounce()
		elif not player.flag.grounded and player.has_method("ObjectBounce"):
			player.ObjectBounce()

		if has_node("Effects"):
			for p in get_node("Effects").get_children():
				if p is CPUParticles3D:
					p.emitting = true
					if p.has_method("restart"):
						p.restart()

		debounce = 30
		SoundManager.PlaySound(player, "ItemBox")
		homing_target = false
		broken = true

		if static_body:
			var col = static_body.get_node_or_null("CollisionShape3D")
			if col and is_instance_valid(col):
				col.queue_free()
			if static_body.get_parent() == self:
				static_body.queue_free()

		if not air:
			var parent_node = static_body if static_body else model
			for child in parent_node.get_children():
				if child is MeshInstance3D and child.name != "Bottom":
					child.visible = false
			icon.visible = false
		else:
			model.visible = false
			icon.visible = false

		_play_explosion()

# explosion animation
func _play_explosion() -> void:
	explosion.visible = true
	var mat = explosion.get_surface_override_material(0)
	if mat:
		mat = mat.duplicate()
		explosion.set_surface_override_material(0, mat)
	var tween = create_tween()
	tween.tween_method(func(v):
		if mat:
			mat.set_shader_parameter("progress", v)
	, 0.0, 1.0, 0.5)
	tween.parallel().tween_method(func(v):
		explosion.scale = Vector3(v, v, v)
	, 3.0, 8.0, 0.5)
	if air:
		tween.tween_callback(queue_free)
