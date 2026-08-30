class_name PlayerHomingAttack

static func HomingCond_Init(_player, v):
	return is_instance_valid(v) and "homing_target" in v and v.homing_target

static func HomingCond_Dist(player, v):
	if not is_instance_valid(v) or not v is BaseObject or v.root == null:
		return false
	var world_cf = Transform3D(player.ang, player.pos)
	var local_pos = world_cf.inverse() * v.root.global_position

	if local_pos.y > 20 * player.p.scale:
		return false

	var mypos = player.GetMiddle()
	var target_pos = v.root.global_position
	if v.has_method("GetMiddle"):
		target_pos = v.GetMiddle()

	var space_state = player.get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(mypos, target_pos)
	if player.has_method("get_rid"):
		query.exclude = [player.get_rid()]
	var result = space_state.intersect_ray(query)

	if result.is_empty():
		return true
	else:
		if v is BaseObject and (result.collider == v or result.collider == v.root or v.is_ancestor_of(result.collider)):
			return true
		return false

static func GetHomingObject(player, obj_mgr):
	if not obj_mgr:
		obj_mgr = DSEObjectManager.instance
	if not obj_mgr:
		return null

	return obj_mgr.GetNearestDot(player.pos, player.GetLook(), 100 * player.p.scale, 0.3825, 1.0, 0.5,
		func(v): return HomingCond_Init(player, v),
		func(v): return HomingCond_Dist(player, v)
	)

static func CheckStartHoming(player, obj_mgr):
	var target = GetHomingObject(player, obj_mgr)
	if target != null:
		player.homing_obj = target
		return true
	return false

static func RunHoming(player, _obj_mgr = null) -> bool:
	if player.homing_obj != null and is_instance_valid(player.homing_obj) and player.homing_obj.root != null:
		if "homing_target" in player.homing_obj and not player.homing_obj.homing_target:
			return true

		PlayerMovement.AlignToGravity(player)

		var root_pos = player.homing_obj.root.global_position
		if player.homing_obj.has_method("GetMiddle"):
			root_pos = player.homing_obj.GetMiddle()

		var world_cf = Transform3D(player.ang, player.pos)
		world_cf.origin += player.GetUp() * (player.p.height * player.p.scale)
		var local_pos = world_cf.inverse() * root_pos

		if local_pos.length() < 1.2 * player.p.scale:
			return true

		var local_turnpos = Vector3(local_pos.x, 0, local_pos.z)
		var local_dir = local_turnpos.normalized() if local_turnpos.length() > 0.0001 else Vector3(1, 0, 0)

		var max_turn = deg_to_rad(11.25)
		max_turn *= 1.0 + (player.homing_timer / 40.0)

		var turn = VectorHelpers.SignedAngle(Vector3(1, 0, 0), local_dir, Vector3(0, 1, 0))
		player.Turn(clampf(turn, -max_turn, max_turn))

		var power = 10.0
		var dist = local_pos.length()

		if dist > 0.0001:
			var local_spd_dir = local_pos.normalized()
			var step_power = min(power, dist)
			player.spd = local_spd_dir * step_power

		player.homing_timer += 1
		if player.homing_timer > 60:
			return true

		var next_pos = player.pos + player.ToGlobal(player.spd) * player.p.scale
		var pos_diff = root_pos - next_pos
		if pos_diff.length() > 0.0001:
			if player.homing_timer > 2 and pos_diff.normalized().dot(player.GetLook()) < -0.8:
				return true

		return false
	else:
		player.spd *= 0.98
		var weight: float = player.GetWeight()
		player.spd += player.ToLocal(player.gravity) * weight
		player.spd += player.spd * Vector3(
			player.p.air_resist_air,
			player.GetAirResistY(),
			player.p.air_resist_z
		)
		player.homing_timer += 1
		return player.homing_timer >= 15
