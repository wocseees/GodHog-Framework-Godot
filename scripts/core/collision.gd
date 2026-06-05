class_name Collision

# raycast against objects
static func Raycast(collision_objects, from: Vector3, dir: Vector3):
	if dir.length() < 0.0001:
		return null

	var space_state = null
	for obj in collision_objects:
		if obj and obj.has_method("get_world_3d"):
			space_state = obj.get_world_3d().direct_space_state
			break
		elif obj and obj.has_method("get_world_3d_direct_space_state"):
			space_state = obj.get_world_3d_direct_space_state()
			break

	if space_state == null:
		return null

	var query = PhysicsRayQueryParameters3D.create(from, from + dir, 1)
	var result = space_state.intersect_ray(query)

	if result:
		return result.collider
	else:
		return null
