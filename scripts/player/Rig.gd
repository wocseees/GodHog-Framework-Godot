extends Node3D

@export var UseRigSettings: bool = true

@export_group("Camera Settings")
@export var CameraDistance: float = 9.365
@export var CameraOffset: Vector3 = Vector3(0.0, 0.0, 0.0)
@export var CameraSensMouse: float = 0.003
@export var CameraSensJoy: float = 3.0
@export var AutoCamera: bool = true
@export var CameraAutoSpeed: float = 1.0
@export var CameraFovBase: float = 65.0
@export var CameraFovMax: float = 85.0
@export var CameraFovSpeedStart: float = 3.0
@export var CameraFovSpeedMax: float = 10.0
@export var CameraFovLerpSpeed: float = 4.0

@export_group("Gameplay Tweaks")
@export var LoopAssist: bool = true
@export var LoopStickSpeed: float = 1.16

@export_group("Boost")
@export var BoostSpeed: float = 8.0
@export var BoostAirSpeed: float = 8.2
@export var BoostAccel: float = 0.28
@export var BoostTurnScale: float = 0.78
@export var BoostMaxEnergy: float = 100.0
@export var BoostDrainRate: float = 10.5
@export var BoostAirCost: float = 7.0
@export var BoostPassiveRegen: float = 0.0
@export var BoostRingGain: float = 10.0
@export var BoostScoreGain: float = 0.04
@export var BoostEnemyGain: float = 0.0
@export var BoostMinStartEnergy: float = 6.0
@export var BoostStartShakeIntensity: float = 0.56
@export var BoostStartShakeDecay: float = 3.4
@export var BoostLoopShakeStrength: float = 0.011
@export var BoostMusicGainDb: float = 0.0
@export var BoostHitSlowmoScale: float = 1.0
@export var BoostHitSlowmoHoldSec: float = 0.0
@export var BoostHitSlowmoRecoverSec: float = 0.05
@export var BoostHitShakeIntensity: float = 0.82
@export var BoostHitShakeDecay: float = 3.2
@export var BoostHitFovKickDeg: float = 4.0

@export_group("Drift")
@export var DriftMinSpeed: float = 1.8
@export var DriftExitSpeed: float = 0.85
@export var DriftTurnBaseDeg: float = 1.9
@export var DriftTurnMaxDeg: float = 4.25
@export var DriftTurnWideDeg: float = 0.75
@export var DriftBoostTurnScale: float = 0.52
@export var DriftSpeedDecay: float = 0.996
@export var DriftLateralSlip: float = 0.34
@export var DriftExitSpeedPreserve: float = 0.96
@export var DriftVisualRollDeg: float = 0.0
@export var DriftVisualYawDeg: float = 0.0
@export var DriftVisualDropY: float = 0.0
@export var DriftCameraAssist: float = 0.75
@export var DriftCameraSideOffset: float = 0.55
@export var DriftCameraRollDeg: float = 2.6

@export_group("Super Flight")
@export var SuperFlySpeed: float = 8.5
@export var SuperFlyBoostSpeed: float = 14.0
@export var SuperFlyVertSpeed: float = 3.8
@export var SuperFlyAccel: float = 0.20
@export var SuperFlyTurnDeg: float = 9.0

@export_group("Visuals")
@export var ShowPlayerDuringJumpball: bool = false
@export var ShowPlayerDuringSpindash: bool = false
@export var AllowAirKick: bool = true
@export var ShowHomingReticle: bool = true
@export var MotionBlurEnabled: bool = true
@export var MotionBlurStrength: float = 0.35
@export var MotionBlurSpeedStart: float = 4.0
@export var MotionBlurSpeedMax: float = 12.0
@export var TailsBallScale: float = 2.55

@export_group("Animation Settings")
@export var DefaultBlendTime: float = 0.24
@export var RunBlendTime: float = 0.3
@export var AnimSpeeds: Animationspeeds
@export var IdleVariationDelay: float = 7.0
@export var IdleSleepDelay: float = 60.0

