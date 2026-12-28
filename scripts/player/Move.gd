class_name Playermovement

static func Decel(Spd: float, Dec: float) -> float:
	if Spd > 0:
		return -min(Spd, -Dec)
	elif Spd < 0:
		return min(-Spd, -Dec)
	return 0

static func Rotatedbygravity(Player) -> float:
	var A1a = Player.Worldvec(Player.Spd)
	var Dotp = (A1a.normalized()).dot(Player.Gravity.normalized())

	if A1a.length() <= Player.P.jog_speed or Dotp >= -0.86:
		var A2a = Player.Localvec(Player.Gravity.normalized())

		if A2a.y <= 0 and A2a.y > -0.87:
			if A2a.x < 0:
				A2a.x *= -1

			var Turn = -atan2(A2a.z, A2a.x)

			if A2a.z < 0:
				A2a.z *= -1

			var MaxTurn: float
			if Player.Flag.ball_aura:
				MaxTurn = A2a.z * deg_to_rad(16.875)
			else:
				MaxTurn = A2a.z * deg_to_rad(8.4375)

			Turn = clampf(Turn, -MaxTurn, MaxTurn)
			return Player.Turn(Turn)
	return 0

static func Rotation(Player) -> void:
	var Analogue = Inputmanager.Analogue(Player)
	var HasControl = Analogue[0]
	var AnalogueTurn = Analogue[1]

	if HasControl:
		Player.Adjustangley(AnalogueTurn)

# Force=true is used by Airboost so flying off a vertical wall still snaps upright past dash_speed
static func Aligntogravity(Player, Force: bool = false) -> void:
	if Force or Player.Spd.length() < Player.P.dash_speed:
		var PrevSpd = Player.Worldvec(Player.Spd)

		var From = Player.Upvec()
		var To = -Player.Gravity.normalized()
		var Turn = Vectorhelpers.Angle(From, To)

		if Turn != 0:
			var MaxTurn = deg_to_rad(11.25)
			var LimTurn = clampf(Turn, -MaxTurn, MaxTurn)

			var NextAng = Cframehelpers.Fromtorotation(From, To) * Player.Ang

			Player.Setangle(Player.Ang.orthonormalized().slerp(NextAng.orthonormalized(), LimTurn / Turn))

		Player.Spd = Player.Localvec(PrevSpd)

# skid
static func Skidspeed(Player) -> void:
	var Weight = Player.Weight()

	var Acc = Player.Localvec(Player.Gravity * Weight)

	Player.Spd += Player.Spd * Vector3(
		Player.P.air_resist,
		Player.Airresisty(),
		Player.P.air_resist_z
	)

	var XFrict = Player.P.run_break * Player.FrictMult
	var ZFrict = Player.P.grd_frict_z * Player.FrictMult
	var XAccel = Decel(Player.Spd.x + Acc.x, XFrict)
	var ZAccel = Decel(Player.Spd.z + Acc.z, ZFrict)

	Acc += Vector3(XAccel, 0, ZAccel)
	Player.Spd += Acc

# inertia
static func Inertia(Player) -> void:
	var Weight = Player.Weight()
	var Acc = Player.Localvec(Player.Gravity) * Weight

	if Player.Flag.grounded and Player.Spd.x > Player.P.run_speed and Player.Dotp < 0:
		Acc.y *= -8

	if Player.Flag.ball_aura and Player.Dotp < 0.98:
		Acc.x += Player.Spd.x * -0.0002
	else:
		Acc.x += Player.Spd.x * Player.P.air_resist
	Acc.y += Player.Spd.y * Player.P.air_resist_y
	Acc.z += Player.Spd.z * Player.P.air_resist_z

	Player.Spd += Acc
