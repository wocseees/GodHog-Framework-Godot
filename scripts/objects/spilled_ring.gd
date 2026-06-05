extends BaseObject
class_name SpilledRing

var velocity: Vector3 = Vector3.ZERO
var life: float = 0
var collected: bool = false
var can_collect: bool = false
var has_landed: bool = false
var max_height_reached: float = 0.0
var spawn_pos: Vector3 = Vector3.ZERO
var spawn_timer: float = 0.0

const SPAWN_DELAY: float = 0.1
const MIN_FALL_HEIGHT: float = 0.5
const MIN_DISTANCE_FROM_SPAWN: float = 1.5
const COLLECT_DISTANCE: float = 2.0
const BOUNCE_DAMPING: float = 0.6
const FLOOR_Y: float = 0.5
const CEILING_Y: float = 50.0

# ready
func _ready():
	super._ready()
	spawn_pos = global_position

# physics process
func _physics_process(delta: float) -> void:
	if collected:
		return

	life += delta
	spawn_timer += delta

	if spawn_timer < SPAWN_DELAY:
		position += velocity * delta
		return

	velocity.y -= 60.0 * delta

	position += velocity * delta

	var height_above_floor = position.y - FLOOR_Y
	if height_above_floor > max_height_reached:
		max_height_reached = height_above_floor

	if position.y > CEILING_Y:
		position.y = CEILING_Y
		if velocity.y > 0:
			velocity.y = -velocity.y * 0.3

	var space = get_world_3d().direct_space_state
	if space:
		var ray = PhysicsRayQueryParameters3D.create(position + Vector3(0, 0.5, 0), position + Vector3(0, -2.0, 0), 1)
		var result = space.intersect_ray(ray)
		if result.size() > 0:
			var floor_y = result.position.y + FLOOR_Y
			if position.y <= floor_y:
				position.y = floor_y
				if velocity.y < 0:
					velocity.y = -velocity.y * BOUNCE_DAMPING
					velocity.x *= 0.8
					velocity.z *= 0.8
					if abs(velocity.y) < 1.0:
						velocity.y = 0
					if not has_landed and max_height_reached >= MIN_FALL_HEIGHT:
						has_landed = true
						can_collect = true
		elif position.y <= FLOOR_Y:
			position.y = FLOOR_Y
			if velocity.y < 0:
				velocity.y = -velocity.y * BOUNCE_DAMPING
				velocity.x *= 0.8
				velocity.z *= 0.8
				if abs(velocity.y) < 1.0:
					velocity.y = 0
				if not has_landed and max_height_reached >= MIN_FALL_HEIGHT:
					has_landed = true
					can_collect = true

	rotate_y(deg_to_rad(6.0))

	var player = get_tree().get_first_node_in_group("Player")
	if player:
		_check_collision_with_player(player)

	if life > 8.0:
		visible = int(life * 10) % 2 == 0

	if life > 10.0:
		queue_free()

# collision with player
func _check_collision_with_player(player):
	if collected or not can_collect or not has_landed:
		return

	if spawn_timer < SPAWN_DELAY:
		return

	if global_position.distance_to(spawn_pos) < MIN_DISTANCE_FROM_SPAWN:
		return

	var player_center = player.global_position
	if player.has_method("GetMiddle"):
		player_center = player.GetMiddle()

	var dist = global_position.distance_to(player_center)

	if dist <= COLLECT_DISTANCE:
		touch_player(player)

# handle ring collect
func touch_player(player) -> void:
	if collected:
		return

	if not can_collect or not has_landed:
		return

	if spawn_timer < SPAWN_DELAY:
		return
	if global_position.distance_to(spawn_pos) < MIN_DISTANCE_FROM_SPAWN:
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
			if p is CPUParticles3D:
				p.emitting = true
				if p.has_method("restart"):
					p.restart()

	get_tree().create_timer(1.0).timeout.connect(queue_free)
