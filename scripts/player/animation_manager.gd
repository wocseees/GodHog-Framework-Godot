class_name AnimationManager

static func _lerp(x: float, y: float, z: float) -> float:
	return x + (y - x) * z

static func _psign(x: float) -> float:
	if x < 0:
		return -1.0
	return 1.0

# animate player
static func Animate(_player) -> void:
	if _player.animation == null:
		return

	if not _player.anim_player.has_animation(_player.animation) and _player.animation != "Run" and _player.animation != "Walk":
		var fallback = _player.animation
		match fallback:
			"SpringStart":
				fallback = "Spring"
			"Spring", "DashRing", "RainbowRing":
				fallback = "Fall"
			"DashRamp":
				fallback = "FallSpeed"
			"FallSpeed", "AirKick", "AirKickUp":
				fallback = "Fall"
			"Land":
				fallback = "Idle"
			"Trick1", "Trick2", "Trick3":
				fallback = "Fall"
			"RailLand", "RailCrouch":
				fallback = "Rail"
			"RailSwitchLeft", "RailSwitchRight":
				fallback = "Rail"
			_:
				if fallback.begins_with("Hurt"):
					fallback = "Fall"
				else:
					fallback = "Idle"
		if not _player.anim_player.has_animation(fallback):
			if fallback == "FallSpeed" and _player.anim_player.has_animation("Fall"):
				fallback = "Fall"
			elif _player.anim_player.has_animation("Idle"):
				fallback = "Idle"
		_player.animation = fallback

	if _player.animation == _player.prev_animation:
		if _player.animation == "Spring":
			if _player.spd.y < 0:
				_player.animation = "Fall"
		elif _player.animation == "DashRing" or _player.animation == "RainbowRing":
			if _player.dashring_timer <= 0:
				_player.animation = "Fall"
		elif _player.animation == "DashRamp":
			if _player.dashpanel_timer <= 0:
				_player.animation = "FallSpeed"
		elif _player.animation == "SpringStart":
			if not _player.anim_player.is_playing() or _player.anim_player.current_animation_position >= _player.anim_player.current_animation_length - 0.05:
				_player.animation = "Spring"
		elif _player.animation.begins_with("Trick"):
			if not _player.anim_player.is_playing() or _player.anim_player.current_animation_position >= _player.anim_player.current_animation_length - 0.05:
				_player.animation = "Fall"
		elif _player.animation == "Land":
			if not _player.anim_player.is_playing() or _player.anim_player.current_animation_position >= _player.anim_player.current_animation_length - 0.05:
				_player.animation = "Idle"
		elif _player.animation == "RailLand":
			if not _player.anim_player.is_playing() or _player.anim_player.current_animation_position >= _player.anim_player.current_animation_length - 0.05:
				_player.animation = "Rail"
		elif _player.animation == "RailSwitchLeft" or _player.animation == "RailSwitchRight":
			if not _player.anim_player.is_playing() or _player.anim_player.current_animation_position >= _player.anim_player.current_animation_length - 0.05:
				_player.animation = "Rail"

	if _player.animation == "Run" or _player.animation == "Walk":
		var speed: float = (0.25 + abs(_player.anim_speed) / 0.95) * _psign(_player.anim_speed)
		var target_run_anim: String = "Walk"
		if _player.animation == "Run":
			target_run_anim = "Jog1"

		var current_sub = _player.run_sub_anim
		var abs_speed = abs(_player.anim_speed)

		if current_sub == "Run":
			if abs_speed < 3.25:
				target_run_anim = "Jog2"
			else:
				target_run_anim = "Run"
		elif current_sub == "Jog2":
			if abs_speed >= 3.75:
				target_run_anim = "Run"
			elif abs_speed < 1.1:
				target_run_anim = "Walk" if _player.animation == "Walk" else "Jog1"
			else:
				target_run_anim = "Jog2"
		else:
			if abs_speed >= 3.75:
				target_run_anim = "Run"
			elif abs_speed >= 1.5:
				target_run_anim = "Jog2"

		if not _player.anim_player.has_animation(target_run_anim):
			if _player.anim_player.has_animation("Run") and abs_speed >= 1.5:
				target_run_anim = "Run"
			elif _player.anim_player.has_animation("Walk"):
				target_run_anim = "Walk"
		if _player.reset_anim == true or _player.prev_animation != _player.animation:
			_player.prev_animation = _player.animation
			_player.run_sub_anim = target_run_anim
			_player.anim_player.play(target_run_anim, _player.run_blend_time)
		elif target_run_anim != _player.run_sub_anim:
			var cur_len: float = _player.anim_player.current_animation_length
			var cur_pos: float = _player.anim_player.current_animation_position
			var ratio: float = 0.0
			if cur_len > 0.0:
				ratio = cur_pos / cur_len
			_player.run_sub_anim = target_run_anim
			var transition_blend = _player.run_blend_time * 1.5
			_player.anim_player.play(target_run_anim, transition_blend)
			var new_len: float = _player.anim_player.current_animation_length
			if new_len > 0.0:
				_player.anim_player.advance(0.0)
				_player.anim_player.seek(ratio * new_len, true)
		_player.anim_player.speed_scale = speed * _player.anim_speed_multiplier
	elif _player.anim_player.has_animation(_player.animation):
		if _player.reset_anim == true or _player.animation != _player.prev_animation:
			var is_switch = _player.animation == "RailSwitchLeft" or _player.animation == "RailSwitchRight"
			_player.prev_animation = _player.animation
			if is_switch or _player.reset_anim:
				_player.anim_player.stop()
				_player.anim_player.play(_player.animation, 0.0)
			else:
				_player.anim_player.play(_player.animation, _player.default_blend_time)
		if _player.animation == "Roll" or _player.animation == "Spindash":
			_player.anim_player.speed_scale = (1.5 + abs(_player.anim_speed) / 1.55) * _player.anim_speed_multiplier
		elif _player.animation == "Rail" or _player.animation == "RailCrouch" or _player.animation == "RailBalance" or _player.animation == "RailLand":
			_player.anim_player.speed_scale = clamp(1.0 + abs(_player.anim_speed) / 2.0, 1.0, 2.5) * _player.anim_speed_multiplier
		elif _player.animation == "RailSwitchLeft" or _player.animation == "RailSwitchRight":
			_player.anim_player.speed_scale = clamp(1.5, 1.0, 2.5) * _player.anim_speed_multiplier
		else:
			_player.anim_player.speed_scale = 1.0 * _player.anim_speed_multiplier

	_player.reset_anim = false

