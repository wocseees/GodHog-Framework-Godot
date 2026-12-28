class_name Collision

static func Raycast(CollisionObjects, From: Vector3, Dir: Vector3):
	if Dir.length() < 0.0001:
		return null

	var SpaceState = null
	for Obj in CollisionObjects:
		if Obj and Obj.has_method("get_world_3d"):
			SpaceState = Obj.get_world_3d().direct_space_state
			break
		elif Obj and Obj.has_method("get_world_3d_direct_space_state"):
			SpaceState = Obj.get_world_3d_direct_space_state()
			break

	if SpaceState == null:
		return null

	var Query = PhysicsRayQueryParameters3D.create(From, From + Dir, 1)
	var Result = SpaceState.intersect_ray(Query)

	if Result:
		return Result.collider
	else:
		return null
