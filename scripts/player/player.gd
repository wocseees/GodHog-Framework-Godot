extends Node3D

enum DeviceType { Pc, Phone, Tablet, console }
@export var CurrentDeviceType: DeviceType = DeviceType.Pc

@export_group("Camera Settings")
@export var CameraDistance: float = 0.0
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
const SONICBOOSTCOLOR := Color(0.10, 0.62, 1.0, 1.0)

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
@export var CharacterId: String = "sonic"
@export var PreviewMode: bool = false
@export var TailsBallScale: float = 2.55

@export_group("Character Abilities")
## Whether to hide the Boost gauge in HUD when CanBoost is disabled for the active character.
@export var HideBoostHudWhenDisabled: bool = true
@export var SonicAbilities: Characterabilities = preload("res://scenes/player/abilities/Sonic.tres")
@export var TailsAbilities: Characterabilities = preload("res://scenes/player/abilities/Tails.tres")
@export var KnucklesAbilities: Characterabilities = preload("res://scenes/player/abilities/Knuckles.tres")
@export var SuperAbilities: Characterabilities = preload("res://scenes/player/abilities/Super.tres")
@export var CustomCharacterAbilities: Dictionary[String, Characterabilities] = {}
var RuntimeAbilitiesCache: Dictionary = {}
const SUPERSONICSCENE: PackedScene = preload("res://scenes/player/Super.tscn")
@export var SuperMusicId: String = "Supertheme"
@export var SuperSelectStartingRings: int = 50
var Hud = null
var IsSuperSonic: bool = false
var IsTransformingSuper: bool = false
var SuperSystem = null
var NormalRig: Node3D = null
var NormalBones: Skeleton3D = null
var NormalAnimPlayer: AnimationPlayer = null
var SuperRig: Node3D = null
var SuperBones: Skeleton3D = null
var SuperAnimPlayer: AnimationPlayer = null
var NormalPhysics: Dictionary = {}
var SuperPhysics: Dictionary = {}
var BallMatPairs: Array = []
var OrigKickMat: Material = null
var TintedBallCache: Dictionary = {}
var TintedKickCache: Dictionary = {}
var BoostMatPairs: Array = []
var TintedBoostCache: Dictionary = {}
var CustomRig: Node3D = null
var TailsBallNode: Node3D = null
var TailsBallPhase: float = 0.0
var TailsBallPitch: float = 0.0
var TailsBallYaw: float = 0.0
const CUSTOMCHARSCENES := {
	"tails": "res://scenes/player/Tails.tscn",
	"knuckles": "res://scenes/player/Knuckles.tscn",
}
var CachedRigs: Dictionary = {}
var BaseSettings: Dictionary = {}
var BaseJumpball: Node3D = null
var BaseSpindash: Node3D = null
var BaseSpindashPivot: Node3D = null
var BaseBoost: Node3D = null
var BaseBoostLight: OmniLight3D = null
var BaseAirkick: MeshInstance3D = null
var BaseTrailsNode: Node3D = null
var BaseJumpballTf: Transform3D = Transform3D.IDENTITY
var BaseSpindashTf: Transform3D = Transform3D.IDENTITY
var BaseBoostTf: Transform3D = Transform3D.IDENTITY
var BaseAirkickTf: Transform3D = Transform3D.IDENTITY
var ActiveBoostLightEnergy: float = 3.0
var CustomEffectCache: Dictionary = {}
var SuperFxNodes: Dictionary = {}
var BgPreloadQueue: Array[String] = []
var BgPreloadCooldown: int = 12
var BgWarmupEntry: Dictionary = {}
var BgWarmupFrames: int = 0
@export_group("Void & Death")
@export var VoidCameraY: float = -35.0
@export var VoidKillY: float = -60.0
var VoidCameraActive: bool = false
var VoidCameraPos: Vector3 = Vector3.ZERO
var IsFatalHurt: bool = false
var DeathFreeze: bool = false
var GoalTimerFrozen: bool = false
var GoalClear: bool = false
var DeathZoomTime: float = 0.0
@export_group("Animation Settings")
@export var DefaultBlendTime: float = 0.24
@export var RunBlendTime: float = 0.3
## Per-animation playback speeds. Create a new Animationspeeds resource in the Inspector.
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

@export_group("CharInfo Visuals")
@export var CharHrpSizeY: float = 1.3
@export var CharHipHeight: float = 0.0

@onready var Visual: Node3D = $Visual
@onready var CameraPivot: Node3D = $CameraPivot
@onready var CameraNode: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var MeshNormal: Node3D = $"Visual/Rig"
@onready var MeshJumpball: Node3D = get_node_or_null("Visual/Jumpball") as Node3D
@onready var MeshSpindash: Node3D = (get_node_or_null("Visual/Spindashball") if has_node("Visual/Spindashball") else get_node_or_null("Visual/SpindashBall")) as Node3D
@onready var MeshSpindashPivot: Node3D = get_node_or_null("Visual/Spindashball/SpinPivot") as Node3D
@onready var MeshBoost: Node3D = get_node_or_null("Visual/Boost") as Node3D
@onready var BoostLight: OmniLight3D = get_node_or_null("Visual/Boost/BoostLight") as OmniLight3D
@onready var TrailsNode: Node3D = $Visual/TrailsNode3D
@onready var Airkick: MeshInstance3D = $Visual/AirKick
@onready var Bones = $Visual/Rig/SonicRoot/Skeleton3D
@onready var AnimPlayer = $Visual/Rig/AnimationPlayer
@onready var FxFootstepDust: CPUParticles3D = get_node_or_null("FootstepDust") as CPUParticles3D
@onready var FxFootstepWater: CPUParticles3D = get_node_or_null("FootstepWater") as CPUParticles3D
@onready var FxFootstepRipple: CPUParticles3D = get_node_or_null("FootstepRipple") as CPUParticles3D
@onready var FxLandDust: CPUParticles3D = get_node_or_null("LandDust") as CPUParticles3D
@onready var FxSkidDust: CPUParticles3D = get_node_or_null("SkidDust") as CPUParticles3D

var TrailMarkers: Array = []
var RibbonTrail = null
var TrailForced: bool = false
var PrevPos: Vector3 = Vector3.ZERO
var RenderPos: Vector3 = Vector3.ZERO
var P: Dictionary
var VisualParams: Dictionary

var Pos: Vector3 = Vector3.ZERO
var Ang: Basis = Basis(Vector3.UP, PI / 2.0)
var VisAng: Basis = Basis.IDENTITY
var Spd: Vector3 = Vector3.ZERO
var Gspd: Vector3 = Vector3.ZERO

var State: int = Constants.State.Idle:
	set(Val):
		if (State == Constants.State.Dead or DeathFreeze or IsFatalHurt) and Val != Constants.State.Dead:
			return
		if Val != State:
			Resetidlestate()
		State = Val

var Flag: Dictionary = {"grounded": true, "ball_aura": false, "dash_aura": false, "boost_aura": false, "air_kick": false, "bounce2": false, "ceiling_clip": false, "underwater": false, "scripted_spring": false}

var Gravity: Vector3 = Vector3(0.0, -1.0, 0.0)
var FloorNormal: Vector3 = Vector3(0.0, 1.0, 0.0)
var Dotp: float = 1.0

var FloorNode: Node = null
var FloorShapeIdx: int = -1
var FloorOff: Transform3D = Transform3D.IDENTITY
var FloorLast = null
var FloorMove = null

var FrictMult: float = 1.0

var JumpTimer: float = 0.0
var SpringTimer: float = 0.0
var DashpanelTimer: float = 0.0
var DashringTimer: float = 0.0
var ActiveAutomation: Node = null
var AutomationSkip: Node = null
var AutomationDir: float = 1.0
var ActiveSection: Gate = null
var SpindashSpeed: float = 0.0
var FlyTimer: float = 480.0
var FlySfxActive: bool = false
var GlideSfxActive: bool = false
var TailsMachSfxActive: bool = false
var ClimbWallNormal: Vector3 = Vector3.ZERO
var ClimbVelSmooth: Vector2 = Vector2.ZERO
var VisualClimbLean: float = 0.0
var VisualClimbPitch: float = 0.0
var VisualSuperFlyRoll: float = 0.0
var VisualSuperFlyPitch: float = 0.0
var SuperFlyTakeoffFrames: int = 0
var SuperFlySfxActive: bool = false
var DriftDir: float = 0.0
var DriftSteerFactor: float = 0.0
var DriftTimer: float = 0.0
var DriftSwitchCooldown: float = 0.0
var DriftSwitchHoldTimer: float = 0.0
var DriftPendingSwitchDir: float = 0.0
var DriftTurnRate: float = 0.0
var DriftEndAnimActive: bool = false
var DriftEndAnimTimer: float = 0.0
var DriftSfxActive: bool = false
var VisualDriftRoll: float = 0.0
var VisualDriftYaw: float = 0.0
var VisualDriftDrop: float = 0.0
var CamDriftRoll: float = 0.0
var CamDriftSideOff: float = 0.0

var Rail = null
var RailDir: float = 1.0
var RailPathOffset: float = 0.0
var RailBalance: float = 0.0
var RailTgtBalance: float = 0.0
var RailBalanceFail: float = 0.0
var RailOff: Vector3 = Vector3.ZERO
var RailTrick: float = 0.0
var RailSnd: bool = false
var RailGrace = null
var RailBonusTime: int = 0
var CustomPulley = null
var PulleyGrace = null
var PulleyGraceTimer: int = 0
var RailDoBalance: bool = false
var RailDebounce: int = 0
var RailCons: Array = []
var RailSwitchTimer: float = 0.0
var RailCamOff: Vector3 = Vector3.ZERO
var RailCamSmoothOff: Vector3 = Vector3.ZERO
var RailSwitchLerp: float = 1.0
var VisualRailBalance: float = 0.0
var RailSwitchVisualOff: Vector3 = Vector3.ZERO
var RailSwitchVisualOffStart: Vector3 = Vector3.ZERO
var RailSwitchAngFrom: Quaternion = Quaternion.IDENTITY
var RailSwitchAngTo: Quaternion = Quaternion.IDENTITY
var RailSwitchCooldown: float = 0.0
var RailIsSwitching: bool = false

var LsdObj = null
var JumpAction = null
var RollAction = null
var SecondaryAction = null
var TertiaryAction = null

var AnimName = null
var PrevAnimation = null
var ResetAnim: bool = false
var AnimSpeed: float = 0.0
var AnimTurn: float = 0.0
var RunSubAnim: String = "Walk"

var Score: int = 0
var Rings: int = 0
var GameTime: float = 0.0
var InvincibilityTime: float = 0.0
var SpeedShoesTime: float = 0.0
var DashAuraTimer: float = 0.0
var IsBoosting: bool = false
var BoostEnergy: float = 100.0
var BoostRegenDelay: float = 0.0
var BoostVoiceCd: float = 0.0
var BoostLoopSfxActive: bool = false
var BoostBaseBasis: Basis = Basis.IDENTITY
var BoostBaseScale: Vector3 = Vector3.ONE
var BoostSpinAngle: float = 0.0
var AirBoostUsed: bool = false
var AirBoostWaitRelease: bool = false
var BoostShockwaveScene: PackedScene = null
var HomingTimer: float = 0.0
var HomingObj = null
var InvulnerabilityTime: float = 0.0
var PowerupManager = null

var ItemCards: Array = []
var Shield = null
var LsdChain: Array = []
var LsdRingIndex: int = 0
var HurtTime: float = 0.0
var Portrait: String = "Idle"
var AirKickTimer: float = 0.0
var AppInput: Dictionary = {}
var LastTurn: float = 0.0
var LastUp = null
var MusicManager = null
var RingsToSpill: int = 0
var RingSpillTimer: int = 0
var Sounds: Dictionary = {}
var SoundSource: Node3D = null
var SoundVolume: Dictionary = {}
var FootstepSounds: Dictionary = {}
var MusicId: String = "0"
var MusicVolume: float = 1.0
var MusicReset: bool = false
var LevelMusicId: String = "Leveltheme"
var LevelMusicVolume: float = 0.55

var ReticleHud: Node2D = null
var PrevHomingObj = null

var SpaceState: PhysicsDirectSpaceState3D

var CollisionReference = null
var LevelTerrain = null

var UnderwaterOverlay: ColorRect = null
var UnderwaterBlurCurrent: float = 0.0
var UnderwaterPrev: bool = false

var MotionBlurOverlay: ColorRect = null
var MotionBlurCurrent: float = 0.0
var PrevCameraPos: Vector3 = Vector3.ZERO
var PrivPauseMenu: Pausemenu = null
var ScreenFadeRect: ColorRect = null
var ScreenFadeTween: Tween = null
var DeathTransitionStarted: bool = false
var IsVoidDeath: bool = false
var VoidCameraUp: Vector3 = Vector3.UP

var CameraYaw: float = 0.0
var CameraPitch: float = -0.2
var CamYawSmooth: float = 0.0
var CamPitchSmooth: float = -0.2
var DeathTimer: float = 0.0
var RespawnPos: Vector3 = Vector3.ZERO
var RespawnAng: Basis = Basis.IDENTITY

var RailSwitchPos: Vector3 = Vector3.ZERO
var RailSwitchPosFrom: Vector3 = Vector3.ZERO
var RailSwitchPosTo: Vector3 = Vector3.ZERO

var SpringArm: SpringArm3D = null
var CurrentCamDist: float = 8.0
var CamRay: PhysicsRayQueryParameters3D = null
var LastManualCamTime: float = 0.0
var SpilledRingScene: PackedScene = null
var WarmupFramesLeft: int = 0
var WarmupNodes: Array[Dictionary] = []
var TiltNeckWritten: Quaternion = Quaternion.IDENTITY
var TiltNeckDelta: Quaternion = Quaternion.IDENTITY
var TiltTorsoWritten: Quaternion = Quaternion.IDENTITY
var TiltTorsoDelta: Quaternion = Quaternion.IDENTITY
var WaterPointQuery: PhysicsPointQueryParameters3D = null
var WaterSplashBurst: CPUParticles3D = null
var WaterSplashRing: CPUParticles3D = null
var WaterWakeSpray: CPUParticles3D = null
var WaterSurfaceY: float = 1.864
var InWaterBodyPrev: bool = false
var RailGrindSparks: CPUParticles3D = null
var RailGrindGlow: Node3D = null
var RigBaseTransform: Transform3D = Transform3D.IDENTITY
var SpindashDeformAlpha: float = 0.0
var SpindashChargeRatio: float = 0.0
var WaterSplashMist: CPUParticles3D = null
var WaterShaderMat: ShaderMaterial = null
var WaterAabb: AABB = AABB()
var WaterHasBounds: bool = false
var Gm = null
var LastHudRings: int = -1
var LastHudScore: int = -1
var LastHudCharKey: String = ""
var TrailBasis: Basis = Basis.IDENTITY
var TrailBasisInit: bool = false
var TrailWasActive: bool = false
var LastBounceTrick: int = -1
var PrevCamYaw: float = 0.0
var PrevCamPitch: float = 0.0
var CamBlurInit: bool = false
var MotionBlurDir: Vector2 = Vector2.ZERO
var MotionBlurRadial: float = 0.5
var IdleTotalTime: float = 0.0
var IdleWaitTimer: float = 0.0
var IdleLastVar: int = -1
var IdleSleeping: bool = false
var CamShakeTrauma: float = 0.0
var CamShakeTime: float = 0.0
var CamShakeDecay: float = 3.2
var BoostShakeBlend: float = 0.0
var BoostShakeTime: float = 0.0
var BoostMusicBlend: float = 0.0
var HitstopTimer: float = 0.0
var BoostHitSlowmoActive: bool = false
var BoostHitSlowmoElapsed: float = -1.0
var BoostHitCurScale: float = 0.16
var BoostHitCurHoldSec: float = 0.075
var BoostHitComboCount: int = 0
var BoostHitComboTimer: float = 0.0
var BoostHitFovKick: float = 0.0

func Lerpf(X: float, Y: float, Z: float) -> float:
	return X + (Y - X) * Z

func Findhud() -> void:
	if Hud != null and is_instance_valid(Hud) and Hud.is_inside_tree():
		return
	if Hud == null or not is_instance_valid(Hud):
		Hud = get_tree().get_first_node_in_group("HUD")
		if Hud == null and get_tree().current_scene:
			Hud = get_tree().current_scene.find_child("Holder", true, false)
		if Hud == null and get_tree().root:
			Hud = get_tree().root.find_child("Holder", true, false)
	if Hud != null and is_instance_valid(Hud):
		var HudCanvas = Hud
		while HudCanvas != null and not (HudCanvas is CanvasLayer):
			HudCanvas = HudCanvas.get_parent()
		if HudCanvas != null and HudCanvas.has_node("Reticle"):
			ReticleHud = HudCanvas.get_node("Reticle")

func Cacheeffectmaterials() -> void:
	BallMatPairs.clear()
	TintedBallCache.clear()
	TintedKickCache.clear()
	BoostMatPairs.clear()
	TintedBoostCache.clear()
	for BallRoot in [MeshJumpball, MeshSpindash]:
		if BallRoot == null:
			continue
		for LocalNode in BallRoot.find_children("*", "MeshInstance3D", true, false):
			var Mi := LocalNode as MeshInstance3D
			BallMatPairs.append({
				"mesh": Mi,
				"orig_std": Mi.material_override,
				"orig_ov": Mi.material_overlay,
			})
	if MeshBoost != null:
		for LocalNode in MeshBoost.find_children("*", "MeshInstance3D", true, false):
			var Mi := LocalNode as MeshInstance3D
			var OrigSurfs: Array = []
			for S in range(Mi.get_surface_override_material_count()):
				OrigSurfs.append(Mi.get_surface_override_material(S))
			BoostMatPairs.append({
				"mesh": Mi,
				"orig_override": Mi.material_override,
				"orig_overlay": Mi.material_overlay,
				"orig_surfs": OrigSurfs,
			})
	if Airkick != null:
		OrigKickMat = Airkick.get_surface_override_material(0)


func Tintboostmaterial(Orig: Material, Col: Color) -> Material:
	if Orig is StandardMaterial3D:
		var Std := Orig as StandardMaterial3D
		var M := Std.duplicate() as StandardMaterial3D
		M.albedo_color = Color(Col.r, Col.g, Col.b, Std.albedo_color.a)
		if Std.emission_enabled:
			M.emission = Col
		return M
	if Orig is ShaderMaterial:
		var Sm := Orig as ShaderMaterial
		if Sm.shader != null:
			var HasFresnel := false
			var HasColor := false
			for U in Sm.shader.get_shader_uniform_list():
				var Uname: String = str(U.get("name", ""))
				if Uname == "fresnel_color":
					HasFresnel = true
				elif Uname == "color":
					HasColor = true
			if HasFresnel or HasColor:
				var D := Sm.duplicate() as ShaderMaterial
				if HasFresnel:
					D.set_shader_parameter("fresnel_color", Col)
				if HasColor:
					D.set_shader_parameter("color", Col)
				return D
	return null


func Applyeffecttint(Tint) -> void:
	if Tint == null:
		for Entry in BallMatPairs:
			var Mi: MeshInstance3D = Entry["mesh"]
			if is_instance_valid(Mi):
				Mi.material_override = Entry["orig_std"]
				Mi.material_overlay = Entry["orig_ov"]
		for Entry in BoostMatPairs:
			var Mi: MeshInstance3D = Entry["mesh"]
			if is_instance_valid(Mi):
				Mi.material_override = Entry["orig_override"]
				Mi.material_overlay = Entry["orig_overlay"]
				var Surfs: Array = Entry["orig_surfs"]
				for S in range(mini(Mi.get_surface_override_material_count(), Surfs.size())):
					Mi.set_surface_override_material(S, Surfs[S])
		if Airkick != null:
			Airkick.set_surface_override_material(0, OrigKickMat)
		if BoostLight != null and is_instance_valid(BoostLight):
			BoostLight.light_color = SONICBOOSTCOLOR
		return

	var Col: Color = Tint as Color
	if not TintedBallCache.has(Col):
		var List: Array = []
		for Entry in BallMatPairs:
			var TStd: Material = null
			if Entry["orig_std"] is StandardMaterial3D:
				var M := (Entry["orig_std"] as StandardMaterial3D).duplicate() as StandardMaterial3D
				M.albedo_color = Col.lerp(Color.WHITE, 0.25)
				M.emission_enabled = true
				M.emission = Col
				M.emission_energy_multiplier = 0.55
				TStd = M
			var TOv: Material = null
			if Entry["orig_ov"] is ShaderMaterial:
				var S := (Entry["orig_ov"] as ShaderMaterial).duplicate() as ShaderMaterial
				S.set_shader_parameter("fresnel_color", Col)
				TOv = S
			List.append({"std": TStd, "ov": TOv})
		TintedBallCache[Col] = List

	var Pairs: Array = TintedBallCache[Col]
	for Idx in range(mini(BallMatPairs.size(), Pairs.size())):
		var Mi: MeshInstance3D = BallMatPairs[Idx]["mesh"]
		if is_instance_valid(Mi):
			Mi.material_override = Pairs[Idx]["std"] if Pairs[Idx]["std"] != null else BallMatPairs[Idx]["orig_std"]
			Mi.material_overlay = Pairs[Idx]["ov"] if Pairs[Idx]["ov"] != null else BallMatPairs[Idx]["orig_ov"]

	if not TintedBoostCache.has(Col):
		var BoostList: Array = []
		for Entry in BoostMatPairs:
			var TSurfs: Array = []
			for SMat in Entry["orig_surfs"]:
				TSurfs.append(Tintboostmaterial(SMat, Col))
			BoostList.append({
				"override": Tintboostmaterial(Entry["orig_override"], Col),
				"overlay": Tintboostmaterial(Entry["orig_overlay"], Col),
				"surfs": TSurfs,
			})
		TintedBoostCache[Col] = BoostList

	var BoostMats: Array = TintedBoostCache[Col]
	for Idx in range(mini(BoostMatPairs.size(), BoostMats.size())):
		var Entry: Dictionary = BoostMatPairs[Idx]
		var Bm: Dictionary = BoostMats[Idx]
		var Mi: MeshInstance3D = Entry["mesh"]
		if is_instance_valid(Mi):
			Mi.material_override = Bm["override"] if Bm["override"] != null else Entry["orig_override"]
			Mi.material_overlay = Bm["overlay"] if Bm["overlay"] != null else Entry["orig_overlay"]
			var OrigSurfs: Array = Entry["orig_surfs"]
			var TSurfs: Array = Bm["surfs"]
			for S in range(mini(Mi.get_surface_override_material_count(), OrigSurfs.size())):
				var TS: Material = TSurfs[S] if S < TSurfs.size() else null
				Mi.set_surface_override_material(S, TS if TS != null else OrigSurfs[S])

	if Airkick != null:
		if not TintedKickCache.has(Col) and OrigKickMat is ShaderMaterial:
			var Gk := (OrigKickMat as ShaderMaterial).duplicate() as ShaderMaterial
			Gk.set_shader_parameter("color", Col)
			TintedKickCache[Col] = Gk
		Airkick.set_surface_override_material(0, TintedKickCache.get(Col, OrigKickMat))
	if BoostLight != null and is_instance_valid(BoostLight):
		BoostLight.light_color = Col


func Applyeffectmaterials(Golden: bool) -> void:
	if Golden:
		if CharacterId == "knuckles":
			Applyeffecttint(Color(1.0, 0.26, 0.46, 1.0))
		elif CharacterId == "tails":
			Applyeffecttint(Color(1.0, 0.92, 0.18, 1.0))
		else:
			Applyeffecttint(Color(1.0, 0.84, 0.2, 1.0))
	else:
		if CharacterId == "tails":
			Applyeffecttint(Color(1.0, 0.68, 0.12, 1.0))
		elif CharacterId == "knuckles":
			Applyeffecttint(Color(0.95, 0.20, 0.18, 1.0))
		else:
			Applyeffecttint(null)


func Hideallcharacterrigs() -> void:
	if TailsBallNode != null and is_instance_valid(TailsBallNode):
		TailsBallNode.visible = false
	if NormalRig != null and is_instance_valid(NormalRig):
		NormalRig.visible = false
		NormalRig.transform = RigBaseTransform
	if SuperRig != null and is_instance_valid(SuperRig):
		SuperRig.visible = false
		SuperRig.transform = RigBaseTransform
		var Vfx := SuperRig.find_child("SuperSonicVFX", true, false)
		if Vfx and "Enabled" in Vfx:
			Vfx.Enabled = false
	for Cid in CachedRigs.keys():
		var Entry: Dictionary = CachedRigs[Cid]
		var Rig: Node3D = Entry.get("rig", null) as Node3D
		if Rig != null and is_instance_valid(Rig):
			Clearsuperfresnelonrig(Rig)
			Rig.visible = false
			Rig.transform = RigBaseTransform
		var FxDict: Dictionary = Entry.get("fx", {})
		for Fn in FxDict.values():
			if Fn is Node3D and is_instance_valid(Fn):
				(Fn as Node3D).visible = false
	for Fn in SuperFxNodes.values():
		if Fn is Node3D and is_instance_valid(Fn):
			(Fn as Node3D).visible = false


func Ensuretailsballfx(TailsRig: Node3D) -> void:
	if TailsBallNode != null and is_instance_valid(TailsBallNode):
		return
	if Visual == null or TailsRig == null or not is_instance_valid(TailsRig):
		return
	TailsBallNode = Tailsballfx.Buildfromtailsrig(TailsRig)
	if TailsBallNode != null:
		Visual.add_child(TailsBallNode)


func Cachecustomrigfromscene(CharId: String, Ps: PackedScene, MakeVisible: bool) -> Dictionary:
	if Ps == null:
		return {}
	if CachedRigs.has(CharId):
		var Existing: Dictionary = CachedRigs[CharId]
		var ExRig: Node3D = Existing.get("rig", null) as Node3D
		if ExRig != null and is_instance_valid(ExRig):
			if CharId == "tails":
				Ensuretailsballfx(ExRig)
			return Existing
	var Inst := Ps.instantiate() as Node3D
	if Inst == null:
		return {}
	Inst.name = "CustomRig_" + CharId
	Inst.transform = RigBaseTransform
	Inst.visible = MakeVisible
	if Visual:
		Visual.add_child(Inst)
	var Sk := Inst.find_child("Skeleton3D", true, false) as Skeleton3D
	var Ap := Inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
	Animationmanager.Prebuildtree(self, Ap)
	if CharId == "tails":
		Ensuretailsballfx(Inst)
	var FxDict := Detachrigeffects(Inst, CharId)
	var Entry := {"rig": Inst, "bones": Sk, "AnimPlayer": Ap, "fx": FxDict}
	CachedRigs[CharId] = Entry
	return Entry


func Applycustomcharacterrig(CharId: String) -> bool:
	if not CUSTOMCHARSCENES.has(CharId):
		return false
	var Entry: Dictionary = {}
	if CachedRigs.has(CharId) and is_instance_valid(CachedRigs[CharId].get("rig", null)):
		Entry = CachedRigs[CharId]
	else:
		var Path: String = CUSTOMCHARSCENES[CharId]
		var Ps: PackedScene = Dseresourcepreloader.Preloadscene(Path)
		if Ps == null:
			Ps = ResourceLoader.load(Path, "", ResourceLoader.CACHE_MODE_REUSE) as PackedScene
		if Ps == null:
			push_warning("Could not load character scene: " + Path)
			return false
		Entry = Cachecustomrigfromscene(CharId, Ps, true)
		BgPreloadQueue.erase(CharId)
	if Entry.is_empty():
		return false
	Hideallcharacterrigs()
	var Inst: Node3D = Entry["rig"] as Node3D
	Inst.transform = RigBaseTransform
	Inst.visible = true
	if CharId == "tails":
		Ensuretailsballfx(Inst)
	CustomRig = Inst
	MeshNormal = Inst
	Bones = Entry["bones"] as Skeleton3D
	AnimPlayer = Entry["AnimPlayer"] as AnimationPlayer
	var TintCol: Color = Color(1.0, 0.68, 0.16, 1.0) if CharId == "tails" else Color(0.92, 0.16, 0.16, 1.0)
	if Inst.get("UseRigSettings") == true and "CharBallTrailColor" in Inst:
		TintCol = Inst.get("CharBallTrailColor")
	Applyeffecttint(TintCol)
	Applyrigsettings(Inst, Entry.get("fx", {}))
	remove_meta("_anim_cur_name")
	PrevAnimation = null
	ResetAnim = true
	return true

