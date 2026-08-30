class_name InputManager

# initialize input state
static func Initialize(player) -> void:
	player.input = {
		"stick_x": 0.0,
		"stick_y": 0.0,
		"stick_mag": 0.0,

		"button": {},
		"button_press": {},
		"button_prev": {},
	}

static func Quit(_player) -> void:
	pass

# update input state
static func Update(player) -> void:
	var stick_x: float = 0.0
	var stick_y: float = 0.0

	if Input.is_action_pressed("move_right"):
		stick_x += 1.0
	if Input.is_action_pressed("move_left"):
		stick_x -= 1.0
	if Input.is_action_pressed("move_down"):
		stick_y += 1.0
	if Input.is_action_pressed("move_up"):
		stick_y -= 1.0

	var joy_x = Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	var joy_y = Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
	stick_x += joy_x
	stick_y += joy_y

	var buttons = ["jump", "roll", "secondary_action", "tertiary_action", "dbg"]

	player.input.button = {}
	for btn in buttons:
		if Input.is_action_pressed(btn):
			player.input.button[btn] = true

	player.input.stick_mag = sqrt((stick_x * stick_x) + (stick_y * stick_y))
	if player.input.stick_mag > 0.15:
		if player.input.stick_mag > 1:
			player.input.stick_x = stick_x / player.input.stick_mag
			player.input.stick_y = stick_y / player.input.stick_mag
			player.input.stick_mag = 1
		else:
			player.input.stick_x = stick_x
			player.input.stick_y = stick_y
	else:
		player.input.stick_x = 0
		player.input.stick_y = 0
		player.input.stick_mag = 0

	for v in buttons:
		if player.input.button.get(v, false) == true:
			player.input.button_press[v] = player.input.button_prev.get(v, false) != true
			player.input.button_prev[v] = true
		else:
			player.input.button[v] = false
			player.input.button_press[v] = false
			player.input.button_prev[v] = false

	if player.state == Constants.State.homing:
		player.input.stick_x = 0.0
		player.input.stick_y = 0.0
		player.input.stick_mag = 0.0

# check player control
static func HasControl(player) -> bool:
	return player.state != Constants.State.hurt and player.state != Constants.State.dead and player.state != Constants.State.drown

# analogue turn angle
static func GetAnalogue_Turn(player) -> float:
	if HasControl(player):
		if player.spring_timer > 0 or player.dashpanel_timer > 0 or player.dashring_timer > 0:
			player.last_turn = 0
			return player.last_turn
		elif player.input.stick_mag != 0:
			var tgt_up = Vector3(0, 1, 0)
			var look = player.GetLook()
			var up = player.GetUp()

			var cam = player.camera_node
			var cam_look = VectorHelpers.PlaneProject(-cam.global_basis.z, tgt_up)
			if cam_look.length() != 0:
				cam_look = cam_look.normalized()
			else:
				cam_look = look

			var cam_move = Basis(tgt_up, atan2(-player.input.stick_x, -player.input.stick_y)) * cam_look

			if player.last_up == null or tgt_up.dot(up) >= -0.999:
				player.last_up = up

			var final_rotation = CFrameHelpers.FromToRotation(tgt_up, player.last_up)

			var final_move = VectorHelpers.PlaneProject(final_rotation * cam_move, up)
			if final_move.length() != 0:
				final_move = final_move.normalized()
			else:
				final_move = look

			player.last_turn = VectorHelpers.SignedAngle(look, final_move, up)
			return player.last_turn

	player.last_turn = 0
	return player.last_turn

# analogue stick magnitude
static func GetAnalogue_Mag(player) -> float:
	if HasControl(player):
		if player.spring_timer > 0:
			return 0
		elif player.dashpanel_timer > 0 or player.dashring_timer > 0:
			return 1
		else:
			return player.input.stick_mag
	else:
		return 0

# full analogue data
static func GetAnalogue(player) -> Array:
	var turn = GetAnalogue_Turn(player)
	var mag = GetAnalogue_Mag(player)
	return [(HasControl(player) and mag != 0), turn, mag]
