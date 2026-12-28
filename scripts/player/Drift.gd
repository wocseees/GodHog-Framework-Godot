class_name Playerdrift

static func Startanim(Player, Dir: float) -> String:
	var StartName: String = "DriftLStart" if Dir > 0.0 else "DriftRStart"
	var LoopName: String = "DriftL" if Dir > 0.0 else "DriftR"
	if Player.AnimPlayer != null and Player.AnimPlayer.has_animation(StartName):
		return StartName
	return LoopName

static func Loopanim(Dir: float) -> String:
	return "DriftL" if Dir > 0.0 else "DriftR"

static func Endanim(Player, Dir: float) -> String:
	var EndName: String = "DriftLEnd" if Dir > 0.0 else "DriftREnd"
	if Player.AnimPlayer != null and Player.AnimPlayer.has_animation(EndName):
		return EndName
	return ""

static func Resetdrifttracking(Player) -> void:
	Player.DriftSwitchCooldown = 0.0
	Player.DriftSwitchHoldTimer = 0.0
	Player.DriftPendingSwitchDir = 0.0
	Player.DriftTurnRate = 0.0

static func Canstartdrift(Player) -> bool:
	if not Player.Capable(&"CanDrift"):
		return false
	if not Player.Flag.grounded:
		return false
	if not Inputmanager.Controllable(Player) or Player.Scripted():
		return false
	if Player.SpringTimer > 0.0 or Player.DashpanelTimer > 0.0 or Player.DashringTimer > 0.0:
		return false
	if not bool(Player.AppInput.button.get("drift", false)):
		return false
	return Player.Spd.x >= Player.DriftMinSpeed

static func Resolvestartdir(Player) -> float:
	var StickX: float = float(Player.AppInput.get("stick_x", 0.0))
	if absf(StickX) > 0.15:
		return -1.0 if StickX > 0.0 else 1.0
	var Analogue = Inputmanager.Analogue(Player)
	var HasCtrl: bool = Analogue[0]
	var AnalogueTurn: float = Analogue[1]
	if HasCtrl and absf(AnalogueTurn) > deg_to_rad(5.0):
		return 1.0 if AnalogueTurn > 0.0 else -1.0
	if bool(Player.AppInput.button_press.get("drift", false)) and absf(Player.LastTurn) > 0.004:
		return 1.0 if Player.LastTurn > 0.0 else -1.0
	return 0.0

static func Checkstartdrift(Player) -> bool:
	if not Canstartdrift(Player):
		return false
	var Dir: float = Resolvestartdir(Player)
	if Dir == 0.0:
		return false
	Player.Uncurl()
	Player.State = Constants.State.Drift
	Player.DriftDir = Dir
	Player.DriftSteerFactor = 0.55
	Player.DriftTimer = 0.0
	Player.DriftSwitchCooldown = 0.22
	Player.DriftSwitchHoldTimer = 0.0
	Player.DriftPendingSwitchDir = 0.0
	Player.DriftTurnRate = 0.0
	Player.DriftEndAnimActive = false
	Player.DriftEndAnimTimer = 0.0
	Player.AnimName = Startanim(Player, Dir)
	Player.ResetAnim = true
	Startdriftsfx(Player)
	return true

static func Startdriftsfx(Player) -> void:
	Soundmanager.Setsoundvolume(Player, "Drift", 0.78)
	Soundmanager.Setsoundpitch(Player, "Drift", clampf(0.95 + Player.Spd.x * 0.02, 0.94, 1.15))
	Soundmanager.Sound(Player, "Drift")
	Player.DriftSfxActive = true

static func Stopdriftsfx(Player) -> void:
	if Player.DriftSfxActive:
		Soundmanager.Stopsfx(Player, "Drift", 0.12)
		Soundmanager.Setsoundpitch(Player, "Drift", 1.0)
		Soundmanager.Setsoundvolume(Player, "Drift", 1.0)
		Player.DriftSfxActive = false

static func Updatedriftsfx(Player) -> void:
	if not Player.Flag.grounded or Player.State != Constants.State.Drift:
		Stopdriftsfx(Player)
		return
	var Pitch: float = clampf(0.95 + Player.Spd.x * 0.02 + Player.DriftSteerFactor * 0.06, 0.94, 1.15)
	var Vol: float = clampf(0.65 + Player.Spd.x * 0.04, 0.65, 0.95)
	Soundmanager.Setsoundpitch(Player, "Drift", Pitch)
	Soundmanager.Setsoundvolume(Player, "Drift", Vol)
	var DriftNode: AudioStreamPlayer = Player.Sounds.get("Drift") as AudioStreamPlayer
	if DriftNode != null and is_instance_valid(DriftNode) and not DriftNode.playing:
		Soundmanager.Sound(Player, "Drift")
	Player.DriftSfxActive = true

