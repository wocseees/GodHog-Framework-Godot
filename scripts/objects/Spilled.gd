extends Baseobject
class_name Spilledring

var Velocity: Vector3 = Vector3.ZERO
var Life: float = 0.0
var Collected: bool = false
var CanCollect: bool = false
var HasLanded: bool = false
var MaxHeightReached: float = 0.0
var SpawnPos: Vector3 = Vector3.ZERO
var SpawnTimer: float = 0.0

const SpawnDelay: float = 0.1
const MinFallHeight: float = 0.5
const MinDistanceFromSpawn: float = 1.5
const CollectDistance: float = 2.0
const BounceDamping: float = 0.6
const DefaultFloorY: float = 0.5
const CeilingY: float = 50.0

var FloorRay: PhysicsRayQueryParameters3D = null

func _ready() -> void:
	super._ready()
	SpawnPos = global_position
	FloorRay = PhysicsRayQueryParameters3D.new()
	FloorRay.collision_mask = 1

func Radius() -> float:
	return CollectDistance

func Center() -> Vector3:
	return global_position

func _physics_process(Delta: float) -> void:
	if Collected:
		set_physics_process(false)
		return

	Life += Delta
	SpawnTimer += Delta

	if SpawnTimer < SpawnDelay:
		position += Velocity * Delta
		return

	Velocity.y -= 60.0 * Delta
	position += Velocity * Delta

	var HeightAboveFloor: float = position.y - DefaultFloorY
	if HeightAboveFloor > MaxHeightReached:
		MaxHeightReached = HeightAboveFloor

	if position.y > CeilingY:
		position.y = CeilingY
		if Velocity.y > 0.0:
			Velocity.y = -Velocity.y * 0.3

	var Space := get_world_3d().direct_space_state
	var LandedOnSurface := false
	if Space:
		FloorRay.from = position + Vector3(0.0, 0.5, 0.0)
		FloorRay.to = position + Vector3(0.0, -2.0, 0.0)
		var Result: Dictionary = Space.intersect_ray(FloorRay)
		if Result.size() > 0:
			var FloorY: float = Result.position.y + DefaultFloorY
			if position.y <= FloorY:
				position.y = FloorY
				LandedOnSurface = true

	if not LandedOnSurface and position.y <= DefaultFloorY:
		position.y = DefaultFloorY
		LandedOnSurface = true

	if LandedOnSurface and Velocity.y < 0.0:
		Velocity.y = -Velocity.y * BounceDamping
		Velocity.x *= 0.8
		Velocity.z *= 0.8
		if absf(Velocity.y) < 1.0:
			Velocity.y = 0.0
		if not HasLanded and MaxHeightReached >= MinFallHeight:
			HasLanded = true
			CanCollect = true

	rotate_y(deg_to_rad(6.0))

	if Life > 8.0:
		visible = int(Life * 10.0) % 2 == 0

	if Life > 10.0:
		if Dseobjectmanager.Instance:
			Dseobjectmanager.Instance.Unregisterobject(self)
		queue_free()

func Touch(Player) -> void:
	if Collected or not CanCollect or not HasLanded:
		return
	if SpawnTimer < SpawnDelay:
		return
	if global_position.distance_squared_to(SpawnPos) < MinDistanceFromSpawn * MinDistanceFromSpawn:
		return

	Collected = true
	set_physics_process(false)
	if Dseobjectmanager.Instance:
		Dseobjectmanager.Instance.Unregisterobject(self)

	if "Rings" in Player:
		Player.Rings += 1
		if Player.get("Hud"):
			Player.Hud.Flashringtext(Player.Rings)
	if Player.has_method("Energize"):
		Player.Energize(Player.BoostRingGain)
	if "Score" in Player:
		Player.Score += 10

	Soundmanager.Sound(Player, "Ring")

	var RingMesh := get_node_or_null("RingMesh")
	if RingMesh:
		RingMesh.visible = false
	var Anim := get_node_or_null("AnimationPlayer2")
	if Anim and Anim.has_method("stop"):
		Anim.stop()

	var Effects := get_node_or_null("Effects")
	if Effects:
		for P in Effects.get_children():
			if P is CPUParticles3D or P is GPUParticles3D:
				P.emitting = true
				if P.has_method("restart"):
					P.restart()

	if is_inside_tree():
		get_tree().create_timer(1.0).timeout.connect(Safefree)

func Safefree() -> void:
	if is_instance_valid(self):
		queue_free()
