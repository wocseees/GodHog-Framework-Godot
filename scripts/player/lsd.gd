class_name PlayerLSD

static func LSD_Init(_player, v) -> bool:
	return is_instance_valid(v) and v is Ring and not v.collected

static func LSD_Dist(player, v) -> bool:
	if not is_instance_valid(v) or not v is BaseObject or v.root == null:
		return false
	var mypos = player.GetMiddle()
	var target_pos = v.GetMiddle() if v.has_method("GetMiddle") else v.root.global_position
	var space_state = player.get_world_3d().direct_space_state if player.has_method("get_world_3d") and player.get_world_3d() else null
	if space_state:
		var query = PhysicsRayQueryParameters3D.create(mypos, target_pos)
		if player.has_method("get_rid"):
			query.exclude = [player.get_rid()]
		var res = space_state.intersect_ray(query)
		if not res.is_empty():
			if res.collider != v and res.collider != v.root and not v.is_ancestor_of(res.collider):
				return false
	return true

static func GetLSDObject(player, object_instance):
	if not object_instance:
		object_instance = DSEObjectManager.instance
	if not object_instance:
		return null
	var _dis = 25.0 if player.lsd_obj != null else 12.0
	var _dot = -0.3 if player.lsd_obj != null else 0.2
	return object_instance.GetNearestDot(player.GetMiddle(), player.GetLook(), _dis, _dot, 1.0, 0.5,
		func(v): return LSD_Init(player, v),
		func(v): return LSD_Dist(player, v)
	)

static func ValidateStartLSD(player, _object_instance) -> bool:
	if player.lsd_obj != null and is_instance_valid(player.lsd_obj) and player.lsd_obj is BaseObject and player.lsd_obj.root != null:
		return true
	return false

static func CheckStartLSD(player, object_instance) -> bool:
	player.lsd_obj = GetLSDObject(player, object_instance)
	return ValidateStartLSD(player, object_instance)

static func RunLSD(player, object_instance) -> bool:
	if not object_instance:
		object_instance = DSEObjectManager.instance
	player.flag.grounded = false
	player.SetAngle(CFrameHelpers.FromToRotation(player.GetUp(), -player.gravity.normalized()) * player.ang)

	player.lsd_obj = GetLSDObject(player, object_instance)
	if player.lsd_obj == null or not is_instance_valid(player.lsd_obj) or not player.lsd_obj is BaseObject or player.lsd_obj.root == null:
		if player.spd.length() != 0:
			player.spd = player.spd.normalized() * 5.0
		return true

	var target_pos = player.lsd_obj.GetMiddle() if player.lsd_obj.has_method("GetMiddle") else player.lsd_obj.root.global_position
	var world_cf = Transform3D(player.ang, player.pos)
	world_cf.origin += player.GetUp() * (player.p.height * player.p.scale)
	var local_pos = world_cf.inverse() * target_pos
	var local_turnpos = Vector3(local_pos.x, 0, local_pos.z)
	var local_dir = local_turnpos.normalized() if local_turnpos.length() > 0.0001 else Vector3(1, 0, 0)

	var max_turn = deg_to_rad(45.0)
	var turn = VectorHelpers.SignedAngle(Vector3(1, 0, 0), local_dir, Vector3(0, 1, 0))
	player.Turn(clampf(turn, -max_turn, max_turn))

	var world_cf2 = Transform3D(player.ang, player.pos)
	world_cf2.origin += player.GetUp() * (player.p.height * player.p.scale)
	var local_pos2 = world_cf2.inverse() * target_pos
	var power = clampf(local_pos2.length() / max(player.p.scale, 0.001), 3.0, 10.0)

	if local_pos2.length() > 0.0001:
		player.spd = local_pos2.normalized() * power

	return false
