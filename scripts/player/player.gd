extends Node3D

enum DeviceType { PC, PHONE, TABLET, CONSOLE }
@export var device_type: DeviceType = DeviceType.PC

@export_group("Camera Settings")
@export var camera_distance: float = 0.0
@export var camera_offset: Vector3 = Vector3(0, 0, 0)
@export var camera_sens_mouse: float = 0.003
@export var camera_sens_joy: float = 3.0
@export var auto_camera: bool = true
@export var camera_auto_speed: float = 1.0

@export_group("Gameplay Tweaks")
@export var loop_assist: bool = true
@export var loop_stick_speed: float = 1.16

@export_group("Visuals")
@export var show_player_during_jumpball: bool = false
@export var show_player_during_spindash: bool = false
@export var allow_air_kick: bool = true
@export var show_homing_reticle: bool = true
@export var character_id: String = "sonic"
var hud = null
@export_group("Void & Death")
@export var void_camera_y: float = -35.0
@export var void_kill_y: float = -60.0
var void_camera_active: bool = false
var void_camera_pos: Vector3 = Vector3.ZERO
var is_fatal_hurt: bool = false
var death_freeze: bool = false
var death_zoom_time: float = 0.0
@export_group("Animation Settings")
@export var default_blend_time: float = 0.15
@export var run_blend_time: float = 0.35
@export var anim_speed_multiplier: float = 1.0

@export_group("CharInfo Physics")
@export var char_ball_trail_color: Color = Color("5bbeffff")
@export var char_scale: float = 0.1274
@export var char_jump2_timer: int = 60
@export var char_pos_error: float = 2.0
@export var char_lim_h_spd: float = 16.0
@export var char_lim_v_spd: float = 16.0
@export var char_max_x_spd: float = 3.0
@export var char_max_psh_spd: float = 0.6
@export var char_jmp_y_spd: float = 1.66
@export var char_nocon_spd: float = 3.0
@export var char_slide_speed: float = 0.23
@export var char_jog_speed: float = 0.46
@export var char_run_speed: float = 1.39
@export var char_rush_speed: float = 2.3
@export var char_crash_speed: float = 3.7
@export var char_dash_speed: float = 5.09
@export var char_jmp_addit: float = 0.076
@export var char_run_accel: float = 0.05
@export var char_air_accel: float = 0.031
@export var char_slow_down: float = -0.06
@export var char_run_break: float = -0.18
@export var char_air_break: float = -0.17
@export var char_air_resist_air: float = -0.028
@export var char_air_resist: float = -0.008
@export var char_air_resist_y: float = -0.01
@export var char_air_resist_z: float = -0.4
@export var char_grd_frict: float = -0.1
@export var char_grd_frict_z: float = -0.6
@export var char_lim_frict: float = -0.2825
@export var char_rat_bound: float = 0.3
@export var char_rad: float = 3.0
@export var char_height: float = 5.0
@export var char_weight: float = 0.08
@export var char_eyes_height: float = 7.0
@export var char_center_height: float = 5.4

@export_group("CharInfo Visuals")
@export var char_hrp_size_y: float = 1.3
@export var char_hip_height: float = 0.0


@onready var visual: Node3D = $Visual
@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera_node: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var mesh_normal: Node3D = $"Visual/Rig"
@onready var mesh_jumpball: Node3D = $Visual/Jumpball
@onready var mesh_spindash: MeshInstance3D = $Visual/Spindashball
@onready var trails_node: Node3D = $Visual/TrailsNode3D
@onready var airkick: MeshInstance3D = $Visual/AirKick
@onready var bones = $Visual/Rig/SonicRoot/Skeleton3D
@onready var anim_player = $Visual/Rig/AnimationPlayer

var trail_markers: Array = []
var ribbon_trail = null
var trail_forced: bool = false

var p: Dictionary
var visual_params: Dictionary

var pos: Vector3 = Vector3.ZERO
var ang: Basis = Basis(Vector3.UP, PI / 2)
var vis_ang: Basis = Basis.IDENTITY
var spd: Vector3 = Vector3.ZERO
var gspd: Vector3 = Vector3.ZERO

var state: int = Constants.State.idle

var flag: Dictionary = {"grounded": true, "ball_aura": false, "dash_aura": false, "air_kick": false, "bounce2": false, "ceiling_clip": false, "underwater": false, "scripted_spring": false}

var gravity: Vector3 = Vector3(0, -1, 0)
var floor_normal: Vector3 = Vector3(0, 1, 0)
var dotp: float = 1.0

var floor_node: Node = null
var floor_shape_idx: int = -1
var floor_off: Transform3D = Transform3D.IDENTITY
var floor_last = null
var floor_move = null

var frict_mult: float = 1.0

var jump_timer: float = 0
var spring_timer: float = 0
var dashpanel_timer: float = 0
var dashring_timer: float = 0
var spindash_speed: float = 0

var rail = null
var rail_dir: float = 1.0
var rail_balance: float = 0.0
var rail_tgt_balance: float = 0.0
var rail_balance_fail: float = 0.0
var rail_off: Vector3 = Vector3.ZERO
var rail_trick: float = 0.0
var rail_snd: bool = false
var rail_grace = null
var rail_bonus_time: int = 0
var rail_do_balance: bool = false
var rail_debounce: int = 0
var rail_cons: Array = []
var rail_switch_timer: float = 0.0
var rail_cam_off: Vector3 = Vector3.ZERO
var rail_cam_smooth_off: Vector3 = Vector3.ZERO
var rail_switch_lerp: float = 1.0
var visual_rail_balance: float = 0.0
var rail_switch_visual_off: Vector3 = Vector3.ZERO
var rail_switch_visual_off_start: Vector3 = Vector3.ZERO
var rail_switch_ang_from: Quaternion = Quaternion.IDENTITY
var rail_switch_ang_to: Quaternion = Quaternion.IDENTITY
var rail_switch_cooldown: float = 0.0
var rail_is_switching: bool = false

var lsd_obj = null
var jump_action = null
var roll_action = null
var secondary_action = null
var tertiary_action = null

var animation = null
var prev_animation = null
var reset_anim: bool = false
var anim_speed: float = 0
var anim_turn: float = 0
var run_sub_anim: String = "Jog2"

var score: int = 0
var rings: int = 0
var time: float = 0
var invincibility_time: float = 0
var speed_shoes_time: float = 0
var dash_aura_timer: float = 0
var homing_timer: float = 0
var homing_obj = null
var invulnerability_time: float = 0
var powerup_manager = null

var item_cards: Array = []
var shield = null
var lsd_chain: Array = []
var lsd_ring_index: int = 0
var hurt_time: float = 0
var portrait: String = "Idle"
var air_kick_timer: float = 0
var input: Dictionary = {}
var last_turn: float = 0
var last_up = null
var music_manager = null
var rings_to_spill: int = 0
var ring_spill_timer: int = 0
var sounds: Dictionary = {}
var sound_source: Node3D = null
var sound_volume: Dictionary = {}
var footstep_sounds: Dictionary = {}
var music_id: String = "0"
var music_volume: float = 1.0
var music_reset: bool = false
var level_music_id: String = "LevelTheme"
var level_music_volume: float = 1.0

