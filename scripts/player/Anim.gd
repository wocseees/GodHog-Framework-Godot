class_name Animationmanager

const RunStageMinMs: int = 650

static func Lerp(X: float, Y: float, Z: float) -> float:
	return X + (Y - X) * Z

static func Currentanim(Player) -> String:
	return str(Player.get_meta("_anim_cur_name", "")) if Player.has_meta("_anim_cur_name") else ""

static func Clipposition(Player) -> float:
	return float(Player.get_meta("_anim_clip_pos", 0.0)) if Player.has_meta("_anim_clip_pos") else 0.0

static func Cliplength(Player) -> float:
	return float(Player.get_meta("_anim_clip_len", 0.0)) if Player.has_meta("_anim_clip_len") else 0.0

static func Isclipfinished(Player, Margin: float = 0.03) -> bool:
	if bool(Player.get_meta("_anim_clip_loop", false)):
		return false
	var Clen: float = Cliplength(Player)
	var Cpos: float = Clipposition(Player)
	return Clen <= 0.001 or Cpos >= maxf(Clen - Margin, 0.0)

static func Animate(Player) -> void:
	if Player.AnimName == null or Player.AnimPlayer == null:
		return

	var RawDt: float = Player.get_process_delta_time()
	var Dt: float = clampf(RawDt if RawDt > 0.0 else (1.0 / 60.0), 0.001, 0.05)

	var PrevStr: String = str(Player.PrevAnimation) if Player.PrevAnimation != null else ""
	var IsHurtFrozen: bool = PrevStr == "Hurt" and (Player.DeathFreeze or Player.IsFatalHurt or Player.State == Constants.State.Dead) and Isclipfinished(Player, 0.015)
	if Player.PrevAnimation != null and PrevStr != "Run" and PrevStr != "Walk" and PrevStr != "WallClimb" and PrevStr != "WallClimbIdle" and not IsHurtFrozen:
		var PrevSpeed: float = float(Player.get_meta("_anim_clip_spd", 1.0)) if Player.has_meta("_anim_clip_spd") else 1.0
		var Clen: float = Cliplength(Player)
		var Cpos: float = Clipposition(Player) + Dt * PrevSpeed
		if bool(Player.get_meta("_anim_clip_loop", false)) and Clen > 0.001:
			Cpos = fposmod(Cpos, Clen)
		else:
			Cpos = minf(Cpos, Clen)
		Player.set_meta("_anim_clip_pos", Cpos)

	if not Player.AnimPlayer.has_animation(Player.AnimName) and Player.AnimName != "Run" and Player.AnimName != "Walk":
		var Fallback = Player.AnimName
		match Fallback:
			"SpringStart":
				Fallback = "Spring"
			"Spring", "DashRing", "RainbowRing":
				Fallback = "Fall"
			"DashRamp":
				Fallback = "FallSpeed"
			"AirKickUp":
				Fallback = "Spring"
			"Mach":
				Fallback = "FallSpeed"
			"DriftLStart", "DriftLEnd":
				Fallback = "DriftL" if Player.AnimPlayer.has_animation("DriftL") else ("Skid" if Player.AnimPlayer.has_animation("Skid") else "Run")
			"DriftRStart", "DriftREnd":
				Fallback = "DriftR" if Player.AnimPlayer.has_animation("DriftR") else ("Skid" if Player.AnimPlayer.has_animation("Skid") else "Run")
			"DriftL", "DriftR", "Drift":
				if Player.AnimPlayer.has_animation("Skid"):
					Fallback = "Skid"
				elif Player.AnimPlayer.has_animation("RailCrouch"):
					Fallback = "RailCrouch"
				else:
					Fallback = "Run"
			"Boost":
				Fallback = "Mach"
			"AirBoost":
				Fallback = "FallSpeed"
			"TransformLoop":
				Fallback = "Fall"
			"FallSpeed", "AirKick", "Drown":
				Fallback = "Fall"
			"Spindash":
				Fallback = "Roll"
			"Land", "Idle1", "Idle2", "Idle3", "Idle4", "IdleSleepStart", "IdleSleepLoop":
				Fallback = "Idle"
			"Trick1", "Trick2", "Trick3", "TrickRail1", "TrickRail2", "TrickRail3", "TrickRail4", "Homing1", "Homing2", "Homing3", "Homing4", "Homing5", "Homing6":
				Fallback = "Fall"
			"RailLand", "RailCrouch":
				Fallback = "Rail"
			"RailSwitchLeft", "RailSwitchRight":
				Fallback = "Rail"
			"PulleyStart":
				Fallback = "Pulley" if Player.AnimPlayer.has_animation("Pulley") else "Fall"
			"Pulley":
				Fallback = "Fall"
			"PulleyEnd":
				Fallback = "Fall"
			"WallClimbIdle":
				Fallback = "WallClimb" if Player.AnimPlayer.has_animation("WallClimb") else "Idle"
			_:
				if Fallback.begins_with("Hurt"):
					Fallback = "Fall"
				else:
					Fallback = "Idle"
		if not Player.AnimPlayer.has_animation(Fallback):
			if Fallback == "FallSpeed" and Player.AnimPlayer.has_animation("Fall"):
				Fallback = "Fall"
			elif Player.AnimPlayer.has_animation("Idle"):
				Fallback = "Idle"
		Player.AnimName = Fallback

	if Player.AnimName == Player.PrevAnimation:
		if Player.AnimName == "Spring":
			if Player.Spd.y < 0:
				Player.AnimName = "Fall"
		elif Player.AnimName == "DashRing" or Player.AnimName == "RainbowRing":
			if Player.DashringTimer <= 0:
				Player.AnimName = "Fall"
		elif Player.AnimName == "DashRamp":
			if Player.DashpanelTimer <= 0:
				Player.AnimName = "FallSpeed"
		elif Player.AnimName == "SpringStart":
			if Isclipfinished(Player, 0.05):
				Player.AnimName = "Spring"
		elif Player.AnimName.begins_with("Trick") or Player.AnimName.begins_with("Homing"):
			if Isclipfinished(Player, 0.05):
				Player.AnimName = "Rail" if Player.State == Constants.State.Rail else "Fall"
		elif Player.AnimName == "Land":
			if Isclipfinished(Player, 0.05):
				Player.AnimName = "Idle"
		elif Player.AnimName == "RailLand":
			if Isclipfinished(Player, 0.05):
				Player.AnimName = "Rail"
		elif Player.AnimName == "RailSwitchLeft" or Player.AnimName == "RailSwitchRight":
			if Isclipfinished(Player, 0.02):
				Player.RailSwitchLerp = 1.0
				Player.RailIsSwitching = false
				Player.AnimName = "Rail"
		elif Player.AnimName == "PulleyStart":
			if Isclipfinished(Player, 0.03):
				Player.AnimName = "Pulley" if Player.AnimPlayer.has_animation("Pulley") else "Fall"
		elif Player.AnimName == "PulleyEnd":
			if Isclipfinished(Player, 0.03):
				Player.AnimName = "Fall"
		elif Player.AnimName == "DriftLStart":
			if Isclipfinished(Player, 0.03):
				Player.AnimName = "DriftL"
		elif Player.AnimName == "DriftRStart":
			if Isclipfinished(Player, 0.03):
				Player.AnimName = "DriftR"
		elif Player.AnimName == "DriftLEnd" or Player.AnimName == "DriftREnd":
			if Isclipfinished(Player, 0.03):
				Player.DriftEndAnimActive = false
				Player.AnimName = "Mach" if Player.State == Constants.State.Boost else ("Run" if absf(Player.Spd.x) > 0.05 else "Idle")

	var AnimTree: AnimationTree = Ensurelocomotiontree(Player)
	if AnimTree == null:
		Player.ResetAnim = false
		return

	if not AnimTree.active:
		AnimTree.active = true
	Player.AnimPlayer.speed_scale = 1.0
	var Trans: AnimationNodeTransition = AnimTree.get_meta("trans") as AnimationNodeTransition

	if Player.AnimName == "Run" or Player.AnimName == "Walk":
		var Stages: Array[String] = AnimTree.get_meta("stages", ["Walk", "Jog1", "Jog2", "Run", "Mach"])
		var UpThresholds: Array[float] = [1.3, 3.2, 5.2, 8.0]
		var DownThresholds: Array[float] = [0.9, 2.7, 4.5, 7.2]
		var AbsSpeed: float = absf(Player.AnimSpeed)
		var MaxIdx: int = maxi(Stages.size() - 1, 0)
		var IsBoostAnim: bool = bool(Player.get("IsBoosting"))

		var DesiredUp: int = 0
		for I in range(mini(UpThresholds.size(), MaxIdx)):
			if AbsSpeed >= UpThresholds[I]:
				DesiredUp = I + 1
		var DesiredDown: int = 0
		for I in range(mini(DownThresholds.size(), MaxIdx)):
			if AbsSpeed >= DownThresholds[I]:
				DesiredDown = I + 1

		var NowMs: int = Time.get_ticks_msec()
		var PrevName: String = str(Player.PrevAnimation) if Player.PrevAnimation != null else ""
		var EnteringLocomotion: bool = Player.ResetAnim == true or (PrevName != "Run" and PrevName != "Walk")
		var StageIdx: int = int(Player.get_meta("_loco_stage_idx", 0)) if Player.has_meta("_loco_stage_idx") else 0
		var CurBlend: float = float(Player.get_meta("_loco_blend_pos", 0.0)) if Player.has_meta("_loco_blend_pos") else 0.0

		if EnteringLocomotion:
			var FirstAnim: bool = Player.PrevAnimation == null or PrevName == "" or PrevName == "null"
			var FromDriftEnd: bool = PrevName == "DriftLEnd" or PrevName == "DriftREnd"
			var FromRest: bool = FirstAnim or PrevName.begins_with("Idle") or PrevName == "Skid" or PrevName == "Land" or PrevName == "StandUP" or PrevName == "Spindash" or PrevName == "Roll"
			if IsBoostAnim:
				StageIdx = MaxIdx
			elif FromRest and AbsSpeed < 3.0:
				StageIdx = 0
			elif AbsSpeed >= 8.0:
				StageIdx = mini(4, MaxIdx)
			elif AbsSpeed >= 5.2:
				StageIdx = mini(3, MaxIdx)
			elif AbsSpeed >= 3.0:
				StageIdx = mini(2, MaxIdx)
			elif AbsSpeed >= 1.3:
				StageIdx = mini(1, MaxIdx)
			else:
				StageIdx = 0
			CurBlend = float(StageIdx)
			Player.set_meta("_loco_stage_time", NowMs)
			Trans.xfade_time = 0.0 if FirstAnim else (0.06 if IsBoostAnim else (0.10 if FromDriftEnd else maxf(Player.DefaultBlendTime, 0.16)))
			AnimTree.set("parameters/state/transition_request", "loco")
			if FirstAnim:
				AnimTree.advance(0.0)
		elif IsBoostAnim:
			StageIdx = MaxIdx
			CurBlend = float(MaxIdx)
			Player.set_meta("_loco_stage_time", NowMs)
		else:
			var LastChange: int = int(Player.get_meta("_loco_stage_time", 0)) if Player.has_meta("_loco_stage_time") else 0
			if DesiredUp > StageIdx and NowMs - LastChange >= RunStageMinMs:
				StageIdx += 1
				Player.set_meta("_loco_stage_time", NowMs)
			elif DesiredDown < StageIdx and NowMs - LastChange >= RunStageMinMs:
				StageIdx -= 1
				Player.set_meta("_loco_stage_time", NowMs)
			CurBlend = lerpf(CurBlend, float(StageIdx), 1.0 - exp(-5.0 * Dt))
			if absf(float(StageIdx) - CurBlend) < 0.005:
				CurBlend = float(StageIdx)

		Player.PrevAnimation = Player.AnimName
		Player.set_meta("_anim_cur_name", Player.AnimName)
		Player.set_meta("_anim_clip_pos", 0.0)
		Player.set_meta("_anim_clip_len", 1.333)
		Player.set_meta("_anim_clip_loop", true)

		Player.set_meta("_loco_stage_idx", StageIdx)
		Player.set_meta("_loco_blend_pos", CurBlend)
		Player.RunSubAnim = Stages[clampi(StageIdx, 0, Stages.size() - 1)]
		AnimTree.set("parameters/locomotion/blend_position", CurBlend)

		var StageScales: Array[float] = [1.35, 2.0, 2.6, 3.2, 3.85]
		var IdxLo: int = clampi(int(floor(CurBlend)), 0, StageScales.size() - 1)
		var IdxHi: int = clampi(IdxLo + 1, 0, StageScales.size() - 1)
		var BaseScale: float = lerpf(StageScales[IdxLo], StageScales[IdxHi], CurBlend - float(IdxLo))
		var SpeedFactor: float = clampf(0.85 + AbsSpeed * 0.065, 0.9, 1.55)
		var TargetScale: float = BaseScale * SpeedFactor * Speed(Player, "Walk")
		var CurScale: float = float(Player.get_meta("_loco_speed_scale", TargetScale)) if Player.has_meta("_loco_speed_scale") else TargetScale
		if EnteringLocomotion or IsBoostAnim:
			CurScale = TargetScale
		else:
			CurScale = lerpf(CurScale, TargetScale, 1.0 - exp(-10.0 * Dt))
		Player.set_meta("_loco_speed_scale", CurScale)
		AnimTree.set("parameters/loco_speed/scale", CurScale)
	elif (Player.AnimName == "WallClimb" or Player.AnimName == "WallClimbIdle") and AnimTree.get_meta("has_climb_loco", false):
		var PrevName: String = str(Player.PrevAnimation) if Player.PrevAnimation != null else ""
		var EnteringClimb: bool = Player.ResetAnim == true or (PrevName != "WallClimb" and PrevName != "WallClimbIdle")
		if EnteringClimb:
			Trans.xfade_time = 0.12
			AnimTree.set("parameters/state/transition_request", "climb_loco")
		var TargetCb: float = clampf(float(Player.get_meta("_climb_move_blend", 0.0)), 0.0, 1.0)
		var CurCb: float = float(Player.get_meta("_climb_blend", TargetCb)) if (Player.has_meta("_climb_blend") and not EnteringClimb) else TargetCb
		CurCb = lerpf(CurCb, TargetCb, 1.0 - exp(-8.5 * Dt))
		Player.set_meta("_climb_blend", CurCb)
		AnimTree.set("parameters/climb_blend/blend_amount", CurCb)
		AnimTree.set("parameters/climb_idle_speed/scale", Speed(Player, "WallClimbIdle"))
		AnimTree.set("parameters/climb_move_speed/scale", Speed(Player, "WallClimb") * float(Player.get_meta("_climb_anim_spd", 1.0)))
		Player.PrevAnimation = Player.AnimName
		Player.set_meta("_anim_cur_name", Player.AnimName)
		Player.set_meta("_anim_clip_pos", 0.0)
		Player.set_meta("_anim_clip_len", 1.0)
		Player.set_meta("_anim_clip_loop", true)
	elif Player.AnimPlayer.has_animation(Player.AnimName):
		if Player.ResetAnim == true or Player.AnimName != Player.PrevAnimation:
			var PreviousAnimation: String = str(Player.PrevAnimation) if Player.PrevAnimation != null else ""
			var FirstAnim: bool = Player.PrevAnimation == null or PreviousAnimation == "" or PreviousAnimation == "null"
			var BlendTime: float = maxf(Player.DefaultBlendTime, 0.16)
			if FirstAnim or Player.AnimName == "Roll" or Player.AnimName == "Spindash" or Player.AnimName == "PulleyStart" or Player.AnimName == "TransformEnd":
				BlendTime = 0.0
			elif Player.AnimName == "TransformStart" or Player.AnimName == "TransformLoop" or Player.AnimName == "Mach" or Player.AnimName == "Boost" or Player.AnimName == "AirBoost":
				BlendTime = 0.06
			elif Player.AnimName == "Fly" or Player.AnimName == "Glide" or Player.AnimName == "WallClimb":
				BlendTime = 0.10
			elif Player.AnimName in ["DriftLStart", "DriftRStart", "DriftL", "DriftR", "DriftLEnd", "DriftREnd", "Drift", "Skid"]:
				var FlipSides: bool = (PreviousAnimation.begins_with("DriftL") and Player.AnimName.begins_with("DriftR")) or (PreviousAnimation.begins_with("DriftR") and Player.AnimName.begins_with("DriftL"))
				if FlipSides:
					BlendTime = 0.14
				elif (PreviousAnimation == "DriftLStart" and Player.AnimName == "DriftL") or (PreviousAnimation == "DriftRStart" and Player.AnimName == "DriftR"):
					BlendTime = 0.06
				else:
					BlendTime = 0.08
			if (PreviousAnimation == "TransformLoop" and Player.AnimName == "AirBoost") or (PreviousAnimation == "AirBoost" and Player.AnimName == "TransformLoop"):
				BlendTime = 0.14
			if (PreviousAnimation == "Idle" and Player.AnimName == "AirBoost") or (PreviousAnimation == "AirBoost" and Player.AnimName == "Idle"):
				BlendTime = 0.14
			if (PreviousAnimation == "Roll" and Player.AnimName == "Spindash") or (PreviousAnimation == "Spindash" and Player.AnimName == "Roll"):
				BlendTime = 0.0

			var SlotIdx: int = (int(Player.get_meta("_anim_slot_idx", 2)) + 1) % 3
			var Clips: Array = AnimTree.get_meta("clips", [])
			(Clips[SlotIdx] as AnimationNodeAnimation).animation = StringName(Player.AnimName)
			Trans.xfade_time = BlendTime
			AnimTree.set("parameters/state/transition_request", "slot_" + str(SlotIdx))
			if BlendTime == 0.0:
				AnimTree.advance(0.0)

			Player.PrevAnimation = Player.AnimName
			Player.set_meta("_anim_slot_idx", SlotIdx)
			Player.set_meta("_anim_cur_name", Player.AnimName)
			var ClipRes: Animation = Player.AnimPlayer.get_animation(Player.AnimName)
			Player.set_meta("_anim_clip_pos", 0.0)
			Player.set_meta("_anim_clip_len", ClipRes.length if ClipRes != null else 0.0)
			Player.set_meta("_anim_clip_loop", ClipRes != null and ClipRes.loop_mode != Animation.LOOP_NONE)

		var CurSlot: int = int(Player.get_meta("_anim_slot_idx", 0))
		var SpdScale: float = Speed(Player, Player.AnimName)
		if Player.AnimName == "Hurt" and (Player.DeathFreeze or Player.IsFatalHurt or Player.State == Constants.State.Dead):
			if Isclipfinished(Player, 0.015):
				SpdScale = 0.0
		elif Player.AnimName == "WallClimb":
			SpdScale *= float(Player.get_meta("_climb_anim_spd", 1.0))
		elif Player.AnimName == "Boost":
			SpdScale *= 4.5
		elif Player.AnimName == "Mach":
			SpdScale *= 4.2
		AnimTree.set("parameters/spd_" + str(CurSlot) + "/scale", SpdScale)
		Player.set_meta("_anim_clip_spd", SpdScale)

	Player.ResetAnim = false

