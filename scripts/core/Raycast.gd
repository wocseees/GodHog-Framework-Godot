class_name Collisionhelpers

static var DebugRecord: bool = false
static var DebugRays: Array[Dictionary] = []
static var LastFrameRays: Array[Dictionary] = []
static var DebugRenderRays: Array[Dictionary] = []

static func Beginphysicsframe() -> void:
	if not DebugRecord:
		DebugRays.clear()
		LastFrameRays.clear()
		return
	if DebugRays.size() > 0:
		LastFrameRays = DebugRays.duplicate()
		DebugRays.clear()

static func Cleardebugrays() -> void:
	DebugRays.clear()
	LastFrameRays.clear()
	DebugRenderRays.clear()

static func Recorddebugray(From: Vector3, To: Vector3, Hit: bool, HitPos: Vector3, HitNormal: Vector3, Tag: String = "") -> void:
	if DebugRecord and DebugRays.size() < 256:
		DebugRays.append({
			"from": From,
			"to": To,
			"hit": Hit,
			"hit_pos": HitPos,
			"hit_normal": HitNormal,
			"tag": Tag,
		})

static func Recordrenderray(From: Vector3, To: Vector3, Hit: bool, HitPos: Vector3, HitNormal: Vector3, Tag: String = "") -> void:
	if DebugRecord and DebugRenderRays.size() < 64:
		DebugRenderRays.append({
			"from": From,
			"to": To,
			"hit": Hit,
			"hit_pos": HitPos,
			"hit_normal": HitNormal,
			"tag": Tag,
		})

static func Raycast(SpaceState: PhysicsDirectSpaceState3D, From: Vector3, Dir: Vector3, Mask: int = 1, Areas: bool = false, Bodies: bool = true, Tag: String = "") -> Dictionary:
	if Dir.length() < 0.0001 or SpaceState == null:
		return {}
	var To: Vector3 = From + Dir
	var Query = PhysicsRayQueryParameters3D.create(From, To, Mask)
	Query.collide_with_areas = Areas
	Query.collide_with_bodies = Bodies
	var Result = SpaceState.intersect_ray(Query)
	if Result:
		if DebugRecord:
			Recorddebugray(From, To, true, Result.position, Result.normal, Tag)
		return {
			"hit": Result.collider,
			"position": Result.position,
			"normal": Result.normal,
			"shape": Result.shape,
		}
	else:
		if DebugRecord:
			Recorddebugray(From, To, false, To, Vector3.UP, Tag)
		return {}

static func Sqdistpointaabb(Point: Vector3, BoxMin: Vector3, BoxMax: Vector3) -> float:
	var SqDist = 0.0

	var V = Point.x
	if V < BoxMin.x:
		SqDist += (BoxMin.x - V) * (BoxMin.x - V)
	if V > BoxMax.x:
		SqDist += (V - BoxMax.x) * (V - BoxMax.x)

	V = Point.y
	if V < BoxMin.y:
		SqDist += (BoxMin.y - V) * (BoxMin.y - V)
	if V > BoxMax.y:
		SqDist += (V - BoxMax.y) * (V - BoxMax.y)

	V = Point.z
	if V < BoxMin.z:
		SqDist += (BoxMin.z - V) * (BoxMin.z - V)
	if V > BoxMax.z:
		SqDist += (V - BoxMax.z) * (V - BoxMax.z)

	return SqDist

static func Testsphereaabb(SphereCenter: Vector3, SphereRadius: float, BoxMin: Vector3, BoxMax: Vector3) -> bool:
	var SqDist = Sqdistpointaabb(SphereCenter, BoxMin, BoxMax)
	return SqDist <= (SphereRadius * SphereRadius)

static func Testsphererotatedbox(SphereCenter: Vector3, SphereRadius: float, BoxTransform: Transform3D, BoxSize: Vector3) -> bool:
	var LocalCenter = BoxTransform.affine_inverse() * SphereCenter
	var SqDist = Sqdistpointaabb(LocalCenter, BoxSize / -2.0, BoxSize / 2.0)
	return SqDist <= (SphereRadius * SphereRadius)