var reticle_hud: Sprite2D = null
var prev_homing_obj = null

var space_state: PhysicsDirectSpaceState3D

var collision_reference = null
var level_terrain = null

var _underwater_overlay: ColorRect = null
var _underwater_blur_current: float = 0.0
var _underwater_prev: bool = false

var camera_yaw: float = 0.0
var camera_pitch: float = -0.2
var cam_yaw_smooth: float = 0.0
var cam_pitch_smooth: float = -0.2
var death_timer: float = 0
var respawn_pos: Vector3 = Vector3.ZERO
var respawn_ang: Basis = Basis.IDENTITY

var rail_switch_pos: Vector3 = Vector3.ZERO
var rail_switch_pos_from: Vector3 = Vector3.ZERO
var rail_switch_pos_to: Vector3 = Vector3.ZERO
# var _camera_smoothed_pos: Vector3 = Vector3.ZERO

# lerp helper
func _lerp_f(x: float, y: float, z: float) -> float:
	return x + (y - x) * z

func _find_hud() -> void:
	if hud == null or not is_instance_valid(hud):
		hud = get_tree().get_first_node_in_group("HUD")
		if hud == null and get_tree().current_scene:
			hud = get_tree().current_scene.find_child("Holder", true, false)
		if hud == null and get_tree().root:
			hud = get_tree().root.find_child("Holder", true, false)
	if hud != null and is_instance_valid(hud):
		var hud_canvas = hud
		while hud_canvas != null and not (hud_canvas is CanvasLayer):
			hud_canvas = hud_canvas.get_parent()
		if hud_canvas != null and hud_canvas.has_node("Reticle"):
			reticle_hud = hud_canvas.get_node("Reticle")

func _ready():
	DSEResourcePreloader.preload_all()
	_find_hud()

	if device_type == DeviceType.PHONE or device_type == DeviceType.TABLET:
		var mobile_hud_scene = load("res://scenes/player/mobile_hud.tscn")
		if mobile_hud_scene:
			var mobile_hud = mobile_hud_scene.instantiate()
			add_child(mobile_hud)

	process_priority = 100
	add_to_group("Player")
	var char_info = CharInfo.CreateInstance(character_id)
	p = char_info.physics
	visual_params = char_info.visual_params

	p["ball_trail_color"] = char_ball_trail_color
	p["scale"] = char_scale
	p["jump2_timer"] = char_jump2_timer
	p["pos_error"] = char_pos_error
	p["lim_h_spd"] = char_lim_h_spd
	p["lim_v_spd"] = char_lim_v_spd
	p["max_x_spd"] = char_max_x_spd
	p["max_psh_spd"] = char_max_psh_spd
	p["jmp_y_spd"] = char_jmp_y_spd
	p["nocon_spd"] = char_nocon_spd
	p["slide_speed"] = char_slide_speed
	p["jog_speed"] = char_jog_speed
	p["run_speed"] = char_run_speed
	p["rush_speed"] = char_rush_speed
	p["crash_speed"] = char_crash_speed
	p["dash_speed"] = char_dash_speed
	p["jmp_addit"] = char_jmp_addit
	p["run_accel"] = char_run_accel
	p["air_accel"] = char_air_accel
	p["slow_down"] = char_slow_down
	p["run_break"] = char_run_break
	p["air_break"] = char_air_break
	p["air_resist_air"] = char_air_resist_air
	p["air_resist"] = char_air_resist
	p["air_resist_y"] = char_air_resist_y
	p["air_resist_z"] = char_air_resist_z
	p["grd_frict"] = char_grd_frict
	p["grd_frict_z"] = char_grd_frict_z
	p["lim_frict"] = char_lim_frict
	p["rat_bound"] = char_rat_bound
	p["rad"] = char_rad
	p["height"] = char_height
	p["weight"] = char_weight
	p["eyes_height"] = char_eyes_height
	p["center_height"] = char_center_height

	visual_params["hrp_size_y"] = char_hrp_size_y
	visual_params["hip_height"] = char_hip_height
	pos = global_position
	ang = AngleFromRbx(global_basis)
	vis_ang = AngleToRbx(ang)
	respawn_pos = pos
	respawn_ang = ang

	InputManager.Initialize(self)
	SoundManager.LoadSounds(self)

	var MusicManagerClass = load("res://scripts/player/music_manager.gd")
	if MusicManagerClass:
		music_manager = MusicManagerClass.new(self)

	var PowerupManagerClass = load("res://scripts/player/powerup_manager.gd")
	if PowerupManagerClass:
		powerup_manager = PowerupManagerClass.new(visual)

	var spring_arm = camera_pivot.get_node_or_null("SpringArm3D") if camera_pivot else null
	if spring_arm:
		spring_arm.collision_mask = 1

		var shape = SphereShape3D.new()
		shape.radius = 0.25
		spring_arm.shape = shape
		spring_arm.position.y = 1.5

		var camera = spring_arm.get_node_or_null("Camera3D")
		if camera:
			camera.position.y = 0

	if spring_arm and camera_distance == 0.0:
		camera_distance = spring_arm.spring_length

	var TrailClass = load("res://scripts/player/trail.gd")
	if TrailClass and trails_node:
		ribbon_trail = TrailClass.new()
		add_child(ribbon_trail)
		if p.has("ball_trail_color"):
			ribbon_trail.setup_color(p.ball_trail_color)

		trail_markers = trails_node.get_children()
		ribbon_trail.setup_markers(trail_markers.size())

	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	var level_node = get_tree().current_scene.get_node_or_null("Level")
	if level_node:
		level_terrain = level_node.get_node_or_null("Terrain")
		var collision_node = level_node.get_node_or_null("Map/Collision")
		if collision_node:
			collision_reference = collision_node

	if camera_node and not camera_node.has_node("AudioListener3D"):
		var listener = AudioListener3D.new()
		listener.name = "AudioListener3D"
		camera_node.add_child(listener)
		listener.make_current()

	_setup_interaction_hitbox()

# setup interaction hitbox
func _setup_interaction_hitbox():
	if not has_node("Hitbox"):
		var area = Area3D.new()
		area.name = "Hitbox"
		area.collision_layer = 2
		area.collision_mask = 4
		add_child(area)

		var shape = CollisionShape3D.new()
		var sphere = SphereShape3D.new()
		sphere.radius = p.rad * p.scale * 1.5
		shape.shape = sphere
		area.add_child(shape)
		area.add_to_group("Player")

# exit tree
func _exit_tree():
	InputManager.Quit(self)
	SoundManager.UnloadSounds(self)
	if music_manager:
		music_manager.Destroy()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

# get character y off
func GetCharacterYOff() -> float:
	return visual_params.hip_height + visual_params.hrp_size_y / 2.0

# to global
func ToGlobal(vec: Vector3) -> Vector3:
	return ang * vec

