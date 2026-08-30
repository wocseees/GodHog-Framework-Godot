class_name CollisionHelpers

# raycast hit info
static func Raycast(space_state: PhysicsDirectSpaceState3D, from: Vector3, dir: Vector3, mask: int = 1, areas: bool = false, bodies: bool = true) -> Dictionary:
	if dir.length() < 0.0001:
		return {}
	var query = PhysicsRayQueryParameters3D.create(from, from + dir, mask)
	query.collide_with_areas = areas
	query.collide_with_bodies = bodies
	var result = space_state.intersect_ray(query)
	if result:
		return {
			"hit": result.collider,
			"position": result.position,
			"normal": result.normal,
			"shape": result.shape,
		}
	else:
		return {}

# distance point to aabb
static func SqDistPointAABB(point: Vector3, box_min: Vector3, box_max: Vector3) -> float:
	var sq_dist = 0.0

	var v = point.x
	if v < box_min.x:
		sq_dist += (box_min.x - v) * (box_min.x - v)
	if v > box_max.x:
		sq_dist += (v - box_max.x) * (v - box_max.x)

	v = point.y
	if v < box_min.y:
		sq_dist += (box_min.y - v) * (box_min.y - v)
	if v > box_max.y:
		sq_dist += (v - box_max.y) * (v - box_max.y)

	v = point.z
	if v < box_min.z:
		sq_dist += (box_min.z - v) * (box_min.z - v)
	if v > box_max.z:
		sq_dist += (v - box_max.z) * (v - box_max.z)

	return sq_dist

# sphere vs aabb test
static func TestSphereAABB(sphere_center: Vector3, sphere_radius: float, box_min: Vector3, box_max: Vector3) -> bool:
	var sq_dist = SqDistPointAABB(sphere_center, box_min, box_max)
	return sq_dist <= (sphere_radius * sphere_radius)

# sphere vs rotated box
static func TestSphereRotatedBox(sphere_center: Vector3, sphere_radius: float, box_transform: Transform3D, box_size: Vector3) -> bool:
	var local_center = box_transform.inverse() * sphere_center
	var sq_dist = SqDistPointAABB(local_center, box_size / -2.0, box_size / 2.0)
	return sq_dist <= (sphere_radius * sphere_radius)
