class_name PlayerLSD

# lsd target check
static func LSD_Init(_player, v) -> bool:
	return v is Ring and v.collected != true

# line of sight check
static func LSD_Dist(player, v) -> bool:
	if not v is BaseObject:
		return false
	var mypos = player.GetMiddle()
	var hit = Collision.Raycast([player.level_terrain, player.collision_reference], mypos, v.root.global_position - mypos)
	return hit == null

# nearest lsd target
static func GetLSDObject(player, object_instance):
	var _dis = 20.0 if player.lsd_obj != null else 5.0
	var _dot = -0.1
	return object_instance.GetNearestDot(player.GetMiddle(), player.GetLook(), _dis, _dot, 1, 0,
		func(v): return LSD_Init(player, v),
		func(v): return LSD_Dist(player, v)
	)

# validate lsd chain
static func ValidateStartLSD(player, object_instance) -> bool:
	if player.lsd_obj != null and player.lsd_obj is BaseObject:
		var look = player.GetLook()
		var dis = 20
		var near = object_instance.GetNearest(player.lsd_obj.root.global_position, dis,
			func(v): return LSD_Init(player, v) and v != player.lsd_obj,
			func(_v): return true
		)
		if near == null or not near is BaseObject:
			return false

		var dir = near.root.global_position - player.lsd_obj.root.global_position
		if dir.length() == 0:
			return false
		else:
			dir = dir.normalized()

		return abs(look.dot(dir)) > 0.5
	else:
		return false

# check start lsd
static func CheckStartLSD(player, object_instance) -> bool:
	player.lsd_obj = GetLSDObject(player, object_instance)
	return ValidateStartLSD(player, object_instance)

# run lsd logic
static func RunLSD(player, object_instance) -> bool:
	player.flag.grounded = false
	player.SetAngle(CFrameHelpers.FromToRotation(player.GetUp(), -player.gravity.normalized()) * player.ang)

	player.lsd_obj = GetLSDObject(player, object_instance)
	if player.lsd_obj == null or not player.lsd_obj is BaseObject:
		if player.spd.length() != 0:
			player.spd = player.spd.normalized() * 5
		return true

	var world_cf = player.ToWorldCFrame()
	world_cf.origin += player.GetUp() * (player.p.height * player.p.scale)
	var local_pos = world_cf.inverse() * player.lsd_obj.root.global_position
	var local_turnpos = Vector3(local_pos.x, 0, local_pos.z)
	var local_dir = local_turnpos.normalized() if local_turnpos.length() != 0 else Vector3(0, 0, -1)

	var max_turn = deg_to_rad(33.75)

	var turn = VectorHelpers.SignedAngle(Vector3(0, 0, -1), local_dir, Vector3(0, 1, 0))
	player.Turn(clampf(turn, -max_turn, max_turn))

	var world_cf2 = player.ToWorldCFrame()
	world_cf2.origin += player.GetUp() * (player.p.height * player.p.scale)
	var local_pos2 = world_cf2.inverse() * player.lsd_obj.root.global_position
	var power = clampf(local_pos2.length() / player.p.scale, 2, 8)

	if local_pos2.length() != 0:
		player.spd = player.PosToSpd(local_pos2.normalized() * power)

	return false