# to local
func ToLocal(vec: Vector3) -> Vector3:
	return ang.inverse() * vec

# get look
func GetLook() -> Vector3:
	return ang.x

# get right
func GetRight() -> Vector3:
	return ang.z

# get up
func GetUp() -> Vector3:
	return ang.y

# angle from rbx
func AngleFromRbx(a: Basis) -> Basis:
	return a * Basis(Vector3(0, 1, 0), PI / 2)

# angle to rbx
func AngleToRbx(a: Basis) -> Basis:
	return a * Basis(Vector3(0, 1, 0), PI / -2)

# to world c frame
func ToWorldCFrame() -> Transform3D:
	return Transform3D(AngleToRbx(ang), pos)

# pos to spd
func PosToSpd(vec: Vector3) -> Vector3:
	return Vector3(-vec.z, vec.y, vec.x)

# spd to pos
func SpdToPos(vec: Vector3) -> Vector3:
	return Vector3(vec.z, vec.y, -vec.x)

# get middle
func GetMiddle() -> Vector3:
	return pos + (GetUp() * (p.height * p.scale))

# get sphere radius
func GetSphereRadius() -> float:
	return ((p.height + p.rad) / 2.0) * p.scale

# get sphere
func GetSphere() -> Dictionary:
	return {
		"center": GetMiddle(),
		"radius": GetSphereRadius()
	}

# is blinking
func IsBlinking() -> bool:
	return invulnerability_time > 0 and invincibility_time <= 0 and state != Constants.State.hurt and state != Constants.State.dead

func Damage(hurt_origin) -> bool:
	if invulnerability_time > 0 or invincibility_time > 0 or state == Constants.State.dead or death_freeze:
		return false

	ResetObjectState()
	ExitBall()
	hurt_time = 1.5 * Constants.FRAMERATE
	invulnerability_time = 2.75 * Constants.FRAMERATE
	state = Constants.State.hurt
	flag.grounded = false

	animation = "Fall"

	var diff: Vector3
	if hurt_origin != null:
		diff = VectorHelpers.PlaneProject((hurt_origin - GetMiddle()), -gravity.normalized())
	else:
		diff = VectorHelpers.PlaneProject(GetLook(), -gravity.normalized())

	if diff.length() != 0:
		var factor = abs(ToGlobal(spd).dot(diff.normalized())) / 5.0
		SetAngle(CFrameHelpers.FromToRotation(GetLook(), diff.normalized()) * ang)
		spd = ToLocal((diff.normalized() * -1.6 * (1 + factor)) + (-gravity.normalized() * 2.0 * (1 + factor / 4.0)))
	else:
		spd = ToLocal(-gravity.normalized() * 2.8)

	if shield != null:
		shield = null
		SoundManager.PlaySound(self, "LoseShields")
		if powerup_manager:
			powerup_manager.DisableAllShields()
	else:
		if rings > 0:
			var lose_rings: int
			if rings > 50:
				lose_rings = int(rings * 0.2)
			else:
				lose_rings = mini(rings, 20)

			rings_to_spill = lose_rings
			ring_spill_timer = 12

			SoundManager.PlaySound(self, "LoseRings")
			rings = maxi(rings - lose_rings, 0)
			_find_hud()
			if hud:
				hud.flash_ring_text(rings)
		else:
			is_fatal_hurt = true
			void_camera_active = true
			if camera_pivot:
				void_camera_pos = camera_pivot.global_position + Vector3(0, 2.5, 0)
			SoundManager.PlaySound(self, "Hurt")

	return true

func Die(hurt_origin = null) -> void:
	if state == Constants.State.dead:
		return
	ResetObjectState()
	ExitBall()
	is_fatal_hurt = false
	state = Constants.State.dead
	flag.grounded = false
	animation = "Fall"
	invulnerability_time = 3 * Constants.FRAMERATE
	death_timer = 2.5 * Constants.FRAMERATE
	SoundManager.PlaySound(self, "Hurt")
	if camera_pivot and not void_camera_active:
		void_camera_active = true
		void_camera_pos = camera_pivot.global_position + Vector3(0, 2.5, 0)

	var diff: Vector3
	if hurt_origin != null:
		diff = VectorHelpers.PlaneProject((hurt_origin - GetMiddle()), -gravity.normalized())
	else:
		diff = VectorHelpers.PlaneProject(GetLook(), -gravity.normalized())

	if diff.length() != 0:
		var factor = abs(ToGlobal(spd).dot(diff.normalized())) / 5.0
		SetAngle(CFrameHelpers.FromToRotation(GetLook(), diff.normalized()) * ang)
		spd = ToLocal((diff.normalized() * -1.6 * (1 + factor)) + (-gravity.normalized() * 2.0 * (1 + factor / 4.0)))
	else:
		spd = ToLocal(-gravity.normalized() * 2.8)

# reset object state
func ResetObjectState() -> void:
	flag.scripted_spring = false
	spring_timer = 0
	dashpanel_timer = 0
	dashring_timer = 0
	rail_trick = 0
	PlayerRail.SetRail(self, null)

# enter ball
func EnterBall() -> void:
	flag.ball_aura = true

# exit ball
func ExitBall() -> void:
	SoundManager.StopSound(self, "SpindashCharged")
	flag.air_kick = false
	flag.ball_aura = false
	flag.dash_aura = false

# set trail
func SetTrail(enabled: bool) -> void:
	trail_forced = enabled

# land
func Land() -> void:
	ExitBall()
	flag.bounce2 = false

# trail active
func TrailActive() -> bool:
	if flag.grounded:
		return flag.ball_aura and state != Constants.State.spindash
	else:
		return flag.dash_aura or state == Constants.State.homing or state == Constants.State.bounce

# ball active
func BallActive() -> bool:
	if state == Constants.State.homing:
		return homing_obj != null or flag.ball_aura
	return flag.ball_aura

# object bounce
func ObjectBounce() -> void:
	if state == Constants.State.homing or state == Constants.State.air_kick:
		flag.dash_aura = false
		flag.air_kick = true
		flag.ball_aura = true
	state = Constants.State.airborne
	flag.grounded = false
	homing_obj = null
	var horizontal_speed = abs(spd.x)
	spd.y = 3.0 + horizontal_speed * 0.15
	anim_speed = spd.x

# use floor move
func UseFloorMove() -> void:
	if floor_move != null:
		spd += ToLocal(floor_move) / p.scale
		floor_move = null

# scripted
func Scripted() -> bool:
	if flag.grounded:
		return false
	else:
		return (spring_timer > 0 or dashring_timer > 0)

# get weight
func GetWeight() -> float:
	return p.weight * (0.45 if flag.underwater else 1.0)

# get air resist y
func GetAirResistY() -> float:
	return p.air_resist_y * (1.5 if flag.underwater else 1.0)

# get max x speed
func GetMaxXSpeed() -> float:
	return p.max_x_spd * (2.0 if (speed_shoes_time > 0) else 1.0)