static func Prebuildtree(Player, Ap: AnimationPlayer) -> AnimationTree:
	if Ap == null or Ap.get_parent() == null:
		return null
	var ParentNode := Ap.get_parent()
	var Existing := ParentNode.get_node_or_null("LocomotionTree") as AnimationTree
	if Existing != null and Existing.has_meta("stages"):
		return Existing
	return Buildlocomotiontree(Player, Ap, Existing, false)


static func Ensurelocomotiontree(Player) -> AnimationTree:
	var Ap: AnimationPlayer = Player.AnimPlayer
	if Ap == null or Ap.get_parent() == null:
		return null
	var Cached: AnimationTree = (Player.get_meta("_locomotion_tree") as AnimationTree) if Player.has_meta("_locomotion_tree") else null
	if Cached != null and is_instance_valid(Cached):
		if Cached.get_parent() == Ap.get_parent():
			return Cached
		Cached.active = false
	var ParentNode := Ap.get_parent()
	var AnimTree := ParentNode.get_node_or_null("LocomotionTree") as AnimationTree
	if AnimTree != null and AnimTree.has_meta("stages"):
		AnimTree.active = true
		Player.set_meta("_locomotion_tree", AnimTree)
		return AnimTree
	AnimTree = Buildlocomotiontree(Player, Ap, AnimTree, true)
	if AnimTree != null:
		Player.set_meta("_locomotion_tree", AnimTree)
	return AnimTree