# dynamic bone tilt
static func DynTilt(_player, _dt: float, bones) -> void:
	if bones == null:
		return
	var tilt_neck_idx: int = bones.find_bone("Neck")
	var tilt_torso_idx: int = bones.find_bone("Reference")
	if tilt_neck_idx == -1 or tilt_torso_idx == -1:
		return
	var turn: float = _player.last_turn
	turn = wrapf(turn, -PI, PI)
	turn = clamp(turn, deg_to_rad(-80), deg_to_rad(80))
	var prev_anim_turn: float = _player.anim_turn
	_player.anim_turn = lerp(prev_anim_turn, turn, 1.0 - exp(-12.0 * _dt))
	var neck_tilt: float = clamp(_player.anim_turn * (1.625 + _player.spd.x / 6.0), deg_to_rad(-60), deg_to_rad(60))
	_TiltJoint(_dt, bones, tilt_neck_idx, Vector3.UP, neck_tilt)
	var torso_tilt: float = clamp(_player.anim_turn * (1.15 + _player.spd.x / 4.0), deg_to_rad(-20), deg_to_rad(20))
	_TiltJoint(_dt, bones, tilt_torso_idx, Vector3.BACK, -torso_tilt)

static func _TiltJoint(_dt: float, bones, bone_idx: int, axis: Vector3, angle: float) -> void:
	var current_rot: Quaternion = bones.get_bone_pose_rotation(bone_idx)
	var rest_rot: Quaternion = bones.get_bone_rest(bone_idx).basis.get_rotation_quaternion()
	var tilt_rot: Quaternion = Quaternion(axis, angle)
	var target_rot: Quaternion = rest_rot * tilt_rot
	var lerp_factor: float = 1.0 - pow(0.675, 60.0 * _dt)
	var new_rot: Quaternion = current_rot.slerp(target_rot, lerp_factor)
	bones.set_bone_pose_rotation(bone_idx, new_rot)