# get run accel
func GetRunAccel() -> float:
	return p.run_accel * (0.65 if flag.underwater else 1.0) * (2.0 if (speed_shoes_time > 0) else 1.0)

func GiveScore(s: int) -> void:
	score += s
	_find_hud()
	if hud and hud.has_method("score_change"):
		hud.score_change(score)

func GiveRings(r: int) -> void:
	rings += r
	_find_hud()
	if hud and hud.has_method("flash_ring_text"):
		hud.flash_ring_text(rings)
	elif hud and hud.has_method("ring_change"):
		hud.ring_change(rings)

# give item
func GiveItem(item: String) -> void:
	match item:
		"5Rings": GiveRings(5)
		"10Rings": GiveRings(10)
		"20Rings": GiveRings(20)
		"SpeedShoes":
			SoundManager.StopSound(self, "SpeedShoes")
			SoundManager.StopSound(self, "Invincibility")
			speed_shoes_time = 20 * Constants.FRAMERATE
			invincibility_time = 0
			if powerup_manager:
				powerup_manager.DisableInvincibility()
		"Invincibility":
			SoundManager.StopSound(self, "SpeedShoes")
			SoundManager.StopSound(self, "Invincibility")
			invincibility_time = 20 * Constants.FRAMERATE
			speed_shoes_time = 0
			if powerup_manager:
				powerup_manager.EnableInvincibility()
		"Shield":
			shield = "Normal"
			SoundManager.PlaySound(self, "ItemBox")
			if powerup_manager:
				powerup_manager.DisableAllShields()
				powerup_manager.EnableShield()
		"MagnetShield":
			shield = "Magnet"
			SoundManager.PlaySound(self, "ItemBox")
			if powerup_manager:
				powerup_manager.DisableAllShields()
				powerup_manager.EnableMagnetShield()
		"ThunderShield":
			shield = "Thunder"
			SoundManager.PlaySound(self, "ItemBox")
			if powerup_manager:
				powerup_manager.DisableAllShields()
				powerup_manager.EnableShield()
		"1Up":
			SoundManager.PlaySound(self, "ExtraLife")

# display card
func DisplayCard(value) -> void:
	var item_card_ui_node = get_tree().get_first_node_in_group("ItemCardUI")
	if item_card_ui_node and item_card_ui_node.has_method("display_card"):
		item_card_ui_node.display_card(value)
	elif hud and hud.has_method("create_itemcard"):
		hud.create_itemcard(value)

# set angle
func SetAngle(new_ang: Basis) -> void:
	new_ang = new_ang.orthonormalized()
	if flag.grounded:
		ang = new_ang
	else:
		pos += GetUp() * p.height * p.scale
		ang = new_ang
		pos -= GetUp() * p.height * p.scale

	dotp = -GetUp().dot(gravity.normalized())
	floor_normal = GetUp()

# turn
func Turn(turn: float) -> float:
	ang = ang * Basis(Vector3(0, 1, 0), turn)
	last_turn = turn
	return turn

# adjust angle y
func AdjustAngleY(turn: float) -> float:
	var analogue = InputManager.GetAnalogue(self)
	var has_control = analogue[0]
	var prev_spd = ToGlobal(spd)

	var max_turn = abs(turn)

	if max_turn <= deg_to_rad(45):
		if max_turn <= deg_to_rad(22.5):
			max_turn /= 8.0
		else:
			max_turn /= 4.0
	else:
		max_turn = deg_to_rad(11.25)

	turn = clampf(turn, -max_turn, max_turn)
	turn = Turn(turn)

	if not flag.grounded:
		spd = spd * 0.1 + ToLocal(prev_spd) * 0.9
	else:
		var inertia: float
		if has_control:
			if dotp <= 0.4:
				inertia = 0.5
			else:
				inertia = 0.01
		else:
			inertia = 0.95

		if frict_mult < 1:
			inertia *= frict_mult

		spd = spd * (1 - inertia) + ToLocal(prev_spd) * inertia

	return turn

# adjust angle yq
func AdjustAngleYQ(turn: float) -> float:
	var prev_spd = ToGlobal(spd)

	turn = clampf(turn, deg_to_rad(-45), deg_to_rad(45))
	turn = Turn(turn)

	spd = ToLocal(prev_spd)

	return turn

# adjust angle ys
func AdjustAngleYS(turn: float) -> float:
	var prev_spd = ToGlobal(spd)

	var max_turn = deg_to_rad(1.40625)
	if spd.x > p.dash_speed:
		max_turn = max(max_turn - (sqrt(((spd.x - p.dash_speed) * 0.0625)) * max_turn), 0)

	turn = clampf(turn, -max_turn, max_turn)
	turn = Turn(turn)

	var inertia: float
	if dotp <= 0.4:
		inertia = 0.5
	else:
		inertia = 0.01

	spd = spd * (1 - inertia) + ToLocal(prev_spd) * inertia

	return turn

# get walk state
func _GetWalkState() -> int:
	if abs(spd.x) > 0.01:
		return Constants.State.walk
	else:
		return Constants.State.idle

# check jump
func _CheckJump() -> bool:
	jump_action = "Jump"
	if input.button_press.get("jump", false):
		spd.y = p.jmp_y_spd
		UseFloorMove()
		jump_timer = p.jump2_timer
		flag.grounded = false

		PlayerRail.SetRail(self, null)

		state = Constants.State.airborne
		EnterBall()

		animation = "Roll"
		anim_speed = spd.x
		SoundManager.PlaySound(self, "Jump")
		return true
	return false

# check spindash
func _CheckSpindash() -> bool:
	roll_action = "Spindash"
	if input.button_press.get("roll", false):
		state = Constants.State.spindash
		EnterBall()
		spindash_speed = max(spd.x, 2)
		SoundManager.PlaySound(self, "SpindashCharged")
		return true
	return false

# check uncurl
func _CheckUncurl() -> bool:
	roll_action = "Roll"
	if input.button_press.get("roll", false) and not flag.ceiling_clip:
		state = Constants.State.walk
		ExitBall()
		return true
	return false

# check light speed dash
func _CheckLightSpeedDash(_object_instance) -> bool:
	secondary_action = "LightSpeedDash"
	if input.button_press.get("secondary_action", false) and PlayerLSD.CheckStartLSD(self, _object_instance):
		animation = "LSD"
		state = Constants.State.light_speed_dash
		ExitBall()
		ResetObjectState()
		return true
	return false

# check homing attack
func _CheckHomingAttack(_object_instance) -> bool:
	if flag.ball_aura:
		jump_action = "HomingAttack"
		if input.button_press.get("jump", false):
			var obj_mgr = DSEObjectManager.instance
			if PlayerHomingAttack.CheckStartHoming(self, obj_mgr):
				animation = "Roll"
				EnterBall()
				flag.dash_aura = false
			else:
				spd.x = 5.0
				animation = "Fall"
				ExitBall()
				flag.dash_aura = true
				dash_aura_timer = 15.0
				homing_obj = null

			state = Constants.State.homing
			homing_timer = 0
			SoundManager.PlaySound(self, "Dash")
			return true
	return false