static func Exitdrift(Player, ToAir: bool = false) -> void:
	var PrevDir: float = Player.DriftDir
	Stopdriftsfx(Player)
	var PlanarSpd: float = Vector2(Player.Spd.x, Player.Spd.z).length()
	if Player.Spd.x >= 0.0:
		Player.Spd.x = maxf(Player.Spd.x, PlanarSpd * Player.DriftExitSpeedPreserve)
	Player.Spd.z = 0.0
	Player.DriftDir = 0.0
	Player.DriftSteerFactor = 0.0
	Resetdrifttracking(Player)
	if ToAir:
		Player.DriftEndAnimActive = false
		Player.DriftEndAnimTimer = 0.0
		if Player.IsBoosting and bool(Player.AppInput.button.get("boost", false)) and Player.Capable(&"CanBoost"):
			Player.State = Constants.State.Airboost
			Player.AnimName = "AirBoost"
		else:
			Player.Cancelboost(false)
			Player.State = Constants.State.Airborne
			Player.AnimName = "Fall"
	else:
		if Player.IsBoosting and bool(Player.AppInput.button.get("boost", false)) and Player.Capable(&"CanBoost"):
			Player.State = Constants.State.Boost
		else:
			Player.Cancelboost(false)
			Player.State = Player.Walkstate()
		var EndAnim: String = Endanim(Player, PrevDir)
		if EndAnim != "" and Player.State != Constants.State.Idle:
			Player.AnimName = EndAnim
			Player.ResetAnim = true
			Player.DriftEndAnimActive = true
			Player.DriftEndAnimTimer = 0.36
		else:
			Player.DriftEndAnimActive = false
			Player.DriftEndAnimTimer = 0.0
			if Player.State == Constants.State.Boost:
				Player.AnimName = "Mach"

static func Shouldkeependanim(Player) -> bool:
	if not Player.DriftEndAnimActive:
		return false
	if Player.AnimName != "DriftLEnd" and Player.AnimName != "DriftREnd":
		Player.DriftEndAnimActive = false
		Player.DriftEndAnimTimer = 0.0
		return false
	Player.DriftEndAnimTimer -= 1.0 / float(Constants.Framerate)
	if Player.DriftEndAnimTimer <= 0.0 or (not Player.ResetAnim and Animationmanager.Currentanim(Player) == Player.AnimName and Animationmanager.Isclipfinished(Player, 0.03)):
		Player.DriftEndAnimActive = false
		Player.DriftEndAnimTimer = 0.0
		return false
	Player.AnimSpeed = absf(Player.Spd.x)
	return true

static func Checkexitdrift(Player) -> bool:
	if not Player.Capable(&"CanDrift") or not Inputmanager.Controllable(Player) or Player.Scripted() or Player.SpringTimer > 0.0 or Player.DashpanelTimer > 0.0 or Player.DashringTimer > 0.0:
		Exitdrift(Player, not Player.Flag.grounded)
		return true
	if not bool(Player.AppInput.button.get("drift", false)) or Player.Spd.x < Player.DriftExitSpeed:
		Exitdrift(Player, false)
		return true
	return false

