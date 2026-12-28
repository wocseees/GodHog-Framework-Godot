class_name Playeracceleration

# ground
static func Getacceleration(Player) -> void:
	var Weight = Player.Weight()
	var MaxXSpd = Player.Topspeed()
	var RunAccel = Player.Accel()
	var FrictMult = Player.FrictMult if Player.Flag.grounded else 1.0

	var Acc = Player.Localvec(Player.Gravity * Weight)

	var TnormCrossVelocity = Player.FloorNormal.cross(Player.Worldvec(Player.Spd))

	if Player.Dotp < 0.875:
		if Player.Dotp >= 0.1 or abs(TnormCrossVelocity.y) <= 0.6 or Player.Spd.x < 1.16:
			if Player.Dotp >= -0.4 or Player.Spd.x <= 1.16:
				if Player.Dotp < 0.5 and abs(Player.Spd.x) < Player.P.run_speed:
					Acc.x *= 4.225
					Acc.z *= 4.225
				elif Player.Dotp >= 0.7 or abs(Player.Spd.x) > Player.P.run_speed:
					if not (Player.Dotp >= 0.87 or Player.P.jog_speed <= abs(Player.Spd.x)):
						Acc.z *= 1.4
				else:
					Acc.z *= 2
		else:
			Acc = Vector3(0, -Weight, 0)
	else:
		Acc = Vector3(0, -Weight, 0)

	var Analogue = Inputmanager.Analogue(Player)
	var HasControl = Analogue[0]
	var AnalogueTurn = Analogue[1]
	var AnalogueMag = Analogue[2]

	var SpdX = Player.Spd.x
	var MoveAccel: float = 0

	if HasControl:
		if SpdX <= MaxXSpd or Player.Dotp <= 0.96:
			if SpdX > MaxXSpd:
				Acc.x += (SpdX - MaxXSpd) * Player.P.air_resist
			elif SpdX < 0:
				Acc.x += SpdX * Player.P.air_resist
		else:
			Acc.x += (SpdX - MaxXSpd) * (Player.P.air_resist * 1.7)
	else:
		if SpdX > Player.P.run_speed:
			Acc.x += SpdX * Player.P.air_resist
		elif SpdX > MaxXSpd:
			Acc.x += (SpdX - MaxXSpd) * Player.P.air_resist
		elif SpdX < 0:
			Acc.x += SpdX * Player.P.air_resist

	Player.Spd += Player.Spd * Vector3(0, Player.Airresisty(), Player.P.air_resist_z)

	if HasControl:
		if Player.Spd.x >= MaxXSpd:
			if Player.Spd.x < MaxXSpd or Player.Dotp >= 0:
				MoveAccel = RunAccel * AnalogueMag * 0.4
			else:
				MoveAccel = RunAccel * AnalogueMag
		else:
			MoveAccel = 0

			if Player.Spd.x >= Player.P.jog_speed:
				if Player.Spd.x >= Player.P.run_speed:
					if Player.Spd.x >= Player.P.rush_speed:
						MoveAccel = RunAccel * AnalogueMag
					elif AnalogueMag <= 0.9:
						MoveAccel = RunAccel * AnalogueMag * 0.3
					else:
						MoveAccel = RunAccel * AnalogueMag
				elif AnalogueMag <= 0.7:
					if Player.Spd.x < Player.P.run_speed:
						MoveAccel = RunAccel * AnalogueMag
				else:
					MoveAccel = RunAccel * AnalogueMag
			elif AnalogueMag <= 0.5:
				if Player.Spd.x < (Player.P.jog_speed + Player.P.run_speed) * 0.5:
					MoveAccel = RunAccel * AnalogueMag
			else:
				MoveAccel = RunAccel * AnalogueMag

		var DiffAngle = abs(AnalogueTurn)
		var ForwardSpeed = Player.Spd.x

		if abs(ForwardSpeed) < 0.001 and DiffAngle > deg_to_rad(22.5):
			MoveAccel = 0
			Player.Adjustangleyq(AnalogueTurn)
		else:
			if ForwardSpeed < (Player.P.jog_speed + Player.P.run_speed) * 0.5 or DiffAngle <= deg_to_rad(22.5):
				if ForwardSpeed < Player.P.jog_speed or DiffAngle >= deg_to_rad(22.5):
					if ForwardSpeed < Player.P.dash_speed or not Player.Flag.grounded:
						if ForwardSpeed >= Player.P.jog_speed and ForwardSpeed <= Player.P.rush_speed and DiffAngle > deg_to_rad(45):
							MoveAccel *= 0.8
						Player.Adjustangley(AnalogueTurn)
					else:
						Player.Adjustangleys(AnalogueTurn)
				else:
					Player.Adjustangleys(AnalogueTurn)
			elif Player.IsBoosting:
				if DiffAngle > deg_to_rad(45):
					MoveAccel *= 0.85
				Player.Adjustangleys(AnalogueTurn)
			else:
				MoveAccel = Player.P.slow_down * 1.0 / FrictMult
				Player.Adjustangley(AnalogueTurn)
	else:
		MoveAccel = Playermovement.Decel(Player.Spd.x + Acc.x, Player.P.slow_down)

	Acc.x += MoveAccel * FrictMult

	Player.Spd += Acc

# air
static func Airacceleration(Player) -> void:
	var Analogue = Inputmanager.Analogue(Player)
	var HasControl = Analogue[0]
	var AnalogueTurn = Analogue[1]
	var AnalogueMag = Analogue[2]

	var Weight: float
	if (Player.DashringTimer > 0) or (Player.SpringTimer > 0 and Player.Flag.scripted_spring == true):
		Weight = 0
	else:
		Weight = Player.Weight()

	Player.Spd += Player.Localvec(Player.Gravity) * Weight

	Player.Spd += Player.Spd * Vector3(
		Player.P.air_resist_air,
		Player.Airresisty(),
		Player.P.air_resist_z
	) / (1.0 + Player.RailTrick)

	if (Player.RailTrick > 0) or (Player.JumpTimer > 0 and Player.Flag.ball_aura and Player.AppInput.button.get("jump", false)):
		Player.JumpTimer = max(Player.JumpTimer - 1, 0)
		Player.Spd.y += Player.P.jmp_addit * 0.8 * (1.0 + Player.RailTrick / 2.0)

	var Accel: float
	if Player.RailTrick > 0:
		Accel = Player.P.air_accel * (1.0 + Player.RailTrick / 2.5)
		Player.LastTurn = 0
	elif not HasControl:
		Accel = 0
	else:
		if Player.IsBoosting or (Player.Spd.x <= Player.P.run_speed) or (abs(AnalogueTurn) <= deg_to_rad(135)):
			if abs(AnalogueTurn) <= deg_to_rad(22.5):
				if Player.Spd.y >= 0:
					Accel = Player.P.air_accel * AnalogueMag
				else:
					Accel = Player.P.air_accel * 2 * AnalogueMag
			else:
				Accel = 0

			Player.Adjustangley(AnalogueTurn)
		else:
			Accel = Player.P.air_break * AnalogueMag

	Player.Spd.x += Accel