# check bounce
func _CheckBounce() -> bool:
	if flag.ball_aura:
		roll_action = "Bounce"
		if input.button_press.get("roll", false):
			state = Constants.State.bounce
			animation = "Roll"
			spd.x *= 0.75
			if flag.bounce2 == true:
				spd.y = -7
			else:
				spd.y = -5
			anim_speed = -spd.y
			return true
	return false

# check air kick
func _CheckAirKick() -> bool:
	if not allow_air_kick or not flag.air_kick:
		return false

	tertiary_action = "AirKick"
	if input.button_press.get("tertiary_action", false):
		GiveScore(200)
		state = Constants.State.air_kick
		ExitBall()
		if InputManager.GetAnalogue_Mag(self) <= 0:
			animation = "AirKickUp"
			spd = Vector3(0.2, 2.65, 0)
			air_kick_timer = 60
		else:
			animation = "AirKick"
			spd = Vector3(4.5, 1.425, 0)
			air_kick_timer = 120
		return true
	return false

# check skid
func _CheckSkid() -> bool:
	var analogue = InputManager.GetAnalogue(self)
	var has_control = analogue[0]
	var analogue_turn = analogue[1]
	if has_control:
		return abs(analogue_turn) > deg_to_rad(135)
	return false

# check stop skid
func _CheckStopSkid() -> bool:
	if spd.x <= 0.01:
		spd = VectorHelpers.SetX(spd, 0)
		return true
	else:
		var analogue = InputManager.GetAnalogue(self)
		var has_control = analogue[0]
		var analogue_turn = analogue[1]
		if has_control:
			return abs(analogue_turn) <= deg_to_rad(135)
		return false

# check start walk
func _CheckStartWalk() -> bool:
	var analogue = InputManager.GetAnalogue(self)
	var has_control = analogue[0]
	if has_control or abs(spd.x) > p.slide_speed:
		state = Constants.State.walk
		return true
	return false

# check stop walk
func _CheckStopWalk() -> bool:
	var analogue = InputManager.GetAnalogue(self)
	var has_control = analogue[0]
	if has_control or abs(spd.x) > 0.01:
		return false
	state = Constants.State.idle
	return true

# check moves
func _CheckMoves(object_instance) -> bool:
	match state:
		Constants.State.idle:
			return _CheckLightSpeedDash(object_instance) or _CheckJump() or _CheckSpindash() or _CheckStartWalk()
		Constants.State.walk:
			if _CheckLightSpeedDash(object_instance) or _CheckJump() or _CheckSpindash() or _CheckStopWalk():
				return true
			else:
				if spd.x > p.jog_speed and _CheckSkid():
					state = Constants.State.skid
					SoundManager.PlaySound(self, "Skid")
					return true
			return false
		Constants.State.skid:
			if _CheckLightSpeedDash(object_instance) or _CheckJump() or _CheckSpindash():
				return true
			else:
				if _CheckStopSkid():
					state = _GetWalkState()
					return true
			return false
		Constants.State.roll:
			if _CheckLightSpeedDash(object_instance) or _CheckJump() or _CheckUncurl():
				return true
			else:
				if spd.x < p.run_speed:
					if flag.ceiling_clip:
						spd.x = p.run_speed
					else:
						state = _GetWalkState()
						ExitBall()
						return true
			return false
		Constants.State.spindash:
			if _CheckLightSpeedDash(object_instance):
				return true
			else:
				roll_action = "Spindash"
				if input.button.get("roll", false):
					if spindash_speed < 10:
						spindash_speed += 0.4
				else:
					state = Constants.State.roll
					EnterBall()
					spd.x = spindash_speed
					SoundManager.StopSound(self, "SpindashCharged")
					SoundManager.PlaySound(self, "SpindashRelease")
					return true
			return false
		Constants.State.airborne:
			return _CheckLightSpeedDash(object_instance) or _CheckHomingAttack(object_instance) or _CheckBounce() or _CheckAirKick()
		Constants.State.homing:
			if homing_obj == null:
				if _CheckLightSpeedDash(object_instance):
					return true
			else:
				jump_action = "Jump"
			return false
		Constants.State.bounce:
			roll_action = "Bounce"
			return _CheckLightSpeedDash(object_instance) or _CheckHomingAttack(object_instance)
		Constants.State.light_speed_dash:
			secondary_action = "LightSpeedDash"
			return false
		Constants.State.air_kick:
			return _CheckLightSpeedDash(object_instance)
		Constants.State.rail:
			jump_action = "Jump"
			roll_action = "Crouch"
			if input.button_press.get("jump", false):
				if PlayerRail.CheckSwitch(self):
					SoundManager.PlaySound(self, "Jump")
					return true
				elif rail_switch_lerp < 1.0:
					return true
				elif PlayerRail.CheckTrick(self):
					SoundManager.PlaySound(self, "Jump")
					return true
				else:
					return _CheckJump()
			return false
	return false

# point in water check
func PointInWater(check_pos: Vector3) -> bool:
	var q = PhysicsPointQueryParameters3D.new()
	q.position = check_pos
	q.collision_mask = 8
	q.collide_with_areas = true
	q.collide_with_bodies = false
	return space_state.intersect_point(q).size() > 0

