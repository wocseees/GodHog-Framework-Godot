class_name PlayerMovement

# deceleration value
static func GetDecel(spd: float, dec: float) -> float:
	if spd > 0:
		return -min(spd, -dec)
	elif spd < 0:
		return min(-spd, -dec)
	return 0

# gravity rotation low speed
static func RotatedByGravity(player) -> float:
	var a1a = player.ToGlobal(player.spd)
	var dotp = (a1a.normalized()).dot(player.gravity.normalized())

	if a1a.length() <= player.p.jog_speed or dotp >= -0.86:
		var a2a = player.ToLocal(player.gravity.normalized())

		if a2a.y <= 0 and a2a.y > -0.87:
			if a2a.x < 0:
				a2a = VectorHelpers.MulX(a2a, -1)

			var turn = -atan2(a2a.z, a2a.x)

			if a2a.z < 0:
				a2a = VectorHelpers.MulZ(a2a, -1)

			var max_turn: float
			if player.flag.ball_aura:
				max_turn = a2a.z * deg_to_rad(16.875)
			else:
				max_turn = a2a.z * deg_to_rad(8.4375)

			turn = clampf(turn, -max_turn, max_turn)
			return player.Turn(turn)
	return 0

# input rotation
static func GetRotation(player) -> void:
	var analogue = InputManager.GetAnalogue(player)
	var has_control = analogue[0]
	var analogue_turn = analogue[1]

	if has_control:
		player.AdjustAngleY(analogue_turn)

# align to gravity
static func AlignToGravity(player) -> void:
	if player.spd.length() < player.p.dash_speed:
		var prev_spd = player.ToGlobal(player.spd)

		var from = player.GetUp()
		var to = -player.gravity.normalized()
		var turn = VectorHelpers.Angle(from, to)

		if turn != 0:
			var max_turn = deg_to_rad(11.25)
			var lim_turn = clampf(turn, -max_turn, max_turn)

			var next_ang = CFrameHelpers.FromToRotation(from, to) * player.ang

			player.SetAngle(player.ang.orthonormalized().slerp(next_ang.orthonormalized(), lim_turn / turn))

		player.spd = player.ToLocal(prev_spd)

# skid speed physics
static func GetSkidSpeed(player) -> void:
	var weight = player.GetWeight()

	var acc = player.ToLocal(player.gravity * weight)

	player.spd += player.spd * Vector3(
		player.p.air_resist,
		player.GetAirResistY(),
		player.p.air_resist_z
	)

	var x_frict = player.p.run_break * player.frict_mult
	var z_frict = player.p.grd_frict_z * player.frict_mult
	var x_accel = GetDecel(player.spd.x + acc.x, x_frict)
	var z_accel = GetDecel(player.spd.z + acc.z, z_frict)

	acc += Vector3(x_accel, 0, z_accel)
	player.spd += acc

# inertia physics
static func GetInertia(player) -> void:
	var weight = player.GetWeight()
	var acc = player.ToLocal(player.gravity) * weight

	if player.flag.grounded and player.spd.x > player.p.run_speed and player.dotp < 0:
		acc = VectorHelpers.MulY(acc, -8)

	if player.flag.ball_aura and player.dotp < 0.98:
		acc = VectorHelpers.AddX(acc, player.spd.x * -0.0002)
	else:
		acc = VectorHelpers.AddX(acc, player.spd.x * player.p.air_resist)
	acc = VectorHelpers.AddY(acc, player.spd.y * player.p.air_resist_y)
	acc = VectorHelpers.AddZ(acc, player.spd.z * player.p.air_resist_z)

	player.spd += acc
