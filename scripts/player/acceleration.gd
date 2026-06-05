class_name PlayerAcceleration

# ground acceleration
static func GetAcceleration(player) -> void:
	var weight = player.GetWeight()
	var max_x_spd = player.GetMaxXSpeed()
	var run_accel = player.GetRunAccel()
	var frict_mult = player.frict_mult if player.flag.grounded else 1.0

	var acc = player.ToLocal(player.gravity * weight)

	var tnorm_cross_velocity = player.floor_normal.cross(player.ToGlobal(player.spd))

	if player.dotp < 0.875:
		if player.dotp >= 0.1 or abs(tnorm_cross_velocity.y) <= 0.6 or player.spd.x < 1.16:
			if player.dotp >= -0.4 or player.spd.x <= 1.16:
				if player.dotp < 0.5 and abs(player.spd.x) < player.p.run_speed:
					acc = VectorHelpers.MulX(acc, 4.225)
					acc = VectorHelpers.MulZ(acc, 4.225)
				elif player.dotp >= 0.7 or abs(player.spd.x) > player.p.run_speed:
					if not (player.dotp >= 0.87 or player.p.jog_speed <= abs(player.spd.x)):
						acc = VectorHelpers.MulZ(acc, 1.4)
				else:
					acc = VectorHelpers.MulZ(acc, 2)
		else:
			acc = Vector3(0, -weight, 0)
	else:
		acc = Vector3(0, -weight, 0)

	var analogue = InputManager.GetAnalogue(player)
	var has_control = analogue[0]
	var analogue_turn = analogue[1]
	var analogue_mag = analogue[2]

	var spd_x = player.spd.x
	var move_accel: float = 0

	if has_control:
		if spd_x <= max_x_spd or player.dotp <= 0.96:
			if spd_x > max_x_spd:
				acc = VectorHelpers.AddX(acc, (spd_x - max_x_spd) * player.p.air_resist)
			elif spd_x < 0:
				acc = VectorHelpers.AddX(acc, spd_x * player.p.air_resist)
		else:
			acc = VectorHelpers.AddX(acc, (spd_x - max_x_spd) * (player.p.air_resist * 1.7))
	else:
		if spd_x > player.p.run_speed:
			acc = VectorHelpers.AddX(acc, spd_x * player.p.air_resist)
		elif spd_x > max_x_spd:
			acc = VectorHelpers.AddX(acc, (spd_x - max_x_spd) * player.p.air_resist)
		elif spd_x < 0:
			acc = VectorHelpers.AddX(acc, spd_x * player.p.air_resist)

	player.spd += player.spd * Vector3(0, player.GetAirResistY(), player.p.air_resist_z)

	if has_control:
		if player.spd.x >= max_x_spd:
			if player.spd.x < max_x_spd or player.dotp >= 0:
				move_accel = run_accel * analogue_mag * 0.4
			else:
				move_accel = run_accel * analogue_mag
		else:
			move_accel = 0

			if player.spd.x >= player.p.jog_speed:
				if player.spd.x >= player.p.run_speed:
					if player.spd.x >= player.p.rush_speed:
						move_accel = run_accel * analogue_mag
					elif analogue_mag <= 0.9:
						move_accel = run_accel * analogue_mag * 0.3
					else:
						move_accel = run_accel * analogue_mag
				elif analogue_mag <= 0.7:
					if player.spd.x < player.p.run_speed:
						move_accel = run_accel * analogue_mag
				else:
					move_accel = run_accel * analogue_mag
			elif analogue_mag <= 0.5:
				if player.spd.x < (player.p.jog_speed + player.p.run_speed) * 0.5:
					move_accel = run_accel * analogue_mag
			else:
				move_accel = run_accel * analogue_mag

		var diff_angle = abs(analogue_turn)
		var forward_speed = player.spd.x

		if abs(forward_speed) < 0.001 and diff_angle > deg_to_rad(22.5):
			move_accel = 0
			player.AdjustAngleYQ(analogue_turn)
		else:
			if forward_speed < (player.p.jog_speed + player.p.run_speed) * 0.5 or diff_angle <= deg_to_rad(22.5):
				if forward_speed < player.p.jog_speed or diff_angle >= deg_to_rad(22.5):
					if forward_speed < player.p.dash_speed or not player.flag.grounded:
						if forward_speed >= player.p.jog_speed and forward_speed <= player.p.rush_speed and diff_angle > deg_to_rad(45):
							move_accel *= 0.8
						player.AdjustAngleY(analogue_turn)
					else:
						player.AdjustAngleYS(analogue_turn)
				else:
					player.AdjustAngleYS(analogue_turn)
			else:
				move_accel = player.p.slow_down * 1.0 / frict_mult
				player.AdjustAngleY(analogue_turn)
	else:
		move_accel = PlayerMovement.GetDecel(player.spd.x + acc.x, player.p.slow_down)

	acc = VectorHelpers.AddX(acc, move_accel * frict_mult)

	player.spd += acc

# air acceleration
static func GetAirAcceleration(player) -> void:
	var analogue = InputManager.GetAnalogue(player)
	var has_control = analogue[0]
	var analogue_turn = analogue[1]
	var analogue_mag = analogue[2]

	var weight: float
	if (player.dashring_timer > 0) or (player.spring_timer > 0 and player.flag.scripted_spring == true):
		weight = 0
	else:
		weight = player.GetWeight()

	player.spd += player.ToLocal(player.gravity) * weight

	player.spd += player.spd * Vector3(
		player.p.air_resist_air,
		player.GetAirResistY(),
		player.p.air_resist_z
	) / (1.0 + player.rail_trick)

	if (player.rail_trick > 0) or (player.jump_timer > 0 and player.flag.ball_aura and player.input.button.get("jump", false)):
		player.jump_timer = max(player.jump_timer - 1, 0)
		player.spd = VectorHelpers.AddY(player.spd, player.p.jmp_addit * 0.8 * (1.0 + player.rail_trick / 2.0))

	var accel: float
	if player.rail_trick > 0:
		accel = player.p.air_accel * (1.0 + player.rail_trick / 2.5)
		player.last_turn = 0
	elif not has_control:
		accel = 0
	else:
		if (player.spd.x <= player.p.run_speed) or (abs(analogue_turn) <= deg_to_rad(135)):
			if abs(analogue_turn) <= deg_to_rad(22.5):
				if player.spd.y >= 0:
					accel = player.p.air_accel * analogue_mag
				else:
					accel = player.p.air_accel * 2 * analogue_mag
			else:
				accel = 0

			player.AdjustAngleY(analogue_turn)
		else:
			accel = player.p.air_break * analogue_mag

	player.spd = VectorHelpers.AddX(player.spd, accel)