# update player state
func Update() -> void:
	if not is_inside_tree():
		return
	InputManager.Update(self)
	var prev_invincibility = invincibility_time
	invincibility_time = max(invincibility_time - 1, 0)
	speed_shoes_time = max(speed_shoes_time - 1, 0)
	if prev_invincibility > 0 and invincibility_time == 0 and powerup_manager:
		powerup_manager.DisableInvincibility()
	if powerup_manager:
		powerup_manager.Update(1.0 / Constants.FRAMERATE)
	if state == Constants.State.rail:
		music_id = "Grind"
		music_volume = clamp(sqrt(abs(spd.x) / 8.0) + 0.25, 0.4, 1.0)
	elif invincibility_time > 0:
		music_id = "Invincibility"
		music_volume = 1.0
	elif speed_shoes_time > 0:
		music_id = "SpeedShoes"
		music_volume = 1.0
	else:
		music_id = level_music_id
		music_volume = level_music_volume
	if music_manager:
		music_manager.Update(music_id, music_volume, music_reset)
		music_reset = false
	if not Scripted():
		var obj_mgr = get_tree().get_first_node_in_group("DSEObjectManager")
		_CheckMoves(obj_mgr)
		if obj_mgr and obj_mgr.has_method("touch_player"):
			obj_mgr.touch_player(self)
	var was_underwater = _underwater_prev
	flag.underwater = PointInWater(pos + GetUp() * (p.height * p.scale))
	_underwater_prev = flag.underwater
	if flag.underwater and not was_underwater:
		if shield in ["Thunder", "ThunderShield", "Electric", "Lightning", "Magnet", "MagnetShield"]:
			shield = null
			if powerup_manager:
				powerup_manager.DisableAllShields()
			SoundManager.PlaySound(self, "LoseShields")
	if flag.underwater:
		if state == Constants.State.roll:
			spd.x += spd.x * -0.06
		else:
			spd.x += spd.x * -0.03
	if spring_timer > 0:
		spring_timer -= 1
		if spring_timer <= 0:
			spring_timer = 0
			flag.scripted_spring = false
	invulnerability_time = max(invulnerability_time - 1, 0)
	if dashpanel_timer > 0:
		dashpanel_timer = max(dashpanel_timer - 1, 0)
	if dashring_timer > 0:
		dashring_timer = max(dashring_timer - 1, 0)
	if rail_debounce > 0:
		rail_debounce = max(rail_debounce - 1, 0)
	if dash_aura_timer > 0:
		dash_aura_timer = max(dash_aura_timer - 1, 0)
		if dash_aura_timer <= 0:
			flag.dash_aura = false
	if rail_trick > 0:
		rail_trick = max(rail_trick - 0.015, 0)
	if rail_switch_timer > 0:
		rail_switch_timer = max(rail_switch_timer - (1.0 / Constants.FRAMERATE), 0.0)
	if rail_switch_lerp < 1.0:
		rail_switch_lerp = min(rail_switch_lerp + (1.0 / Constants.FRAMERATE) * 4.0, 1.0)
		if rail_switch_lerp >= 1.0:
			rail_is_switching = false

	if ring_spill_timer > 0:
		ring_spill_timer -= 1
		if ring_spill_timer <= 0:
			SpillRings()

	match state:
		Constants.State.idle:
			PlayerMovement.GetRotation(self)
			PlayerMovement.RotatedByGravity(self)
			PlayerAcceleration.GetAcceleration(self)
			if not PlayerRail.CollideRails(self):
				PlayerCollision.Run(self)
				if not flag.grounded:
					state = Constants.State.airborne
					animation = "Fall"
				else:
					if animation != "Land":
						animation = "Idle"
		Constants.State.walk:
			PlayerAcceleration.GetAcceleration(self)
			if not PlayerRail.CollideRails(self):
				PlayerCollision.Run(self)
				if not flag.grounded:
					state = Constants.State.airborne
					animation = "Fall"
				else:
					animation = "Run"
					var slip_factor = sqrt(frict_mult)
					var acc_factor = min(abs(spd.x) / p.crash_speed, 1)
					anim_speed = _lerp_f(spd.x / slip_factor + (1 - slip_factor) * 2, spd.x, acc_factor)
		Constants.State.skid:
			PlayerMovement.GetSkidSpeed(self)
			if not PlayerRail.CollideRails(self):
				PlayerCollision.Run(self)
				if not flag.grounded:
					state = Constants.State.airborne
					animation = "Fall"
				else:
					animation = "Skid"
		Constants.State.spindash:
			PlayerMovement.GetRotation(self)
			PlayerMovement.GetSkidSpeed(self)
			if not PlayerRail.CollideRails(self):
				PlayerCollision.Run(self)
				if not flag.grounded:
					state = Constants.State.airborne
					SoundManager.StopSound(self, "SpindashCharged")
					animation = "Roll"
					anim_speed = spd.length()
				else:
					animation = "Spindash"
					anim_speed = spindash_speed
		Constants.State.roll:
			PlayerMovement.GetRotation(self)
			PlayerMovement.GetInertia(self)
			if not PlayerRail.CollideRails(self):
				PlayerCollision.Run(self)
				if not flag.grounded:
					state = Constants.State.airborne
				animation = "Roll"
				if flag.grounded:
					anim_speed = spd.x
				else:
					anim_speed = spd.length()
		Constants.State.airborne:
			PlayerAcceleration.GetAirAcceleration(self)
			if spring_timer <= 0 and dashring_timer <= 0:
				PlayerMovement.AlignToGravity(self)

			if flag.ball_aura:
				var obj_mgr = DSEObjectManager.instance
				homing_obj = PlayerHomingAttack.GetHomingObject(self, obj_mgr)
			else:
				homing_obj = null
			var fall_ysp = -spd.y
			flag.grounded = false
			if not PlayerRail.CollideRails(self):
				PlayerCollision.Run(self)
				if flag.grounded:
					if abs(spd.x) < p.jog_speed:
						if fall_ysp > 2:
							animation = "Land"
						else:
							animation = "Idle"
						spd.x = 0
						state = Constants.State.idle
					else:
						state = _GetWalkState()
					Land()
					if fall_ysp > 0:
						SoundManager.SetSoundVolume(self, "Land", fall_ysp / 5.0)
						SoundManager.PlaySound(self, "Land")
				else:
					if animation == null or (not animation in ["Roll", "Spring", "SpringStart", "DashRing", "RainbowRing", "DashRamp", "FallSpeed", "AirKick", "AirKickUp"] and not animation.begins_with("Hurt")):
						animation = "Fall"
		Constants.State.homing:
			var stop_homing = PlayerHomingAttack.RunHoming(self, null)
			anim_speed = spd.x
			flag.grounded = false
			PlayerMovement.AlignToGravity(self)
			if not PlayerRail.CollideRails(self):
				PlayerCollision.Run(self)
				if flag.grounded:
					state = _GetWalkState()
					Land()
				else:
					if stop_homing or (homing_obj != null and spd.length() < 2.5):
						state = Constants.State.airborne
						ExitBall()
						animation = "Fall"
		Constants.State.bounce:
			PlayerAcceleration.GetAirAcceleration(self)
			flag.grounded = false
			PlayerMovement.AlignToGravity(self)
			if not PlayerRail.CollideRails(self):
				PlayerCollision.Run(self)
				if flag.grounded:
					state = Constants.State.airborne
					SoundManager.PlaySound(self, "Bounce")
					jump_timer = 0
					var fac = 1 + (abs(spd.x) / 16.0)
					if flag.bounce2 == true:
						spd.y = 3.575 * fac
					else:
						spd.y = 2.825 * fac
						flag.bounce2 = true
					UseFloorMove()
		Constants.State.rail:
			if PlayerRail.Movement(self):
				state = Constants.State.airborne
				animation = "Fall"
		Constants.State.light_speed_dash:
			var obj_mgr = get_tree().get_first_node_in_group("DSEObjectManager")
			if PlayerLSD.RunLSD(self, obj_mgr):
				state = Constants.State.airborne
				animation = "Fall"
			flag.grounded = false
			PlayerCollision.Run(self)
		Constants.State.air_kick:
			var analogue = InputManager.GetAnalogue(self)
			var analogue_turn = analogue[1]
			var analogue_mag = analogue[2]
			spd += spd * Vector3(p.air_resist_air * (0.285 - analogue_mag * 0.1), GetAirResistY(), p.air_resist_z)
			spd += ToLocal(gravity) * GetWeight() * 0.4
			AdjustAngleYS(analogue_turn)
			var fall_ysp = -spd.y
			flag.grounded = false
			PlayerMovement.AlignToGravity(self)
			PlayerCollision.Run(self)
			if flag.grounded:
				state = _GetWalkState()
				Land()
				if fall_ysp > 0:
					SoundManager.SetSoundVolume(self, "Land", fall_ysp / 5.0)
					SoundManager.PlaySound(self, "Land")
			else:
				air_kick_timer -= 1
				if air_kick_timer <= 0 or spd.length() < 0.35:
					state = Constants.State.airborne
					animation = "Fall"
		Constants.State.hurt:
			if death_freeze:
				spd = Vector3.ZERO
				gspd = Vector3.ZERO
				animation = "Fall"
			else:
				PlayerMovement.GetInertia(self)
				flag.grounded = false
				PlayerMovement.AlignToGravity(self)
				PlayerCollision.Run(self)
				if flag.grounded:
					if is_fatal_hurt:
						death_freeze = true
						death_zoom_time = 1.0
						state = Constants.State.dead
						animation = "Fall"
						spd = Vector3.ZERO
						gspd = Vector3.ZERO
					else:
						state = _GetWalkState()
						Land()
						animation = "Land"
						spd = spd.lerp(Vector3.ZERO, abs(dotp) * 0.1)
				elif hurt_time > 0:
					hurt_time = max(hurt_time - 1, 0)
					if hurt_time <= 0 and not is_fatal_hurt:
						state = Constants.State.airborne
						animation = "Fall"
		Constants.State.dead:
			if not death_freeze:
				PlayerAcceleration.GetAirAcceleration(self)
				PlayerMovement.AlignToGravity(self)
				pos += ToGlobal(spd) * p.scale
				death_timer -= 1
				if death_timer <= 0:
					get_tree().reload_current_scene()
					return
			else:
				spd = Vector3.ZERO
				gspd = Vector3.ZERO
			animation = "Fall"
		Constants.State.drown:
			pass
	jump_action = null
	roll_action = null
	secondary_action = null
	tertiary_action = null
	if state == Constants.State.hurt or state == Constants.State.dead:
		portrait = "Hurt"
	else:
		portrait = "Idle"
	if animation == "AirKick":
		airkick.visible = true
	else:
		airkick.visible = false
	if state != Constants.State.dead:
		time += 1.0 / Constants.FRAMERATE
	_find_hud()
	if hud:
		hud.time_change(time)
		hud.ring_change(rings)
		hud.score_change(score)

	if state != Constants.State.airborne:
		homing_obj = null

	if show_homing_reticle and reticle_hud:
		if homing_obj and is_instance_valid(homing_obj) and camera_node:
			reticle_hud.visible = true
			var target_pos: Vector3
			if homing_obj.has_method("GetMiddle"):
				target_pos = homing_obj.GetMiddle()
			elif homing_obj.has_property("root") and homing_obj.root:
				target_pos = homing_obj.root.global_position
			else:
				target_pos = homing_obj.global_position

			var screen_pos = camera_node.unproject_position(target_pos)
			# Account for CanvasLayer scale (0.7)
			var hud_layer = reticle_hud.get_parent()
			if hud_layer is CanvasLayer:
				screen_pos /= hud_layer.scale
			reticle_hud.position = screen_pos

			if homing_obj != prev_homing_obj:
				SoundManager.PlaySound(self, "Reticle")
				prev_homing_obj = homing_obj

			reticle_hud.rotation = 0
		else:
			reticle_hud.visible = false
			prev_homing_obj = null
	elif reticle_hud:
		reticle_hud.visible = false
		prev_homing_obj = null

	if not is_inside_tree():
		return

	global_position = pos
	if has_node("Hitbox"):
		$Hitbox.position = Vector3(0, GetCharacterYOff(), 0)

