class_name Inputmanager

static func Initialize(Player) -> void:
	Player.AppInput = {
		"stick_x": 0.0,
		"stick_y": 0.0,
		"stick_mag": 0.0,

		"button": {},
		"button_press": {},
		"button_prev": {},
	}

static func Quit(_Player) -> void:
	pass

static func Update(Player) -> void:
	var StickX: float = 0.0
	var StickY: float = 0.0

	if Input.is_action_pressed("move_right"):
		StickX += 1.0
	if Input.is_action_pressed("move_left"):
		StickX -= 1.0
	if Input.is_action_pressed("move_down"):
		StickY += 1.0
	if Input.is_action_pressed("move_up"):
		StickY -= 1.0

	var JoyX = Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	var JoyY = Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
	StickX += JoyX
	StickY += JoyY

	var Buttons = ["jump", "roll", "secondary_action", "tertiary_action", "super_transform", "super_fly", "boost", "drift", "dbg"]

	Player.AppInput.button = {}
	for Btn in Buttons:
		if Input.is_action_pressed(Btn):
			Player.AppInput.button[Btn] = true

	Player.AppInput.stick_mag = sqrt((StickX * StickX) + (StickY * StickY))
	if Player.AppInput.stick_mag > 0.15:
		if Player.AppInput.stick_mag > 1:
			Player.AppInput.stick_x = StickX / Player.AppInput.stick_mag
			Player.AppInput.stick_y = StickY / Player.AppInput.stick_mag
			Player.AppInput.stick_mag = 1
		else:
			Player.AppInput.stick_x = StickX
			Player.AppInput.stick_y = StickY
	else:
		Player.AppInput.stick_x = 0
		Player.AppInput.stick_y = 0
		Player.AppInput.stick_mag = 0

	for V in Buttons:
		if Player.AppInput.button.get(V, false) == true:
			Player.AppInput.button_press[V] = Player.AppInput.button_prev.get(V, false) != true
			Player.AppInput.button_prev[V] = true
		else:
			Player.AppInput.button[V] = false
			Player.AppInput.button_press[V] = false
			Player.AppInput.button_prev[V] = false

	if Player.State == Constants.State.Homing:
		Player.AppInput.stick_x = 0.0
		Player.AppInput.stick_y = 0.0
		Player.AppInput.stick_mag = 0.0

static func Controllable(Player) -> bool:
	return Player.State != Constants.State.Hurt and Player.State != Constants.State.Dead and Player.State != Constants.State.Drown and Player.State != Constants.State.Transform

# analogue
static func Anaturn(Player) -> float:
	if Controllable(Player):
		if Player.SpringTimer > 0 or Player.DashpanelTimer > 0 or Player.DashringTimer > 0 or Player.ActiveAutomation != null:
			Player.LastTurn = 0
			return Player.LastTurn
		elif Player.AppInput.stick_mag != 0:
			var TgtUp = Vector3(0, 1, 0)
			var Look = Player.Heading()
			var Up = Player.Upvec()

			var Cam = Player.CameraNode
			var CamLook = Vectorhelpers.Planeproject(-Cam.global_basis.z, TgtUp)
			if CamLook.length() != 0:
				CamLook = CamLook.normalized()
			else:
				CamLook = Look

			var CamMove = Basis(TgtUp, atan2(-Player.AppInput.stick_x, -Player.AppInput.stick_y)) * CamLook

			if Player.LastUp == null or TgtUp.dot(Up) >= -0.999:
				Player.LastUp = Up

			var FinalRotation = Cframehelpers.Fromtorotation(TgtUp, Player.LastUp)

			var FinalMove = Vectorhelpers.Planeproject(FinalRotation * CamMove, Up)
			if FinalMove.length() != 0:
				FinalMove = FinalMove.normalized()
			else:
				FinalMove = Look

			Player.LastTurn = Vectorhelpers.Signedangle(Look, FinalMove, Up)
			return Player.LastTurn

	Player.LastTurn = 0
	return Player.LastTurn

static func Anamag(Player) -> float:
	if Controllable(Player):
		if Player.SpringTimer > 0:
			return 0
		elif Player.DashpanelTimer > 0 or Player.DashringTimer > 0:
			return 1
		else:
			return Player.AppInput.stick_mag
	else:
		return 0

static func Analogue(Player) -> Array:
	var Turn = Anaturn(Player)
	var Mag = Anamag(Player)
	return [(Controllable(Player) and Mag != 0), Turn, Mag]