@export_group("Trail Settings")
@export var TrailWidth: float = 1.0
@export_range(0.05, 3.0, 0.01) var TrailLength: float = 0.35
@export_range(0.0, 1.0, 0.01) var TrailAlpha: float = 0.9
@export_range(0.0, 3.0, 0.01) var TrailBrightness: float = 0.75
@export_range(0.01, 2.0, 0.01) var TrailFadeTime: float = 0.25

@export_group("CharInfo Physics")
@export var CharBallTrailColor: Color = Color("5bbeffff")
@export var CharScale: float = 0.1274
@export var CharJump2Timer: int = 60
@export var CharPosError: float = 2.0
@export var CharLimHSpd: float = 16.0
@export var CharLimVSpd: float = 16.0
@export var CharMaxXSpd: float = 3.75
@export var CharMaxPshSpd: float = 0.7
@export var CharJmpYSpd: float = 1.82
@export var CharNoconSpd: float = 3.5
@export var CharSlideSpeed: float = 0.23
@export var CharJogSpeed: float = 0.46
@export var CharRunSpeed: float = 1.39
@export var CharRushSpeed: float = 2.3
@export var CharCrashSpeed: float = 4.4
@export var CharDashSpeed: float = 6.2
@export var CharJmpAddit: float = 0.082
@export var CharRunAccel: float = 0.07
@export var CharAirAccel: float = 0.042
@export var CharSlowDown: float = -0.06
@export var CharRunBreak: float = -0.18
@export var CharAirBreak: float = -0.17
@export var CharAirResistAir: float = -0.028
@export var CharAirResist: float = -0.008
@export var CharAirResistY: float = -0.01
@export var CharAirResistZ: float = -0.4
@export var CharGrdFrict: float = -0.1
@export var CharGrdFrictZ: float = -0.6
@export var CharLimFrict: float = -0.2825
@export var CharRatBound: float = 0.3
@export var CharRad: float = 3.0
@export var CharHeight: float = 5.0
@export var CharWeight: float = 0.08
@export var CharEyesHeight: float = 7.0
@export var CharCenterHeight: float = 5.4

@export_group("Character Abilities")
@export var Abilities: Characterabilities
@export var SuperMusicId: String = "Supertheme"
@export var SuperSelectStartingRings: int = 50

@export_group("Effects")
@export var JumpballScene: PackedScene
@export var SpindashScene: PackedScene
@export var BoostScene: PackedScene
@export var AirKickScene: PackedScene
@export var JumpballScale: Vector3 = Vector3.ONE
@export var SpindashScale: Vector3 = Vector3.ONE
@export var BoostScale: Vector3 = Vector3.ONE
@export var AirKickScale: Vector3 = Vector3.ONE
@export var JumpballOffset: Vector3 = Vector3.ZERO
@export var SpindashOffset: Vector3 = Vector3.ZERO
@export var BoostOffset: Vector3 = Vector3.ZERO
@export var AirKickOffset: Vector3 = Vector3.ZERO
@export var BoostLightColor: Color = Color("5bbeffff")
@export var BoostLightEnergy: float = 3.0

@export_group("CharInfo Visuals")
@export var CharHrpSizeY: float = 1.3
@export var CharHipHeight: float = 0.0

const SYNCKEYS := [
	"CameraDistance", "CameraOffset", "CameraSensMouse", "CameraSensJoy",
	"AutoCamera", "CameraAutoSpeed", "CameraFovBase", "CameraFovMax",
	"CameraFovSpeedStart", "CameraFovSpeedMax", "CameraFovLerpSpeed",
	"LoopAssist", "LoopStickSpeed",
	"BoostSpeed", "BoostAirSpeed", "BoostAccel", "BoostTurnScale",
	"BoostMaxEnergy", "BoostDrainRate", "BoostAirCost", "BoostPassiveRegen",
	"BoostRingGain", "BoostScoreGain", "BoostEnemyGain", "BoostMinStartEnergy",
	"BoostStartShakeIntensity", "BoostStartShakeDecay", "BoostLoopShakeStrength",
	"BoostMusicGainDb", "BoostHitSlowmoScale", "BoostHitSlowmoHoldSec",
	"BoostHitSlowmoRecoverSec", "BoostHitShakeIntensity", "BoostHitShakeDecay",
	"BoostHitFovKickDeg",
	"DriftMinSpeed", "DriftExitSpeed", "DriftTurnBaseDeg", "DriftTurnMaxDeg",
	"DriftTurnWideDeg", "DriftBoostTurnScale", "DriftSpeedDecay",
	"DriftLateralSlip", "DriftExitSpeedPreserve", "DriftVisualRollDeg",
	"DriftVisualYawDeg", "DriftVisualDropY", "DriftCameraAssist",
	"DriftCameraSideOffset", "DriftCameraRollDeg",
	"SuperFlySpeed", "SuperFlyBoostSpeed", "SuperFlyVertSpeed",
	"SuperFlyAccel", "SuperFlyTurnDeg",
	"ShowPlayerDuringJumpball", "ShowPlayerDuringSpindash", "AllowAirKick",
	"ShowHomingReticle", "MotionBlurEnabled", "MotionBlurStrength",
	"MotionBlurSpeedStart", "MotionBlurSpeedMax", "TailsBallScale",
	"DefaultBlendTime", "RunBlendTime", "IdleVariationDelay", "IdleSleepDelay",
	"TrailWidth", "TrailLength", "TrailAlpha", "TrailBrightness", "TrailFadeTime",
]