func Applyrigsettings(Rig: Node3D, FxDict: Dictionary = {}) -> void:
	if Rig == null or not is_instance_valid(Rig):
		return
	if Rig.get("UseRigSettings") != true:
		return
	if Rig.has_method("Apply"):
		Rig.Apply(self)
	if Rig.has_method("Physics"):
		P = Rig.Physics()
	if Rig.has_method("Visuals"):
		VisualParams = Rig.Visuals()
	Applyrigeffects(Rig, FxDict)

func Swapeffect(Key: String, BaseNode: Node3D, BaseTf: Transform3D, Scn: PackedScene, ScaleMult: Vector3, OffVec: Vector3) -> Node3D:
	for K in CustomEffectCache.keys():
		if K.ends_with("_" + Key):
			var OldN: Node3D = CustomEffectCache[K] as Node3D
			if OldN != null and is_instance_valid(OldN):
				OldN.visible = false
	var Target: Node3D = BaseNode
	if Scn != null and Visual != null:
		var Ckey: String = str(Scn.get_rid().get_id()) + "_" + Key
		var Inst: Node3D = CustomEffectCache.get(Ckey, null) as Node3D
		if Inst == null or not is_instance_valid(Inst):
			Inst = Scn.instantiate() as Node3D
			if Inst != null:
				Inst.name = "Custom_" + Key + "_" + str(Scn.get_rid().get_id())
				Visual.add_child(Inst)
				CustomEffectCache[Ckey] = Inst
		if Inst != null:
			if BaseNode != null and is_instance_valid(BaseNode):
				BaseNode.visible = false
			Target = Inst
	if Target != null and is_instance_valid(Target):
		var Sc := BaseTf.basis.get_scale() * ScaleMult
		var RotB := BaseTf.basis.orthonormalized()
		Target.transform = Transform3D(RotB * Basis.from_scale(Sc), BaseTf.origin + OffVec)
	return Target

func Detachrigeffects(Rig: Node3D, Tag: String) -> Dictionary:
	var Out := {}
	if Rig == null or Visual == null:
		return Out
	for Key in ["Jumpball", "Spindashball", "Boost", "AirKick", "TrailsNode3D"]:
		var N := Rig.get_node_or_null(Key) as Node3D
		if N == null:
			continue
		var RelTf: Transform3D = Rig.transform * N.transform
		Rig.remove_child(N)
		N.name = Tag + "_" + Key
		Visual.add_child(N)
		N.transform = RelTf
		if Key != "TrailsNode3D":
			N.visible = false
		Out[Key] = N
	return Out

func Applyrigeffects(Rig: Node3D, FxDict: Dictionary = {}) -> void:
	if Rig == null or not is_instance_valid(Rig):
		return
	var JNode: Node3D = FxDict.get("Jumpball", Rig.get_node_or_null("Jumpball")) as Node3D
	var SNode: Node3D = FxDict.get("Spindashball", Rig.get_node_or_null("Spindashball")) as Node3D
	var BNode: Node3D = FxDict.get("Boost", Rig.get_node_or_null("Boost")) as Node3D
	var KNode: MeshInstance3D = FxDict.get("AirKick", Rig.get_node_or_null("AirKick")) as MeshInstance3D
	var TNode: Node3D = FxDict.get("TrailsNode3D", Rig.get_node_or_null("TrailsNode3D")) as Node3D
	if JNode != null and Rig.get("JumpballScene") == null:
		if BaseJumpball != null and is_instance_valid(BaseJumpball):
			BaseJumpball.visible = false
		MeshJumpball = JNode
		MeshJumpball.visible = false
	else:
		MeshJumpball = Swapeffect("Jumpball", BaseJumpball, BaseJumpballTf, Rig.get("JumpballScene"), Rig.get("JumpballScale"), Rig.get("JumpballOffset"))
	if SNode != null and Rig.get("SpindashScene") == null:
		if BaseSpindash != null and is_instance_valid(BaseSpindash):
			BaseSpindash.visible = false
		MeshSpindash = SNode
		MeshSpindash.visible = false
	else:
		MeshSpindash = Swapeffect("Spindash", BaseSpindash, BaseSpindashTf, Rig.get("SpindashScene"), Rig.get("SpindashScale"), Rig.get("SpindashOffset"))
	MeshSpindashPivot = MeshSpindash.find_child("SpinPivot", true, false) as Node3D if MeshSpindash != null else null
	if BNode != null and Rig.get("BoostScene") == null:
		if BaseBoost != null and is_instance_valid(BaseBoost):
			BaseBoost.visible = false
		MeshBoost = BNode
		MeshBoost.visible = false
	else:
		MeshBoost = Swapeffect("Boost", BaseBoost, BaseBoostTf, Rig.get("BoostScene"), Rig.get("BoostScale"), Rig.get("BoostOffset"))
	if MeshBoost != null:
		BoostBaseScale = MeshBoost.scale
		BoostBaseBasis = MeshBoost.transform.basis.orthonormalized()
		var Bl := MeshBoost.find_child("BoostLight", true, false) as OmniLight3D
		BoostLight = Bl if Bl != null else BaseBoostLight
		if BoostLight != null and is_instance_valid(BoostLight):
			var Lc = Rig.get("BoostLightColor")
			if Lc is Color:
				BoostLight.light_color = Lc
			ActiveBoostLightEnergy = float(Rig.get("BoostLightEnergy"))
	if KNode != null and Rig.get("AirKickScene") == null:
		if BaseAirkick != null and is_instance_valid(BaseAirkick):
			BaseAirkick.visible = false
		Airkick = KNode
		Airkick.visible = false
	else:
		var NewKick := Swapeffect("AirKick", BaseAirkick, BaseAirkickTf, Rig.get("AirKickScene"), Rig.get("AirKickScale"), Rig.get("AirKickOffset"))
		if NewKick is MeshInstance3D:
			Airkick = NewKick as MeshInstance3D
	if TNode != null and TNode.get_child_count() > 0:
		TrailsNode = TNode
		TrailMarkers = TrailsNode.get_children()
		if RibbonTrail != null and RibbonTrail.has_method("Setupmarkers"):
			RibbonTrail.Setupmarkers(TrailMarkers.size())