static func Buildlocomotiontree(Player, Ap: AnimationPlayer, ExistingTree: AnimationTree, MakeActive: bool) -> AnimationTree:
	var ParentNode := Ap.get_parent()
	var AnimTree := ExistingTree
	if AnimTree == null:
		AnimTree = AnimationTree.new()
		AnimTree.name = "LocomotionTree"
		ParentNode.add_child(AnimTree)
	AnimTree.anim_player = AnimTree.get_path_to(Ap)
	var Bs := AnimationNodeBlendSpace1D.new()
	Bs.blend_mode = AnimationNodeBlendSpace1D.BLEND_MODE_INTERPOLATED
	Bs.sync = false
	var CandidateStages: Array[String] = ["Walk", "Jog1", "Jog2", "Run", "Mach"]
	var ActiveStages: Array[String] = []
	for SName in CandidateStages:
		if Ap.has_animation(SName):
			var AnimNode := AnimationNodeAnimation.new()
			AnimNode.animation = StringName(SName)
			Bs.add_blend_point(AnimNode, float(ActiveStages.size()), -1, StringName(SName))
			ActiveStages.append(SName)
	if ActiveStages.is_empty():
		return null
	Bs.min_space = 0.0
	Bs.max_space = maxf(float(ActiveStages.size() - 1), 1.0)
	var LocoTs := AnimationNodeTimeScale.new()

	var HasClimbLoco: bool = Ap.has_animation("WallClimb") and Ap.has_animation("WallClimbIdle")
	var Trans := AnimationNodeTransition.new()
	Trans.xfade_time = maxf(Player.DefaultBlendTime, 0.16)
	Trans.input_count = 5 if HasClimbLoco else 4
	Trans.set_input_name(0, &"loco")
	Trans.set_input_reset(0, false)

	var Root := AnimationNodeBlendTree.new()
	Root.add_node(&"locomotion", Bs)
	Root.add_node(&"loco_speed", LocoTs)
	Root.connect_node(&"loco_speed", 0, &"locomotion")
	Root.add_node(&"state", Trans)
	Root.connect_node(&"state", 0, &"loco_speed")

	var Clips: Array[AnimationNodeAnimation] = []
	for I in range(3):
		var ClipNode := AnimationNodeAnimation.new()
		ClipNode.animation = &"Idle"
		var SpdNode := AnimationNodeTimeScale.new()
		Clips.append(ClipNode)
		var CId := StringName("clip_" + str(I))
		var SId := StringName("spd_" + str(I))
		Root.add_node(CId, ClipNode)
		Root.add_node(SId, SpdNode)
		Root.connect_node(SId, 0, CId)
		Trans.set_input_name(I + 1, StringName("slot_" + str(I)))
		Trans.set_input_reset(I + 1, true)
		Root.connect_node(&"state", I + 1, SId)

	if HasClimbLoco:
		var ClimbIdleNode := AnimationNodeAnimation.new()
		ClimbIdleNode.animation = &"WallClimbIdle"
		var ClimbIdleSpd := AnimationNodeTimeScale.new()
		var ClimbMoveNode := AnimationNodeAnimation.new()
		ClimbMoveNode.animation = &"WallClimb"
		var ClimbMoveSpd := AnimationNodeTimeScale.new()
		var ClimbBlend := AnimationNodeBlend2.new()
		Root.add_node(&"climb_idle", ClimbIdleNode)
		Root.add_node(&"climb_idle_speed", ClimbIdleSpd)
		Root.add_node(&"climb_move", ClimbMoveNode)
		Root.add_node(&"climb_move_speed", ClimbMoveSpd)
		Root.add_node(&"climb_blend", ClimbBlend)
		Root.connect_node(&"climb_idle_speed", 0, &"climb_idle")
		Root.connect_node(&"climb_move_speed", 0, &"climb_move")
		Root.connect_node(&"climb_blend", 0, &"climb_idle_speed")
		Root.connect_node(&"climb_blend", 1, &"climb_move_speed")
		Trans.set_input_name(4, &"climb_loco")
		Trans.set_input_reset(4, false)
		Root.connect_node(&"state", 4, &"climb_blend")

	Root.connect_node(&"output", 0, &"state")
	AnimTree.tree_root = Root
	AnimTree.active = MakeActive
	AnimTree.set_meta("stages", ActiveStages)
	AnimTree.set_meta("trans", Trans)
	AnimTree.set_meta("clips", Clips)
	AnimTree.set_meta("has_climb_loco", HasClimbLoco)
	return AnimTree