static func Updatedrift(Player) -> void:
	if Player.DriftDir == 0.0:
		Exitdrift(Player, not Player.Flag.grounded)
		return

	var DtStep: float = 1.0 / float(Constants.Framerate)
	Player.DriftTimer += DtStep
	Player.DriftSwitchCooldown = maxf(Player.DriftSwitchCooldown - DtStep, 0.0)

	var Analogue = Inputmanager.Analogue(Player)
	var HasCtrl: bool = Analogue[0]
	var AnalogueTurn: float = Analogue[1]
	var Mag: float = Analogue[2]
	var StickX: float = float(Player.AppInput.get("stick_x", 0.0))

	var WantSwitchDir: float = 0.0
	var RequiredHold: float = 0.14
	if absf(StickX) > 0.25:
		WantSwitchDir = -1.0 if StickX > 0.0 else 1.0
		RequiredHold = 0.11
	elif HasCtrl and absf(AnalogueTurn) > deg_to_rad(22.0):
		WantSwitchDir = 1.0 if AnalogueTurn > 0.0 else -1.0
		RequiredHold = 0.14

	if Player.DriftSwitchCooldown <= 0.0 and WantSwitchDir != 0.0 and WantSwitchDir != Player.DriftDir:
		if Player.DriftPendingSwitchDir == WantSwitchDir:
			Player.DriftSwitchHoldTimer += DtStep
		else:
			Player.DriftPendingSwitchDir = WantSwitchDir
			Player.DriftSwitchHoldTimer = DtStep
		if Player.DriftSwitchHoldTimer >= RequiredHold:
			Player.DriftDir = WantSwitchDir
			Player.DriftSwitchCooldown = 0.24
			Player.DriftSwitchHoldTimer = 0.0
			Player.DriftPendingSwitchDir = 0.0
			Player.DriftSteerFactor = 0.55
			Player.AnimName = Startanim(Player, WantSwitchDir)
			Player.ResetAnim = true
	else:
		Player.DriftPendingSwitchDir = 0.0
		Player.DriftSwitchHoldTimer = 0.0

	var SignedSteer: float = 0.0
	if absf(StickX) > 0.15:
		SignedSteer = clampf(-StickX, -1.0, 1.0)
	elif HasCtrl:
		SignedSteer = clampf(AnalogueTurn / deg_to_rad(40.0), -1.0, 1.0)

	var IntoTurn: float = SignedSteer * Player.DriftDir
	if WantSwitchDir != 0.0 and WantSwitchDir != Player.DriftDir:
		IntoTurn = minf(IntoTurn, -0.5)
	var TargetFactor: float = clampf((IntoTurn + 1.0) * 0.5, 0.0, 1.0)
	Player.DriftSteerFactor = lerpf(Player.DriftSteerFactor, TargetFactor, 0.22)

	var TurnDeg: float = lerpf(Player.DriftTurnBaseDeg, Player.DriftTurnMaxDeg, clampf(IntoTurn, 0.0, 1.0)) if IntoTurn >= 0.0 else lerpf(Player.DriftTurnBaseDeg, Player.DriftTurnWideDeg, clampf(-IntoTurn, 0.0, 1.0))
	var SpeedScale: float = clampf(1.10 - (Player.Spd.x / 18.0), 0.78, 1.08)
	if Player.IsBoosting:
		TurnDeg *= Player.DriftBoostTurnScale
	var TargetTurnRad: float = deg_to_rad(TurnDeg * SpeedScale) * Player.DriftDir
	Player.DriftTurnRate = lerpf(Player.DriftTurnRate, TargetTurnRad, 0.24)
	Player.Turn(Player.DriftTurnRate)

	var Acc: Vector3 = Player.Localvec(Player.Gravity * Player.Weight())
	Player.Spd.x += Acc.x * 0.75
	if Player.IsBoosting:
		var BoostMult: float = 1.25 if Player.IsSuperSonic else 1.0
		var TargetBoostDrift: float = Player.BoostSpeed * BoostMult * 0.90
		Player.Spd.x = lerpf(Player.Spd.x, maxf(Player.Spd.x, TargetBoostDrift), 0.14)
	else:
		var Scrub: float = lerpf(0.9985, Player.DriftSpeedDecay, Player.DriftSteerFactor)
		Player.Spd.x *= Scrub
		if HasCtrl and Player.Spd.x < Player.P.max_x_spd * 0.85:
			Player.Spd.x += Player.Accel() * 0.35 * Mag

	var SlipFactor: float = (0.45 + 0.55 * Player.DriftSteerFactor) * (1.25 if Player.IsBoosting else 1.0)
	var TargetSlipZ: float = Player.DriftDir * clampf(Player.Spd.x * Player.DriftLateralSlip * SlipFactor, 0.0, 2.6)
	Player.Spd.z = lerpf(Player.Spd.z, TargetSlipZ, 0.18)
	Player.Spd.x = clampf(Player.Spd.x, -Player.P.lim_h_spd, Player.P.lim_h_spd)

	if Playerrail.Colliderails(Player):
		Stopdriftsfx(Player)
		Player.DriftDir = 0.0
		Resetdrifttracking(Player)
		Player.DriftEndAnimActive = false
		Player.DriftEndAnimTimer = 0.0
		return

	Playercollision.Run(Player)
	if not Player.Flag.grounded:
		Exitdrift(Player, true)
		return

	var StartName: String = Startanim(Player, Player.DriftDir)
	var LoopName: String = Loopanim(Player.DriftDir)
	if Player.AnimName == StartName and StartName != LoopName:
		if Animationmanager.Currentanim(Player) == StartName and Animationmanager.Isclipfinished(Player, 0.03):
			Player.AnimName = LoopName
	elif Player.AnimName != LoopName:
		Player.AnimName = LoopName
		Player.ResetAnim = true

	Player.AnimSpeed = absf(Player.Spd.x)
	Updatedriftsfx(Player)