func Tinteffectnode(RootNode: Node, Col: Color) -> void:
	if RootNode == null or not is_instance_valid(RootNode):
		return
	var Stack: Array = [RootNode]
	while Stack.size() > 0:
		var N = Stack.pop_back()
		if N is MeshInstance3D:
			var Mi := N as MeshInstance3D
			if Mi.material_override is StandardMaterial3D:
				var M := (Mi.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
				M.albedo_color = Col.lerp(Color.WHITE, 0.25)
				M.emission_enabled = true
				M.emission = Col
				M.emission_energy_multiplier = 0.55
				Mi.material_override = M
			if Mi.material_overlay is ShaderMaterial:
				var Tm := Tintboostmaterial(Mi.material_overlay, Col)
				if Tm != null:
					Mi.material_overlay = Tm
			for S in range(Mi.get_surface_override_material_count()):
				var Sm := Mi.get_surface_override_material(S)
				if Sm != null:
					var Ts := Tintboostmaterial(Sm, Col)
					if Ts != null:
						Mi.set_surface_override_material(S, Ts)
		for Ch in N.get_children():
			Stack.push_back(Ch)

func Restoreeffects() -> void:
	for K in CustomEffectCache.keys():
		var N: Node3D = CustomEffectCache[K] as Node3D
		if N != null and is_instance_valid(N):
			N.visible = false
	for K in SuperFxNodes.keys():
		if K == "TrailsNode3D":
			continue
		var Sn: Node3D = SuperFxNodes[K] as Node3D
		if Sn != null and is_instance_valid(Sn):
			Sn.visible = false
			if K == "Boost":
				var Sbl := Sn.find_child("BoostLight", true, false) as OmniLight3D
				if Sbl != null:
					Sbl.visible = false
	for Cid in CachedRigs.keys():
		var FxDict: Dictionary = CachedRigs[Cid].get("fx", {})
		for K in FxDict.keys():
			if K == "TrailsNode3D":
				continue
			var Fn: Node3D = FxDict[K] as Node3D
			if Fn != null and is_instance_valid(Fn):
				Fn.visible = false
	for OldN in [MeshJumpball, MeshSpindash, MeshBoost, Airkick]:
		if OldN != null and is_instance_valid(OldN):
			OldN.visible = false
	if BoostLight != null and is_instance_valid(BoostLight):
		BoostLight.visible = false
	MeshJumpball = BaseJumpball
	MeshSpindash = BaseSpindash
	MeshSpindashPivot = BaseSpindashPivot
	MeshBoost = BaseBoost
	BoostLight = BaseBoostLight
	Airkick = BaseAirkick
	if MeshJumpball != null:
		MeshJumpball.transform = BaseJumpballTf
	if MeshSpindash != null:
		MeshSpindash.transform = BaseSpindashTf
	if MeshBoost != null:
		MeshBoost.transform = BaseBoostTf
		BoostBaseScale = MeshBoost.scale
		BoostBaseBasis = MeshBoost.transform.basis.orthonormalized()
	if Airkick != null:
		Airkick.transform = BaseAirkickTf
	if BaseTrailsNode != null and is_instance_valid(BaseTrailsNode):
		TrailsNode = BaseTrailsNode
		TrailMarkers = TrailsNode.get_children()
		if RibbonTrail != null and RibbonTrail.has_method("Setupmarkers"):
			RibbonTrail.Setupmarkers(TrailMarkers.size())
	ActiveBoostLightEnergy = 3.0

func Restoresettings() -> void:
	if not BaseSettings.is_empty():
		var RigScript = load("res://scripts/player/Rig.gd")
		if RigScript != null:
			for Key in BaseSettings.keys():
				if Key in self:
					set(Key, BaseSettings[Key])
	Restoreeffects()


func Startbgrigpreload() -> void:
	# Skip eager main-thread preload of unused character rigs to eliminate startup hitches;
	# rigs still load on demand in Morph() and Ensuresuperrig().
	BgPreloadQueue.clear()
	BgPreloadCooldown = 0
	return


func Stepbgrigpreload() -> void:
	if PreviewMode:
		return
	if BgWarmupFrames > 0:
		BgWarmupFrames -= 1
		if BgWarmupFrames <= 0:
			var WRig: Node3D = BgWarmupEntry.get("rig", null) as Node3D
			var WCid: String = str(BgWarmupEntry.get("cid", ""))
			if WRig != null and is_instance_valid(WRig):
				WRig.transform = RigBaseTransform
				var ShouldShow: bool = (CharacterId == WCid) or (WCid == "super_sonic" and IsSuperSonic)
				WRig.visible = ShouldShow
			BgWarmupEntry.clear()
		return
	if BgPreloadQueue.is_empty():
		return
	if BgPreloadCooldown > 0:
		BgPreloadCooldown -= 1
		return
	var Cid: String = BgPreloadQueue.pop_front()
	BgPreloadCooldown = 8
	if Cid == "super_sonic":
		if Ensuresuperrig() and DisplayServer.get_name() != "headless" and SuperRig != null and not IsSuperSonic:
			SuperRig.scale = Vector3(0.0005, 0.0005, 0.0005)
			SuperRig.visible = true
			BgWarmupEntry = {"cid": "super_sonic", "rig": SuperRig}
			BgWarmupFrames = 2
		return
	if not CUSTOMCHARSCENES.has(Cid) or CachedRigs.has(Cid):
		return
	var Path: String = CUSTOMCHARSCENES[Cid]
	var Ps: PackedScene = Dseresourcepreloader.Preloadscene(Path)
	if Ps == null:
		Ps = ResourceLoader.load(Path, "", ResourceLoader.CACHE_MODE_REUSE) as PackedScene
	if Ps == null:
		return
	var Entry := Cachecustomrigfromscene(Cid, Ps, false)
	if DisplayServer.get_name() != "headless" and not Entry.is_empty():
		var Rig: Node3D = Entry["rig"] as Node3D
		if Rig != null and is_instance_valid(Rig) and CharacterId != Cid:
			Rig.scale = Vector3(0.0005, 0.0005, 0.0005)
			Rig.visible = true
			BgWarmupEntry = {"cid": Cid, "rig": Rig}
			BgWarmupFrames = 2


func Ensuresuperrig() -> bool:
	if SuperRig != null and is_instance_valid(SuperRig):
		return true
	if SUPERSONICSCENE == null:
		push_warning("Could not load res://scenes/player/Super.tscn")
		return false
	var Inst := SUPERSONICSCENE.instantiate() as Node3D
	if Inst == null:
		return false
	Inst.name = "SuperRig"
	Inst.transform = RigBaseTransform
	Inst.visible = false
	if Visual:
		Visual.add_child(Inst)
	SuperRig = Inst
	SuperBones = Inst.find_child("Skeleton3D", true, false) as Skeleton3D
	SuperAnimPlayer = Inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var Vfx := Inst.find_child("SuperSonicVFX", true, false)
	if Vfx and "Enabled" in Vfx:
		Vfx.Enabled = false
	SuperFxNodes = Detachrigeffects(Inst, "super")
	Animationmanager.Prebuildtree(self, SuperAnimPlayer)
	return true


const SUPER_AURA_SHELL_SHADER: Shader = preload("res://assets/shaders/Supersonicaurashell.gdshader")
var SuperFresnelMats: Dictionary = {}

func Applysuperfresnel(Active: bool) -> void:
	if MeshNormal == null or not is_instance_valid(MeshNormal):
		return
	var Stack: Array = [MeshNormal]
	var Mat: ShaderMaterial = null
	if Active:
		var TintKey: String = CharacterId
		if not SuperFresnelMats.has(TintKey):
			var Sm := ShaderMaterial.new()
			Sm.shader = SUPER_AURA_SHELL_SHADER
			if CharacterId == "knuckles":
				# Pinkish-red Fresnel for Super Knuckles
				Sm.set_shader_parameter("core_color", Color(1.0, 0.16, 0.34, 1.0))
				Sm.set_shader_parameter("rim_color", Color(1.0, 0.45, 0.62, 1.0))
				Sm.set_shader_parameter("lightning_color", Color(1.0, 0.78, 0.85, 1.0))
				Sm.set_shader_parameter("aura_intensity", 1.15)
				Sm.set_shader_parameter("fresnel_power", 2.0)
				Sm.set_shader_parameter("electric_strength", 0.9)
			else:
				# Yellow Fresnel for Super Tails
				Sm.set_shader_parameter("core_color", Color(1.0, 0.85, 0.12, 1.0))
				Sm.set_shader_parameter("rim_color", Color(1.0, 0.98, 0.58, 1.0))
				Sm.set_shader_parameter("lightning_color", Color(1.0, 1.0, 0.82, 1.0))
				Sm.set_shader_parameter("aura_intensity", 1.15)
				Sm.set_shader_parameter("fresnel_power", 2.0)
				Sm.set_shader_parameter("electric_strength", 0.9)
			SuperFresnelMats[TintKey] = Sm
		Mat = SuperFresnelMats[TintKey] as ShaderMaterial
	while Stack.size() > 0:
		var NodeCur = Stack.pop_back()
		if NodeCur is MeshInstance3D:
			(NodeCur as MeshInstance3D).material_overlay = Mat
		for Child in NodeCur.get_children():
			Stack.push_back(Child)

func Clearsuperfresnelonrig(Rig: Node3D) -> void:
	if Rig == null or not is_instance_valid(Rig):
		return
	var Stack: Array = [Rig]
	while Stack.size() > 0:
		var NodeCur = Stack.pop_back()
		if NodeCur is MeshInstance3D:
			(NodeCur as MeshInstance3D).material_overlay = null
		for Child in NodeCur.get_children():
			Stack.push_back(Child)

func Setsupersonicform(Active: bool) -> void:
	if CharacterId != "sonic" and CharacterId != "super_sonic":
		IsSuperSonic = Active
		Applysuperfresnel(Active)
		Applyeffectmaterials(Active)
		if Active:
			FlyTimer = 480.0
		else:
			if SuperFlySfxActive:
				Soundmanager.Stopsfx(self, "SuperFly")
				SuperFlySfxActive = false
			if State == Constants.State.SuperFly:
				Cancelboost(false)
				State = Constants.State.Airborne
				AnimName = "Fall"
		if RibbonTrail != null and P.has("ball_trail_color"):
			var TrailCol: Color = (Color(1.0, 0.28, 0.46, 1.0) if CharacterId == "knuckles" else Color(1.0, 0.9, 0.18, 1.0)) if Active else P["ball_trail_color"]
			RibbonTrail.Setupcolor(TrailCol)
		return

	if Active and not Ensuresuperrig():
		return

	IsSuperSonic = Active
	if NormalRig != null and is_instance_valid(NormalRig):
		NormalRig.visible = not Active
	if SuperRig != null and is_instance_valid(SuperRig):
		SuperRig.visible = Active
		var Vfx := SuperRig.find_child("SuperSonicVFX", true, false)
		if Vfx and "Enabled" in Vfx:
			Vfx.Enabled = Active

	if Active:
		MeshNormal = SuperRig
		Bones = SuperBones
		AnimPlayer = SuperAnimPlayer
		if not SuperPhysics.is_empty():
			P = SuperPhysics.duplicate(true)
		Applyrigsettings(SuperRig, SuperFxNodes)
	else:
		if SuperFlySfxActive:
			Soundmanager.Stopsfx(self, "SuperFly")
			SuperFlySfxActive = false
		if CharacterId == "super_sonic":
			CharacterId = "sonic"
			if Gm != null:
				Gm.Selectchar("sonic")
		MeshNormal = NormalRig
		Bones = NormalBones
		AnimPlayer = NormalAnimPlayer
		Restoresettings()
		if not NormalPhysics.is_empty():
			P = NormalPhysics.duplicate(true)
		if State == Constants.State.SuperFly:
			Cancelboost(false)
			State = Constants.State.Airborne
			AnimName = "Fall"

	Applyeffectmaterials(Active)
	if RibbonTrail != null and P.has("ball_trail_color"):
		RibbonTrail.Setupcolor(P["ball_trail_color"])

	remove_meta("_anim_cur_name")
	PrevAnimation = null
	ResetAnim = true


func Morph(NewCharId: String) -> void:
	if not (NewCharId in ["sonic", "super_sonic", "tails", "knuckles"]):
		NewCharId = "sonic"
	Stopabilitysfx()
	IsTransformingSuper = false
	if SuperSystem != null:
		SuperSystem.Stopcam(self, false)
		if SuperSystem.Fx != null and is_instance_valid(SuperSystem.Fx) and SuperSystem.Fx.has_method("Hideemeralds"):
			SuperSystem.Fx.Hideemeralds()
	if State in [Constants.State.Fly, Constants.State.Glide, Constants.State.WallClimb, Constants.State.Transform, Constants.State.Homing, Constants.State.SuperFly, Constants.State.Drift]:
		DriftDir = 0.0
		Playerdrift.Resetdrifttracking(self)
		DriftEndAnimActive = false
		DriftEndAnimTimer = 0.0
		Playermovement.Aligntogravity(self)
		State = Constants.State.Idle if Flag.grounded else Constants.State.Airborne
		AnimName = "Idle" if Flag.grounded else "Fall"
		if Flag.grounded:
			Spd = Vector3.ZERO
			Gspd = Vector3.ZERO
	HomingObj = null
	PrevHomingObj = null
	FlyTimer = 480.0
	Uncurl()

	if BgWarmupFrames > 0:
		BgWarmupFrames = 0
		var WRig: Node3D = BgWarmupEntry.get("rig", null) as Node3D
		if WRig != null and is_instance_valid(WRig):
			WRig.transform = RigBaseTransform
			WRig.visible = false
		BgWarmupEntry.clear()

	var OldTree = get_meta("_locomotion_tree") if has_meta("_locomotion_tree") else null
	if OldTree is AnimationTree and is_instance_valid(OldTree):
		OldTree.active = false
	if has_meta("_locomotion_tree"):
		remove_meta("_locomotion_tree")
	for MetaK in ["_anim_cur_name", "_anim_slot_idx", "_anim_clip_pos", "_anim_clip_len", "_anim_clip_loop", "_anim_clip_spd", "_loco_stage_idx", "_loco_blend_pos", "_loco_speed_scale", "_climb_blend", "_climb_move_blend", "_climb_anim_spd", "_climb_look_vec", "_climb_look_smooth"]:
		remove_meta(MetaK)

	Hideallcharacterrigs()
	if not (NewCharId in ["tails", "knuckles"]):
		CustomRig = null

	CharacterId = NewCharId
	if Gm != null:
		Gm.Selectchar(CharacterId)

	var LocalCharInfo = Charinfo.Createinstance(CharacterId)
	if CharacterId == "super_sonic":
		P = SuperPhysics.duplicate(true) if not SuperPhysics.is_empty() else LocalCharInfo.Physics.duplicate(true)
	elif CharacterId == "sonic":
		P = NormalPhysics.duplicate(true) if not NormalPhysics.is_empty() else LocalCharInfo.Physics.duplicate(true)
	else:
		P = LocalCharInfo.Physics.duplicate(true)
	VisualParams = LocalCharInfo.VisualParams
	if CharacterId == "sonic":
		VisualParams["hrp_size_y"] = CharHrpSizeY
		VisualParams["hip_height"] = CharHipHeight

	if SuperSystem == null:
		var SuperSysCls = load("res://scripts/player/Super.gd")
		if SuperSysCls:
			SuperSystem = SuperSysCls.new(self)
			SuperSystem.Prewarmfx(self)
	if CharacterId == "sonic" or CharacterId == "super_sonic":
		Ensuresuperrig()
		if CharacterId == "super_sonic":
			Rings = maxi(Rings, SuperSelectStartingRings)
			Findhud()
			if Hud:
				Hud.Ringchange(Rings)
			Setsupersonicform(true)
		else:
			Setsupersonicform(false)
	else:
		IsSuperSonic = false
		Applycustomcharacterrig(CharacterId)
		Setsupersonicform(false)

	if RibbonTrail != null and P.has("ball_trail_color"):
		RibbonTrail.Setupcolor(P["ball_trail_color"])

	if AnimName == null or str(AnimName) == "":
		AnimName = "Idle" if Flag.grounded else "Fall"
	PrevAnimation = null
	ResetAnim = true
	Animationmanager.Animate(self)
	var CurTree = get_meta("_locomotion_tree", null)
	if CurTree is AnimationTree and is_instance_valid(CurTree):
		CurTree.advance(0.0)
	Syncboosthudvisibility()


func Charmoves(TargetId: String = "") -> Characterabilities:
	var Id: String = TargetId if TargetId != "" else ("super_sonic" if (IsSuperSonic and CharacterId == "sonic") else CharacterId)
	if TargetId == "" and MeshNormal != null and is_instance_valid(MeshNormal) and MeshNormal.get("UseRigSettings") == true:
		var RigAb := MeshNormal.get("Abilities") as Characterabilities
		if RigAb != null:
			return RigAb
	var Res: Characterabilities = null
	match Id:
		"sonic":
			Res = SonicAbilities
		"tails":
			Res = TailsAbilities
		"knuckles":
			Res = KnucklesAbilities
		"super_sonic":
			Res = SuperAbilities
		_:
			if CustomCharacterAbilities.has(Id):
				Res = CustomCharacterAbilities[Id]
	if Res == null:
		if not RuntimeAbilitiesCache.has(Id):
			RuntimeAbilitiesCache[Id] = Charinfo.Getabilities(Id)
		Res = RuntimeAbilitiesCache[Id]
		match Id:
			"sonic":
				SonicAbilities = Res
			"tails":
				TailsAbilities = Res
			"knuckles":
				KnucklesAbilities = Res
			"super_sonic":
				SuperAbilities = Res
			_:
				CustomCharacterAbilities[Id] = Res
	return Res


func Moveset() -> Characterabilities:
	return Charmoves("super_sonic" if (IsSuperSonic and CharacterId == "sonic") else CharacterId)


func Capable(AbilityName: StringName) -> bool:
	if AbilityName == &"CanAirKick" and not AllowAirKick:
		return false
	var Ab: Characterabilities = Moveset()
	return Ab.Isenabled(AbilityName) if Ab != null else true


func Toggleability(AbilityName: StringName, Enabled: bool, TargetId: String = "") -> void:
	var Ab: Characterabilities = Charmoves(TargetId)
	if Ab == null:
		return
	Ab.Setenabled(AbilityName, Enabled)
	if AbilityName == &"CanBoost" and not Enabled and IsBoosting:
		Cancelboost(false)
	Syncboosthudvisibility()


func Resetabilities(TargetId: String = "") -> void:
	var Id: String = TargetId if TargetId != "" else ("super_sonic" if (IsSuperSonic and CharacterId == "sonic") else CharacterId)
	var Ab: Characterabilities = Charmoves(Id)
	if Ab != null:
		Ab.Copyfrom(Charinfo.Getabilities(Id))
	Syncboosthudvisibility()


func Syncboosthudvisibility() -> void:
	Findhud()
	if Hud != null:
		var ShowBoost: bool = (not HideBoostHudWhenDisabled) or (Capable(&"CanBoost") and Capable(&"ShowBoostHud"))
		Hud.Setboostvisible(ShowBoost)


func _ready() -> void:
	NormalRig = MeshNormal
	NormalBones = Bones
	NormalAnimPlayer = AnimPlayer
	if MeshNormal:
		RigBaseTransform = MeshNormal.transform
	BaseJumpball = MeshJumpball
	BaseSpindash = MeshSpindash
	BaseSpindashPivot = MeshSpindashPivot
	BaseBoost = MeshBoost
	BaseBoostLight = BoostLight
	BaseAirkick = Airkick
	BaseTrailsNode = TrailsNode
	if BaseJumpball != null:
		BaseJumpballTf = BaseJumpball.transform
	if BaseSpindash != null:
		BaseSpindashTf = BaseSpindash.transform
	if BaseBoost != null:
		BaseBoostTf = BaseBoost.transform
	if BaseAirkick != null:
		BaseAirkickTf = BaseAirkick.transform
	Cacheeffectmaterials()
	if not PreviewMode:
		Gm = get_node_or_null("/root/GameManager")
		if Gm != null and "SelectedCharacterId" in Gm and str(Gm.SelectedCharacterId) != "":
			CharacterId = str(Gm.SelectedCharacterId)
	if PreviewMode:
		if CharacterId == "super_sonic":
			Setsupersonicform(true)
		elif CharacterId == "tails" or CharacterId == "knuckles":
			Applycustomcharacterrig(CharacterId)
		set_physics_process(false)
		set_process(false)
		if CameraPivot:
			CameraPivot.queue_free()
		var PrevAp = AnimPlayer if AnimPlayer != null else find_child("AnimationPlayer", true, false)
		if PrevAp:
			PrevAp.play("Idle")
			PrevAp.advance(0.0)
		return

	Dseresourcepreloader.Preloadall()
	Gm = get_node_or_null("/root/GameManager")
	SpilledRingScene = Dseresourcepreloader.Preloadscene("res://scenes/objects/Spilled.tscn")
	Findhud()

	if CurrentDeviceType == DeviceType.Phone or CurrentDeviceType == DeviceType.Tablet:
		var MobileHudPath := "res://scenes/hud/Mobile.tscn"
		if ResourceLoader.exists(MobileHudPath):
			var MobileHudScene = load(MobileHudPath)
			if MobileHudScene:
				add_child(MobileHudScene.instantiate())

	process_priority = 100
	add_to_group("Player")
	NormalPhysics = Charinfo.Getphysics("sonic")
	NormalPhysics["ball_trail_color"] = CharBallTrailColor
	NormalPhysics["scale"] = CharScale
	NormalPhysics["jump2_timer"] = CharJump2Timer
	NormalPhysics["pos_error"] = CharPosError
	NormalPhysics["lim_h_spd"] = CharLimHSpd
	NormalPhysics["lim_v_spd"] = CharLimVSpd
	NormalPhysics["max_x_spd"] = CharMaxXSpd
	NormalPhysics["max_psh_spd"] = CharMaxPshSpd
	NormalPhysics["jmp_y_spd"] = CharJmpYSpd
	NormalPhysics["nocon_spd"] = CharNoconSpd
	NormalPhysics["slide_speed"] = CharSlideSpeed
	NormalPhysics["jog_speed"] = CharJogSpeed
	NormalPhysics["run_speed"] = CharRunSpeed
	NormalPhysics["rush_speed"] = CharRushSpeed
	NormalPhysics["crash_speed"] = CharCrashSpeed
	NormalPhysics["dash_speed"] = CharDashSpeed
	NormalPhysics["jmp_addit"] = CharJmpAddit
	NormalPhysics["run_accel"] = CharRunAccel
	NormalPhysics["air_accel"] = CharAirAccel
	NormalPhysics["slow_down"] = CharSlowDown
	NormalPhysics["run_break"] = CharRunBreak
	NormalPhysics["air_break"] = CharAirBreak
	NormalPhysics["air_resist_air"] = CharAirResistAir
	NormalPhysics["air_resist"] = CharAirResist
	NormalPhysics["air_resist_y"] = CharAirResistY
	NormalPhysics["air_resist_z"] = CharAirResistZ
	NormalPhysics["grd_frict"] = CharGrdFrict
	NormalPhysics["grd_frict_z"] = CharGrdFrictZ
	NormalPhysics["lim_frict"] = CharLimFrict
	NormalPhysics["rat_bound"] = CharRatBound
	NormalPhysics["rad"] = CharRad
	NormalPhysics["height"] = CharHeight
	NormalPhysics["weight"] = CharWeight
	NormalPhysics["eyes_height"] = CharEyesHeight
	NormalPhysics["center_height"] = CharCenterHeight
	if BaseSettings.is_empty():
		var RigCls = load("res://scripts/player/Rig.gd")
		if RigCls != null:
			for Key in RigCls.SYNCKEYS:
				if Key in self:
					BaseSettings[Key] = get(Key)
			BaseSettings["AnimSpeeds"] = AnimSpeeds
	SuperPhysics = Charinfo.Getphysics("super_sonic")

	var LocalCharInfo = Charinfo.Createinstance(CharacterId)
	if CharacterId == "super_sonic":
		P = SuperPhysics.duplicate(true)
	elif CharacterId == "sonic":
		P = NormalPhysics.duplicate(true)
	else:
		P = LocalCharInfo.Physics.duplicate(true)
	VisualParams = LocalCharInfo.VisualParams
	if CharacterId == "sonic":
		VisualParams["hrp_size_y"] = CharHrpSizeY
		VisualParams["hip_height"] = CharHipHeight
	Pos = global_position
	PrevPos = Pos
	RenderPos = Pos
	Ang = Anglefromrbx(global_basis)
	VisAng = Angletorbx(Ang)
	RespawnPos = Pos
	RespawnAng = Ang

	if Gm != null and Gm.has_method("Hascheckpointfor"):
		var CurScene := get_tree().current_scene
		var ScenePath := CurScene.scene_file_path if CurScene != null else ""
		if Gm.Hascheckpointfor(ScenePath):
			global_position = Gm.CheckpointPos
			Pos = Gm.CheckpointPos
			PrevPos = Pos
			RenderPos = Pos
			Ang = Anglefromrbx(Gm.CheckpointBasis)
			VisAng = Angletorbx(Ang)
			RespawnPos = Pos
			RespawnAng = Ang
			GameTime = Gm.CheckpointTime
			if Hud != null and Hud.has_method("Timechange"):
				Hud.Timechange(GameTime)

	Inputmanager.Initialize(self)
	Soundmanager.Loadsounds(self)

	var MusicManagerClass = load("res://scripts/player/Music.gd")
	if MusicManagerClass:
		MusicManager = MusicManagerClass.new(self)

	var PowerupManagerClass = load("res://scripts/player/Powerups.gd")
	if PowerupManagerClass:
		PowerupManager = PowerupManagerClass.new(Visual)

	Setupcamerarig()

	var TrailClass = load("res://scripts/player/Trail.gd")
	if TrailClass and TrailsNode:
		RibbonTrail = TrailClass.new()
		add_child(RibbonTrail)
		if P.has("ball_trail_color"):
			RibbonTrail.Setupcolor(P.ball_trail_color)

		TrailMarkers = TrailsNode.get_children()
		RibbonTrail.Setupmarkers(TrailMarkers.size())

	if DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	Resolvelevelrefs()

	if CameraNode and not CameraNode.has_node("AudioListener3D"):
		var Listener = AudioListener3D.new()
		Listener.name = "AudioListener3D"
		CameraNode.add_child(Listener)
		Listener.make_current()

	WaterPointQuery = PhysicsPointQueryParameters3D.new()
	WaterPointQuery.collision_mask = 8
	WaterPointQuery.collide_with_areas = true
	WaterPointQuery.collide_with_bodies = false

	RailGrindSparks = get_node_or_null("Visual/RailGrindSparks") as CPUParticles3D
	RailGrindGlow = get_node_or_null("Visual/RailGrindGlow") as Node3D
	Setupinteractionhitbox()
	Setupmotionblur()
	Setupunderwateroverlay()
	Setupscreenfade()
	if not PreviewMode:
		PrivPauseMenu = Pausemenu.new()
		add_child(PrivPauseMenu)
	if CharacterId == "sonic" or CharacterId == "super_sonic":
		var SuperSysCls = load("res://scripts/player/Super.gd")
		if SuperSysCls:
			SuperSystem = SuperSysCls.new(self)
			SuperSystem.Prewarmfx(self)
		Ensuresuperrig()
		if CharacterId == "super_sonic":
			Rings = maxi(Rings, SuperSelectStartingRings)
			Setsupersonicform(true)
	elif CharacterId == "tails" or CharacterId == "knuckles":
		Applycustomcharacterrig(CharacterId)
	Startbgrigpreload()
	if MeshBoost:
		BoostBaseScale = MeshBoost.scale
		BoostBaseBasis = MeshBoost.transform.basis.orthonormalized()
		MeshBoost.visible = false
	if BoostLight:
		BoostLight.visible = false
	Beginshaderwarmup()

func Sceneroot() -> Node:
	var SceneTreeRef := get_tree()
	if SceneTreeRef == null:
		return null
	if SceneTreeRef.current_scene != null and is_instance_valid(SceneTreeRef.current_scene):
		return SceneTreeRef.current_scene
	var PNode: Node = get_parent()
	while PNode != null and PNode.get_parent() != SceneTreeRef.root:
		PNode = PNode.get_parent()
	if PNode != null:
		return PNode
	return get_parent()

func Resolvelevelrefs() -> void:
	var SceneRoot := Sceneroot()
	if SceneRoot == null:
		return
	var LevelNode := SceneRoot.get_node_or_null("Level")
	if LevelNode:
		LevelTerrain = LevelNode.get_node_or_null("Terrain")
		var CollisionNode := LevelNode.get_node_or_null("Map/Collision")
		if CollisionNode:
			CollisionReference = CollisionNode
	var WaterNode := SceneRoot.get_node_or_null("Level/Water")
	if WaterNode:
		WaterSplashBurst = WaterNode.get_node_or_null("WaterSplashBurst") as CPUParticles3D
		WaterSplashRing = WaterNode.get_node_or_null("WaterSplashRing") as CPUParticles3D
		WaterSplashMist = WaterNode.get_node_or_null("WaterSplashMist") as CPUParticles3D
		WaterWakeSpray = WaterNode.get_node_or_null("WaterWakeSpray") as CPUParticles3D
		var WaterMesh := WaterNode.get_node_or_null("WaterArea/MeshInstance3D") as MeshInstance3D
		if WaterMesh:
			if WaterMesh.material_override is ShaderMaterial:
				WaterShaderMat = WaterMesh.material_override as ShaderMaterial
			if WaterMesh.mesh is BoxMesh:
				var Box := WaterMesh.mesh as BoxMesh
				var Xf := WaterMesh.global_transform
				WaterSurfaceY = Xf.origin.y + Xf.basis.y.length() * Box.size.y * 0.5
				var ColNode := WaterNode.get_node_or_null("WaterArea/CollisionShape3D") as CollisionShape3D
				if ColNode and ColNode.shape is BoxShape3D:
					var Cbox := ColNode.shape as BoxShape3D
					var Cxf := ColNode.global_transform
					var Half := Vector3(Cxf.basis.x.length() * Cbox.size.x, Cxf.basis.y.length() * Cbox.size.y, Cxf.basis.z.length() * Cbox.size.z) * 0.5
					WaterAabb = AABB(Cxf.origin - Half, Half * 2.0)
					WaterHasBounds = true

func Setupcamerarig() -> void:
	if CameraPivot == null:
		return
	CameraPivot.top_level = true
	CameraPivot.scale = Vector3.ONE
	SpringArm = CameraPivot.get_node_or_null("SpringArm3D")
	if SpringArm:
		if CameraDistance <= 0.0:
			CameraDistance = SpringArm.spring_length
		SpringArm.collision_mask = 0
		SpringArm.spring_length = 0.0
		SpringArm.position = Vector3(0.0, 1.5, 0.0)

	CurrentCamDist = maxf(CameraDistance, 1.5)
	if CameraNode:
		CameraNode.position = Vector3(0.0, 0.0, CurrentCamDist)

	var LookFlat := Vector3(Heading().x, 0.0, Heading().z)
	if LookFlat.length_squared() > 0.001:
		LookFlat = LookFlat.normalized()
		CameraYaw = atan2(-LookFlat.x, -LookFlat.z)
	CamYawSmooth = CameraYaw
	CamPitchSmooth = CameraPitch

	CameraPivot.global_position = Pos + Vector3(0.0, Characteryoff(), 0.0) + CameraOffset
	CameraPivot.global_rotation = Vector3(CamPitchSmooth, CamYawSmooth, 0.0)

	CamRay = PhysicsRayQueryParameters3D.new()
	CamRay.collision_mask = 1
	CamRay.collide_with_areas = false
	CamRay.collide_with_bodies = true

func Beginshaderwarmup() -> void:
	if DisplayServer.get_name() == "headless":
		return
	WarmupNodes.clear()
	var WarmupCandidates: Array = [MeshJumpball, MeshSpindash, MeshBoost, Airkick, Visual.get_node_or_null("Shield"), Visual.get_node_or_null("MagnetShield")]
	if SuperRig != null and is_instance_valid(SuperRig):
		if not IsSuperSonic:
			WarmupCandidates.append(SuperRig)
		var SVfx := SuperRig.find_child("SuperSonicVFX", true, false)
		if SVfx:
			for Child in SVfx.get_children():
				if Child is MeshInstance3D or Child is GPUParticles3D or Child is CPUParticles3D:
					WarmupCandidates.append(Child)
	if SuperSystem != null and SuperSystem.has_method("Fxwarmupnodes"):
		WarmupCandidates.append_array(SuperSystem.Fxwarmupnodes(self))
	var InvParticles := Visual.get_node_or_null("Invincibility")
	if InvParticles and InvParticles is CPUParticles3D:
		WarmupCandidates.append(InvParticles)
	var EnemyWarmupRoot := Objectcommon.Warmupfx(self)
	if EnemyWarmupRoot != null:
		for Child in EnemyWarmupRoot.get_children():
			WarmupCandidates.append(Child)
	for NodeRef in WarmupCandidates:
		if NodeRef and NodeRef is Node3D:
			var Entry := {
				"node": NodeRef,
				"scale": NodeRef.scale,
				"visible": NodeRef.visible,
			}
			if NodeRef is CPUParticles3D or NodeRef is GPUParticles3D:
				Entry["emitting"] = NodeRef.emitting
			WarmupNodes.append(Entry)
	WarmupFramesLeft = 3

func Stepshaderwarmup() -> void:
	if WarmupFramesLeft <= 0:
		return
	WarmupFramesLeft -= 1
	var SVfx = SuperRig.find_child("SuperSonicVFX", true, false) if (SuperRig != null and is_instance_valid(SuperRig)) else null
	if WarmupFramesLeft > 0:
		if SVfx and "Enabled" in SVfx:
			SVfx.Enabled = true
		for Entry in WarmupNodes:
			var N: Node = Entry["node"]
			if is_instance_valid(N):
				if N is Node3D:
					N.scale = Vector3(0.0005, 0.0005, 0.0005)
					N.visible = true
				if N is CPUParticles3D or N is GPUParticles3D:
					N.emitting = true
		if MotionBlurOverlay and MotionBlurOverlay.material:
			MotionBlurOverlay.visible = true
			MotionBlurOverlay.material.set_shader_parameter("blur_strength", 0.0001)
	else:
		if SVfx and "Enabled" in SVfx:
			SVfx.Enabled = IsSuperSonic
		for Entry in WarmupNodes:
			var N: Node = Entry["node"]
			if is_instance_valid(N):
				if N is Node3D:
					N.scale = Entry["scale"]
					N.visible = Entry["visible"]
				if N is CPUParticles3D or N is GPUParticles3D:
					N.emitting = bool(Entry.get("emitting", false))
		WarmupNodes.clear()
		if MotionBlurOverlay and MotionBlurOverlay.material:
			MotionBlurOverlay.visible = false
			MotionBlurOverlay.material.set_shader_parameter("blur_strength", 0.0)

func Setupinteractionhitbox() -> void:
	if not has_node("Hitbox"):
		var Area = Area3D.new()
		Area.name = "Hitbox"
		Area.collision_layer = 2
		Area.collision_mask = 4
		add_child(Area)

		var Shape = CollisionShape3D.new()
		var Sphere = SphereShape3D.new()
		Sphere.radius = P.rad * P.scale * 1.5
		Shape.shape = Sphere
		Area.add_child(Shape)
		Area.add_to_group("Player")

func Setupmotionblur() -> void:
	if not MotionBlurEnabled:
		return
	var LocalShader = load("res://assets/shaders/Motionblur.gdshader")
	if not LocalShader:
		return
	var Mat = ShaderMaterial.new()
	Mat.shader = LocalShader
	Mat.set_shader_parameter("blur_strength", 0.0)
	Mat.set_shader_parameter("blur_direction", Vector2.ZERO)
	Mat.set_shader_parameter("samples", 8)

	MotionBlurOverlay = ColorRect.new()
	MotionBlurOverlay.name = "MotionBlurOverlay"
	MotionBlurOverlay.material = Mat
	MotionBlurOverlay.anchors_preset = Control.PRESET_FULL_RECT
	MotionBlurOverlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	MotionBlurOverlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	MotionBlurOverlay.visible = false

	var Canvas = CanvasLayer.new()
	Canvas.name = "MotionBlurLayer"
	Canvas.layer = 5
	Canvas.add_child(MotionBlurOverlay)
	add_child(Canvas)

	if CameraNode:
		PrevCameraPos = CameraNode.global_position

func Setupunderwateroverlay() -> void:
	var LocalShader = load("res://assets/shaders/Underwater.gdshader")
	if not LocalShader:
		return
	var Mat = ShaderMaterial.new()
	Mat.shader = LocalShader
	Mat.set_shader_parameter("blur_amount", 0.0)
	Mat.set_shader_parameter("tint_color", Color(0.06, 0.42, 0.72, 0.0))

	UnderwaterOverlay = ColorRect.new()
	UnderwaterOverlay.name = "UnderwaterOverlay"
	UnderwaterOverlay.material = Mat
	UnderwaterOverlay.anchors_preset = Control.PRESET_FULL_RECT
	UnderwaterOverlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UnderwaterOverlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UnderwaterOverlay.visible = false

	var Canvas = CanvasLayer.new()
	Canvas.name = "UnderwaterLayer"
	Canvas.layer = 4
	Canvas.add_child(UnderwaterOverlay)
	add_child(Canvas)

func Setupscreenfade() -> void:
	if PreviewMode:
		return
	var Canvas := CanvasLayer.new()
	Canvas.name = "ScreenFadeLayer"
	Canvas.layer = 25

	ScreenFadeRect = ColorRect.new()
	ScreenFadeRect.name = "ScreenFadeRect"
	ScreenFadeRect.anchors_preset = Control.PRESET_FULL_RECT
	ScreenFadeRect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ScreenFadeRect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ScreenFadeRect.color = Color(0.0, 0.0, 0.0, 1.0)
	Canvas.add_child(ScreenFadeRect)
	add_child(Canvas)

	ScreenFadeTween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	ScreenFadeTween.tween_property(ScreenFadeRect, "color:a", 0.0, 0.55)

func Startdeathfade(Duration: float) -> void:
	if ScreenFadeRect == null or not is_instance_valid(ScreenFadeRect) or not is_inside_tree():
		return
	if ScreenFadeTween != null and ScreenFadeTween.is_valid():
		ScreenFadeTween.kill()
	ScreenFadeTween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ScreenFadeTween.tween_property(ScreenFadeRect, "color:a", 1.0, Duration)

func _exit_tree() -> void:
	Unslowmo()
	Inputmanager.Quit(self)
	Soundmanager.Unloadsounds(self)
	if MusicManager:
		MusicManager.Destroy()
		MusicManager = null
	PowerupManager = null
	CamRay = null
	WarmupNodes.clear()
	if DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func Characteryoff() -> float:
	return VisualParams.hip_height + VisualParams.hrp_size_y / 2.0

func Worldvec(Vec: Vector3) -> Vector3:
	return Ang * Vec

func Localvec(Vec: Vector3) -> Vector3:
	return Ang.inverse() * Vec

func Heading() -> Vector3:
	return Ang.x

func Rightvec() -> Vector3:
	return Ang.z

func Upvec() -> Vector3:
	return Ang.y

func Anglefromrbx(A: Basis) -> Basis:
	return A * Basis(Vector3(0.0, 1.0, 0.0), PI / 2.0)

func Angletorbx(A: Basis) -> Basis:
	return A * Basis(Vector3(0.0, 1.0, 0.0), PI / -2.0)

func Toworldcframe() -> Transform3D:
	return Transform3D(Angletorbx(Ang), Pos)

func Postospd(Vec: Vector3) -> Vector3:
	return Vector3(-Vec.z, Vec.y, Vec.x)

func Spdtopos(Vec: Vector3) -> Vector3:
	return Vector3(Vec.z, Vec.y, -Vec.x)

func Middle() -> Vector3:
	return Pos + (Upvec() * (P.height * P.scale))

func Sphereradius() -> float:
	return ((P.height + P.rad) / 2.0) * P.scale

func Getsphere() -> Dictionary:
	return {
		"center": Middle(),
		"radius": Sphereradius()
	}

func Isblinking() -> bool:
	return InvulnerabilityTime > 0.0 and InvincibilityTime <= 0.0 and State != Constants.State.Hurt and State != Constants.State.Dead

func Damage(HurtOrigin) -> bool:
	if InvulnerabilityTime > 0.0 or InvincibilityTime > 0.0 or IsSuperSonic or IsTransformingSuper or State == Constants.State.Dead or DeathFreeze or IsFatalHurt:
		return false

	Disengage()
	Uncurl()
	HurtTime = 0.0
	InvulnerabilityTime = 3.75 * Constants.Framerate
	State = Constants.State.Hurt
	Flag.grounded = false

	AnimName = "Hurt"
	ResetAnim = true
	Shake(0.55, 3.0)

	var WillDie: bool = (Shield == null and Rings <= 0)
	var Diff: Vector3
	if HurtOrigin != null:
		Diff = Vectorhelpers.Planeproject((HurtOrigin - Middle()), -Gravity.normalized())
	else:
		Diff = Vectorhelpers.Planeproject(Heading(), -Gravity.normalized())

	if Diff.length() != 0.0:
		Setangle(Cframehelpers.Fromtorotation(Heading(), Diff.normalized()) * Ang)
		if WillDie:
			var DeathFactor: float = clampf(absf(Worldvec(Spd).dot(Diff.normalized())) / 10.0, 0.0, 0.55)
			Spd = Localvec((Diff.normalized() * -0.95 * (1.0 + DeathFactor)) + (-Gravity.normalized() * 1.25))
		else:
			var Factor: float = clampf(absf(Worldvec(Spd).dot(Diff.normalized())) / 6.0, 0.0, 1.1)
			Spd = Localvec((Diff.normalized() * -1.25 * (1.0 + Factor)) + (-Gravity.normalized() * 1.7 * (1.0 + Factor / 5.0)))
	else:
		Spd = Localvec(-Gravity.normalized() * (1.35 if WillDie else 2.2))

	if Shield != null:
		Shield = null
		Soundmanager.Sound(self, "LoseShields")
		if PowerupManager:
			PowerupManager.Disableallshields()
	else:
		if Rings > 0:
			var LoseRings: int
			if Rings > 50:
				LoseRings = int(Rings * 0.2)
			else:
				LoseRings = mini(Rings, 20)

			RingsToSpill = LoseRings
			RingSpillTimer = 12

			Soundmanager.Sound(self, "LoseRings")
			Rings = maxi(Rings - LoseRings, 0)
			Findhud()
			if Hud:
				Hud.Flashringtext(Rings)
		else:
			IsFatalHurt = true
			VoidCameraActive = true
			VoidCameraPos = Pickdeathcampos(HurtOrigin)
			VoidCameraUp = Vector3.UP
			Soundmanager.Sound(self, "Hurt")

	Stopabilitysfx()
	Soundmanager.Voice(self, "Death" if IsFatalHurt else "Hurt", true)
	return true

func Die(HurtOrigin = null, IsVoid: bool = false) -> void:
	if State == Constants.State.Dead:
		return
	Unslowmo()
	Disengage()
	Uncurl()
	Stopabilitysfx()
	SpindashDeformAlpha = 0.0
	SpindashChargeRatio = 0.0
	IsFatalHurt = false
	IsVoidDeath = IsVoid
	State = Constants.State.Dead
	Flag.grounded = false
	AnimName = "Hurt"
	ResetAnim = true
	Shake(0.55, 3.0)
	InvulnerabilityTime = 3.0 * Constants.Framerate
	Soundmanager.Sound(self, "Hurt")
	Soundmanager.Voice(self, "Death", true)
	if CameraPivot and not VoidCameraActive:
		VoidCameraActive = true
		if IsVoid:
			VoidCameraPos = CameraPivot.global_position
			var Fwd := Vector3(-CameraPivot.global_basis.z.x, 0.0, -CameraPivot.global_basis.z.z)
			VoidCameraUp = Fwd.normalized() if Fwd.length_squared() > 0.001 else Vector3.FORWARD
		else:
			VoidCameraPos = Pickdeathcampos(HurtOrigin)
			VoidCameraUp = Vector3.UP

	if IsVoid:
		DeathTimer = 0.85 * Constants.Framerate
		Startdeathfade(0.65)
		if MusicManager:
			MusicManager.Fadeout(0.6)
		return

	DeathTimer = 2.5 * Constants.Framerate
	var Diff: Vector3
	if HurtOrigin != null:
		Diff = Vectorhelpers.Planeproject((HurtOrigin - Middle()), -Gravity.normalized())
	else:
		Diff = Vectorhelpers.Planeproject(Heading(), -Gravity.normalized())

	if Diff.length() != 0.0:
		var DeathFactor: float = clampf(absf(Worldvec(Spd).dot(Diff.normalized())) / 10.0, 0.0, 0.55)
		Setangle(Cframehelpers.Fromtorotation(Heading(), Diff.normalized()) * Ang)
		Spd = Localvec((Diff.normalized() * -0.95 * (1.0 + DeathFactor)) + (-Gravity.normalized() * 1.25))
	else:
		Spd = Localvec(-Gravity.normalized() * 1.35)
	Startdeathfade(2.0)
	if MusicManager:
		MusicManager.Fadeout(1.8)

func Ondeathcomplete() -> void:
	if DeathTransitionStarted or not is_inside_tree():
		return
	DeathTransitionStarted = true
	if ScreenFadeRect != null and is_instance_valid(ScreenFadeRect) and ScreenFadeRect.color.a < 0.99:
		Startdeathfade(0.45)
		var SceneTreeRef := get_tree()
		if SceneTreeRef:
			await SceneTreeRef.create_timer(0.45).timeout
		if not is_inside_tree():
			return
	var TreeAfter := get_tree()
	if TreeAfter == null:
		return
	if IsVoidDeath:
		TreeAfter.reload_current_scene()
	elif has_node("/root/GameManager"):
		get_node("/root/GameManager").Handledeath(TreeAfter)
	else:
		TreeAfter.reload_current_scene()

func Stopabilitysfx(KeepBoost: bool = false) -> void:
	if FlySfxActive:
		Soundmanager.Stopsfx(self, "TailsFly")
		FlySfxActive = false
	if GlideSfxActive:
		Soundmanager.Stopsfx(self, "KnucklesGlide")
		GlideSfxActive = false
	if SuperFlySfxActive:
		Soundmanager.Stopsfx(self, "SuperFly")
		SuperFlySfxActive = false
	if TailsMachSfxActive:
		Soundmanager.Stopsfx(self, "TailsMachRun")
		TailsMachSfxActive = false
	Playerdrift.Stopdriftsfx(self)
	if State != Constants.State.Drift:
		DriftDir = 0.0
		Playerdrift.Resetdrifttracking(self)
	DriftEndAnimActive = false
	DriftEndAnimTimer = 0.0
	if not KeepBoost:
		Cancelboost(false)

func Disengage() -> void:
	Stopabilitysfx()
	Cancelboost(true)
	Flag.scripted_spring = false
	SpringTimer = 0.0
	DashpanelTimer = 0.0
	DashringTimer = 0.0
	RailTrick = 0.0
	Playerrail.Setrail(self, null)
	if CustomPulley != null and is_instance_valid(CustomPulley) and CustomPulley.has_method("Releaseplayer"):
		CustomPulley.Releaseplayer(self, false)
	CustomPulley = null

func Curl() -> void:
	Flag.ball_aura = true

func Uncurl() -> void:
	Soundmanager.Stopsfx(self, "SpindashCharged")
	Flag.air_kick = false
	Flag.ball_aura = false
	Flag.dash_aura = false

func Settrail(Enabled: bool) -> void:
	TrailForced = Enabled

func Land() -> void:
	var KeepBoostOnLand: bool = (State == Constants.State.Airboost or State == Constants.State.SuperFly) and bool(AppInput.button.get("boost", false))
	Stopabilitysfx(KeepBoostOnLand)
	FlyTimer = 480.0
	var ImpactSpeed: float = absf(Spd.y)
	Uncurl()
	Flag.bounce2 = false
	if IsSuperSonic and CharacterId == "knuckles" and ImpactSpeed > 2.2:
		Triggerknuxquake()
	if InWaterBodyPrev:
		var SplashPos := Vector3(Pos.x, WaterSurfaceY + 0.05, Pos.z)
		if WaterSplashBurst and is_instance_valid(WaterSplashBurst):
			WaterSplashBurst.global_position = SplashPos
			WaterSplashBurst.restart()
			WaterSplashBurst.emitting = true
		if WaterSplashRing and is_instance_valid(WaterSplashRing):
			WaterSplashRing.global_position = SplashPos
			WaterSplashRing.restart()
			WaterSplashRing.emitting = true
	elif FxLandDust and is_instance_valid(FxLandDust):
		var FloorMat: String = Floormaterial()
		var ScaleMult: float = clampf(ImpactSpeed / 4.2, 0.72, 1.35)
		FxLandDust.color = Dustcolor(FloorMat)
		FxLandDust.scale_amount_min = 0.42 * ScaleMult
		FxLandDust.scale_amount_max = 0.88 * ScaleMult
		FxLandDust.global_position = Pos + Upvec() * 0.06
		FxLandDust.restart()
		FxLandDust.emitting = true

func Triggerknuxquake() -> void:
	Shake(0.65, 3.5)
	Soundmanager.Sound(self, "EnemyExplode")
	if is_inside_tree():
		var Origin: Vector3 = global_position
		for NodeCur in get_tree().get_nodes_in_group("DSE_Object"):
			if NodeCur != null and is_instance_valid(NodeCur) and NodeCur.has_method("Touch"):
				var NName: String = str(NodeCur.name).to_lower()
				if "efighter" in NName or "spinner" in NName or "enemy" in NName:
					if NodeCur.global_position.distance_to(Origin) <= 14.0:
						NodeCur.Touch(self)

func Trailactive() -> bool:
	if IsBoosting or bool(Flag.get("boost_aura", false)) or State == Constants.State.SuperFly:
		return false
	if Flag.grounded:
		return Flag.ball_aura and State != Constants.State.Spindash
	else:
		return Flag.dash_aura or State == Constants.State.Homing or State == Constants.State.Bounce or (Flag.ball_aura and Flag.bounce2)

func Isairboosting() -> bool:
	return State == Constants.State.Airboost

func Curled() -> bool:
	if State == Constants.State.Homing:
		return HomingObj != null or Flag.ball_aura
	return Flag.ball_aura

func Rebound() -> void:
	var WasHoming: bool = State == Constants.State.Homing
	var PrevState: int = State
	Cancelboost(true)
	Uncurl()
	if WasHoming or PrevState == Constants.State.AirKick:
		Flag.air_kick = true
	State = Constants.State.Airborne
	Flag.grounded = false
	HomingObj = null
	if WasHoming:
		Spd.x = 0.0
		Spd.z = 0.0
		Spd.y = 3.2
	else:
		var HorizontalSpeed: float = absf(Spd.x)
		Spd.y = 3.0 + HorizontalSpeed * 0.15
	var TrickIdx: int = randi() % 6
	if TrickIdx == LastBounceTrick:
		TrickIdx = (TrickIdx + 1 + (randi() % 5)) % 6
	LastBounceTrick = TrickIdx
	AnimName = "Homing" + str(TrickIdx + 1)
	ResetAnim = true
	AnimSpeed = Spd.x

func Usefloormove() -> void:
	if FloorMove != null:
		Spd += Localvec(FloorMove) / P.scale
		FloorMove = null

func Scripted() -> bool:
	if Flag.grounded:
		return false
	else:
		return (SpringTimer > 0.0 or DashringTimer > 0.0)

func Weight() -> float:
	return P.weight * (0.45 if Flag.underwater else 1.0)

func Airresisty() -> float:
	return P.air_resist_y * (1.5 if Flag.underwater else 1.0)

func Topspeed() -> float:
	var BaseMax: float = P.max_x_spd * (2.0 if (SpeedShoesTime > 0.0) else 1.0)
	if IsBoosting:
		return maxf(BaseMax, BoostSpeed * (1.25 if IsSuperSonic else 1.0))
	return BaseMax

func Accel() -> float:
	return P.run_accel * (0.65 if Flag.underwater else 1.0) * (2.0 if (SpeedShoesTime > 0.0) else 1.0) * (2.0 if IsBoosting else 1.0)

func Award(S: int) -> void:
	Score += S
	if S > 0:
		Energize(minf(float(S) * BoostScoreGain, BoostMaxEnergy))
	Findhud()
	if Hud and Hud.has_method("Scorechange"):
		Hud.Scorechange(Score)

func Boosthudcolor() -> Color:
	if IsSuperSonic:
		if CharacterId == "knuckles":
			return Color(1.0, 0.26, 0.46, 1.0)
		if CharacterId == "tails":
			return Color(1.0, 0.92, 0.18, 1.0)
		return Color(1.0, 0.84, 0.20, 1.0)
	if CharacterId == "tails":
		return Color(1.0, 0.72, 0.14, 1.0)
	if CharacterId == "knuckles":
		return Color(0.95, 0.22, 0.18, 1.0)
	if CharacterId == "sonic":
		return SONICBOOSTCOLOR
	if P != null and P.has("ball_trail_color"):
		return Color(P["ball_trail_color"])
	return SONICBOOSTCOLOR

func Energize(Amount: float) -> void:
	BoostEnergy = clampf(BoostEnergy + Amount, 0.0, BoostMaxEnergy)
	if Amount > 0.0:
		Findhud()
		if Hud and Hud.has_method("Flashboostgain"):
			Hud.Flashboostgain()

func Bank(R: int) -> void:
	Rings += R
	if has_node("/root/GameManager"):
		get_node("/root/GameManager").Addrings(R, self)
	Energize(minf(float(R) * BoostRingGain, BoostMaxEnergy))
	Findhud()
	if Hud and Hud.has_method("Flashringtext"):
		Hud.Flashringtext(Rings)
	elif Hud and Hud.has_method("Ringchange"):
		Hud.Ringchange(Rings)

func Grant(Item: String) -> void:
	match Item:
		"5Rings": Bank(5)
		"10Rings": Bank(10)
		"20Rings": Bank(20)
		"SpeedShoes":
			Soundmanager.Stopsfx(self, "SpeedShoes")
			Soundmanager.Stopsfx(self, "Invincibility")
			SpeedShoesTime = 20.0 * Constants.Framerate
			InvincibilityTime = 0.0
			if PowerupManager:
				PowerupManager.Disableinvincibility()
		"Invincibility":
			Soundmanager.Stopsfx(self, "SpeedShoes")
			Soundmanager.Stopsfx(self, "Invincibility")
			InvincibilityTime = 20.0 * Constants.Framerate
			SpeedShoesTime = 0.0
			if PowerupManager:
				PowerupManager.Enableinvincibility()
		"Shield":
			Shield = "Normal"
			Soundmanager.Sound(self, "ItemBox")
			if PowerupManager:
				PowerupManager.Disableallshields()
				PowerupManager.Enableshield()
		"MagnetShield":
			Shield = "Magnet"
			Soundmanager.Sound(self, "ItemBox")
			if PowerupManager:
				PowerupManager.Disableallshields()
				PowerupManager.Enablemagnetshield()
		"ThunderShield":
			Shield = "Thunder"
			Soundmanager.Sound(self, "ItemBox")
			if PowerupManager:
				PowerupManager.Disableallshields()
				PowerupManager.Enableshield()
		"1Up":
			if has_node("/root/GameManager"):
				get_node("/root/GameManager").Addlife(1)
			Soundmanager.Sound(self, "ExtraLife")

func Showcard(Value) -> void:
	var ItemCardUiNode = get_tree().get_first_node_in_group("ItemCardUI")
	if ItemCardUiNode and ItemCardUiNode.has_method("Showcard"):
		ItemCardUiNode.Showcard(Value)
	elif Hud and Hud.has_method("CreateItemcard"):
		Hud.CreateItemcard(Value)

func Setangle(NewAng: Basis) -> void:
	NewAng = NewAng.orthonormalized()
	if Flag.grounded:
		Ang = NewAng
	else:
		Pos += Upvec() * P.height * P.scale
		Ang = NewAng
		Pos -= Upvec() * P.height * P.scale

	Dotp = -Upvec().dot(Gravity.normalized())
	FloorNormal = Upvec()

func Turn(LocalTurn: float) -> float:
	if Dotp < 0.95:
		var Fac: float = minf(absf(Spd.x) / maxf(P.max_x_spd, 0.001), 1.0)
		LocalTurn *= Fac + 0.01
	if (State == Constants.State.Boost or State == Constants.State.Airboost or IsBoosting) and State != Constants.State.Drift:
		LocalTurn *= BoostTurnScale
	Ang = Ang * Basis(Vector3(0.0, 1.0, 0.0), LocalTurn)
	LastTurn = LocalTurn
	return LocalTurn

func Adjustangley(LocalTurn: float) -> float:
	var Analogue = Inputmanager.Analogue(self)
	var HasControl = Analogue[0]
	var PrevSpd = Worldvec(Spd)

	var MaxTurn = absf(LocalTurn)

	if MaxTurn <= deg_to_rad(45.0):
		if MaxTurn <= deg_to_rad(22.5):
			MaxTurn /= 8.0
		else:
			MaxTurn /= 4.0
	else:
		MaxTurn = deg_to_rad(11.25)

	LocalTurn = clampf(LocalTurn, -MaxTurn, MaxTurn)
	LocalTurn = Turn(LocalTurn)

	if not Flag.grounded:
		Spd = Spd * 0.1 + Localvec(PrevSpd) * 0.9
	else:
		var Inertia: float
		if HasControl:
			if Dotp <= 0.4:
				Inertia = 0.5
			else:
				Inertia = 0.01
		else:
			Inertia = 0.95

		if FrictMult < 1.0:
			Inertia *= FrictMult

		Spd = Spd * (1.0 - Inertia) + Localvec(PrevSpd) * Inertia

	return LocalTurn

func Adjustangleyq(LocalTurn: float) -> float:
	var PrevSpd = Worldvec(Spd)

	LocalTurn = clampf(LocalTurn, deg_to_rad(-45.0), deg_to_rad(45.0))
	LocalTurn = Turn(LocalTurn)

	Spd = Localvec(PrevSpd)

	return LocalTurn

func Adjustangleys(LocalTurn: float) -> float:
	var PrevSpd = Worldvec(Spd)

	var MaxTurn = deg_to_rad(1.40625)
	if Spd.x > P.dash_speed:
		MaxTurn = maxf(MaxTurn - (sqrt(((Spd.x - P.dash_speed) * 0.0625)) * MaxTurn), 0.0)
	if IsBoosting or State == Constants.State.Boost:
		MaxTurn = maxf(MaxTurn, deg_to_rad(2.2))

	LocalTurn = clampf(LocalTurn, -MaxTurn, MaxTurn)
	LocalTurn = Turn(LocalTurn)

	var Inertia: float
	if Dotp <= 0.4:
		Inertia = 0.5
	else:
		Inertia = 0.01

	Spd = Spd * (1.0 - Inertia) + Localvec(PrevSpd) * Inertia

	return LocalTurn

func Walkstate() -> int:
	if absf(Spd.x) > 0.01:
		return Constants.State.Walk
	else:
		return Constants.State.Idle

func Checkjump() -> bool:
	if not Capable(&"CanJump"):
		return false
	JumpAction = "Jump"
	if AppInput.button_press.get("jump", false):
		var WasRailSwitch: bool = RailIsSwitching or AnimName == "RailSwitchLeft" or AnimName == "RailSwitchRight" or RailSwitchVisualOff.length_squared() > 0.0001
		if RailSwitchVisualOff.length_squared() > 0.0001:
			# The switch offset is visual only. Keep its sideways part when jumping,
			# but never copy vertical animation/rail-height correction into physics.
			var JumpSwitchOffset: Vector3 = RailSwitchVisualOff
			var UpAxis: Vector3 = Upvec().normalized()
			JumpSwitchOffset -= UpAxis * JumpSwitchOffset.dot(UpAxis)
			Pos += JumpSwitchOffset
			PrevPos = Pos
			RenderPos = Pos
		RailSwitchVisualOff = Vector3.ZERO
		RailSwitchVisualOffStart = Vector3.ZERO
		RailSwitchLerp = 1.0
		RailIsSwitching = false

		Spd.y = P.jmp_y_spd
		Usefloormove()
		JumpTimer = P.jump2_timer
		Flag.grounded = false

		Playerrail.Setrail(self, null)

		if State == Constants.State.Drift:
			Spd.x = maxf(Spd.x, Vector2(Spd.x, Spd.z).length() * 0.92)
			Spd.z = 0.0
			DriftDir = 0.0
			Playerdrift.Resetdrifttracking(self)
			Playerdrift.Stopdriftsfx(self)
		DriftEndAnimActive = false
		DriftEndAnimTimer = 0.0

		if State == Constants.State.Boost or IsBoosting:
			Cancelboost(true)

		State = Constants.State.Airborne
		Curl()

		AnimName = "Roll"
		AnimSpeed = Spd.x
		if WasRailSwitch:
			ResetAnim = true
		Soundmanager.Sound(self, "Jump")
		Soundmanager.Voice(self, "Jump")
		return true
	return false

func Checkspindash() -> bool:
	if Capable(&"CanSpindash"):
		RollAction = "Spindash"
		if AppInput.button_press.get("roll", false):
			State = Constants.State.Spindash
			Curl()
			SpindashSpeed = maxf(Spd.x, 2.0)
			Soundmanager.Sound(self, "SpindashCharged")
			return true
		return false
	if Capable(&"CanRoll") and State == Constants.State.Walk and Spd.x >= P.run_speed:
		RollAction = "Roll"
		if AppInput.button_press.get("roll", false):
			State = Constants.State.Roll
			Curl()
			return true
	return false

func Checkuncurl() -> bool:
	RollAction = "Roll"
	if AppInput.button_press.get("roll", false) and not Flag.ceiling_clip:
		State = Constants.State.Walk
		Uncurl()
		return true
	return false

func Checklightspeeddash(ObjectInstance) -> bool:
	if not Capable(&"CanLightSpeedDash"):
		return false
	SecondaryAction = "LightSpeedDash"
	if AppInput.button_press.get("secondary_action", false) and Playerlsd.Checkstartlsd(self, ObjectInstance):
		AnimName = "LSD"
		State = Constants.State.LightSpeedDash
		Uncurl()
		Disengage()
		return true
	return false

func Canhomingattack() -> bool:
	return Capable(&"CanHomingAttack")

func Checkhomingattack(_ObjectInstance) -> bool:
	var AllowHoming: bool = Capable(&"CanHomingAttack")
	var AllowAirDash: bool = Capable(&"CanAirDash")
	if not AllowHoming and not AllowAirDash:
		return false
	JumpAction = "HomingAttack" if AllowHoming else "Dash"
	if AppInput.button_press.get("jump", false):
		var ObjMgr = Dseobjectmanager.Instance
		var HasTarget = false
		if AllowHoming:
			if HomingObj != null and is_instance_valid(HomingObj):
				HasTarget = true
			elif Playerhomingattack.Checkstarthoming(self, ObjMgr):
				HasTarget = true

		if HasTarget:
			AnimName = "Roll"
			Curl()
			Flag.dash_aura = false
		else:
			if not AllowAirDash or Flag.get("air_dash_used", false):
				return false
			Flag.air_dash_used = true
			Spd.x = maxf(Spd.x, 5.5)
			AnimName = "Fall"
			Uncurl()
			Flag.dash_aura = true
			DashAuraTimer = 15.0
			HomingObj = null

		State = Constants.State.Homing
		HomingTimer = 0.0
		Soundmanager.Sound(self, "Dash")
		Soundmanager.Voice(self, "Homing")
		return true
	return false

func Checktailsfly() -> bool:
	if not Capable(&"CanFly") or FlyTimer <= 0.0:
		return false
	JumpAction = "Fly"
	if AppInput.button_press.get("jump", false):
		Uncurl()
		State = Constants.State.Fly
		Flag.grounded = false
		AnimName = "Fly"
		ResetAnim = true
		Spd.y = maxf(Spd.y, 0.55)
		if not FlySfxActive:
			Soundmanager.Sound(self, "TailsFly")
			FlySfxActive = true
		return true
	return false

func Checkknucklesglide() -> bool:
	if not Capable(&"CanGlide"):
		return false
	JumpAction = "Glide"
	if AppInput.button_press.get("jump", false):
		Uncurl()
		State = Constants.State.Glide
		Flag.grounded = false
		AnimName = "Glide"
		ResetAnim = true
		Spd.x = maxf(Spd.x, 3.2)
		Spd.y = clampf(Spd.y, -0.45, 0.25)
		Spd.z = 0.0
		if not GlideSfxActive:
			Soundmanager.Sound(self, "KnucklesGlide")
			GlideSfxActive = true
		return true
	return false

func Checksuperfly() -> bool:
	if not IsSuperSonic or not Capable(&"CanSuperFly"):
		return false
	if Scripted() or SpringTimer > 0.0 or DashringTimer > 0.0 or DashpanelTimer > 0.0:
		return false
	if AppInput.button_press.get("super_fly", false):
		AppInput.button_press["super_fly"] = false
		var WasGrounded: bool = Flag.grounded
		var KeepBoost: bool = (State == Constants.State.Boost or State == Constants.State.Airboost or IsBoosting) and bool(AppInput.button.get("boost", false))
		Uncurl()
		if not KeepBoost:
			Cancelboost(false)
		State = Constants.State.SuperFly
		Flag.grounded = false
		if WasGrounded:
			Pos += Upvec() * 0.45
			Spd.y = maxf(Spd.y, 1.8)
			SuperFlyTakeoffFrames = 8
		else:
			Spd.y = maxf(Spd.y, 0.5)
			SuperFlyTakeoffFrames = 0
		Spd.z = 0.0
		AnimName = "AirBoost" if (KeepBoost or Spd.x > 1.8) else "Idle"
		ResetAnim = true
		Soundmanager.Sound(self, "Dash")
		if not SuperFlySfxActive:
			Soundmanager.Sound(self, "SuperFly")
			SuperFlySfxActive = true
		return true
	return false

func Worldup() -> Vector3:
	return (-Gravity).normalized() if Gravity.length_squared() > 0.0001 else Vector3.UP

func Wallbasisfromnormal(WallNorm: Vector3) -> Basis:
	var N: Vector3 = WallNorm.normalized()
	var UpWorld: Vector3 = Worldup()
	var WUp: Vector3 = UpWorld - N * UpWorld.dot(N)
	WUp = WUp.normalized() if WUp.length_squared() > 0.0001 else Vector3.UP
	var WallFace: Vector3 = -N
	var WallRight: Vector3 = WallFace.cross(WUp)
	WallRight = WallRight.normalized() if WallRight.length_squared() > 0.0001 else Vector3.RIGHT
	return Basis(WallFace, WUp, WallRight).orthonormalized()

func Updateabilitysfx() -> void:
	if State != Constants.State.Fly and FlySfxActive:
		Soundmanager.Stopsfx(self, "TailsFly")
		FlySfxActive = false
	if State != Constants.State.Glide and GlideSfxActive:
		Soundmanager.Stopsfx(self, "KnucklesGlide")
		GlideSfxActive = false
	if State != Constants.State.Drift and DriftSfxActive:
		Playerdrift.Stopdriftsfx(self)
	var WantTailsMach: bool = (
		CharacterId == "tails"
		and State == Constants.State.Walk
		and Flag.grounded
		and AnimName == "Run"
		and RunSubAnim == "Mach"
	)
	if WantTailsMach != TailsMachSfxActive:
		TailsMachSfxActive = WantTailsMach
		if WantTailsMach:
			Soundmanager.Sound(self, "TailsMachRun")
		else:
			Soundmanager.Stopsfx(self, "TailsMachRun")

func Updatetailsfly() -> void:
	var IsSuperTails: bool = IsSuperSonic and CharacterId == "tails"
	if IsSuperTails:
		FlyTimer = 480.0
	else:
		FlyTimer = maxf(FlyTimer - 1.0, 0.0)
	if AppInput.button_press.get("roll", false) or (not IsSuperTails and FlyTimer <= 0.0):
		Stopabilitysfx()
		State = Constants.State.Airborne
		AnimName = "Fall"
		return
	if not FlySfxActive:
		Soundmanager.Sound(self, "TailsFly")
		FlySfxActive = true
	var WantFlyBoost: bool = IsSuperTails and IsBoosting
	var ClimbSpd: float = (3.2 if WantFlyBoost else 2.15) if IsSuperTails else 1.25
	var FlyMaxSpd: float = (12.0 if WantFlyBoost else 5.4) if IsSuperTails else 2.85
	if AppInput.button_press.get("jump", false):
		Spd.y = maxf(Spd.y, ClimbSpd * 0.92)
	if AppInput.button.get("jump", false):
		Spd.y = lerpf(Spd.y, ClimbSpd, 0.2 if IsSuperTails else 0.16)
	else:
		if Spd.y > 0.0:
			Spd.y *= 0.94
		Spd.y = maxf(Spd.y - 0.055, -0.75 if IsSuperTails else -1.05)

	var Analogue = Inputmanager.Analogue(self)
	var HasControl: bool = Analogue[0]
	var LocalTurn: float = Analogue[1]
	var Mag: float = Analogue[2]
	if HasControl:
		var PrevSpd: Vector3 = Worldvec(Spd)
		Turn(clampf(LocalTurn, deg_to_rad(-6.5), deg_to_rad(6.5)))
		Spd = Spd * 0.25 + Localvec(PrevSpd) * 0.75
		Spd.x = maxf(Spd.x * 0.992, minf(Spd.x + ((0.55 if WantFlyBoost else 0.26) if IsSuperTails else 0.15) * Mag, FlyMaxSpd * Mag))
	elif WantFlyBoost:
		Spd.x = minf(Spd.x + 0.55, FlyMaxSpd)
	else:
		Spd.x *= 0.96
	Spd.z = lerpf(Spd.z, 0.0, 0.2)

	Flag.grounded = false
	Playermovement.Aligntogravity(self)
	if not Playerrail.Colliderails(self):
		Playercollision.Run(self)
		if Flag.grounded:
			State = Walkstate()
			Land()
			Soundmanager.Sound(self, "Land")
			return
	AnimName = "Fly"
	AnimSpeed = 1.65 if AppInput.button.get("jump", false) else 0.95

func Updateknucklesglide() -> void:
	var IsSuperKnux: bool = IsSuperSonic and CharacterId == "knuckles"
	if not AppInput.button.get("jump", false) or AppInput.button_press.get("roll", false):
		Stopabilitysfx()
		State = Constants.State.Airborne
		AnimName = "Fall"
		return
	if not GlideSfxActive:
		Soundmanager.Sound(self, "KnucklesGlide")
		GlideSfxActive = true

	var WantGlideBoost: bool = IsSuperKnux and IsBoosting
	var GlideCap: float = (15.5 if WantGlideBoost else 10.2) if IsSuperKnux else 6.8
	var GlideDrop: float = (-0.02 if WantGlideBoost else -0.10) if IsSuperKnux else -0.28
	Spd.x = minf(maxf(Spd.x, (8.0 if WantGlideBoost else 4.2) if IsSuperKnux else 3.2) + ((0.45 if WantGlideBoost else 0.14) if IsSuperKnux else 0.065), GlideCap) if Spd.x < GlideCap else Spd.x * 0.996
	Spd.y = lerpf(Spd.y, GlideDrop, 0.18)
	Spd.z = lerpf(Spd.z, 0.0, 0.25)

	var Analogue = Inputmanager.Analogue(self)
	if Analogue[0]:
		var PrevSpd: Vector3 = Worldvec(Spd)
		var PrevHoriz: float = Vector2(Spd.x, Spd.z).length()
		Turn(clampf(Analogue[1], deg_to_rad(-2.4), deg_to_rad(2.4)))
		Spd = Spd * 0.2 + Localvec(PrevSpd) * 0.8
		Spd.x = maxf(Spd.x, PrevHoriz * 0.985)

	Flag.grounded = false
	Playermovement.Aligntogravity(self)

	if Capable(&"CanWallClimb"):
		var UpWorld: Vector3 = Worldup()
		var RayLen: float = (P.rad + maxf(Spd.x, 0.0) + 0.35) * P.scale
		for HFrac in [0.95, 1.65]:
			var Origin: Vector3 = Pos + Upvec() * (P.height * HFrac * P.scale)
			var WallHit: Dictionary = Collisionhelpers.Raycast(SpaceState, Origin, Heading() * RayLen, 1, false, true, "glide_wall")
			if WallHit.has("hit"):
				var Hn: Vector3 = (WallHit.normal as Vector3).normalized()
				if Hn.dot(UpWorld) < 0.55 and Heading().dot(Hn) < -0.3:
					Enterwallclimb(WallHit.position, Hn)
					return

		var UpDiagDir: Vector3 = (Heading() * 0.55 + UpWorld * 0.85).normalized()
		var CeilDiagHit: Dictionary = Collisionhelpers.Raycast(SpaceState, Pos + Upvec() * (P.height * 1.45 * P.scale), UpDiagDir * ((P.height * 0.85 + P.rad) * P.scale), 1, false, true, "glide_ceil_diag")
		if CeilDiagHit.has("hit"):
			var HnD: Vector3 = (CeilDiagHit.normal as Vector3).normalized()
			if HnD.dot(UpWorld) < -0.4:
				Enterwallclimb(CeilDiagHit.position, HnD)
				return

		var CeilUpHit: Dictionary = Collisionhelpers.Raycast(SpaceState, Pos + Upvec() * (P.height * P.scale), UpWorld * ((P.height * 1.05 + P.rad) * P.scale), 1, false, true, "glide_ceil")
		if CeilUpHit.has("hit"):
			var HnU: Vector3 = (CeilUpHit.normal as Vector3).normalized()
			if HnU.dot(UpWorld) < -0.45:
				Enterwallclimb(CeilUpHit.position, HnU)
				return

	if not Playerrail.Colliderails(self):
		Playercollision.Run(self)
		if Flag.grounded:
			State = Walkstate()
			Land()
			Soundmanager.Sound(self, "Land")
			return
	AnimName = "Glide"
	AnimSpeed = 1.0

func Updatesuperfly() -> void:
	if not IsSuperSonic:
		if SuperFlySfxActive:
			Soundmanager.Stopsfx(self, "SuperFly")
			SuperFlySfxActive = false
		Cancelboost(false)
		SuperFlyTakeoffFrames = 0
		State = Constants.State.Airborne
		AnimName = "Fall"
		return

	var CamBasis: Basis = CameraPivot.global_basis if (CameraPivot != null and is_instance_valid(CameraPivot)) else (CameraNode.global_basis if (CameraNode != null and is_instance_valid(CameraNode)) else Ang)
	var CamFwd3d: Vector3 = (-CamBasis.z).normalized()
	var CamRight3d: Vector3 = CamBasis.x.normalized()

	var HasControl: bool = Inputmanager.Controllable(self) and AppInput.stick_mag > 0.0
	var Mag: float = AppInput.stick_mag if HasControl else 0.0
	var MaxTurnRad: float = deg_to_rad(SuperFlyTurnDeg)
	if HasControl or IsBoosting:
		var RawDir: Vector3 = (CamFwd3d * (-AppInput.stick_y) + CamRight3d * AppInput.stick_x) if HasControl else CamFwd3d
		var Dir3d: Vector3 = RawDir.normalized() if RawDir.length_squared() > 0.0001 else CamFwd3d
		var HorizDir := Vector3(Dir3d.x, 0.0, Dir3d.z)
		var HorizLen: float = HorizDir.length()
		var PrevHorizWorld: Vector3 = Worldvec(Vector3(Spd.x, 0.0, Spd.z))
		if HorizLen > 0.02:
			var TurnAngle: float = Vectorhelpers.Signedangle(Heading(), HorizDir / HorizLen, Upvec())
			Turn(clampf(TurnAngle, -MaxTurnRad, MaxTurnRad))
		var LocalPrevH: Vector3 = Localvec(PrevHorizWorld)
		Spd.x = lerpf(Spd.x, LocalPrevH.x, 0.55)
		Spd.z = lerpf(Spd.z, LocalPrevH.z, 0.55)
		var TargetTotal: float = SuperFlyBoostSpeed if IsBoosting else (SuperFlySpeed * Mag)
		var AccelRate: float = 0.24 if IsBoosting else SuperFlyAccel
		Spd.x = lerpf(Spd.x, TargetTotal * HorizLen, AccelRate)
		Spd.y = lerpf(Spd.y, TargetTotal * Dir3d.y, AccelRate)
	else:
		Spd.x = lerpf(Spd.x, 0.0, 0.14)
		if absf(Spd.x) < 0.05:
			Spd.x = 0.0
		var AscendHeld: bool = bool(AppInput.button.get("jump", false))
		var DescendHeld: bool = bool(AppInput.button.get("secondary_action", false))
		if AscendHeld and not DescendHeld:
			Spd.y = lerpf(Spd.y, SuperFlyVertSpeed, 0.18)
		elif DescendHeld and not AscendHeld:
			Spd.y = lerpf(Spd.y, -SuperFlyVertSpeed, 0.18)
		else:
			Spd.y = lerpf(Spd.y, 0.0, 0.16)
			if absf(Spd.y) < 0.02:
				Spd.y = 0.0
	Spd.z = lerpf(Spd.z, 0.0, 0.25)

	if SuperFlyTakeoffFrames > 0:
		SuperFlyTakeoffFrames -= 1
		Spd.y = maxf(Spd.y, 0.5)

	Flag.grounded = false
	Playermovement.Aligntogravity(self)
	if not Playerrail.Colliderails(self):
		Playercollision.Run(self)
		if Flag.grounded and SuperFlyTakeoffFrames <= 0:
			var KeepBoost: bool = bool(AppInput.button.get("boost", false)) and (AppInput.stick_mag > 0.15 or Spd.x > 0.35)
			Land()
			if KeepBoost:
				State = Constants.State.Boost
				AnimName = "Mach"
			else:
				Cancelboost(false)
				State = Walkstate()
			Soundmanager.Sound(self, "Land")
			return
		elif Flag.grounded:
			Flag.grounded = false

	var FlightSpd: float = Vector2(Spd.x, Spd.y).length()
	if IsBoosting or HasControl or FlightSpd > 1.8 or (AnimName == "AirBoost" and FlightSpd > 1.0):
		AnimName = "AirBoost"
		AnimSpeed = 1.35 if IsBoosting else 1.0
	else:
		AnimName = "Idle"
		AnimSpeed = 1.0

func Transitionclimbsurface(HitPos: Vector3, NewNorm: Vector3, IsInitial: bool = false) -> void:
	var N: Vector3 = NewNorm.normalized()
	var UpWorld: Vector3 = Worldup()
	var NewAng: Basis
	if IsInitial:
		if N.dot(UpWorld) < -0.55:
			var WFace: Vector3 = -N
			var ProjLook: Vector3 = Heading() - N * Heading().dot(N)
			if ProjLook.length_squared() < 0.0001:
				ProjLook = Vector3.FORWARD - N * Vector3.FORWARD.dot(N)
			var WUp: Vector3 = ProjLook.normalized()
			var WRight: Vector3 = WFace.cross(WUp)
			WRight = WRight.normalized() if WRight.length_squared() > 0.0001 else Vector3.RIGHT
			NewAng = Basis(WFace, WUp, WRight).orthonormalized()
		else:
			NewAng = Wallbasisfromnormal(N)
	else:
		var Rot: Basis = Cframehelpers.Fromtorotation(ClimbWallNormal, N) if ClimbWallNormal.dot(N) > -0.999 else Basis(Upvec(), PI)
		var Transported: Basis = (Rot * Ang).orthonormalized()
		var WFace: Vector3 = -N
		var WUp: Vector3 = Transported.y - N * Transported.y.dot(N)
		if WUp.length_squared() < 0.0001:
			WUp = UpWorld - N * UpWorld.dot(N)
		if WUp.length_squared() < 0.0001:
			WUp = Rightvec().cross(WFace)
		WUp = WUp.normalized()
		if absf(N.dot(UpWorld)) < 0.35 and WUp.dot(UpWorld) > 0.35:
			var WorldWallUp: Vector3 = UpWorld - N * UpWorld.dot(N)
			if WorldWallUp.length_squared() > 0.001:
				WUp = WUp.lerp(WorldWallUp.normalized(), 0.14).normalized()
		var WRight: Vector3 = WFace.cross(WUp)
		WRight = WRight.normalized() if WRight.length_squared() > 0.0001 else Vector3.RIGHT
		NewAng = Basis(WFace, WUp, WRight).orthonormalized()

	ClimbWallNormal = N
	Setangle(NewAng)
	Pos = HitPos + ClimbWallNormal * (P.rad * P.scale) - Upvec() * (P.height * P.scale)

func Enterwallclimb(HitPos: Vector3, HitNorm: Vector3) -> void:
	if not Capable(&"CanWallClimb"):
		return
	Stopabilitysfx()
	Uncurl()
	Flag.grounded = false
	Transitionclimbsurface(HitPos, HitNorm, true)
	Spd = Vector3.ZERO
	Gspd = Vector3.ZERO
	ClimbVelSmooth = Vector2.ZERO
	State = Constants.State.WallClimb
	AnimName = "WallClimbIdle"
	ResetAnim = true
	set_meta("_climb_move_blend", 0.0)
	set_meta("_climb_look_vec", Vector2.ZERO)
	set_meta("_climb_anim_spd", 1.0)

func Landfromclimb(FloorPos: Vector3, FloorNorm: Vector3, WalkSpd: float = 0.0) -> void:
	Pos = FloorPos
	Flag.grounded = true
	Playercollision.Alignnormal(self, FloorNorm.normalized())
	Spd = Vector3(WalkSpd, 0.0, 0.0)
	Gspd = Worldvec(Spd)
	State = Constants.State.Walk if WalkSpd > 0.01 else Constants.State.Idle
	AnimName = "Walk" if WalkSpd > 0.01 else "Idle"
	Soundmanager.Sound(self, "Land")

func Updatewallclimb() -> void:
	var UpWorld: Vector3 = Worldup()
	if AppInput.button_press.get("jump", false):
		if ClimbWallNormal.dot(UpWorld) < -0.5:
			var DropFwd: Vector3 = Upvec() - UpWorld * Upvec().dot(UpWorld)
			DropFwd = DropFwd.normalized() if DropFwd.length_squared() > 0.001 else Vector3.FORWARD
			var DropRight: Vector3 = DropFwd.cross(UpWorld)
			DropRight = DropRight.normalized() if DropRight.length_squared() > 0.001 else Vector3.RIGHT
			Setangle(Basis(DropFwd, UpWorld, DropRight).orthonormalized())
			Pos += ClimbWallNormal * (0.3 * P.scale)
			Spd = Vector3(1.4, -0.8, 0.0)
		else:
			var OutDir: Vector3 = ClimbWallNormal - UpWorld * ClimbWallNormal.dot(UpWorld)
			OutDir = OutDir.normalized() if OutDir.length_squared() > 0.001 else (-Heading())
			var JumpRight: Vector3 = OutDir.cross(UpWorld)
			JumpRight = JumpRight.normalized() if JumpRight.length_squared() > 0.001 else Vector3.RIGHT
			Setangle(Basis(OutDir, UpWorld, JumpRight).orthonormalized())
			Pos += OutDir * (0.2 * P.scale)
			Spd = Vector3(2.2, P.jmp_y_spd * 0.92, 0.0)
		State = Constants.State.Airborne
		AnimName = "Roll"
		Curl()
		ResetAnim = true
		Soundmanager.Sound(self, "Jump")
		Soundmanager.Voice(self, "Jump")
		return

	if AppInput.button_press.get("roll", false):
		Pos += ClimbWallNormal * (0.25 * P.scale)
		Playermovement.Aligntogravity(self)
		Spd = Localvec(ClimbWallNormal * 0.55)
		State = Constants.State.Airborne
		AnimName = "Fall"
		return

	var HasCtrl: bool = Inputmanager.Controllable(self)
	var InV: float = -AppInput.stick_y if HasCtrl else 0.0
	var InH: float = AppInput.stick_x if HasCtrl else 0.0
	var RawInput := Vector2(InH, InV)
	ClimbVelSmooth = ClimbVelSmooth.lerp(RawInput, 0.22)
	if RawInput.length_squared() < 0.001 and ClimbVelSmooth.length() < 0.02:
		ClimbVelSmooth = Vector2.ZERO
	if ClimbWallNormal.dot(UpWorld) <= -0.5 and absf(InH) > 0.08:
		var SteerRot := Basis(ClimbWallNormal, -InH * deg_to_rad(2.6))
		Setangle((SteerRot * Ang).orthonormalized())
	var SmoothMag: float = clampf(ClimbVelSmooth.length(), 0.0, 1.0)
	var ClimbV: float = InV * 1.5
	var ClimbH: float = InH * 1.25

	var StepVec: Vector3 = (Upvec() * ClimbV + Rightvec() * ClimbH) * P.scale
	var StepLen: float = StepVec.length()
	var Center: Vector3 = Middle()
	var Transitioned: bool = false

	# Stage A: Concave inside corner (adjacent wall, ceiling, or floor directly ahead in travel dir)
	if StepLen > 0.0005:
		var StepDir: Vector3 = StepVec / StepLen
		var FwdHit: Dictionary = Collisionhelpers.Raycast(SpaceState, Center, StepDir * (P.rad * 1.45 * P.scale + StepLen), 1, false, true, "climb_concave")
		if FwdHit.has("hit"):
			var HnF: Vector3 = (FwdHit.normal as Vector3).normalized()
			if HnF.dot(UpWorld) > 0.6:
				Landfromclimb(FwdHit.position, HnF, 0.0)
				return
			Transitionclimbsurface(FwdHit.position, HnF, false)
			Transitioned = true

	# Stage B: Continue along current wall or ceiling
	if not Transitioned:
		var NextCenter: Vector3 = Center + StepVec
		var WallHit: Dictionary = Collisionhelpers.Raycast(SpaceState, NextCenter, Heading() * (P.rad * 2.5 * P.scale), 1, false, true, "climb_wall")
		if WallHit.has("hit"):
			var Hn: Vector3 = (WallHit.normal as Vector3).normalized()
			if Hn.dot(UpWorld) > 0.6:
				Landfromclimb(WallHit.position, Hn, 0.0)
				return
			Transitionclimbsurface(WallHit.position, Hn, false)
		else:
			# Stage C: Top ledge mantle OR convex outside corner wrap
			var DidWrap: bool = false
			if ClimbWallNormal.dot(UpWorld) > -0.5 and StepLen > 0.0005 and (StepVec / StepLen).dot(UpWorld) > 0.35:
				var LedgeOrigin: Vector3 = NextCenter + UpWorld * (P.height * 1.15 * P.scale) + Heading() * (P.rad * 2.2 * P.scale)
				var LedgeHit: Dictionary = Collisionhelpers.Raycast(SpaceState, LedgeOrigin, -UpWorld * (P.height * 2.5 * P.scale), 1, false, true, "climb_ledge")
				if LedgeHit.has("hit") and (LedgeHit.normal as Vector3).normalized().dot(UpWorld) > 0.55:
					Landfromclimb(LedgeHit.position, LedgeHit.normal, 1.5)
					return

			if StepLen > 0.0005:
				var StepDir: Vector3 = StepVec / StepLen
				for DepthMult in [1.15, 1.85]:
					var EdgeOrigin: Vector3 = NextCenter + Heading() * (P.rad * DepthMult * P.scale)
					var WrapHit: Dictionary = Collisionhelpers.Raycast(SpaceState, EdgeOrigin, -StepDir * (P.rad * 2.8 * P.scale + StepLen), 1, false, true, "climb_convex")
					if WrapHit.has("hit"):
						var HnW: Vector3 = (WrapHit.normal as Vector3).normalized()
						if HnW.dot(UpWorld) > 0.6:
							Landfromclimb(WrapHit.position, HnW, 1.2)
							return
						Transitionclimbsurface(WrapHit.position, HnW, false)
						DidWrap = true
						break

			if not DidWrap:
				Playermovement.Aligntogravity(self)
				State = Constants.State.Airborne
				AnimName = "Fall"
				return

	Spd = Vector3(0.0, ClimbV, ClimbH)
	Gspd = Worldvec(Spd)
	AnimName = "WallClimb" if SmoothMag > 0.06 else "WallClimbIdle"
	set_meta("_climb_move_blend", SmoothMag)
	set_meta("_climb_look_vec", ClimbVelSmooth)
	var AnimDir: float = -1.0 if (ClimbVelSmooth.y < -0.15 and absf(ClimbVelSmooth.y) >= absf(ClimbVelSmooth.x)) else 1.0
	set_meta("_climb_anim_spd", AnimDir * clampf(0.7 + SmoothMag * 0.65, 0.7, 1.35))

func Checkbounce() -> bool:
	if not Capable(&"CanBounce"):
		return false
	if Flag.ball_aura:
		RollAction = "Bounce"
		if AppInput.button_press.get("roll", false):
			State = Constants.State.Bounce
			AnimName = "Roll"
			Spd.x *= 0.75
			if Flag.bounce2 == true:
				Spd.y = -7.0
			else:
				Spd.y = -5.0
			AnimSpeed = -Spd.y
			return true
	return false

func Checkairkick() -> bool:
	if not Capable(&"CanAirKick") or not Flag.air_kick:
		return false

	TertiaryAction = "AirKick"
	if AppInput.button_press.get("tertiary_action", false):
		Award(200)
		State = Constants.State.AirKick
		Uncurl()
		if Inputmanager.Anamag(self) <= 0.0:
			AnimName = "AirKickUp"
			Spd = Vector3(0.2, 2.65, 0.0)
			AirKickTimer = 60.0
		else:
			AnimName = "AirKick"
			Spd = Vector3(4.5, 1.425, 0.0)
			AirKickTimer = 120.0
		return true
	return false

func Checkskid() -> bool:
	if IsBoosting:
		return false
	var Analogue = Inputmanager.Analogue(self)
	var HasControl = Analogue[0]
	var AnalogueTurn = Analogue[1]
	if HasControl:
		return absf(AnalogueTurn) > deg_to_rad(135.0)
	return false

func Checkstopskid() -> bool:
	if Spd.x <= 0.01:
		Spd = Vectorhelpers.Setx(Spd, 0.0)
		return true
	else:
		var Analogue = Inputmanager.Analogue(self)
		var HasControl = Analogue[0]
		var AnalogueTurn = Analogue[1]
		if HasControl:
			return absf(AnalogueTurn) <= deg_to_rad(135.0)
		return false

func Checkstartwalk() -> bool:
	var Analogue = Inputmanager.Analogue(self)
	var HasControl = Analogue[0]
	if HasControl or absf(Spd.x) > P.slide_speed:
		State = Constants.State.Walk
		return true
	return false

func Checkstopwalk() -> bool:
	var Analogue = Inputmanager.Analogue(self)
	var HasControl = Analogue[0]
	if HasControl or absf(Spd.x) > 0.01:
		return false
	State = Constants.State.Idle
	return true

func Cancelboost(WaitRelease: bool = false) -> void:
	var WasAirBoostAnim: bool = (AnimName == "AirBoost")
	IsBoosting = false
	Flag["boost_aura"] = false
	if State == Constants.State.Boost:
		State = Walkstate()
	elif State == Constants.State.Airboost:
		State = Constants.State.Airborne
	if WaitRelease:
		AirBoostWaitRelease = true
	if BoostLoopSfxActive:
		Soundmanager.Stopsfx(self, "BoostLoop", 0.14)
		BoostLoopSfxActive = false
	if WasAirBoostAnim and State == Constants.State.Airborne:
		AnimName = "Fall"

func Spawnboostshockwave() -> void:
	if BoostShockwaveScene == null:
		const RING_PATH := "res://scenes/effects/Shockwave.tscn"
		if ResourceLoader.exists(RING_PATH):
			BoostShockwaveScene = load(RING_PATH) as PackedScene
	if BoostShockwaveScene == null:
		return
	var LocalRing := BoostShockwaveScene.instantiate() as Node3D
	if LocalRing == null:
		return
	var SceneTreeRef := get_tree()
	var Host: Node = SceneTreeRef.current_scene if (SceneTreeRef != null and SceneTreeRef.current_scene != null) else get_parent()
	if Host == null:
		LocalRing.queue_free()
		return
	var SpawnBasis: Basis = Visual.global_basis.orthonormalized() if Visual != null else global_basis.orthonormalized()
	var SpawnPos: Vector3 = (Visual.global_transform * Vector3(0.0, 0.35, 0.35)) if Visual != null else (global_position + Vector3(0.0, 0.35, 0.0))
	Host.add_child(LocalRing)
	LocalRing.global_transform = Transform3D(SpawnBasis, SpawnPos)
	var BoostCol: Color = Boosthudcolor()
	if LocalRing.has_method("Setup"):
		LocalRing.Setup(BoostCol, 1.18 if IsSuperSonic else 1.0, 1.25 if IsSuperSonic else 1.0)

func Startboostfx(PlayShake: bool = true) -> void:
	Soundmanager.Sound(self, "BoostStart")
	Spawnboostshockwave()
	if not BoostLoopSfxActive:
		Soundmanager.Sound(self, "BoostLoop")
		BoostLoopSfxActive = true
	if BoostVoiceCd <= 0.0:
		Soundmanager.Voice(self, "Boost")
		BoostVoiceCd = 1.8
	if PlayShake:
		Shake(BoostStartShakeIntensity, BoostStartShakeDecay)

func Checkboost() -> bool:
	if not Capable(&"CanBoost"):
		return false
	if not Inputmanager.Controllable(self) or Scripted():
		return false
	if SpringTimer > 0.0 or DashpanelTimer > 0.0 or DashringTimer > 0.0:
		return false
	var HasBoostEnergy: bool = IsSuperSonic or BoostEnergy >= BoostMinStartEnergy
	if not HasBoostEnergy:
		return false
	var Mult: float = 1.25 if IsSuperSonic else 1.0
	if State == Constants.State.Walk:
		var IsMoving: bool = AppInput.stick_mag > 0.15 or absf(Spd.x) > 0.35
		if bool(AppInput.button.get("boost", false)) and IsMoving:
			State = Constants.State.Boost
			Spd.x = maxf(Spd.x, BoostSpeed * Mult)
			IsBoosting = true
			Flag["boost_aura"] = true
			Startboostfx(true)
			AnimName = "Mach"
			return true
	elif State == Constants.State.Airborne:
		if not Capable(&"CanAirBoost"):
			return false
		var BoostTriggered: bool = bool(AppInput.button_press.get("boost", false)) or (bool(AppInput.button.get("boost", false)) and not AirBoostWaitRelease)
		if BoostTriggered and not AirBoostUsed:
			AirBoostUsed = true
			if not IsSuperSonic:
				BoostEnergy = maxf(BoostEnergy - minf(BoostAirCost, maxf(BoostEnergy - 3.0, 0.0)), 0.0)
				BoostRegenDelay = 0.45
			Uncurl()
			State = Constants.State.Airboost
			Spd.x = maxf(Spd.x, BoostAirSpeed * Mult)
			Spd.y = 2.2
			IsBoosting = true
			Flag["boost_aura"] = true
			Startboostfx(false)
			Shake(BoostStartShakeIntensity * 0.85, BoostStartShakeDecay * 1.1)
			AnimName = "AirBoost"
			ResetAnim = true
			return true
	return false

func Updateboost() -> void:
	var DtStep: float = 1.0 / float(Constants.Framerate)
	BoostVoiceCd = maxf(BoostVoiceCd - DtStep, 0.0)
	if Flag.grounded or State in [Constants.State.Walk, Constants.State.Idle, Constants.State.Roll, Constants.State.Spindash, Constants.State.Skid, Constants.State.Drift, Constants.State.Rail, Constants.State.Pulley, Constants.State.WallClimb, Constants.State.Homing, Constants.State.Bounce, Constants.State.Boost, Constants.State.SuperFly] or SpringTimer > 0.0 or DashringTimer > 0.0:
		AirBoostUsed = false
		if State != Constants.State.Airborne and State != Constants.State.Airboost:
			AirBoostWaitRelease = false

	if not bool(AppInput.button.get("boost", false)) and State != Constants.State.Boost and State != Constants.State.Airboost:
		AirBoostWaitRelease = false

	if SpringTimer > 0.0 or DashpanelTimer > 0.0 or DashringTimer > 0.0 or Scripted():
		Cancelboost(true)
		return

	var BoostHeld: bool = Capable(&"CanBoost") and Inputmanager.Controllable(self) and bool(AppInput.button.get("boost", false))
	var Mult: float = 1.25 if IsSuperSonic else 1.0
	var TargetGround: float = BoostSpeed * Mult

	if State == Constants.State.Rail:
		if BoostHeld and (IsBoosting or IsSuperSonic or BoostEnergy >= BoostMinStartEnergy):
			if not IsBoosting:
				Startboostfx(true)
				Spd.x = maxf(Spd.x, TargetGround)
			elif Spd.x < TargetGround:
				Spd.x = TargetGround
			IsBoosting = true
			Flag["boost_aura"] = true
		else:
			Cancelboost(false)
	elif State == Constants.State.SuperFly:
		if BoostHeld and IsSuperSonic:
			if not IsBoosting:
				Startboostfx(true)
				Spd.x = maxf(Spd.x, SuperFlyBoostSpeed * 0.85)
			IsBoosting = true
			Flag["boost_aura"] = true
		else:
			Cancelboost(false)
	elif (State == Constants.State.Fly and IsSuperSonic and CharacterId == "tails") or (State == Constants.State.Glide and IsSuperSonic and CharacterId == "knuckles"):
		if BoostHeld:
			if not IsBoosting:
				Startboostfx(true)
			IsBoosting = true
			Flag["boost_aura"] = true
		else:
			Cancelboost(false)
	elif State == Constants.State.Drift:
		if BoostHeld and (IsBoosting or IsSuperSonic or BoostEnergy >= BoostMinStartEnergy):
			if not IsBoosting:
				Startboostfx(true)
			IsBoosting = true
			Flag["boost_aura"] = true
		else:
			Cancelboost(false)
	elif State == Constants.State.Boost or State == Constants.State.Airboost:
		if not BoostHeld:
			Cancelboost(false)
		else:
			IsBoosting = true
			Flag["boost_aura"] = true
	else:
		if IsBoosting or Flag.get("boost_aura", false) or BoostLoopSfxActive:
			Cancelboost(false)

	if IsSuperSonic:
		BoostEnergy = BoostMaxEnergy
		BoostRegenDelay = 0.0
	elif IsBoosting:
		BoostRegenDelay = 0.45
		var Drain: float = BoostDrainRate * (1.25 if State == Constants.State.Airboost else 1.0)
		BoostEnergy = maxf(BoostEnergy - Drain * DtStep, 0.0)
		if BoostEnergy <= 0.0:
			Cancelboost(true)
	else:
		if BoostRegenDelay > 0.0:
			BoostRegenDelay = maxf(BoostRegenDelay - DtStep, 0.0)
		elif BoostPassiveRegen > 0.0:
			BoostEnergy = minf(BoostEnergy + BoostPassiveRegen * DtStep, BoostMaxEnergy)

func Checkmoves(ObjectInstance) -> bool:
	match State:
		Constants.State.Idle:
			return Checklightspeeddash(ObjectInstance) or Checksuperfly() or Checkjump() or Checkspindash() or Checkstartwalk()
		Constants.State.Walk:
			if Checklightspeeddash(ObjectInstance) or Checksuperfly() or Checkjump() or Playerdrift.Checkstartdrift(self) or Checkboost() or Checkspindash() or Checkstopwalk():
				return true
			else:
				if Spd.x > P.jog_speed and Checkskid():
					State = Constants.State.Skid
					Soundmanager.Sound(self, "Skid")
					return true
			return false
		Constants.State.Boost:
			if Checklightspeeddash(ObjectInstance) or Checksuperfly() or Checkjump() or Playerdrift.Checkstartdrift(self) or Checkstopwalk():
				return true
			if not Inputmanager.Controllable(self) or not bool(AppInput.button.get("boost", false)) or SpringTimer > 0.0 or DashpanelTimer > 0.0 or DashringTimer > 0.0:
				Cancelboost(false)
				State = Walkstate()
				return true
			return false
		Constants.State.Drift:
			if Checklightspeeddash(ObjectInstance) or Checksuperfly() or Checkjump():
				return true
			return Playerdrift.Checkexitdrift(self)
		Constants.State.Airboost:
			if Checklightspeeddash(ObjectInstance) or Checktailsfly() or Checkknucklesglide() or Checksuperfly() or Checkhomingattack(ObjectInstance) or Checkbounce():
				return true
			if not Inputmanager.Controllable(self) or not bool(AppInput.button.get("boost", false)) or SpringTimer > 0.0 or DashpanelTimer > 0.0 or DashringTimer > 0.0:
				Cancelboost(false)
				State = Constants.State.Airborne
				AnimName = "Fall"
				return true
			return false
		Constants.State.Skid:
			if Checklightspeeddash(ObjectInstance) or Checkjump() or Checkspindash():
				return true
			else:
				if Checkstopskid():
					State = Walkstate()
					return true
			return false
		Constants.State.Roll:
			if Checklightspeeddash(ObjectInstance) or Checkjump() or Checkuncurl():
				return true
			else:
				if Spd.x < P.run_speed:
					if Flag.ceiling_clip:
						Spd.x = P.run_speed
					else:
						State = Walkstate()
						Uncurl()
						return true
			return false
		Constants.State.Spindash:
			if Checklightspeeddash(ObjectInstance):
				return true
			else:
				RollAction = "Spindash"
				if AppInput.button.get("roll", false):
					if SpindashSpeed < 10.0:
						SpindashSpeed += 0.4
				else:
					if Capable(&"CanRoll"):
						State = Constants.State.Roll
						Curl()
					else:
						State = Walkstate()
						Uncurl()
					Spd.x = SpindashSpeed
					Soundmanager.Stopsfx(self, "SpindashCharged")
					Soundmanager.Sound(self, "SpindashRelease")
					return true
			return false
		Constants.State.Airborne:
			if Checklightspeeddash(ObjectInstance):
				return true
			if Checkboost():
				return true
			if Checktailsfly() or Checkknucklesglide() or Checksuperfly():
				return true
			return Checkhomingattack(ObjectInstance) or Checkbounce() or Checkairkick()
		Constants.State.SuperFly:
			RollAction = "Cancel"
			if AppInput.button_press.get("roll", false) or AppInput.button_press.get("super_fly", false):
				AppInput.button_press["super_fly"] = false
				Cancelboost(false)
				SuperFlyTakeoffFrames = 0
				State = Constants.State.Airborne
				AnimName = "Fall"
				return true
			return Checklightspeeddash(ObjectInstance)
		Constants.State.Fly:
			JumpAction = "Fly"
			RollAction = "Cancel"
			return Checklightspeeddash(ObjectInstance)
		Constants.State.Glide:
			JumpAction = "Glide"
			RollAction = "Cancel"
			return Checklightspeeddash(ObjectInstance)
		Constants.State.WallClimb:
			JumpAction = "WallJump"
			RollAction = "Drop"
			return false
		Constants.State.Homing:
			if HomingObj == null:
				if Checklightspeeddash(ObjectInstance):
					return true
			else:
				JumpAction = "Jump"
			return false
		Constants.State.Bounce:
			RollAction = "Bounce"
			return Checklightspeeddash(ObjectInstance) or Checkhomingattack(ObjectInstance)
		Constants.State.LightSpeedDash:
			SecondaryAction = "LightSpeedDash"
			return false
		Constants.State.AirKick:
			return Checklightspeeddash(ObjectInstance)
		Constants.State.Rail:
			JumpAction = "Jump"
			if AppInput.button_press.get("jump", false):
				if Playerrail.Checkswitch(self):
					Soundmanager.Sound(self, "Jump")
					Soundmanager.Voice(self, "Jump")
					return true
				elif RailSwitchLerp < 1.0:
					return true
				elif Playerrail.Checktrick(self):
					Soundmanager.Sound(self, "Jump")
					Soundmanager.Voice(self, "Jump")
					return true
				else:
					return Checkjump()
			return false
		Constants.State.Pulley:
			JumpAction = "Jump"
			if AppInput.button_press.get("jump", false) and CustomPulley != null and is_instance_valid(CustomPulley):
				if CustomPulley.AllowJumpOff:
					CustomPulley.Jumpoff(self)
					return true
			return false
	return false

func Pointinwater(CheckPos: Vector3) -> bool:
	if WaterHasBounds and not WaterAabb.grow(1.5).has_point(CheckPos):
		return false
	if SpaceState == null:
		return false
	if WaterPointQuery == null:
		WaterPointQuery = PhysicsPointQueryParameters3D.new()
		WaterPointQuery.collision_mask = 8
		WaterPointQuery.collide_with_areas = true
		WaterPointQuery.collide_with_bodies = false
	WaterPointQuery.position = CheckPos
	return SpaceState.intersect_point(WaterPointQuery).size() > 0

func Updatesection() -> void:
	if not is_inside_tree():
		return
	var Found: Gate = null
	for GateNode in get_tree().get_nodes_in_group("SectionGate"):
		var G := GateNode as Gate
		if G == null:
			continue
		var Inside: bool = G.Contains(Pos)
		G.Setinside(Inside)
		if Found == null and Inside:
			Found = G
	ActiveSection = Found
	if ActiveSection == null:
		return
	var AxisDir: Vector3 = ActiveSection.Axisdir()
	var SideDir: Vector3 = ActiveSection.Sidedir()
	# Aim the camera straight at the player from the box's side
	var LookInto: Vector3 = -SideDir
	CameraYaw = lerp_angle(CameraYaw, atan2(-LookInto.x, -LookInto.z), 0.16)
	CameraPitch = lerpf(CameraPitch, ActiveSection.CamPitch, 0.16)
	# Only left/right input is allowed inside the 2D box
	AppInput.stick_y = 0.0
	AppInput.stick_mag = absf(AppInput.stick_x)
	# Let Automation drive orientation and velocity on loops/ramps while keeping the 2D camera
	if ActiveAutomation != null and is_instance_valid(ActiveAutomation):
		return
	# Keep velocity and facing strictly along the 2D left/right axis
	var WVel: Vector3 = Worldvec(Spd)
	var Horiz: float = WVel.dot(AxisDir)
	var Planar := AxisDir * Horiz + Vector3.UP * WVel.y
	var FaceSign: float = 0.0
	# Keep facing aligned with velocity while moving/skidding so reversing input triggers Skid
	if absf(Horiz) > 0.05:
		FaceSign = 1.0 if Horiz > 0.0 else -1.0
	elif absf(AppInput.stick_x) > 0.15:
		var ScreenSign: float = -1.0 if ActiveSection.InvertSide else 1.0
		FaceSign = ScreenSign if AppInput.stick_x > 0.0 else -ScreenSign
	else:
		FaceSign = 1.0 if Heading().dot(AxisDir) >= 0.0 else -1.0
	var FaceFwd: Vector3 = AxisDir * FaceSign
	var FaceUp: Vector3 = Upvec().normalized()
	if absf(FaceUp.dot(FaceFwd)) > 0.9:
		FaceUp = Vector3.UP
	var FaceRight: Vector3 = FaceFwd.cross(FaceUp)
	if FaceRight.length_squared() > 0.001:
		FaceRight = FaceRight.normalized()
		FaceUp = FaceRight.cross(FaceFwd).normalized()
		Setangle(Basis(FaceFwd, FaceUp, FaceRight))
	Spd = Localvec(Planar)

func Updateautomation() -> void:
	if not is_inside_tree():
		return
	if AutomationSkip != null and (not is_instance_valid(AutomationSkip) or not AutomationSkip.Contains(Pos)):
		AutomationSkip = null
	if ActiveAutomation != null:
		var StillInside: bool = is_instance_valid(ActiveAutomation) and ActiveAutomation.Contains(Pos)
		if not StillInside or not Flag.grounded:
			if not Flag.grounded and is_instance_valid(ActiveAutomation):
				AutomationSkip = ActiveAutomation
			ActiveAutomation = null
	if ActiveAutomation == null and Flag.grounded and not DeathFreeze and State in [Constants.State.Idle, Constants.State.Walk, Constants.State.Boost, Constants.State.Roll]:
		for NodeCur in get_tree().get_nodes_in_group("Automation"):
			var Auto := NodeCur as Automation
			if Auto == null or Auto == AutomationSkip:
				continue
			if Auto.Contains(Pos):
				ActiveAutomation = Auto
				# Match whichever direction the player entered from so two-way tracks and loops both work
				AutomationDir = -1.0 if Heading().dot(Auto.Forward()) < 0.0 else 1.0
				break
	if ActiveAutomation == null:
		return
	var AutoNode := ActiveAutomation as Automation
	if AutoNode.LockInput:
		AppInput.stick_x = 0.0
		AppInput.stick_y = 0.0
		AppInput.stick_mag = 0.0
	if not AutoNode.AllowBoost:
		AppInput.button["boost"] = false
		AppInput.button_press["boost"] = false
	if not AutoNode.AllowJump:
		AppInput.button["jump"] = false
		AppInput.button_press["jump"] = false
	var TargetB: Basis = AutoNode.Targetbasis()
	if AutomationDir < 0.0:
		TargetB = Basis(-TargetB.x, TargetB.y, -TargetB.z)
	var BlendB: Basis = Ang.orthonormalized().slerp(TargetB.orthonormalized(), 0.35)
	Setangle(BlendB)
	Spd.x = maxf(Spd.x, AutoNode.DriveSpeed)
	Spd.z = 0.0
	if State == Constants.State.Idle:
		State = Constants.State.Walk

func Update() -> void:
	if not is_inside_tree():
		return

	if IsFatalHurt and State != Constants.State.Hurt and State != Constants.State.Dead:
		Die()
		return

	LastTurn = 0.0
	Inputmanager.Update(self)
	Updatesection()
	Updateautomation()
	if SuperSystem != null:
		SuperSystem.Updatephysics(self, 1.0 / float(Constants.Framerate))
	var PrevInvincibility: float = InvincibilityTime
	InvincibilityTime = maxf(InvincibilityTime - 1.0, 0.0)
	SpeedShoesTime = maxf(SpeedShoesTime - 1.0, 0.0)
	if PulleyGraceTimer > 0:
		PulleyGraceTimer -= 1
		if PulleyGraceTimer <= 0:
			PulleyGrace = null
	if PrevInvincibility > 0.0 and InvincibilityTime == 0.0 and PowerupManager:
		PowerupManager.Disableinvincibility()
	if PowerupManager:
		PowerupManager.Update(1.0 / Constants.Framerate)
	if State == Constants.State.Rail and not RailIsSwitching:
		MusicId = "Grind"
		MusicVolume = clampf(sqrt(absf(Spd.x) / 8.0) + 0.25, 0.4, 1.0)
	elif IsSuperSonic:
		MusicId = SuperMusicId
		MusicVolume = 1.0
	elif InvincibilityTime > 0.0:
		MusicId = "Invincibility"
		MusicVolume = 1.0
	elif SpeedShoesTime > 0.0:
		MusicId = "Speedshoes"
		MusicVolume = 1.0
	else:
		MusicId = LevelMusicId
		MusicVolume = LevelMusicVolume
	if MusicManager:
		MusicManager.Update(MusicId, MusicVolume, MusicReset)
		MusicReset = false
	if State != Constants.State.Transform and not Scripted():
		var ObjMgr = Dseobjectmanager.Instance
		if ObjMgr == null:
			ObjMgr = get_tree().get_first_node_in_group("DSEObjectManager")
		if State != Constants.State.Dead and not DeathFreeze and not IsFatalHurt:
			Checkmoves(ObjMgr)
	if State != Constants.State.Dead and not DeathFreeze and not IsFatalHurt:
		Updateboost()
	var WasUnderwater: bool = UnderwaterPrev
	Flag.underwater = Pointinwater(Pos + Upvec() * (P.height * P.scale))
	UnderwaterPrev = Flag.underwater
	if WaterSplashBurst == null:
		Resolvelevelrefs()
	var InWaterBody: bool = Pointinwater(Pos + Upvec() * 0.25)
	if InWaterBody != InWaterBodyPrev:
		var SplashPos := Vector3(Pos.x, WaterSurfaceY + 0.05, Pos.z)
		if WaterSplashBurst and is_instance_valid(WaterSplashBurst):
			WaterSplashBurst.global_position = SplashPos
			WaterSplashBurst.restart()
			WaterSplashBurst.emitting = true
		if WaterSplashRing and is_instance_valid(WaterSplashRing):
			WaterSplashRing.global_position = SplashPos
			WaterSplashRing.restart()
			WaterSplashRing.emitting = true
		if WaterSplashMist and is_instance_valid(WaterSplashMist):
			WaterSplashMist.global_position = SplashPos
			WaterSplashMist.restart()
			WaterSplashMist.emitting = true
	InWaterBodyPrev = InWaterBody
	if WaterWakeSpray and is_instance_valid(WaterWakeSpray):
		var IsWaterRunning: bool = bool(Flag.get("water_run", false))
		if (InWaterBody or IsWaterRunning) and Spd.length() > 0.6:
			WaterWakeSpray.global_position = Vector3(Pos.x, WaterSurfaceY + 0.04, Pos.z)
			WaterWakeSpray.emitting = true
		else:
			WaterWakeSpray.emitting = false
	if WaterSplashMist and is_instance_valid(WaterSplashMist) and bool(Flag.get("water_run", false)) and Spd.length() > 0.8:
		WaterSplashMist.global_position = Vector3(Pos.x, WaterSurfaceY + 0.08, Pos.z)
		WaterSplashMist.emitting = true
	if WaterShaderMat != null:
		var IsWr: bool = bool(Flag.get("water_run", false))
		if InWaterBody or IsWr or (Flag.grounded and absf(Pos.y - WaterSurfaceY) < 0.8 and (not WaterHasBounds or WaterAabb.grow(2.0).has_point(Pos))):
			WaterShaderMat.set_shader_parameter("player_ripple_pos", Vector3(Pos.x, WaterSurfaceY, Pos.z))
			WaterShaderMat.set_shader_parameter("player_ripple_strength", clampf(0.25 + Spd.length() * (0.45 if IsWr else 0.25), 0.2, 2.2))
			var HVel: Vector3 = Worldvec(Vector3(Spd.x, 0.0, Spd.z))
			var MoveDir: Vector3 = HVel.normalized() if HVel.length_squared() > 0.001 else Heading()
			WaterShaderMat.set_shader_parameter("player_move_dir", MoveDir)
			var WrTarget: float = clampf(0.6 + Spd.length() * 0.45, 0.6, 1.8) if IsWr else 0.0
			var WrCur: float = float(WaterShaderMat.get_shader_parameter("player_water_run"))
			WaterShaderMat.set_shader_parameter("player_water_run", lerpf(WrCur, WrTarget, 0.25 if IsWr else 0.14))
		else:
			WaterShaderMat.set_shader_parameter("player_ripple_strength", 0.0)
			var WrCur2: float = float(WaterShaderMat.get_shader_parameter("player_water_run"))
			if WrCur2 > 0.005:
				WaterShaderMat.set_shader_parameter("player_water_run", lerpf(WrCur2, 0.0, 0.12))
			else:
				WaterShaderMat.set_shader_parameter("player_water_run", 0.0)
	if FxSkidDust and is_instance_valid(FxSkidDust):
		if State == Constants.State.Drift and Flag.grounded and not InWaterBody and Spd.length() > 0.35:
			FxSkidDust.color = Dustcolor(Floormaterial())
			FxSkidDust.global_position = Pos + Upvec() * 0.08 - Heading() * 0.28 + Rightvec() * (DriftDir * 0.22)
			FxSkidDust.direction = (-Heading() * 0.65 + Rightvec() * (DriftDir * 0.55) + Upvec() * 0.45).normalized()
			FxSkidDust.scale_amount_min = 0.62
			FxSkidDust.scale_amount_max = 1.22
			FxSkidDust.initial_velocity_min = 1.1
			FxSkidDust.initial_velocity_max = 2.4
			FxSkidDust.emitting = true
		elif State == Constants.State.Skid and Flag.grounded and not InWaterBody and Spd.length() > 0.35:
			FxSkidDust.color = Dustcolor(Floormaterial())
			FxSkidDust.global_position = Pos + Upvec() * 0.08
			FxSkidDust.direction = Vector3(0.0, 0.85, 0.0)
			FxSkidDust.scale_amount_min = 0.45
			FxSkidDust.scale_amount_max = 0.90
			FxSkidDust.initial_velocity_min = 0.65
			FxSkidDust.initial_velocity_max = 1.65
			FxSkidDust.emitting = true
		else:
			FxSkidDust.emitting = false
	if Flag.underwater and not WasUnderwater:
		if Shield in ["Thunder", "ThunderShield", "Electric", "Lightning", "Magnet", "MagnetShield"]:
			Shield = null
			if PowerupManager:
				PowerupManager.Disableallshields()
			Soundmanager.Sound(self, "LoseShields")
	if Flag.underwater:
		if State == Constants.State.Roll:
			Spd.x += Spd.x * -0.06
		else:
			Spd.x += Spd.x * -0.03
	if SpringTimer > 0.0:
		SpringTimer -= 1.0
		if SpringTimer <= 0.0:
			SpringTimer = 0.0
			Flag.scripted_spring = false
	InvulnerabilityTime = maxf(InvulnerabilityTime - 1.0, 0.0)
	if DashpanelTimer > 0.0:
		DashpanelTimer = maxf(DashpanelTimer - 1.0, 0.0)
	if DashringTimer > 0.0:
		DashringTimer = maxf(DashringTimer - 1.0, 0.0)
	if RailDebounce > 0:
		RailDebounce = maxi(RailDebounce - 1, 0)
	if DashAuraTimer > 0.0:
		DashAuraTimer = maxf(DashAuraTimer - 1.0, 0.0)
		if DashAuraTimer <= 0.0:
			Flag.dash_aura = false
	if RailTrick > 0.0:
		RailTrick = maxf(RailTrick - 0.015, 0.0)
	if RailSwitchTimer > 0.0:
		RailSwitchTimer = maxf(RailSwitchTimer - (1.0 / Constants.Framerate), 0.0)
	if State != Constants.State.Rail:
		RailIsSwitching = false
		RailSwitchLerp = 1.0
	elif RailIsSwitching:
		Syncrailswitchfromanim()
	elif RailSwitchLerp < 1.0:
		if AnimName == "RailLand" and Animationmanager.Currentanim(self) == "RailLand" and Animationmanager.Cliplength(self) > 0.001:
			if Animationmanager.Isclipfinished(self, 0.02):
				RailSwitchLerp = 1.0
			else:
				RailSwitchLerp = clampf(Animationmanager.Clipposition(self) / Animationmanager.Cliplength(self), 0.0, 1.0)
		else:
			RailSwitchLerp = minf(RailSwitchLerp + (1.0 / Constants.Framerate) * 8.0, 1.0)

	if RingSpillTimer > 0:
		RingSpillTimer -= 1
		if RingSpillTimer <= 0:
			Spill()

	if State != Constants.State.Idle:
		Resetidlestate()
	if State != Constants.State.Walk and State != Constants.State.Boost:
		DriftEndAnimActive = false
		DriftEndAnimTimer = 0.0

	match State:
		Constants.State.Idle:
			Playermovement.Rotation(self)
			Playermovement.Rotatedbygravity(self)
			Playeracceleration.Getacceleration(self)
			if not Playerrail.Colliderails(self):
				Playercollision.Run(self)
				if not Flag.grounded:
					Resetidlestate()
					State = Constants.State.Airborne
					AnimName = "Fall"
				else:
					Updateidleanim()
		Constants.State.Walk:
			Playeracceleration.Getacceleration(self)
			if not Playerrail.Colliderails(self):
				Playercollision.Run(self)
				if not Flag.grounded:
					State = Constants.State.Airborne
					AnimName = "Fall"
				elif not Playerdrift.Shouldkeependanim(self):
					AnimName = "Run"
					var SlipFactor: float = sqrt(FrictMult)
					var AccFactor: float = minf(absf(Spd.x) / P.crash_speed, 1.0)
					AnimSpeed = Lerpf(Spd.x / SlipFactor + (1.0 - SlipFactor) * 2.0, Spd.x, AccFactor)
		Constants.State.Boost:
			Playeracceleration.Getacceleration(self)
			var BoostMult: float = 1.25 if IsSuperSonic else 1.0
			var TargetBoostSpd: float = BoostSpeed * BoostMult
			if Spd.x > TargetBoostSpd * 1.5:
				Spd.x = TargetBoostSpd * 1.5
			elif Spd.x < TargetBoostSpd:
				Spd.x = TargetBoostSpd
			IsBoosting = true
			Flag["boost_aura"] = true
			if not Playerrail.Colliderails(self):
				Playercollision.Run(self)
				if not Flag.grounded:
					var PrevW: Vector3 = Worldvec(Spd)
					var UpDir: Vector3 = -Gravity.normalized()
					if UpDir.length_squared() > 0.001 and Upvec().dot(UpDir) < 0.98:
						Setangle(Cframehelpers.Fromtorotation(Upvec(), UpDir) * Ang)
						var NewL: Vector3 = Localvec(PrevW)
						NewL.y = minf(NewL.y, 1.35)
						Spd = NewL
					State = Constants.State.Airboost
					AnimName = "AirBoost"
				elif not Playerdrift.Shouldkeependanim(self):
					AnimName = "Mach"
					AnimSpeed = 5.0
		Constants.State.Airboost:
			Playeracceleration.Airacceleration(self)
			Playermovement.Aligntogravity(self, true)
			Playermovement.Rotation(self)
			Playermovement.Rotatedbygravity(self)
			IsBoosting = true
			Flag["boost_aura"] = true
			Flag.dash_aura = false
			Flag.ball_aura = false
			var AirMult: float = 1.25 if IsSuperSonic else 1.0
			var AirboostMinSpeed: float = BoostAirSpeed * 0.9 * AirMult
			var AirboostMaxSpeed: float = BoostSpeed * 2.0 * AirMult
			if Spd.x >= 0.0 and Spd.x < AirboostMinSpeed:
				Spd.x = lerpf(Spd.x, AirboostMinSpeed, 0.22)
			Spd.x = clampf(Spd.x, -AirboostMaxSpeed, AirboostMaxSpeed)
			if not Playerrail.Colliderails(self):
				Playercollision.Run(self)
				if not Flag.grounded:
					AnimName = "AirBoost"
				else:
					Land()
					if bool(AppInput.button.get("boost", false)):
						State = Constants.State.Boost
						AnimName = "Mach"
					else:
						Cancelboost(false)
						State = Walkstate()
		Constants.State.Skid:
			Playermovement.Skidspeed(self)
			if not Playerrail.Colliderails(self):
				Playercollision.Run(self)
				if not Flag.grounded:
					State = Constants.State.Airborne
					AnimName = "Fall"
				else:
					AnimName = "Skid"
		Constants.State.Spindash:
			Playermovement.Rotation(self)
			Playermovement.Skidspeed(self)
			if not Playerrail.Colliderails(self):
				Playercollision.Run(self)
				if not Flag.grounded:
					State = Constants.State.Airborne
					Soundmanager.Stopsfx(self, "SpindashCharged")
					AnimName = "Roll"
					AnimSpeed = Spd.length()
				else:
					AnimName = "Spindash"
					AnimSpeed = SpindashSpeed
		Constants.State.Roll:
			Playermovement.Rotation(self)
			Playermovement.Inertia(self)
			if not Playerrail.Colliderails(self):
				Playercollision.Run(self)
				if not Flag.grounded:
					State = Constants.State.Airborne
				AnimName = "Roll"
				if Flag.grounded:
					AnimSpeed = Spd.x
				else:
					AnimSpeed = Spd.length()
		Constants.State.Airborne:
			Playeracceleration.Airacceleration(self)
			if SpringTimer <= 0.0 and DashringTimer <= 0.0:
				Playermovement.Aligntogravity(self)

			var ObjMgr = Dseobjectmanager.Instance
			HomingObj = Playerhomingattack.Homingobject(self, ObjMgr) if Canhomingattack() else null
			var FallYsp: float = -Spd.y
			Flag.grounded = false
			if not Playerrail.Colliderails(self):
				Playercollision.Run(self)
				if Flag.grounded:
					if absf(Spd.x) < P.jog_speed:
						if FallYsp > 2.0:
							AnimName = "Land"
						else:
							AnimName = "Idle"
						Spd.x = 0.0
						State = Constants.State.Idle
					else:
						State = Walkstate()
					Land()
					if FallYsp > 0.0:
						Soundmanager.Setsoundvolume(self, "Land", FallYsp / 5.0)
						Soundmanager.Sound(self, "Land")
				else:
					if AnimName == null or (not AnimName in ["Roll", "AirBoost", "Spring", "SpringStart", "DashRing", "RainbowRing", "DashRamp", "FallSpeed", "AirKick", "AirKickUp", "PulleyEnd"] and not AnimName.begins_with("Hurt") and not AnimName.begins_with("Trick") and not AnimName.begins_with("Homing")) or (AnimName == "AirBoost" and not Isairboosting()):
						AnimName = "Fall"
		Constants.State.Homing:
			var StopHoming = Playerhomingattack.Runhoming(self, null)
			if State == Constants.State.Homing:
				AnimSpeed = Spd.x
				Flag.grounded = false
				Playermovement.Aligntogravity(self)
				if not Playerrail.Colliderails(self):
					Playercollision.Run(self)
					if Flag.grounded:
						State = Walkstate()
						Land()
					else:
						if StopHoming or (HomingObj != null and Spd.length() < 2.5):
							State = Constants.State.Airborne
							Uncurl()
							AnimName = "Fall"
		Constants.State.Bounce:
			Playeracceleration.Airacceleration(self)
			Flag.grounded = false
			Playermovement.Aligntogravity(self)
			if not Playerrail.Colliderails(self):
				Playercollision.Run(self)
				if Flag.grounded:
					State = Constants.State.Airborne
					Soundmanager.Sound(self, "Bounce")
					JumpTimer = 0.0
					var Fac: float = 1.0 + (absf(Spd.x) / 16.0)
					if Flag.bounce2 == true:
						Spd.y = 3.575 * Fac
					else:
						Spd.y = 2.825 * Fac
						Flag.bounce2 = true
					Usefloormove()
		Constants.State.Rail:
			if Playerrail.Movement(self):
				State = Constants.State.Airborne
				AnimName = "Fall"
		Constants.State.Pulley:
			if CustomPulley == null or not is_instance_valid(CustomPulley) or not CustomPulley.Stepplayer(self):
				CustomPulley = null
				State = Constants.State.Airborne
				if AnimName != "PulleyEnd":
					AnimName = "Fall"
		Constants.State.LightSpeedDash:
			var ObjMgr = Dseobjectmanager.Instance
			if Playerlsd.Runlsd(self, ObjMgr):
				State = Constants.State.Airborne
				AnimName = "Fall"
			Flag.grounded = false
			Playercollision.Run(self)
		Constants.State.AirKick:
			var Analogue = Inputmanager.Analogue(self)
			var AnalogueTurn = Analogue[1]
			var AnalogueMag = Analogue[2]
			Spd += Spd * Vector3(P.air_resist_air * (0.285 - AnalogueMag * 0.1), Airresisty(), P.air_resist_z)
			Spd += Localvec(Gravity) * Weight() * 0.4
			Adjustangleys(AnalogueTurn)
			var FallYsp: float = -Spd.y
			Flag.grounded = false
			Playermovement.Aligntogravity(self)
			Playercollision.Run(self)
			if Flag.grounded:
				State = Walkstate()
				Land()
				if FallYsp > 0.0:
					Soundmanager.Setsoundvolume(self, "Land", FallYsp / 5.0)
					Soundmanager.Sound(self, "Land")
			else:
				AirKickTimer -= 1.0
				if AirKickTimer <= 0.0 or Spd.length() < 0.35:
					State = Constants.State.Airborne
					AnimName = "Fall"
		Constants.State.Hurt:
			if DeathFreeze:
				Spd = Vector3.ZERO
				Gspd = Vector3.ZERO
				AnimName = "Hurt"
			elif AnimName == "StandUP":
				Spd.x = lerpf(Spd.x, 0.0, 0.22)
				Spd.z = lerpf(Spd.z, 0.0, 0.22)
				Spd.y = minf(Spd.y, 0.0)
				Playermovement.Aligntogravity(self)
				Playercollision.Run(self)
				if not Flag.grounded:
					State = Constants.State.Airborne
					AnimName = "Fall"
				elif not ResetAnim and Animationmanager.Currentanim(self) == "StandUP":
					if Animationmanager.Isclipfinished(self, 0.02):
						Spd = Vector3.ZERO
						Gspd = Vector3.ZERO
						State = Constants.State.Idle
						AnimName = "Idle"
			else:
				AnimName = "Hurt"
				if Flag.grounded:
					Spd.x = lerpf(Spd.x, 0.0, 0.14)
					Spd.z = lerpf(Spd.z, 0.0, 0.14)
					Spd.y = minf(Spd.y, 0.0)
					Playermovement.Aligntogravity(self)
					Playercollision.Run(self)
				else:
					Playermovement.Inertia(self)
					Playermovement.Aligntogravity(self)
					Playercollision.Run(self)
					if Flag.grounded:
						Land()
						Soundmanager.Setsoundvolume(self, "Land", 0.55)
						Soundmanager.Sound(self, "Land")
						Spd = Spd.lerp(Vector3.ZERO, absf(Dotp) * 0.25)
				var HurtDone: bool = false
				if not ResetAnim and AnimPlayer != null:
					if Animationmanager.Currentanim(self) == "Hurt":
						if Animationmanager.Isclipfinished(self, 0.02):
							HurtDone = true
					elif not AnimPlayer.has_animation("Hurt"):
						HurtDone = true
				if HurtDone:
					if IsFatalHurt:
						if Flag.grounded:
							DeathFreeze = true
							DeathZoomTime = 1.25
							State = Constants.State.Dead
							AnimName = "Hurt"
							Spd = Vector3.ZERO
							Gspd = Vector3.ZERO
							if MusicManager:
								MusicManager.Fadeout(1.0)
					elif Flag.grounded:
						Spd = Vector3.ZERO
						Gspd = Vector3.ZERO
						AnimName = "StandUP"
						ResetAnim = true
					else:
						State = Constants.State.Airborne
						AnimName = "Fall"
		Constants.State.Dead:
			if not DeathFreeze:
				if IsVoidDeath:
					Playeracceleration.Airacceleration(self)
					Playermovement.Aligntogravity(self)
					Pos += Worldvec(Spd) * P.scale
				elif Flag.grounded:
					Spd = Spd.lerp(Vector3.ZERO, 0.18)
					Playermovement.Aligntogravity(self)
					Playercollision.Run(self)
				else:
					Playermovement.Inertia(self)
					Playermovement.Aligntogravity(self)
					Playercollision.Run(self)
					if Flag.grounded:
						Spd = Vector3.ZERO
						Gspd = Vector3.ZERO
				DeathTimer -= 1.0
				if DeathTimer <= 0.0:
					Ondeathcomplete()
					return
			else:
				Spd = Vector3.ZERO
				Gspd = Vector3.ZERO
			AnimName = "Hurt"
		Constants.State.Drown:
			pass
		Constants.State.Transform:
			pass
		Constants.State.Fly:
			Updatetailsfly()
		Constants.State.Glide:
			Updateknucklesglide()
		Constants.State.WallClimb:
			Updatewallclimb()
		Constants.State.SuperFly:
			Updatesuperfly()
		Constants.State.Drift:
			Playerdrift.Updatedrift(self)
	if Flag.grounded or State == Constants.State.Rail or State == Constants.State.Pulley or SpringTimer > 0.0 or DashringTimer > 0.0:
		FlyTimer = 480.0
	Updateabilitysfx()
	if Flag.grounded or State == Constants.State.Rail:
		Flag.air_dash_used = false
	JumpAction = null
	RollAction = null
	SecondaryAction = null
	TertiaryAction = null
	if State == Constants.State.Hurt or State == Constants.State.Dead:
		Portrait = "Hurt"
	else:
		Portrait = "Idle"
	if Airkick:
		Airkick.visible = (AnimName == "AirKick")
	if State != Constants.State.Dead and not GoalTimerFrozen:
		GameTime += 1.0 / Constants.Framerate
	Findhud()
	if Hud:
		Hud.Timechange(GameTime)
		if Rings != LastHudRings:
			LastHudRings = Rings
			Hud.Ringchange(Rings)
		if Score != LastHudScore:
			LastHudScore = Score
			Hud.Scorechange(Score)
		var CharKey: String = "super_sonic" if IsSuperSonic else CharacterId
		if CharKey != LastHudCharKey:
			LastHudCharKey = CharKey
			if Hud.has_method("Characterchange"):
				Hud.Characterchange(CharacterId, IsSuperSonic and CharacterId == "sonic")
		if Hud.has_method("Setboostvisible"):
			var ShowBoost: bool = (not HideBoostHudWhenDisabled) or (Capable(&"CanBoost") and Capable(&"ShowBoostHud"))
			Hud.Setboostvisible(ShowBoost)
		if Hud.has_method("Boostchange"):
			Hud.Boostchange(BoostEnergy, BoostMaxEnergy, IsBoosting, Boosthudcolor(), IsSuperSonic and (CharacterId == "sonic" or CharacterId == "super_sonic"))

	if State != Constants.State.Airborne and State != Constants.State.Homing:
		HomingObj = null

	if not is_inside_tree():
		return

	global_position = Pos
	if has_node("Hitbox"):
		$Hitbox.position = Vector3(0.0, Characteryoff(), 0.0)

func Resetidlestate() -> void:
	IdleTotalTime = 0.0
	IdleWaitTimer = 0.0
	IdleSleeping = false

func Isidlevaranim(LocalAnimName) -> bool:
	return LocalAnimName == "Idle1" or LocalAnimName == "Idle2" or LocalAnimName == "Idle3" or LocalAnimName == "Idle4"

func Picknextidlevar() -> String:
	var Available: Array[int] = []
	if AnimPlayer != null:
		for I in range(1, 5):
			if AnimPlayer.has_animation("Idle" + str(I)):
				Available.append(I)
	if Available.is_empty():
		return "Idle"
	var Pool: Array[int] = []
	for Idx in Available:
		if Idx != IdleLastVar:
			Pool.append(Idx)
	if Pool.is_empty():
		Pool = Available
	var Chosen: int = Pool[randi() % Pool.size()]
	IdleLastVar = Chosen
	return "Idle" + str(Chosen)

func Startidlesleep() -> void:
	IdleSleeping = true
	IdleWaitTimer = 0.0
	if AnimPlayer != null and AnimPlayer.has_animation("IdleSleepStart"):
		AnimName = "IdleSleepStart"
	elif AnimPlayer != null and AnimPlayer.has_animation("IdleSleepLoop"):
		AnimName = "IdleSleepLoop"
	else:
		AnimName = "Idle"

func Updateidleanim() -> void:
	if AnimName == "Land":
		return
	var StepDt: float = 1.0 / float(Constants.Framerate)
	IdleTotalTime += StepDt

	if IdleSleeping:
		if AnimName == "IdleSleepStart":
			if not ResetAnim and Animationmanager.Currentanim(self) == "IdleSleepStart":
				if Animationmanager.Isclipfinished(self, 0.03):
					if AnimPlayer != null and AnimPlayer.has_animation("IdleSleepLoop"):
						AnimName = "IdleSleepLoop"
		elif AnimName != "IdleSleepLoop":
			if AnimPlayer != null and AnimPlayer.has_animation("IdleSleepLoop"):
				AnimName = "IdleSleepLoop"
			else:
				AnimName = "Idle"
		return

	if Isidlevaranim(AnimName):
		if not ResetAnim and Animationmanager.Currentanim(self) == AnimName:
			if Animationmanager.Isclipfinished(self, 0.03):
				if IdleTotalTime >= IdleSleepDelay:
					Startidlesleep()
				else:
					AnimName = "Idle"
					IdleWaitTimer = 0.0
		return

	if IdleTotalTime >= IdleSleepDelay:
		Startidlesleep()
		return

	if AnimName != "Idle":
		AnimName = "Idle"
		IdleWaitTimer = 0.0
		return

	IdleWaitTimer += StepDt
	if IdleWaitTimer >= IdleVariationDelay:
		IdleWaitTimer = 0.0
		AnimName = Picknextidlevar()

func Syncrailswitchfromanim() -> void:
	if not RailIsSwitching:
		return
	if State != Constants.State.Rail:
		RailIsSwitching = false
		RailSwitchLerp = 1.0
		return
	var IsSwitchAnim: bool = (AnimName == "RailSwitchLeft" or AnimName == "RailSwitchRight")
	if not IsSwitchAnim:
		RailIsSwitching = false
		RailSwitchLerp = 1.0
		return
	if AnimPlayer == null or not AnimPlayer.has_animation(AnimName):
		RailIsSwitching = false
		RailSwitchLerp = 1.0
		return
	if ResetAnim or Animationmanager.Currentanim(self) != AnimName:
		return
	var AnimLen: float = Animationmanager.Cliplength(self)
	var MoveStart: float = minf(0.12, AnimLen * 0.2)
	# Keep the switch offset until the clip reaches its final pose. Ending this
	# interpolation at 70% makes RailSwitchRight appear to sink at the end.
	var MoveEnd: float = maxf(AnimLen - 0.02, MoveStart + 0.05)
	var AnimPos: float = Animationmanager.Clipposition(self)
	if Animationmanager.Isclipfinished(self, 0.02) or AnimPos >= MoveEnd:
		RailSwitchLerp = 1.0
		RailIsSwitching = false
	elif AnimPos <= MoveStart:
		RailSwitchLerp = 0.0
	else:
		RailSwitchLerp = clampf((AnimPos - MoveStart) / (MoveEnd - MoveStart), 0.0, 1.0)

func Draw(Dt: float) -> void:
	if not is_inside_tree():
		return
	Animationmanager.Animate(self)
	Animationmanager.Dyntilt(self, Dt, Bones)
	if RailIsSwitching:
		Syncrailswitchfromanim()

	var TargetBalance: float = RailBalance if State == Constants.State.Rail else 0.0
	var BalanceBlend: float = 1.0 - exp(-8.0 * Dt)
	VisualRailBalance = lerpf(VisualRailBalance, TargetBalance, BalanceBlend)
	if absf(VisualRailBalance) < 0.001 and State != Constants.State.Rail:
		VisualRailBalance = 0.0
	var TargetClimbLean: float = 0.0
	var TargetClimbPitch: float = 0.0
	if State == Constants.State.WallClimb and ClimbWallNormal.dot(Worldup()) > -0.5:
		TargetClimbLean = clampf(ClimbVelSmooth.x * deg_to_rad(32.0), deg_to_rad(-35.0), deg_to_rad(35.0))
		TargetClimbPitch = clampf(-ClimbVelSmooth.y * deg_to_rad(6.0), deg_to_rad(-8.0), deg_to_rad(8.0))
	var ClimbVisBlend: float = 1.0 - exp(-10.0 * Dt)
	VisualClimbLean = lerpf(VisualClimbLean, TargetClimbLean, ClimbVisBlend)
	VisualClimbPitch = lerpf(VisualClimbPitch, TargetClimbPitch, ClimbVisBlend)
	if State != Constants.State.WallClimb and absf(VisualClimbLean) < 0.001:
		VisualClimbLean = 0.0
		VisualClimbPitch = 0.0
	var TargetFlyRoll: float = 0.0
	var TargetFlyPitch: float = 0.0
	if State == Constants.State.SuperFly:
		if AnimName == "AirBoost":
			TargetFlyRoll = clampf(-LastTurn * 4.5, deg_to_rad(-32.0), deg_to_rad(32.0))
			TargetFlyPitch = clampf(atan2(Spd.y, maxf(absf(Spd.x), 0.5)), deg_to_rad(-65.0), deg_to_rad(65.0))
		else:
			TargetFlyRoll = 0.0
			TargetFlyPitch = 0.0
	var FlyVisBlend: float = 1.0 - exp(-8.5 * Dt)
	VisualSuperFlyRoll = lerpf(VisualSuperFlyRoll, TargetFlyRoll, FlyVisBlend)
	VisualSuperFlyPitch = lerpf(VisualSuperFlyPitch, TargetFlyPitch, FlyVisBlend)
	if State != Constants.State.SuperFly:
		if absf(VisualSuperFlyRoll) < 0.001:
			VisualSuperFlyRoll = 0.0
		if absf(VisualSuperFlyPitch) < 0.001:
			VisualSuperFlyPitch = 0.0
	var TargetDriftRoll: float = 0.0
	var TargetDriftYaw: float = 0.0
	var TargetDriftDrop: float = 0.0
	if State == Constants.State.Drift and DriftDir != 0.0:
		var DriftVisIntensity: float = 0.65 + 0.35 * DriftSteerFactor
		TargetDriftRoll = DriftDir * deg_to_rad(DriftVisualRollDeg) * DriftVisIntensity
		TargetDriftYaw = DriftDir * deg_to_rad(DriftVisualYawDeg) * DriftVisIntensity
		TargetDriftDrop = DriftVisualDropY
	var DriftVisBlend: float = 1.0 - exp(-12.0 * Dt)
	VisualDriftRoll = lerpf(VisualDriftRoll, TargetDriftRoll, DriftVisBlend)
	VisualDriftYaw = lerpf(VisualDriftYaw, TargetDriftYaw, DriftVisBlend)
	VisualDriftDrop = lerpf(VisualDriftDrop, TargetDriftDrop, DriftVisBlend)
	if State != Constants.State.Drift and absf(VisualDriftRoll) < 0.001 and absf(VisualDriftYaw) < 0.001:
		VisualDriftRoll = 0.0
		VisualDriftYaw = 0.0
		VisualDriftDrop = 0.0
	var TargetAng: Basis = (
		Angletorbx(Ang)
		* Basis(Vector3(0.0, 1.0, 0.0), VisualDriftYaw)
		* Basis(Vector3(0.0, 0.0, 1.0), -VisualRailBalance - VisualClimbLean + VisualSuperFlyRoll + VisualDriftRoll)
		* Basis(Vector3(1.0, 0.0, 0.0), VisualClimbPitch + VisualSuperFlyPitch)
	)
	var VisBlend: float = 1.0 - pow(0.675, 60.0 * Dt)
	VisAng = VisAng.orthonormalized().slerp(TargetAng.orthonormalized(), VisBlend)

	if RailSwitchLerp < 1.0:
		var T: float = RailSwitchLerp
		var EaseT: float = 1.0 - (1.0 - T) * (1.0 - T)
		RailSwitchVisualOff = RailSwitchVisualOffStart * (1.0 - EaseT)
	else:
		RailSwitchVisualOff = RailSwitchVisualOff.lerp(Vector3.ZERO, 1.0 - exp(-15.0 * Dt))
		if RailSwitchVisualOff.length() < 0.001:
			RailSwitchVisualOff = Vector3.ZERO

	var HrpPos: Vector3 = RenderPos + VisAng.y * (Characteryoff() + VisualDriftDrop) + RailSwitchVisualOff
	if State == Constants.State.SuperFly and AnimName == "Idle":
		HrpPos += VisAng.y * (sin(GameTime * 4.2) * 0.06)

	var IsBall: bool = Curled()
	var IsSpindash: bool = State == Constants.State.Spindash
	var HasTrail: bool = Trailactive()

	if IsBall or IsSpindash:
		HrpPos += VisAng.y * -0.2

	if Visual:
		Visual.global_transform = Transform3D(VisAng, HrpPos)

		var ShowPl: bool = true
		if IsSpindash:
			ShowPl = ShowPlayerDuringSpindash
			if MeshJumpball:
				MeshJumpball.visible = false
			if MeshSpindash:
				MeshSpindash.visible = true
		elif IsBall:
			ShowPl = ShowPlayerDuringJumpball
			if MeshJumpball:
				MeshJumpball.visible = true
			if MeshSpindash:
				MeshSpindash.visible = false
		else:
			if MeshJumpball:
				MeshJumpball.visible = false
			if MeshSpindash:
				MeshSpindash.visible = false

		var IsBoost: bool = bool(Flag.get("boost_aura", false))
		if MeshBoost:
			MeshBoost.visible = IsBoost

		var BlinkHidden: bool = Isblinking() and int(InvulnerabilityTime / 4.0) % 2 == 0
		if BlinkHidden:
			ShowPl = false
		Tailsballfx.Updatevisual(self, Dt, IsBall, IsSpindash, BlinkHidden)

		if MeshNormal:
			MeshNormal.visible = ShowPl
			var BaseRigTf: Transform3D = RigBaseTransform
			if CharacterId == "tails" and (IsBall or IsSpindash):
				BaseRigTf.origin += Vector3(0.0, 0.27, 0.11)
			var TargetDeform: float = 1.0 if IsSpindash else 0.0
			var DeformRate: float = 22.0 if IsSpindash else 18.0
			SpindashDeformAlpha = lerpf(SpindashDeformAlpha, TargetDeform, 1.0 - exp(-DeformRate * Dt))
			if IsSpindash:
				var TargetCharge: float = clampf((SpindashSpeed - 2.0) / 8.0, 0.0, 1.0)
				SpindashChargeRatio = lerpf(SpindashChargeRatio, TargetCharge, 1.0 - exp(-14.0 * Dt))
			elif SpindashDeformAlpha < 0.001:
				SpindashChargeRatio = 0.0
			if SpindashDeformAlpha < 0.001:
				SpindashDeformAlpha = 0.0
				MeshNormal.transform = BaseRigTf
			else:
				var A: float = SpindashDeformAlpha
				var Sx: float = lerpf(1.0, lerpf(0.94, 0.90, SpindashChargeRatio), A)
				var Sy: float = lerpf(1.0, lerpf(0.90, 0.86, SpindashChargeRatio), A)
				var Sz: float = lerpf(1.0, lerpf(1.24, 1.33, SpindashChargeRatio), A)
				var RTilt := Basis(Vector3.RIGHT, deg_to_rad(35.0))
				var MStretch := RTilt * Basis.from_scale(Vector3(Sx, Sy, Sz)) * RTilt.transposed()
				var CRoll := Vector3(0.0, 0.250527, 0.0)
				var CTarget := CRoll.lerp(Vector3(0.0, 0.275, -0.339), A)
				var TDeform := Transform3D(Basis.IDENTITY, CTarget) * Transform3D(MStretch, Vector3.ZERO) * Transform3D(Basis.IDENTITY, -CRoll)
				MeshNormal.transform = TDeform * BaseRigTf

		if IsBall or IsSpindash:
			var RollSign: float = 1.0 if Spd.x >= -0.05 else -1.0
			if MeshJumpball:
				MeshJumpball.rotate_object_local(Vector3.RIGHT, -Dt * (absf(Spd.x) + 5.0) * 2.5 * RollSign)
			if IsSpindash and MeshSpindash:
				var DashSpin: float = -Dt * (SpindashSpeed + 8.0) * 4.0
				if MeshSpindashPivot:
					MeshSpindashPivot.rotate_object_local(Vector3.RIGHT, DashSpin)
				else:
					for Child in MeshSpindash.get_children():
						if Child is Node3D:
							Child.rotate_object_local(Vector3.RIGHT, DashSpin)

		if IsBoost and MeshBoost:
			BoostSpinAngle = fmod(BoostSpinAngle + Dt * 10.0, TAU)
			MeshBoost.transform.basis = BoostBaseBasis * Basis(Vector3.FORWARD, -BoostSpinAngle) * Basis.from_scale(BoostBaseScale)
		if BoostLight != null and is_instance_valid(BoostLight):
			BoostLight.visible = IsBoost
			if IsBoost:
				BoostLight.light_energy = ActiveBoostLightEnergy + sin(GameTime * 28.0) * 0.45

		var TrailShouldEmit: bool = (not IsBoosting) and ((HasTrail and (Spd.length() > P.jog_speed or Flag.dash_aura or State == Constants.State.Homing or State == Constants.State.Bounce or Flag.bounce2)) or TrailForced)
		if TrailsNode and (IsBall or HasTrail or TrailShouldEmit):
			TrailsNode.global_position = Middle() + (RenderPos - Pos)
			var TargetB: Basis = VisAng.orthonormalized()
			var WorldVel: Vector3 = Worldvec(Spd)
			if WorldVel.length_squared() > 0.04:
				var MoveDir: Vector3 = WorldVel.normalized()
				var ZAxis: Vector3 = -MoveDir
				var RightProj: Vector3 = VisAng.x - MoveDir * VisAng.x.dot(MoveDir)
				if RightProj.length_squared() < 0.001 and TrailBasisInit:
					RightProj = TrailBasis.x - MoveDir * TrailBasis.x.dot(MoveDir)
				if RightProj.length_squared() < 0.001:
					RightProj = VisAng.y - MoveDir * VisAng.y.dot(MoveDir)
				if RightProj.length_squared() < 0.001:
					RightProj = Vector3.RIGHT.cross(MoveDir)
				if RightProj.length_squared() < 0.001:
					RightProj = Vector3.FORWARD.cross(MoveDir)
				var RightAxis: Vector3 = RightProj.normalized()
				var UpAxis: Vector3 = ZAxis.cross(RightAxis).normalized()
				RightAxis = UpAxis.cross(ZAxis).normalized()
				TargetB = Basis(RightAxis, UpAxis, ZAxis).orthonormalized()
			if not TrailBasisInit or (TrailShouldEmit and not TrailWasActive):
				TrailBasis = TargetB
				TrailBasisInit = true
			else:
				var TrailBlend: float = 1.0 - exp(-18.0 * Dt)
				TrailBasis = TrailBasis.orthonormalized().slerp(TargetB, TrailBlend).orthonormalized()
			TrailsNode.global_basis = TrailBasis

		if RibbonTrail != null and TrailMarkers.size() > 0:
			RibbonTrail.TrailLifetime = TrailLength
			RibbonTrail.TrailAlpha = TrailAlpha
			RibbonTrail.TrailBrightness = TrailBrightness
			RibbonTrail.TrailFadeTime = TrailFadeTime
			if TrailShouldEmit:
				var PosArray: Array = []
				var TrailCenter: Vector3 = TrailsNode.global_position
				for M in TrailMarkers:
					PosArray.append(TrailCenter + (M.global_position - TrailCenter) * TrailWidth)
				RibbonTrail.Addpoints(PosArray)
			else:
				RibbonTrail.Stoptrail()
		TrailWasActive = TrailShouldEmit

		if RailGrindSparks != null:
			RailGrindSparks.emitting = (State == Constants.State.Rail and not RailIsSwitching and Spd.length() > 0.25)
		if RailGrindGlow != null:
			RailGrindGlow.visible = (State == Constants.State.Rail and not RailIsSwitching and Spd.length() > 0.25)

	Soundmanager.Updatesource(self)
	Soundmanager.Updateboostaudio(self, Dt)

func Drawgoalclear(Dt: float) -> void:
	if not is_inside_tree():
		return
	Animationmanager.Dyntilt(self, Dt, Bones)
	if Visual != null and is_instance_valid(Visual):
		var HrpPos: Vector3 = RenderPos + VisAng.y * (Characteryoff() + VisualDriftDrop)
		Visual.global_transform = Transform3D(VisAng, HrpPos)

func _unhandled_input(Event: InputEvent) -> void:
	if GoalClear:
		if Event is InputEventKey and Event.pressed and not Event.echo and Event.keycode == KEY_ESCAPE:
			var Vp := get_viewport()
			if Vp:
				Vp.set_input_as_handled()
		return
	if Event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED and ActiveSection == null:
		if Gm == null:
			Gm = get_node_or_null("/root/GameManager")
		var SensMult: float = Gm.MouseSensitivity if Gm != null else 1.0
		var Rel: Vector2 = Event.relative.clamp(Vector2(-120.0, -120.0), Vector2(120.0, 120.0))
		CameraYaw -= Rel.x * CameraSensMouse * SensMult
		var MaxPitch: float = 1.1 if State == Constants.State.SuperFly else 0.5
		CameraPitch = clampf(CameraPitch - Rel.y * CameraSensMouse * SensMult, -1.2, MaxPitch)
		LastManualCamTime = Time.get_ticks_msec() * 0.001
	if Event is InputEventKey and Event.pressed and not Event.echo and Event.keycode == KEY_ESCAPE:
		if not PreviewMode and PrivPauseMenu != null and not PrivPauseMenu.visible:
			PrivPauseMenu.Openpause()
			var Vp := get_viewport()
			if Vp:
				Vp.set_input_as_handled()

func Shake(Intensity: float, Decay: float = 3.4) -> void:
	CamShakeTrauma = clampf(maxf(CamShakeTrauma, Intensity), 0.0, 1.0)
	CamShakeDecay = maxf(Decay, 0.5)

func Hitstop(Duration: float = 0.045) -> void:
	HitstopTimer = maxf(HitstopTimer, clampf(Duration, 0.0, 0.12))

func Slowmo(ScaleOverride: float = -1.0) -> void:
	BoostHitComboCount = mini(BoostHitComboCount + 1, 8)
	BoostHitComboTimer = 0.65
	var BaseScale: float = BoostHitSlowmoScale if ScaleOverride < 0.0 else ScaleOverride
	var ComboStep: int = maxi(BoostHitComboCount - 1, 0)
	var StackTrauma: float = clampf(maxf(CamShakeTrauma, BoostHitShakeIntensity) + 0.14 * float(mini(ComboStep, 2)), 0.0, 1.0)
	if ComboStep == 0 and CamShakeTrauma > 0.05:
		StackTrauma = clampf(CamShakeTrauma + 0.18, BoostHitShakeIntensity, 1.0)
	CamShakeTrauma = StackTrauma
	CamShakeDecay = maxf(BoostHitShakeDecay, 0.5)
	BoostHitFovKick = clampf(BoostHitFovKick + BoostHitFovKickDeg, 0.0, 10.0)
	if BaseScale >= 0.999:
		BoostHitSlowmoActive = false
		BoostHitCurScale = 1.0
		if get_tree() == null or not get_tree().paused:
			Engine.time_scale = 1.0
		return
	BoostHitCurScale = clampf(BaseScale, 0.55, 1.0)
	BoostHitCurHoldSec = clampf(BoostHitSlowmoHoldSec, 0.01, 0.08)
	BoostHitSlowmoActive = true
	BoostHitSlowmoElapsed = 0.0
	if get_tree() == null or not get_tree().paused:
		Engine.time_scale = minf(Engine.time_scale, BoostHitCurScale)

func Chainpulse(ChainWeight: float = 1.0) -> void:
	BoostHitComboCount = mini(BoostHitComboCount + 1, 8)
	BoostHitComboTimer = 0.65
	var PulseTrauma: float = clampf(maxf(CamShakeTrauma, BoostHitShakeIntensity * 0.72) + 0.22 * clampf(ChainWeight, 0.4, 1.5), 0.0, 1.0)
	CamShakeTrauma = PulseTrauma
	CamShakeDecay = maxf(BoostHitShakeDecay * 0.92, 0.5)
	BoostHitFovKick = clampf(BoostHitFovKick + BoostHitFovKickDeg * 0.65, 0.0, 10.0)
	if BoostHitSlowmoScale >= 0.999:
		return
	var TargetPulseScale: float = clampf(BoostHitSlowmoScale + 0.05, 0.55, 1.0)
	BoostHitCurScale = minf(BoostHitCurScale, TargetPulseScale) if BoostHitSlowmoActive else TargetPulseScale
	BoostHitCurHoldSec = maxf(BoostHitCurHoldSec, 0.03)
	BoostHitSlowmoActive = true
	BoostHitSlowmoElapsed = 0.0
	if get_tree() == null or not get_tree().paused:
		Engine.time_scale = minf(Engine.time_scale, BoostHitCurScale)

func Unslowmo() -> void:
	BoostHitSlowmoActive = false
	BoostHitSlowmoElapsed = -1.0
	BoostHitComboCount = 0
	BoostHitComboTimer = 0.0
	BoostHitFovKick = 0.0
	BoostHitCurScale = BoostHitSlowmoScale
	BoostHitCurHoldSec = BoostHitSlowmoHoldSec
	if get_tree() == null or not get_tree().paused:
		Engine.time_scale = 1.0

func Tickslowmo(RawDt: float) -> void:
	if get_tree() != null and get_tree().paused:
		return
	var UnscaledDt: float = clampf(RawDt / maxf(Engine.time_scale, 0.05), 0.001, 0.05)
	if BoostHitComboTimer > 0.0:
		BoostHitComboTimer = maxf(BoostHitComboTimer - UnscaledDt, 0.0)
		if BoostHitComboTimer <= 0.0:
			BoostHitComboCount = 0
	if BoostHitFovKick > 0.001:
		BoostHitFovKick = lerpf(BoostHitFovKick, 0.0, 1.0 - exp(-14.0 * UnscaledDt))
		if BoostHitFovKick < 0.01:
			BoostHitFovKick = 0.0
	if not BoostHitSlowmoActive:
		return
	BoostHitSlowmoElapsed += UnscaledDt
	var HoldSec: float = maxf(BoostHitCurHoldSec, 0.0)
	var RecSec: float = maxf(BoostHitSlowmoRecoverSec, 0.01)
	if BoostHitSlowmoElapsed < HoldSec:
		Engine.time_scale = clampf(BoostHitCurScale, 0.05, 1.0)
	elif BoostHitSlowmoElapsed < HoldSec + RecSec:
		var T: float = clampf((BoostHitSlowmoElapsed - HoldSec) / RecSec, 0.0, 1.0)
		var SmoothT: float = 1.0 - pow(1.0 - T, 2.0)
		Engine.time_scale = lerpf(clampf(BoostHitCurScale, 0.05, 1.0), 1.0, SmoothT)
	else:
		BoostHitSlowmoActive = false
		BoostHitSlowmoElapsed = -1.0
		Engine.time_scale = 1.0

func _physics_process(_Delta: float) -> void:
	if not is_inside_tree():
		return
	if GoalClear:
		PrevPos = Pos
		return
	if HitstopTimer > 0.0:
		HitstopTimer = maxf(HitstopTimer - (1.0 / float(Constants.Framerate)), 0.0)
		PrevPos = Pos
		return
	SpaceState = get_world_3d().direct_space_state
	if RailSwitchCooldown > 0.0:
		RailSwitchCooldown = maxf(RailSwitchCooldown - (1.0 / Constants.Framerate), 0.0)
	if VoidCameraActive and Pos.y >= VoidCameraY + 2.0 and not IsFatalHurt and State != Constants.State.Dead:
		VoidCameraActive = false
	if Pos.y < VoidCameraY and not VoidCameraActive and State != Constants.State.Dead and not DeathFreeze:
		VoidCameraActive = true
		if CameraPivot:
			VoidCameraPos = CameraPivot.global_position + Vector3(0.0, 1.2, 0.0)
			var Fwd := Vector3(-CameraPivot.global_basis.z.x, 0.0, -CameraPivot.global_basis.z.z)
			VoidCameraUp = Fwd.normalized() if Fwd.length_squared() > 0.001 else Vector3.FORWARD
	if Pos.y < VoidKillY and State != Constants.State.Dead and not DeathFreeze:
		if IsFatalHurt:
			Ondeathcomplete()
			return
		Die(null, true)
	PrevPos = Pos
	Update()

func _process(RawDt: float) -> void:
	if not is_inside_tree():
		return
	Tickslowmo(RawDt)
	var Dt: float = clampf(RawDt if RawDt > 0.0 else (1.0 / 60.0), 0.001, 0.05)
	if GoalClear:
		Drawgoalclear(Dt)
		return
	if Pos.distance_squared_to(PrevPos) > 25.0:
		PrevPos = Pos
	RenderPos = PrevPos.lerp(Pos, Engine.get_physics_interpolation_fraction())
	Draw(Dt)
	Updatecamera(Dt)
	if not is_inside_tree():
		return
	Updatehomingreticle()
	if not is_inside_tree():
		return
	Postfx(Dt)
	Stepshaderwarmup()
	Stepbgrigpreload()

func Updatehomingreticle() -> void:
	if not is_inside_tree():
		return
	if ShowHomingReticle and Canhomingattack() and ReticleHud:
		if HomingObj and is_instance_valid(HomingObj) and CameraNode and is_instance_valid(CameraNode) and CameraNode.is_inside_tree():
			var TargetPos: Vector3
			if HomingObj.has_method("Middle"):
				TargetPos = HomingObj.Middle()
			elif "Root" in HomingObj and HomingObj.Root:
				TargetPos = HomingObj.Root.global_position
			else:
				TargetPos = HomingObj.global_position

			if CameraNode.is_position_behind(TargetPos):
				ReticleHud.visible = false
				if ReticleHud.has_method("Resetreticle"):
					ReticleHud.Resetreticle()
				return

			ReticleHud.visible = true
			var ScreenPos: Vector2 = CameraNode.unproject_position(TargetPos)
			var HudLayer = ReticleHud.get_parent()
			if HudLayer is CanvasLayer:
				ScreenPos = HudLayer.transform.affine_inverse() * ScreenPos
			elif HudLayer is CanvasItem and HudLayer.scale.x != 0.0 and HudLayer.scale.y != 0.0:
				ScreenPos /= HudLayer.scale
			if ScreenPos.is_finite():
				ReticleHud.position = ScreenPos

			if HomingObj != PrevHomingObj:
				Soundmanager.Sound(self, "Reticle")
				if ReticleHud.has_method("Playlockon"):
					ReticleHud.Playlockon()
				PrevHomingObj = HomingObj

			ReticleHud.rotation = 0.0
		else:
			ReticleHud.visible = false
			if ReticleHud.has_method("Resetreticle"):
				ReticleHud.Resetreticle()
			PrevHomingObj = null
	elif ReticleHud:
		ReticleHud.visible = false
		if ReticleHud.has_method("Resetreticle"):
			ReticleHud.Resetreticle()
		PrevHomingObj = null

func Pickdeathcampos(HurtOrigin) -> Vector3:
	var Focus: Vector3 = RenderPos + Vector3(0.0, Characteryoff() + 0.35, 0.0)
	var AwayDir := Vector3.BACK
	if HurtOrigin is Vector3:
		var Delta: Vector3 = Focus - (HurtOrigin as Vector3)
		Delta.y = 0.0
		if Delta.length_squared() > 0.01:
			AwayDir = Delta.normalized()
	elif CameraPivot != null and is_instance_valid(CameraPivot):
		var Back := Vector3(CameraPivot.global_basis.z.x, 0.0, CameraPivot.global_basis.z.z)
		if Back.length_squared() > 0.01:
			AwayDir = Back.normalized()
	var SideDir := Vector3(-AwayDir.z, 0.0, AwayDir.x).normalized()
	var Dirs: Array[Vector3] = [
		(SideDir * 0.92 + AwayDir * 0.38).normalized(),
		(-SideDir * 0.92 + AwayDir * 0.38).normalized(),
		SideDir,
		-SideDir,
		AwayDir,
		(SideDir * 0.72 - AwayDir * 0.69).normalized(),
		(-SideDir * 0.72 - AwayDir * 0.69).normalized(),
		(AwayDir * 0.7 + Vector3.UP * 0.7).normalized(),
	]
	var DesiredDist: float = 5.2
	var CamHeight: float = 1.65
	var BestPos: Vector3 = Focus + Dirs[0] * DesiredDist + Vector3.UP * CamHeight
	var BestClear: float = -1.0
	for D in Dirs:
		var Candidate: Vector3 = Focus + D * DesiredDist + Vector3.UP * CamHeight
		var Clear: float = DesiredDist
		if SpaceState != null and CamRay != null:
			CamRay.from = Focus
			CamRay.to = Candidate
			var Hit: Dictionary = SpaceState.intersect_ray(CamRay)
			if Hit.size() > 0:
				Clear = Focus.distance_to(Hit.position) - 0.45
		if HurtOrigin is Vector3:
			var ToKiller: Vector3 = (HurtOrigin as Vector3) - Focus
			var Seg: Vector3 = Candidate - Focus
			if Seg.length_squared() > 0.01:
				var T: float = clampf(ToKiller.dot(Seg) / Seg.length_squared(), 0.0, 1.0)
				if (Focus + Seg * T).distance_to(HurtOrigin as Vector3) < 2.2:
					Clear -= 3.0
		if Clear >= DesiredDist - 0.1:
			return Candidate
		if Clear > BestClear:
			BestClear = Clear
			BestPos = Focus + D * clampf(Clear, 2.2, DesiredDist) + Vector3.UP * CamHeight
	return BestPos

func Updatecamera(Dt: float) -> void:
	if DeathFreeze:
		DeathZoomTime -= Dt
		CameraDistance = lerpf(CameraDistance, 2.5, 1.0 - exp(-3.0 * Dt))
		if DeathZoomTime <= 0.0:
			Ondeathcomplete()
			return

	var JoyRx: float = Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	var JoyRy: float = Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	var NowSec: float = Time.get_ticks_msec() * 0.001
	if ActiveSection == null and absf(JoyRx) > 0.1:
		CameraYaw -= JoyRx * Dt * CameraSensJoy
		LastManualCamTime = NowSec
	if ActiveSection == null and absf(JoyRy) > 0.1:
		var MaxPitch: float = 1.1 if State == Constants.State.SuperFly else 0.5
		CameraPitch = clampf(CameraPitch - JoyRy * Dt * (CameraSensJoy * 0.66), -1.2, MaxPitch)
		LastManualCamTime = NowSec
	if State != Constants.State.SuperFly and CameraPitch > 0.5:
		CameraPitch = lerpf(CameraPitch, 0.5, 1.0 - exp(-8.0 * Dt))

	var IsDrifting: bool = State == Constants.State.Drift and DriftDir != 0.0
	var DriftCamBlend: float = 1.0 - exp(-4.5 * Dt)
	var TargetCamDriftSide: float = -DriftDir * DriftCameraSideOffset * (0.55 + 0.45 * DriftSteerFactor) if IsDrifting else 0.0
	var TargetCamDriftRoll: float = -DriftDir * deg_to_rad(DriftCameraRollDeg) * (0.55 + 0.45 * DriftSteerFactor) if IsDrifting else 0.0
	CamDriftSideOff = lerpf(CamDriftSideOff, TargetCamDriftSide, DriftCamBlend)
	CamDriftRoll = lerpf(CamDriftRoll, TargetCamDriftRoll, DriftCamBlend)
	if not IsDrifting:
		if absf(CamDriftSideOff) < 0.001:
			CamDriftSideOff = 0.0
		if absf(CamDriftRoll) < 0.0005:
			CamDriftRoll = 0.0

	var AllowDriftAssist: bool = ActiveSection == null and IsDrifting and AutoCamera and (NowSec - LastManualCamTime > 0.55)
	if ActiveSection == null and ((AutoCamera and (NowSec - LastManualCamTime > 0.65) and absf(Spd.x) > P.jog_speed and State != Constants.State.Dead and State != Constants.State.Hurt) or AllowDriftAssist):
		var LookVec := Vector3(Heading().x, 0.0, Heading().z)
		if LookVec.length_squared() > 0.01:
			LookVec = LookVec.normalized()
			var TargetAutoYaw: float = atan2(-LookVec.x, -LookVec.z)
			var CamFwd := Vector3(-sin(CameraYaw), 0.0, -cos(CameraYaw))
			if CamFwd.dot(LookVec) > -0.75 or AllowDriftAssist:
				var FollowRate: float = (3.4 * maxf(CameraAutoSpeed, 0.5) * DriftCameraAssist) if AllowDriftAssist else (1.6 * CameraAutoSpeed)
				CameraYaw = lerp_angle(CameraYaw, TargetAutoYaw, 1.0 - exp(-FollowRate * Dt))

	CamYawSmooth = lerp_angle(CamYawSmooth, CameraYaw, 1.0 - exp(-24.0 * Dt))
	CamPitchSmooth = lerpf(CamPitchSmooth, CameraPitch, 1.0 - exp(-24.0 * Dt))

	if CameraPivot and is_instance_valid(CameraPivot):
		CameraPivot.scale = Vector3.ONE
		if VoidCameraActive:
			if VoidCameraPos.is_finite():
				CameraPivot.global_position = CameraPivot.global_position.lerp(VoidCameraPos, 1.0 - exp(-4.5 * Dt))
			var TargetLookPos: Vector3 = RenderPos + Vector3(0.0, Characteryoff(), 0.0)
			var LookDelta: Vector3 = TargetLookPos - CameraPivot.global_position
			if LookDelta.is_finite() and LookDelta.length_squared() > 0.01:
				var LookDir: Vector3 = LookDelta.normalized()
				var UpVec: Vector3 = VoidCameraUp if absf(LookDir.dot(Vector3.UP)) > 0.92 else Vector3.UP
				var LookTrans: Transform3D = CameraPivot.global_transform.looking_at(TargetLookPos, UpVec)
				var TargetBasis: Basis = LookTrans.basis.orthonormalized()
				if TargetBasis.is_finite():
					CameraPivot.global_transform.basis = CameraPivot.global_transform.basis.orthonormalized().slerp(TargetBasis, 1.0 - exp(-6.0 * Dt))
		else:
			var CamH: float = Characteryoff()
			var TargetCamPos: Vector3 = RenderPos + RailSwitchVisualOff + Vector3(0.0, CamH, 0.0) + CameraOffset + CameraPivot.global_basis.x * CamDriftSideOff
			if TargetCamPos.is_finite():
				var PosBlend: float = 1.0 - exp(-18.0 * Dt) if State == Constants.State.Rail else 1.0 - exp(-36.0 * Dt)
				if CameraPivot.global_position.distance_squared_to(TargetCamPos) > 100.0 or not CameraPivot.global_position.is_finite():
					CameraPivot.global_position = TargetCamPos
				else:
					CameraPivot.global_position = CameraPivot.global_position.lerp(TargetCamPos, PosBlend)

			var TargetRot := Vector3(CamPitchSmooth, CamYawSmooth, 0.0)
			if TargetRot.is_finite():
				CameraPivot.global_rotation = TargetRot

	if SpringArm and CameraNode:
		var TargetDist: float = 0.0 if (VoidCameraActive and not IsVoidDeath) else maxf(ActiveSection.CamDist if (ActiveSection != null and is_instance_valid(ActiveSection)) else CameraDistance, 1.2)
		if TargetDist > 0.0 and SpaceState != null and CamRay != null:
			var RayFrom: Vector3 = SpringArm.global_position
			var CamBack: Vector3 = CameraPivot.global_basis.z.normalized()
			var RayTo: Vector3 = RayFrom + CamBack * TargetDist
			if RayFrom.is_finite() and RayTo.is_finite() and RayFrom.distance_squared_to(RayTo) > 0.01:
				CamRay.from = RayFrom
				CamRay.to = RayTo
				var Hit: Dictionary = SpaceState.intersect_ray(CamRay)
				if Collisionhelpers.DebugRecord:
					Collisionhelpers.Recordrenderray(RayFrom, RayTo, Hit.size() > 0, Hit.position if Hit.size() > 0 else RayTo, Hit.normal if Hit.size() > 0 else Vector3.UP, "cam")
				if Hit.size() > 0:
					TargetDist = clampf(RayFrom.distance_to(Hit.position) - 0.35, 1.2, TargetDist)

		var DistRate: float = 22.0 if TargetDist < CurrentCamDist else 8.0
		CurrentCamDist = lerpf(CurrentCamDist, TargetDist, 1.0 - exp(-DistRate * Dt))
		var ShakeOff := Vector3.ZERO
		var ShakeRoll: float = 0.0
		var ShakeDt: float = clampf(Dt / maxf(Engine.time_scale, 0.08), 0.001, 0.05)
		if CamShakeTrauma > 0.001:
			CamShakeTime += ShakeDt * 56.0
			var Power: float = CamShakeTrauma * CamShakeTrauma
			ShakeOff.x = sin(CamShakeTime * 1.13) * 0.62 * Power
			ShakeOff.y = cos(CamShakeTime * 1.47 + 0.8) * 0.54 * Power
			ShakeOff.z = sin(CamShakeTime * 0.89 + 1.9) * 0.30 * Power
			ShakeRoll = sin(CamShakeTime * 1.31 + 0.4) * 0.068 * Power
			CamShakeTrauma = maxf(CamShakeTrauma - CamShakeDecay * ShakeDt, 0.0)
		BoostShakeBlend = lerpf(BoostShakeBlend, 1.0 if IsBoosting else 0.0, 1.0 - exp(-10.0 * Dt))
		if BoostShakeBlend > 0.001:
			BoostShakeTime += Dt * 58.0
			var SpeedMul: float = clampf(absf(Spd.x) / maxf(BoostSpeed, 1.0), 0.5, 1.35)
			var Amp: float = BoostLoopShakeStrength * BoostShakeBlend * SpeedMul
			ShakeOff.x += sin(BoostShakeTime * 1.37) * Amp
			ShakeOff.y += cos(BoostShakeTime * 1.91 + 0.5) * Amp * 0.78
			ShakeOff.z += sin(BoostShakeTime * 0.93 + 1.4) * Amp * 0.35
			ShakeRoll += sin(BoostShakeTime * 1.63) * 0.0012 * BoostShakeBlend
		else:
			BoostShakeBlend = 0.0
		CameraNode.position = Vector3(ShakeOff.x, ShakeOff.y, CurrentCamDist + ShakeOff.z)
		CameraNode.rotation = Vector3(0.0, 0.0, ShakeRoll + CamDriftRoll)

		if Gm == null:
			Gm = get_node_or_null("/root/GameManager")
		var BaseFov: float = Gm.CameraFov if Gm != null else CameraFovBase
		var MaxFov: float = BaseFov + (CameraFovMax - CameraFovBase)
		var CurrentSpeed: float = absf(Spd.x)
		var FovRange: float = maxf(CameraFovSpeedMax - CameraFovSpeedStart, 0.01)
		var SpeedFactor: float = clampf((CurrentSpeed - CameraFovSpeedStart) / FovRange, 0.0, 1.0)
		var TargetFov: float = lerpf(BaseFov, MaxFov, SpeedFactor) + BoostHitFovKick
		CameraNode.fov = lerpf(CameraNode.fov, TargetFov, 1.0 - exp(-CameraFovLerpSpeed * ShakeDt))

func Postfx(Dt: float) -> void:
	if not is_inside_tree():
		return
	if Gm == null:
		Gm = get_node_or_null("/root/GameManager")
	if UnderwaterOverlay != null and UnderwaterOverlay.material != null:
		var TargetMix: float = 1.0 if Flag.underwater else 0.0
		UnderwaterBlurCurrent = lerpf(UnderwaterBlurCurrent, TargetMix, 1.0 - exp(-2.0 * Dt))
		if UnderwaterBlurCurrent > 0.005:
			var IsLowFx: bool = (Gm != null and Gm.GraphicsPreset == "low")
			UnderwaterOverlay.visible = true
			UnderwaterOverlay.material.set_shader_parameter("blur_amount", 0.0 if IsLowFx else UnderwaterBlurCurrent * 1.6)
			UnderwaterOverlay.material.set_shader_parameter("tint_color", Color(0.06, 0.42, 0.72, (0.22 if IsLowFx else 0.28) * UnderwaterBlurCurrent))
		else:
			UnderwaterOverlay.visible = false
			UnderwaterBlurCurrent = 0.0

	var AllowBlur: bool = MotionBlurEnabled and (Gm == null or Gm.MotionBlurEnabled)
	if MotionBlurOverlay != null and MotionBlurOverlay.material != null:
		if not AllowBlur:
			MotionBlurOverlay.visible = false
			MotionBlurCurrent = 0.0
			MotionBlurDir = Vector2.ZERO
			CamBlurInit = false
			return
		var SafeDt: float = maxf(Dt, 0.001)
		var RotVec := Vector2.ZERO
		if not CamBlurInit:
			PrevCamYaw = CamYawSmooth
			PrevCamPitch = CamPitchSmooth
			CamBlurInit = true
		else:
			var Dyaw: float = angle_difference(PrevCamYaw, CamYawSmooth) / SafeDt
			var Dpitch: float = (CamPitchSmooth - PrevCamPitch) / SafeDt
			PrevCamYaw = CamYawSmooth
			PrevCamPitch = CamPitchSmooth
			RotVec = Vector2(-Dyaw, Dpitch) * 0.16

		var RotMag: float = RotVec.length()
		var RotStrength: float = clampf((RotMag - 0.08) * 0.68, 0.0, 1.0) * 0.42

		var CurrentSpeed: float = absf(Spd.x)
		var BlurRange: float = maxf(MotionBlurSpeedMax - MotionBlurSpeedStart, 0.01)
		var SpeedFactor: float = clampf((CurrentSpeed - MotionBlurSpeedStart) / BlurRange, 0.0, 1.0)
		var SpeedStrength: float = SpeedFactor * MotionBlurStrength * 0.72

		var LatDir := Vector2.ZERO
		if CameraNode and is_instance_valid(CameraNode) and CameraNode.is_inside_tree():
			var CamBasis: Basis = CameraNode.global_transform.basis
			var CamVel: Vector3 = (CameraNode.global_position - PrevCameraPos) / SafeDt
			PrevCameraPos = CameraNode.global_position
			var LocalCamVel: Vector3 = CamBasis.inverse() * CamVel
			var LateralVel := Vector2(LocalCamVel.x, -LocalCamVel.y)
			if LateralVel.length() > 0.05:
				LatDir = LateralVel.normalized() * clampf(LateralVel.length() / 16.0, 0.0, 1.0) * 0.35

		var TargetDir := Vector2.ZERO
		if RotMag > 0.05:
			TargetDir = RotVec.normalized() * clampf(RotMag, 0.0, 1.0) + LatDir * 0.2
		else:
			TargetDir = LatDir
		if TargetDir.length() > 1.0:
			TargetDir = TargetDir.normalized()

		var TargetStrength: float = clampf(maxf(RotStrength, SpeedStrength) + minf(RotStrength, SpeedStrength) * 0.25, 0.0, 0.52)
		var RotWeight: float = RotStrength / maxf(RotStrength + SpeedStrength, 0.001)
		var TargetRadial: float = lerpf(0.65, 0.05, RotWeight)

		var StrRate: float = 20.0 if TargetStrength > MotionBlurCurrent else 14.0
		if MotionBlurCurrent < 0.015 and TargetStrength > 0.02:
			MotionBlurDir = TargetDir
			MotionBlurRadial = TargetRadial
		else:
			MotionBlurDir = MotionBlurDir.lerp(TargetDir, 1.0 - exp(-22.0 * Dt))
			MotionBlurRadial = lerpf(MotionBlurRadial, TargetRadial, 1.0 - exp(-20.0 * Dt))
		MotionBlurCurrent = lerpf(MotionBlurCurrent, TargetStrength, 1.0 - exp(-StrRate * Dt))

		if MotionBlurCurrent > 0.006:
			MotionBlurOverlay.visible = true
			MotionBlurOverlay.material.set_shader_parameter("blur_strength", MotionBlurCurrent)
			MotionBlurOverlay.material.set_shader_parameter("blur_direction", MotionBlurDir)
			MotionBlurOverlay.material.set_shader_parameter("radial_factor", MotionBlurRadial)
		else:
			MotionBlurOverlay.visible = false
			MotionBlurCurrent = 0.0

func Lstep() -> void:
	Footstep("Foot_L")

func Rstep() -> void:
	Footstep("Foot_R")

func Footworldpos(BoneName: String) -> Vector3:
	if Bones is Skeleton3D and BoneName != "":
		var Idx: int = Bones.find_bone(BoneName)
		if Idx >= 0:
			var FootWorld: Vector3 = Bones.global_transform * Bones.get_bone_global_pose(Idx).origin
			if FootWorld.is_finite():
				return Vector3(FootWorld.x, Pos.y + 0.05, FootWorld.z)
	return Pos + Vector3(0.0, 0.05, 0.0)

func Floormaterial() -> String:
	var LocalMaterial: String = "plastic"
	if FloorNode != null and is_instance_valid(FloorNode):
		if FloorNode.has_meta("Material"):
			LocalMaterial = FloorNode.get_meta("Material").to_lower()
		else:
			var ShapeNode: Node = null
			if FloorNode is CollisionObject3D and FloorShapeIdx >= 0:
				var OwnerId = FloorNode.shape_find_owner(FloorShapeIdx)
				if OwnerId >= 0:
					ShapeNode = FloorNode.shape_owner_get_owner(OwnerId)
			var Parent: Node = ShapeNode.get_parent() if ShapeNode != null else FloorNode
			if Parent != null:
				for Child in Parent.get_children():
					if Child is MeshInstance3D and Child.has_meta("Material"):
						LocalMaterial = Child.get_meta("Material").to_lower()
						break
	return LocalMaterial

func Dustcolor(LocalMaterial: String) -> Color:
	if LocalMaterial == "grass":
		return Color(0.80, 0.88, 0.72, 0.56)
	elif LocalMaterial == "metal":
		return Color(0.90, 0.94, 0.98, 0.44)
	elif LocalMaterial == "dirt" or LocalMaterial == "sand":
		return Color(0.90, 0.82, 0.68, 0.60)
	return Color(0.94, 0.91, 0.86, 0.52)

func Footstep(BoneName: String = "") -> void:
	if not Flag.grounded or State == Constants.State.Roll or State == Constants.State.Spindash or State == Constants.State.Drift:
		return

	var LocalMaterial: String = Floormaterial()
	if not TailsMachSfxActive:
		Soundmanager.Footstep(self, LocalMaterial)

	var StepPos: Vector3 = Footworldpos(BoneName)
	var MoveSpeed: float = Spd.length()
	if InWaterBodyPrev or LocalMaterial == "water":
		var WPos: Vector3 = Vector3(StepPos.x, WaterSurfaceY + 0.03, StepPos.z) if absf(Pos.y - WaterSurfaceY) < 2.0 else StepPos
		var T: float = clampf(MoveSpeed / 6.0, 0.0, 1.0)
		if FxFootstepWater != null and is_instance_valid(FxFootstepWater):
			FxFootstepWater.global_position = WPos
			FxFootstepWater.initial_velocity_min = lerpf(1.4, 3.0, T)
			FxFootstepWater.initial_velocity_max = lerpf(2.8, 5.2, T)
			FxFootstepWater.emitting = false
			FxFootstepWater.restart()
			FxFootstepWater.emitting = true
		if FxFootstepRipple != null and is_instance_valid(FxFootstepRipple):
			FxFootstepRipple.global_position = WPos
			FxFootstepRipple.emitting = false
			FxFootstepRipple.restart()
			FxFootstepRipple.emitting = true
	elif MoveSpeed > 0.25 and FxFootstepDust != null and is_instance_valid(FxFootstepDust):
		var T: float = clampf(MoveSpeed / 6.0, 0.0, 1.0)
		FxFootstepDust.color = Dustcolor(LocalMaterial)
		FxFootstepDust.global_position = StepPos
		FxFootstepDust.direction = (-Heading() * 0.55 + Upvec() * 0.65).normalized()
		FxFootstepDust.scale_amount_min = lerpf(0.24, 0.40, T)
		FxFootstepDust.scale_amount_max = lerpf(0.46, 0.78, T)
		FxFootstepDust.initial_velocity_min = lerpf(0.45, 1.05, T)
		FxFootstepDust.initial_velocity_max = lerpf(1.0, 2.0, T)
		FxFootstepDust.emitting = false
		FxFootstepDust.restart()
		FxFootstepDust.emitting = true

func Spill() -> void:
	if RingsToSpill <= 0:
		return

	var LoseRings: int = RingsToSpill
	var Look: Vector3 = Heading()
	var LookAng: float = atan2(Look.x, Look.z)
	var SpawnPos: Vector3 = Middle()
	if SpilledRingScene == null:
		SpilledRingScene = Dseresourcepreloader.Preloadscene("res://scenes/objects/Spilled.tscn")
	if not SpilledRingScene:
		RingsToSpill = 0
		return

	var SceneTreeRef := get_tree()
	var RingHost: Node = SceneTreeRef.current_scene if (SceneTreeRef != null and SceneTreeRef.current_scene != null) else get_parent()
	if RingHost == null:
		RingsToSpill = 0
		return

	var CircleRings: int = mini(LoseRings, 10)
	var AngInc: float = PI * 2.0 / float(CircleRings)
	var RingAng: float = LookAng

	for I in range(CircleRings):
		var LocalRing = SpilledRingScene.instantiate()
		LocalRing.position = SpawnPos
		LocalRing.Velocity = Vector3(-sin(RingAng) * 4.5, 8.0, -cos(RingAng) * 4.5)
		RingHost.add_child(LocalRing)
		RingAng += AngInc

	if LoseRings > 10:
		var CircleRings2: int = mini(LoseRings - 10, 10)
		var AngInc2: float = PI * 2.0 / float(CircleRings2)
		var Ang2: float = LookAng

		for I in range(CircleRings2):
			var Ring2 = SpilledRingScene.instantiate()
			Ring2.position = SpawnPos
			Ring2.Velocity = Vector3(-sin(Ang2) * 3.0, 6.0, -cos(Ang2) * 3.0)
			RingHost.add_child(Ring2)
			Ang2 += AngInc2

	RingsToSpill = 0