# draw player visuals
func Draw(dt: float) -> void:
	if not is_inside_tree():
		return
	AnimationManager.Animate(self)
	AnimationManager.DynTilt(self, dt, bones)

	var target_balance = rail_balance if state == Constants.State.rail else 0.0
	var balance_blend = 1.0 - exp(-8.0 * dt)
	visual_rail_balance = lerp(visual_rail_balance, target_balance, balance_blend)
	if abs(visual_rail_balance) < 0.001 and state != Constants.State.rail:
		visual_rail_balance = 0.0
	var target_ang = AngleToRbx(ang) * Basis(Vector3(0, 0, 1), -visual_rail_balance)
	var vis_blend = 1.0 - pow(0.675, 60.0 * dt)
	vis_ang = vis_ang.orthonormalized().slerp(target_ang.orthonormalized(), vis_blend)

	if rail_switch_lerp < 1.0:
		var t = rail_switch_lerp
		var smooth_t = t * t * (3.0 - 2.0 * t)
		rail_switch_visual_off = rail_switch_visual_off_start * (1.0 - smooth_t)
	else:
		rail_switch_visual_off = rail_switch_visual_off.lerp(Vector3.ZERO, 1.0 - exp(-15.0 * dt))
		if rail_switch_visual_off.length() < 0.001:
			rail_switch_visual_off = Vector3.ZERO

	var hrp_pos = pos + vis_ang.y * GetCharacterYOff() + rail_switch_visual_off

	var is_ball = BallActive()
	var is_spindash = state == Constants.State.spindash
	var has_trail = TrailActive()

	if is_ball or is_spindash:
		hrp_pos += vis_ang.y * -0.2

	if visual:
		visual.global_transform = Transform3D(vis_ang, hrp_pos)

		if mesh_normal and mesh_jumpball and mesh_spindash:
			var show_pl = true
			if is_spindash:
				show_pl = show_player_during_spindash
				mesh_jumpball.visible = false
				mesh_spindash.visible = true
			elif is_ball:
				show_pl = show_player_during_jumpball
				mesh_jumpball.visible = true
				mesh_spindash.visible = false
			else:
				mesh_jumpball.visible = false
				mesh_spindash.visible = false

			if IsBlinking() and int(invulnerability_time / 4) % 2 == 0:
				show_pl = false

			mesh_normal.visible = show_pl

		if is_ball:
			mesh_jumpball.rotate_object_local(Vector3.UP, dt * (abs(spd.x) + 5.0) * 2.5)

			if trails_node:
				trails_node.global_position = GetMiddle()
				var global_vel = ToGlobal(spd)
				var target_b = vis_ang

				if global_vel.length() > 0.5:
					var target_look = global_vel.normalized()
					var up_vec = floor_normal
					if abs(target_look.dot(up_vec)) > 0.9:
						up_vec = ang.y if abs(target_look.dot(ang.y)) < 0.9 else ang.z
					target_b = Basis.looking_at(target_look, up_vec)

				var final_b = target_b.orthonormalized()
				var current_q = trails_node.global_basis.get_rotation_quaternion()
				var target_q = final_b.get_rotation_quaternion()
				if current_q.dot(target_q) < 0.8:
					trails_node.global_basis = final_b
				else:
					trails_node.global_basis = trails_node.global_basis.orthonormalized().slerp(final_b, dt * 15.0)

			if is_spindash:
				mesh_spindash.rotate_object_local(Vector3.UP, dt * (spindash_speed + 8.0) * 4.0)

			if ribbon_trail != null and trail_markers.size() > 0:
				if has_trail and (spd.length() > p.jog_speed or flag.dash_aura or state == Constants.State.homing or trail_forced):
					var pos_array = []
					for m in trail_markers:
						pos_array.append(m.global_position)
					ribbon_trail.add_points(pos_array)
				else:
					ribbon_trail.stop_trail()

	SoundManager.UpdateSource(self)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		camera_yaw -= event.relative.x * camera_sens_mouse
		camera_pitch -= event.relative.y * camera_sens_mouse
		camera_pitch = clampf(camera_pitch, -1.2, 0.5)
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(_delta: float) -> void:
	if not is_inside_tree():
		return
	space_state = get_world_3d().direct_space_state
	if rail_switch_cooldown > 0.0:
		rail_switch_cooldown = max(rail_switch_cooldown - (1.0 / Constants.FRAMERATE), 0.0)
	if pos.y < void_camera_y and not void_camera_active and state != Constants.State.dead and not death_freeze:
		void_camera_active = true
		if camera_pivot:
			void_camera_pos = camera_pivot.global_position + Vector3(0, 2.0, 0)
	if pos.y < void_kill_y and state != Constants.State.dead and not death_freeze:
		Die()
	Update()