static func Speed(Player, AnimName: String) -> float:
	if Player.AnimSpeeds != null:
		return Player.AnimSpeeds.Speed(AnimName)
	return 1.0

static func Dyntilt(Player, Dt: float, Bones) -> void:
	if Bones == null or Player.State == Constants.State.Transform:
		return
	if Player.State == Constants.State.WallClimb:
		var LookVec: Vector2 = Player.get_meta("_climb_look_vec", Vector2.ZERO)
		var PrevLook: Vector2 = Player.get_meta("_climb_look_smooth", Vector2.ZERO)
		PrevLook = PrevLook.lerp(LookVec, 1.0 - exp(-10.0 * Dt))
		Player.set_meta("_climb_look_smooth", PrevLook)
		var NeckIdx: int = Bones.find_bone("Neck")
		var TorsoIdx: int = Bones.find_bone("Reference")
		if NeckIdx != -1:
			var NUp: Vector3 = (Bones.get_bone_global_rest(NeckIdx).basis.inverse() * Vector3.UP).normalized()
			var NRight: Vector3 = (Bones.get_bone_global_rest(NeckIdx).basis.inverse() * Vector3.RIGHT).normalized()
			var NYaw: float = clampf(-PrevLook.x * deg_to_rad(28.0), deg_to_rad(-30.0), deg_to_rad(30.0))
			var NPitch: float = clampf(PrevLook.y * deg_to_rad(20.0), deg_to_rad(-22.0), deg_to_rad(22.0))
			var NDeltaQ: Quaternion = (Quaternion(NUp, NYaw) * Quaternion(NRight, NPitch)).normalized()
			var CurN: Quaternion = Bones.get_bone_pose_rotation(NeckIdx)
			if CurN.is_equal_approx(Player.TiltNeckWritten):
				CurN = (CurN * Player.TiltNeckDelta.inverse()).normalized()
			var NewN: Quaternion = (CurN * NDeltaQ).normalized()
			Bones.set_bone_pose_rotation(NeckIdx, NewN)
			Player.TiltNeckWritten = NewN
			Player.TiltNeckDelta = NDeltaQ
		if TorsoIdx != -1:
			var TBack: Vector3 = (Bones.get_bone_global_rest(TorsoIdx).basis.inverse() * Vector3.BACK).normalized()
			var TRoll: float = clampf(-PrevLook.x * deg_to_rad(14.0), deg_to_rad(-16.0), deg_to_rad(16.0))
			var ClimbTorsoRes := Applyadditivetilt(Bones, TorsoIdx, TBack, TRoll, Player.TiltTorsoWritten, Player.TiltTorsoDelta)
			Player.TiltTorsoWritten = ClimbTorsoRes[0]
			Player.TiltTorsoDelta = ClimbTorsoRes[1]
		return
	var TiltNeckIdx: int = Bones.find_bone("Neck")
	var TiltTorsoIdx: int = Bones.find_bone("Reference")
	if TiltNeckIdx == -1 or TiltTorsoIdx == -1:
		return
	var Turn: float = Player.LastTurn
	Turn = wrapf(Turn, -PI, PI)
	Turn = clampf(Turn, deg_to_rad(-80.0), deg_to_rad(80.0))
	if Player.AnimName == "Roll" or Player.AnimName == "Spindash" or Player.AnimName == "IdleSleepStart" or Player.AnimName == "IdleSleepLoop" or Player.State == Constants.State.Roll or Player.State == Constants.State.Spindash or Player.State == Constants.State.Pulley or Player.State == Constants.State.Hurt or Player.State == Constants.State.Dead or Player.State == Constants.State.Drift or Player.AnimName in ["DriftLStart", "DriftL", "DriftLEnd", "DriftRStart", "DriftR", "DriftREnd"]:
		Turn = 0.0
	var PrevAnimTurn: float = Player.AnimTurn
	Player.AnimTurn = lerpf(PrevAnimTurn, Turn, 1.0 - exp(-12.0 * Dt))
	var NeckAxis: Vector3 = (Bones.get_bone_global_rest(TiltNeckIdx).basis.inverse() * Vector3.UP).normalized()
	var TorsoAxis: Vector3 = (Bones.get_bone_global_rest(TiltTorsoIdx).basis.inverse() * Vector3.BACK).normalized()
	var NeckTilt: float = clampf(Player.AnimTurn * (1.25 + Player.Spd.x / 7.0), deg_to_rad(-35.0), deg_to_rad(35.0))
	var NeckRes := Applyadditivetilt(Bones, TiltNeckIdx, NeckAxis, NeckTilt, Player.TiltNeckWritten, Player.TiltNeckDelta)
	Player.TiltNeckWritten = NeckRes[0]
	Player.TiltNeckDelta = NeckRes[1]
	var TorsoTilt: float = clampf(Player.AnimTurn * (1.15 + Player.Spd.x / 4.0), deg_to_rad(-18.0), deg_to_rad(18.0))
	var TorsoRes := Applyadditivetilt(Bones, TiltTorsoIdx, TorsoAxis, -TorsoTilt, Player.TiltTorsoWritten, Player.TiltTorsoDelta)
	Player.TiltTorsoWritten = TorsoRes[0]
	Player.TiltTorsoDelta = TorsoRes[1]

static func Applyadditivetilt(Bones, BoneIdx: int, Axis: Vector3, Angle: float, PrevWritten: Quaternion, PrevDelta: Quaternion) -> Array:
	var CurrentRot: Quaternion = Bones.get_bone_pose_rotation(BoneIdx)
	if CurrentRot.is_equal_approx(PrevWritten):
		CurrentRot = (CurrentRot * PrevDelta.inverse()).normalized()
	var NewDelta := Quaternion(Axis, Angle) if absf(Angle) > 0.0005 else Quaternion.IDENTITY
	var NewRot := (CurrentRot * NewDelta).normalized()
	Bones.set_bone_pose_rotation(BoneIdx, NewRot)
	return [NewRot, NewDelta]