func Ownerplayer() -> Node:
	var P1 := get_parent()
	if P1 == null:
		return null
	var P2 := P1.get_parent()
	if P2 != null and P2.has_method("Lstep"):
		return P2
	return null

func Lstep() -> void:
	var P := Ownerplayer()
	if P != null:
		P.Lstep()

func Rstep() -> void:
	var P := Ownerplayer()
	if P != null:
		P.Rstep()

func Physics() -> Dictionary:
	return {
		"ball_trail_color": CharBallTrailColor,
		"scale": CharScale,
		"jump2_timer": CharJump2Timer,
		"pos_error": CharPosError,
		"lim_h_spd": CharLimHSpd,
		"lim_v_spd": CharLimVSpd,
		"max_x_spd": CharMaxXSpd,
		"max_psh_spd": CharMaxPshSpd,
		"jmp_y_spd": CharJmpYSpd,
		"nocon_spd": CharNoconSpd,
		"slide_speed": CharSlideSpeed,
		"jog_speed": CharJogSpeed,
		"run_speed": CharRunSpeed,
		"rush_speed": CharRushSpeed,
		"crash_speed": CharCrashSpeed,
		"dash_speed": CharDashSpeed,
		"jmp_addit": CharJmpAddit,
		"run_accel": CharRunAccel,
		"air_accel": CharAirAccel,
		"slow_down": CharSlowDown,
		"run_break": CharRunBreak,
		"air_break": CharAirBreak,
		"air_resist_air": CharAirResistAir,
		"air_resist": CharAirResist,
		"air_resist_y": CharAirResistY,
		"air_resist_z": CharAirResistZ,
		"grd_frict": CharGrdFrict,
		"grd_frict_z": CharGrdFrictZ,
		"lim_frict": CharLimFrict,
		"rat_bound": CharRatBound,
		"rad": CharRad,
		"height": CharHeight,
		"weight": CharWeight,
		"eyes_height": CharEyesHeight,
		"center_height": CharCenterHeight,
	}

func Visuals() -> Dictionary:
	return {
		"hrp_size_y": CharHrpSizeY,
		"hip_height": CharHipHeight,
	}

func Capture(Player: Node) -> Dictionary:
	var Out := {}
	if Player == null:
		return Out
	for Key in SYNCKEYS:
		if Key in Player:
			Out[Key] = Player.get(Key)
	if "AnimSpeeds" in Player:
		Out["AnimSpeeds"] = Player.get("AnimSpeeds")
	return Out

func Restore(Player: Node, Data: Dictionary) -> void:
	if Player == null or Data.is_empty():
		return
	for Key in Data.keys():
		if Key in Player:
			Player.set(Key, Data[Key])

func Apply(Player: Node) -> void:
	if Player == null or not UseRigSettings:
		return
	for Key in SYNCKEYS:
		if Key in Player:
			var Val = get(Key)
			if Key == "CameraDistance" and float(Val) <= 0.0:
				continue
			Player.set(Key, Val)
	if AnimSpeeds != null and "AnimSpeeds" in Player:
		Player.set("AnimSpeeds", AnimSpeeds)