func _process(dt: float) -> void:
	if not is_inside_tree():
		return
	Draw(dt)

	if death_freeze:
		death_zoom_time -= dt
		camera_distance = lerp(camera_distance, 2.5, 1.0 - exp(-3.0 * dt))
		if death_zoom_time <= 0.0:
			get_tree().reload_current_scene()
			return

	if camera_pivot:
		if void_camera_active:
			camera_pivot.global_position = camera_pivot.global_position.lerp(void_camera_pos, 1.0 - exp(-8.0 * dt))
			var target_look_pos = pos + Vector3(0, GetCharacterYOff(), 0)
			if (target_look_pos - camera_pivot.global_position).length() > 0.1:
				var look_trans = camera_pivot.global_transform.looking_at(target_look_pos, Vector3.UP)
				camera_pivot.global_transform.basis = camera_pivot.global_transform.basis.orthonormalized().slerp(look_trans.basis.orthonormalized(), 1.0 - exp(-10.0 * dt))
		else:
			var cam_h = GetCharacterYOff()
			var is_dying: bool = state == Constants.State.hurt or state == Constants.State.dead or death_freeze or is_fatal_hurt
			if is_dying:
				cam_h += 1.5
			var target_cam_pos: Vector3 = pos + rail_switch_visual_off + Vector3(0, cam_h, 0) + camera_offset

			if is_dying:
				var pos_blend: float = 1.0 - exp(-20.0 * dt)
				camera_pivot.global_position = camera_pivot.global_position.lerp(target_cam_pos, pos_blend)
			else:
				camera_pivot.global_position = target_cam_pos

			var target_pitch = camera_pitch
			if is_dying and target_pitch < -0.15:
				target_pitch = -0.15

			if is_dying:
				var current_rot = camera_pivot.global_rotation
				var rot_blend: float = 1.0 - exp(-22.0 * dt)
				var new_yaw = lerp_angle(current_rot.y, camera_yaw, rot_blend)
				var new_pitch = lerp(current_rot.x, target_pitch, rot_blend)
				camera_pivot.global_rotation = Vector3(new_pitch, new_yaw, 0)
			else:
				camera_pivot.global_rotation = Vector3(target_pitch, camera_yaw, 0)

	var spring_arm = camera_pivot.get_node_or_null("SpringArm3D")
	if spring_arm:
		spring_arm.spring_length = camera_distance

	var joy_rx = Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	var joy_ry = Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	if abs(joy_rx) > 0.1:
		camera_yaw -= joy_rx * dt * camera_sens_joy
	if abs(joy_ry) > 0.1:
		camera_pitch -= joy_ry * dt * (camera_sens_joy * 0.66)
		camera_pitch = clampf(camera_pitch, -1.2, 0.5)

	if _underwater_overlay != null and _underwater_overlay.material != null:
		var target_mix: float = 1.0 if flag.underwater else 0.0
		_underwater_blur_current = lerp(_underwater_blur_current, target_mix, 1.0 - exp(-2.0 * dt))
		if _underwater_blur_current > 0.005:
			_underwater_overlay.visible = true
			_underwater_overlay.material.set_shader_parameter("blur_amount", _underwater_blur_current * 0.8)
			_underwater_overlay.material.set_shader_parameter("tint_color", Color(0.15, 0.35, 0.55, 0.12 * _underwater_blur_current))
		else:
			_underwater_overlay.visible = false
			_underwater_blur_current = 0.0

# footstep callback
func LStep() -> void:
	_play_footstep()

# r step
func RStep() -> void:
	_play_footstep()

# play footstep
func _play_footstep() -> void:
	if not flag.grounded or state == Constants.State.roll or state == Constants.State.spindash:
		return

	var material: String = "plastic"
	if floor_node != null and is_instance_valid(floor_node):
		if floor_node.has_meta("Material"):
			material = floor_node.get_meta("Material").to_lower()
		else:
			var shape_node: Node = null
			if floor_node is CollisionObject3D and floor_shape_idx >= 0:
				var owner_id = floor_node.shape_find_owner(floor_shape_idx)
				if owner_id >= 0:
					shape_node = floor_node.shape_owner_get_owner(owner_id)
			var parent: Node = shape_node.get_parent() if shape_node != null else floor_node
			if parent != null:
				for child in parent.get_children():
					if child is MeshInstance3D and child.has_meta("Material"):
						material = child.get_meta("Material").to_lower()
						break

	SoundManager.PlayFootstep(self, material)

# spill rings on damage
func SpillRings() -> void:
	if rings_to_spill <= 0: return

	var lose_rings = rings_to_spill
	var look = GetLook()
	var look_ang = atan2(look.x, look.z)
	var spawn_pos = GetMiddle()
	var ring_scene = DSEResourcePreloader.preload_scene("res://scenes/objects/spilled_ring.tscn")
	if not ring_scene:
		rings_to_spill = 0
		return

	var circle_rings = mini(lose_rings, 10)
	var ang_inc = PI * 2.0 / circle_rings
	var ring_ang = look_ang

	for i in range(circle_rings):
		var ring = ring_scene.instantiate()
		ring.position = spawn_pos
		ring.velocity = Vector3(-sin(ring_ang) * 4.5, 8.0, -cos(ring_ang) * 4.5)
		get_tree().current_scene.add_child(ring)
		ring_ang += ang_inc

	if lose_rings > 10:
		var circle_rings2 = mini(lose_rings - 10, 10)
		var ang_inc2 = PI * 2.0 / circle_rings2
		var ang2 = look_ang

		for i in range(circle_rings2):
			var ring2 = ring_scene.instantiate()
			ring2.position = spawn_pos
			ring2.velocity = Vector3(-sin(ang2) * 3.0, 6.0, -cos(ang2) * 3.0)
			get_tree().current_scene.add_child(ring2)
			ang2 += ang_inc2

	rings_to_spill = 0
