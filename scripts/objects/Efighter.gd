extends Baseobject
class_name Eggfighterenemy

enum AiMode {
	IdlePatrol,
	Alert,
	Chase,
	Taunt,
	AttackWindup,
	AttackStrike,
	CelebrateTaunt,
	Launched,
	Respawning,
}

@export_group("AI")
@export var AiEnabled: bool = false
@export var DetectRange: float = 24.0
@export var LoseTargetRange: float = 34.0
@export var PatrolRadius: float = 5.0
@export var WalkSpeed: float = 2.6
@export var ChaseSpeed: float = 6.2
@export var AttackRange: float = 4.6
@export var AttackStrikeRange: float = 5.4
@export var AttackCooldownSec: float = 1.55
@export var HeightUnreachableDelta: float = 2.6
@export var BodyRadius: float = 1.15
@export var EnemyFrontStopDist: float = 3.2
@export var EnemyMinSeparation: float = 2.4

@export_group("Combat & Ballistic")
@export var TouchRadius: float = 2.0
@export var CenterHeightOffset: float = 1.85
@export var WallCheckRadius: float = 1.35
@export var FlightGravity: float = 38.0
@export var LaunchSpeedMin: float = 24.0
@export var LaunchSpeedMax: float = 36.0
@export var BoostLaunchSpeedMult: float = 1.75
@export var BoostLaunchBonusMin: float = 22.0
@export var BoostLaunchBonusMax: float = 32.0
@export var MaxLaunchSpeed: float = 195.0
@export var UpwardSpeedMin: float = 9.0
@export var UpwardSpeedMax: float = 14.0
@export var SidewaysStrength: float = 8.0
@export var ExplosionTimeoutSec: float = 3.5
@export var EffectTailTimeSec: float = 2.0

var OriginTransform: Transform3D = Transform3D.IDENTITY
var AnimPlayer: AnimationPlayer = null
var Meshes: Array[MeshInstance3D] = []

var CurrentAi: int = AiMode.IdlePatrol
var IsFlying: bool = false
var IsRespawning: bool = false
var WasBoostLaunched: bool = false
var FlightVel: Vector3 = Vector3.ZERO
var ResetGen: int = 0
var FlightToken: int = 0

var AiTimer: float = 0.0
var AiElapsed: float = 0.0
var AttackCooldown: float = 0.0
var BlockedWaitTimer: float = 0.0
var PatrolWalking: bool = false
var PatrolTarget: Vector3 = Vector3.ZERO
var DetourSign: float = 1.0
var DetourCommitTimer: float = 0.0
var SteerCacheDir: Vector3 = Vector3.ZERO
var SteerCacheTimer: float = 0.0
var SteerLastDesired: Vector3 = Vector3.ZERO
var UnreachableSearchTimer: float = 0.0
var StuckCheckTimer: float = 0.0
var LastProgressPos: Vector3 = Vector3.ZERO
var StuckCount: int = 0
var WindupChargeSwitched: bool = false
var StrikeHitAttempted: bool = false
var StrikeDir: Vector3 = Vector3.FORWARD
var LastPlayedClip: String = ""

func _ready() -> void:
	super._ready()
	add_to_group("EggFighterEnemy")
	add_to_group("Enemies")
	HomingTarget = true
	OriginTransform = transform
	LastProgressPos = global_position
	AnimPlayer = find_child("AnimationPlayer", true, false) as AnimationPlayer
	if AnimPlayer != null:
		AnimPlayer.playback_default_blend_time = 0.18
	Meshes = Objectcommon.Collectmeshes(self)
	Patrol(false)
	Playidleanim(true, 0.0)

func Clip(Candidates: Array[String], ForceRestart: bool = false, Looped: bool = false, BlendSec: float = 0.18) -> void:
	if AnimPlayer == null:
		return
	for Anim in Candidates:
		if AnimPlayer.has_animation(Anim):
			var A: Animation = AnimPlayer.get_animation(Anim)
			if A != null:
				A.loop_mode = Animation.LOOP_LINEAR if Looped else Animation.LOOP_NONE
			var NeedsPlay: bool = ForceRestart or LastPlayedClip != Anim or not AnimPlayer.is_playing()
			if NeedsPlay:
				LastPlayedClip = Anim
				AnimPlayer.play(Anim, BlendSec)
			return

func Playidleanim(ForceRestart: bool = false, BlendSec: float = 0.24) -> void:
	Clip(["efn_idle_loop", "efs_idle_loop"], ForceRestart, true, BlendSec)

func Flinch(AnimName: String) -> void:
	var Ordered: Array[String] = [AnimName, "efn_damage_b", "efn_damage_roll", "efn_damage_f", "efs_damage_b"]
	Clip(Ordered, true, false, 0.05)

func Radius() -> float:
	return TouchRadius

func Center() -> Vector3:
	return global_position + Vector3(0.0, CenterHeightOffset, 0.0)

func Middle() -> Vector3:
	return Center()

func Touch(Player) -> void:
	if IsFlying or IsRespawning or not HomingTarget:
		return
	if Objectcommon.Vulnerable(Player):
		var IsBoost: bool = Objectcommon.Boosting(Player)
		var IsHoming: bool = (Player.get("State") == Constants.State.Homing)
		WasBoostLaunched = IsBoost
		var PlayerWorldSpd: float = Objectcommon.Speedmps(Player)
		var LaunchDir: Vector3 = Objectcommon.Launchdir(Player, global_position)
		var HitClip: String = Objectcommon.Hitanim(Player)
		var SpdOverride: float
		var UpOverride: float = -1.0
		if IsBoost:
			var EffPlayerSpd: float = maxf(PlayerWorldSpd, 48.0)
			SpdOverride = clampf(EffPlayerSpd * BoostLaunchSpeedMult + randf_range(BoostLaunchBonusMin, BoostLaunchBonusMax), LaunchSpeedMin, MaxLaunchSpeed)
			UpOverride = randf_range(UpwardSpeedMin, UpwardSpeedMax) + clampf(EffPlayerSpd * 0.14, 0.0, 14.0)
		elif IsHoming:
			SpdOverride = randf_range(16.0, 24.0)
			UpOverride = randf_range(6.0, 10.0)
		else:
			SpdOverride = clampf(maxf(randf_range(LaunchSpeedMin, LaunchSpeedMax), PlayerWorldSpd * 1.5 + 16.0), LaunchSpeedMin, MaxLaunchSpeed)
			UpOverride = randf_range(UpwardSpeedMin, UpwardSpeedMax) + clampf(PlayerWorldSpd * 0.08, 0.0, 8.0)
		Objectcommon.Reward(Player)
		var SideScale: float = 0.15 if IsBoost else 1.0
		Knock(LaunchDir, SpdOverride, HitClip, SideScale, UpOverride)
	else:
		if Player.has_method("Damage"):
			if Player.Damage(Center()) and AiEnabled:
				Celebrate(Player)

func Chainfx(Weight: float = 1.0) -> void:
	if not WasBoostLaunched:
		return
	var Pl = Target()
	if Pl != null and is_instance_valid(Pl):
		var PlPos: Vector3 = Locate(Pl)
		if global_position.distance_squared_to(PlPos) <= 65.0 * 65.0 and Pl.has_method("Chainpulse"):
			Pl.Chainpulse(Weight)

func Ricochet(IncomingVelocity: Vector3, FromBoost: bool = false) -> void:
	if IsFlying or IsRespawning or not HomingTarget:
		return
	WasBoostLaunched = FromBoost
	if FromBoost:
		Objectcommon.Sfx3d(self, Middle(), Objectcommon.ENEMY_IMPACT_STREAM, -1.0, 0.94, 1.08)
		Chainfx(1.0)
	var Dir := Vector3(IncomingVelocity.x, 0.0, IncomingVelocity.z)
	var SpdMag: float = clampf(IncomingVelocity.length() * 0.95, LaunchSpeedMin, MaxLaunchSpeed)
	Knock(Dir, SpdMag, "efs_damage_roll", 0.25, -1.0)

func Knock(Direction: Vector3, SpeedOverride: float = -1.0, HitClip: String = "efn_damage_b", SideScale: float = 1.0, UpwardOverride: float = -1.0) -> void:
	if IsFlying or IsRespawning:
		return
	CurrentAi = AiMode.Launched
	Objectcommon.Unrevive(Meshes)
	Objectcommon.Sfx3d(self, Middle(), Objectcommon.ENEMY_HIT_STREAM, 0.0, 0.90, 1.10)
	Flinch(HitClip)
	Launch(Direction, SpeedOverride, SideScale, UpwardOverride)

func Launch(Direction: Vector3, SpeedOverride: float = -1.0, SideScale: float = 1.0, UpwardOverride: float = -1.0) -> void:
	IsFlying = true
	HomingTarget = false
	FlightToken += 1
	var MyGen: int = ResetGen
	var MyFlight: int = FlightToken

	var Away := Vector3(Direction.x, 0.0, Direction.z)
	if Away.length_squared() < 0.0001:
		Away = Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
	if Away.length_squared() < 0.0001:
		Away = Vector3.FORWARD
	Away = Away.normalized()

	var LaunchSpd: float = clampf(SpeedOverride if SpeedOverride > 0.0 else randf_range(LaunchSpeedMin, LaunchSpeedMax), LaunchSpeedMin, MaxLaunchSpeed)
	var UpwardSpd: float = UpwardOverride if UpwardOverride > 0.0 else randf_range(UpwardSpeedMin, UpwardSpeedMax)
	var RightAxis: Vector3 = Away.cross(Vector3.UP).normalized()
	var Sideways: float = (randf() - 0.5) * SidewaysStrength * SideScale
	FlightVel = Away * LaunchSpd + Vector3(0.0, UpwardSpd, 0.0) + RightAxis * Sideways

	Snap(-Away)

	if is_inside_tree():
		get_tree().create_timer(ExplosionTimeoutSec).timeout.connect(func():
			if not is_instance_valid(self) or MyGen != ResetGen or MyFlight != FlightToken:
				return
			if IsFlying:
				Explode(Middle())
		)

func Snap(TargetDir: Vector3) -> void:
	var Flat := Vector3(TargetDir.x, 0.0, TargetDir.z)
	if Flat.length_squared() < 0.0001:
		return
	var CurFwd := Vector3(transform.basis.y.x, 0.0, transform.basis.y.z)
	if CurFwd.length_squared() < 0.0001:
		return
	var YawDelta: float = Vectorhelpers.Signedangle(CurFwd.normalized(), Flat.normalized(), Vector3.UP)
	transform.basis = Basis(Vector3.UP, YawDelta) * transform.basis

func Aim(TargetDir: Vector3, MaxStepRad: float) -> void:
	var Flat := Vector3(TargetDir.x, 0.0, TargetDir.z)
	if Flat.length_squared() < 0.0001:
		return
	var CurFwd := Vector3(transform.basis.y.x, 0.0, transform.basis.y.z)
	if CurFwd.length_squared() < 0.0001:
		return
	var SignedAng: float = Vectorhelpers.Signedangle(CurFwd.normalized(), Flat.normalized(), Vector3.UP)
	var StepAng: float = clampf(SignedAng, -MaxStepRad, MaxStepRad)
	if absf(StepAng) > 0.0005:
		transform.basis = Basis(Vector3.UP, StepAng) * transform.basis

func _physics_process(Dt: float) -> void:
	if IsFlying:
		Soar(Dt)
	elif not IsRespawning and HomingTarget:
		if AiEnabled:
			Think(Dt)
		else:
			Playidleanim(false, 0.24)

func Soar(Dt: float) -> void:
	FlightVel.y -= FlightGravity * Dt
	var Move: Vector3 = FlightVel * Dt
	var CurCenter: Vector3 = Middle()
	var NextCenter: Vector3 = CurCenter + Move

	var HitEnemy: Node3D = Findchain(CurCenter, NextCenter)
	if HitEnemy != null:
		if HitEnemy.has_method("Ricochet"):
			HitEnemy.Ricochet(FlightVel, WasBoostLaunched)
		var HitPos: Vector3 = HitEnemy.Middle() if HitEnemy.has_method("Middle") else HitEnemy.global_position
		Explode(HitPos)
		return

	var SpaceState := get_world_3d().direct_space_state if get_world_3d() != null else null
	if SpaceState != null:
		if Move.length_squared() > 0.000001:
			var MoveDir: Vector3 = Move.normalized()
			var FwdQuery := PhysicsRayQueryParameters3D.create(CurCenter, CurCenter + MoveDir * (Move.length() + WallCheckRadius), 1)
			var FwdHit: Dictionary = SpaceState.intersect_ray(FwdQuery)
			if not FwdHit.is_empty():
				var HitPt: Vector3 = FwdHit["position"]
				global_position = HitPt - Vector3(0.0, CenterHeightOffset, 0.0) - MoveDir * 0.35
				Explode(HitPt)
				return

		if FlightVel.y <= 0.0:
			var DownLen: float = CenterHeightOffset + maxf(-Move.y, 0.0)
			for CheckPt in [CurCenter, NextCenter]:
				var GroundQuery := PhysicsRayQueryParameters3D.create(CheckPt, CheckPt + Vector3(0.0, -DownLen, 0.0), 1)
				var GroundHit: Dictionary = SpaceState.intersect_ray(GroundQuery)
				if not GroundHit.is_empty():
					var GroundPt: Vector3 = GroundHit["position"]
					global_position = GroundPt
					Explode(GroundPt + Vector3(0.0, CenterHeightOffset * 0.75, 0.0))
					return

	global_position += Move

func Target():
	if Dseobjectmanager.Instance != null:
		var Pl = Dseobjectmanager.Instance.Getplayer()
		if Pl != null and is_instance_valid(Pl) and Pl.State != Constants.State.Dead and not Pl.IsFatalHurt:
			return Pl
	return null

func Locate(Pl) -> Vector3:
	return Pl.Pos if ("Pos" in Pl) else Pl.global_position

func Visible(Pl, Dist: float) -> bool:
	var SpaceState := get_world_3d().direct_space_state if get_world_3d() != null else null
	if SpaceState == null or Dist < 0.01:
		return true
	var EyeFrom: Vector3 = global_position + Vector3(0.0, CenterHeightOffset * 1.05, 0.0)
	var EyeTo: Vector3 = Locate(Pl) + Vector3(0.0, 0.85, 0.0)
	var Q := PhysicsRayQueryParameters3D.create(EyeFrom, EyeTo, 1)
	Q.hit_from_inside = true
	return SpaceState.intersect_ray(Q).is_empty()

func Solidray(SpaceState: PhysicsDirectSpaceState3D, FromPos: Vector3, ToPos: Vector3) -> Dictionary:
	var Q := PhysicsRayQueryParameters3D.create(FromPos, ToPos, 1)
	Q.collide_with_areas = false
	Q.hit_from_inside = true
	return SpaceState.intersect_ray(Q)

func Depenetrate(Pos: Vector3) -> Vector3:
	var SpaceState := get_world_3d().direct_space_state if get_world_3d() != null else null
	if SpaceState == null:
		return Pos
	var Result := Pos
	var TotalPush := Vector3.ZERO
	var Origin: Vector3 = Result + Vector3(0.0, 1.15, 0.0)
	for K in range(4):
		var Ang: float = (float(K) + 0.5) * TAU / 4.0
		var RayDir := Vector3(cos(Ang), 0.0, sin(Ang))
		var Hit := Solidray(SpaceState, Origin, Origin + RayDir * BodyRadius)
		if not Hit.is_empty():
			var HitPt: Vector3 = Hit["position"]
			var HitN: Vector3 = Hit["normal"]
			if HitN.y < 0.55:
				var DistXZ: float = Vector2(HitPt.x - Origin.x, HitPt.z - Origin.z).length()
				var Pen: float = maxf(BodyRadius - DistXZ, 0.0)
				var PushN := Vector3(HitN.x, 0.0, HitN.z)
				if PushN.length_squared() < 0.001:
					PushN = -RayDir
				else:
					PushN = PushN.normalized()
				if PushN.dot(-RayDir) < 0.0:
					PushN = -RayDir
				TotalPush += PushN * (Pen + 0.03)
	if TotalPush.length_squared() > 0.00001:
		var MaxPushLen: float = minf(TotalPush.length(), BodyRadius * 0.9)
		Result += TotalPush.normalized() * MaxPushLen
	return Result

func Floorcheck(SpaceState: PhysicsDirectSpaceState3D, PosXZ: Vector3, RefY: float) -> Dictionary:
	var FloorFrom := Vector3(PosXZ.x, RefY + 1.25, PosXZ.z)
	var FloorTo := Vector3(PosXZ.x, RefY - 1.85, PosXZ.z)
	var Hit := Solidray(SpaceState, FloorFrom, FloorTo)
	if Hit.is_empty():
		return {}
	var HitY: float = (Hit["position"] as Vector3).y
	if HitY - RefY > 0.95:
		return {}
	var HitN: Vector3 = Hit["normal"]
	if HitN.y < 0.45:
		return {}
	return Hit

func Probe(DirXZ: Vector3, MaxDist: float) -> float:
	var SpaceState := get_world_3d().direct_space_state if get_world_3d() != null else null
	if SpaceState == null:
		return MaxDist
	var Fwd := Vector3(DirXZ.x, 0.0, DirXZ.z)
	if Fwd.length_squared() < 0.0001:
		return 0.0
	Fwd = Fwd.normalized()
	var Side := Fwd.cross(Vector3.UP).normalized()
	var LatOffsets: Array[float] = [0.0, -BodyRadius * 0.78, BodyRadius * 0.78]
	var ClearDist: float = MaxDist

	for Lat in LatOffsets:
		var FromPt: Vector3 = global_position + Vector3(0.0, 1.15, 0.0) + Side * Lat
		var Hit := Solidray(SpaceState, FromPt, FromPt + Fwd * ClearDist)
		if not Hit.is_empty():
			var HitN: Vector3 = Hit["normal"]
			if HitN.y < 0.55:
				var D: float = Vector2((Hit["position"] as Vector3).x - FromPt.x, (Hit["position"] as Vector3).z - FromPt.z).length()
				var SafeD: float = maxf(D - BodyRadius * 0.45, 0.0)
				ClearDist = minf(ClearDist, SafeD)

	var FloorCheckDist: float = minf(ClearDist, 1.85)
	if FloorCheckDist < 0.8:
		return ClearDist
	var F1 := Floorcheck(SpaceState, global_position + Fwd * FloorCheckDist, global_position.y)
	if F1.is_empty():
		return 0.0
	return ClearDist

func Measurewallrepulsion() -> Vector3:
	var SpaceState := get_world_3d().direct_space_state if get_world_3d() != null else null
	if SpaceState == null:
		return Vector3.ZERO
	var Repel := Vector3.ZERO
	var CheckDist: float = BodyRadius + 0.75
	var Origin: Vector3 = global_position + Vector3(0.0, 1.15, 0.0)
	for K in range(4):
		var Ang: float = float(K) * TAU / 4.0
		var RayDir := Vector3(cos(Ang), 0.0, sin(Ang))
		var Hit := Solidray(SpaceState, Origin, Origin + RayDir * CheckDist)
		if not Hit.is_empty() and (Hit["normal"] as Vector3).y < 0.55:
			var D: float = (Hit["position"] as Vector3).distance_to(Origin)
			var Weight: float = clampf((CheckDist - D) / CheckDist, 0.0, 1.0)
			Repel += -RayDir * Weight
	return Vector3(Repel.x, 0.0, Repel.z)

func Navigate(DesiredDir: Vector3, Dt: float) -> Vector3:
	DetourCommitTimer = maxf(DetourCommitTimer - Dt, 0.0)
	SteerCacheTimer = maxf(SteerCacheTimer - Dt, 0.0)
	var FlatDir := Vector3(DesiredDir.x, 0.0, DesiredDir.z)
	if FlatDir.length_squared() < 0.0001:
		return Vector3.ZERO
	FlatDir = FlatDir.normalized()

	var ProbeMax: float = 4.6
	var DirectClear: float = Probe(FlatDir, ProbeMax)
	if DirectClear >= 3.2 and (DetourCommitTimer <= 0.0 or DirectClear >= ProbeMax - 0.1):
		DetourCommitTimer = 0.0
		SteerCacheDir = FlatDir
		SteerCacheTimer = 0.06
		SteerLastDesired = FlatDir
		return FlatDir

	if SteerCacheTimer > 0.0 and SteerCacheDir != Vector3.ZERO and SteerLastDesired.dot(FlatDir) > 0.85:
		if Probe(SteerCacheDir, 2.2) >= 1.35:
			return SteerCacheDir

	var Angles: Array[float] = [0.45, 0.92, 1.40, 2.05]
	var BestLeftDir := Vector3.ZERO
	var BestLeftScore: float = -INF
	var LeftRoomSum: float = 0.0

	var BestRightDir := Vector3.ZERO
	var BestRightScore: float = -INF
	var RightRoomSum: float = 0.0

	for AngOff in Angles:
		for SideSign in [1.0, -1.0]:
			var Cand: Vector3 = FlatDir.rotated(Vector3.UP, AngOff * SideSign).normalized()
			var ClearD: float = Probe(Cand, ProbeMax)
			if ClearD < 1.15:
				continue
			var RoomNorm: float = ClearD / ProbeMax
			var AlignScore: float = Cand.dot(FlatDir)
			var Score: float = RoomNorm * 1.45 + AlignScore * 0.85
			if SideSign > 0.0:
				LeftRoomSum += ClearD
				if Score > BestLeftScore:
					BestLeftScore = Score
					BestLeftDir = Cand
			else:
				RightRoomSum += ClearD
				if Score > BestRightScore:
					BestRightScore = Score
					BestRightDir = Cand

	var ChosenDir := Vector3.ZERO
	if DetourCommitTimer > 0.0:
		ChosenDir = BestLeftDir if DetourSign > 0.0 else BestRightDir
		if ChosenDir == Vector3.ZERO:
			DetourSign = -DetourSign
			DetourCommitTimer = 1.25
			ChosenDir = BestLeftDir if DetourSign > 0.0 else BestRightDir
	else:
		var LeftFinal: float = BestLeftScore + LeftRoomSum * 0.06 + (0.25 if DetourSign > 0.0 and BestLeftDir != Vector3.ZERO else 0.0)
		var RightFinal: float = BestRightScore + RightRoomSum * 0.06 + (0.25 if DetourSign < 0.0 and BestRightDir != Vector3.ZERO else 0.0)
		if BestLeftDir != Vector3.ZERO and (BestRightDir == Vector3.ZERO or LeftFinal >= RightFinal):
			DetourSign = 1.0
			DetourCommitTimer = 1.35
			ChosenDir = BestLeftDir
		elif BestRightDir != Vector3.ZERO:
			DetourSign = -1.0
			DetourCommitTimer = 1.35
			ChosenDir = BestRightDir

	if ChosenDir != Vector3.ZERO:
		var Repel := Measurewallrepulsion()
		if Repel.length_squared() > 0.001:
			var Combined := Vector3(ChosenDir.x + Repel.x * 0.45, 0.0, ChosenDir.z + Repel.z * 0.45)
			if Combined.length_squared() > 0.01:
				ChosenDir = Combined.normalized()
		SteerCacheDir = ChosenDir
		SteerCacheTimer = 0.12
		SteerLastDesired = FlatDir
		return ChosenDir

	SteerCacheDir = Vector3.ZERO
	return Vector3.ZERO

func Isenemyblockingahead(DirXZ: Vector3, CheckDist: float = -1.0) -> Node3D:
	if not is_inside_tree():
		return null
	var Fwd := Vector3(DirXZ.x, 0.0, DirXZ.z)
	if Fwd.length_squared() < 0.0001:
		return null
	Fwd = Fwd.normalized()
	var Side := Fwd.cross(Vector3.UP).normalized()
	var D: float = EnemyFrontStopDist if CheckDist < 0.0 else CheckDist
	var MyPos: Vector3 = global_position
	var ClosestBlocking: Node3D = null
	var BestFwd: float = INF
	for NodeObj in get_tree().get_nodes_in_group("Enemies"):
		if NodeObj == self or not is_instance_valid(NodeObj):
			continue
		if not NodeObj is Node3D:
			continue
		if NodeObj.get("IsFlying") or NodeObj.get("IsRespawning") or not bool(NodeObj.get("HomingTarget")):
			continue
		var OtherPos: Vector3 = (NodeObj as Node3D).global_position
		if absf(OtherPos.y - MyPos.y) > 3.5:
			continue
		var ToOther := Vector3(OtherPos.x - MyPos.x, 0.0, OtherPos.z - MyPos.z)
		var FwdDist: float = ToOther.dot(Fwd)
		var LatDist: float = absf(ToOther.dot(Side))
		var TotalDist: float = ToOther.length()
		var InFrontCorridor: bool = (FwdDist > -0.15 and FwdDist <= D and LatDist <= 1.85)
		var TooCloseAhead: bool = (TotalDist < EnemyMinSeparation and FwdDist >= -0.35)
		if (InFrontCorridor or TooCloseAhead) and FwdDist < BestFwd:
			BestFwd = FwdDist
			ClosestBlocking = NodeObj as Node3D
	return ClosestBlocking

func Stride(DirXZ: Vector3, Speed: float, Dt: float) -> bool:
	if DirXZ.length_squared() < 0.0001 or Speed <= 0.0 or Dt <= 0.0:
		return false
	var SpaceState := get_world_3d().direct_space_state if get_world_3d() != null else null
	var MoveDir: Vector3 = Vector3(DirXZ.x, 0.0, DirXZ.z).normalized()
	if Isenemyblockingahead(MoveDir, EnemyMinSeparation) != null:
		return false
	var TotalMove: float = Speed * Dt
	var SubSteps: int = maxi(1, int(ceilf(TotalMove / 0.35)))
	var StepLen: float = TotalMove / float(SubSteps)
	var MovedAny: bool = false

	for _S in range(SubSteps):
		var CurPos: Vector3 = global_position
		var StepVec: Vector3 = MoveDir * StepLen
		var HitWallThisStep: bool = false
		if SpaceState != null:
			var SlideNormal := Vector3.ZERO
			var Blocked: bool = false
			var SideAxis: Vector3 = MoveDir.cross(Vector3.UP).normalized()
			for Lat in [0.0, -BodyRadius * 0.60, BodyRadius * 0.60]:
				var Origin: Vector3 = CurPos + Vector3(0.0, 1.15, 0.0) + SideAxis * Lat
				var RayTarget: Vector3 = Origin + MoveDir * (StepLen + BodyRadius * 0.68)
				var WallHit := Solidray(SpaceState, Origin, RayTarget)
				if not WallHit.is_empty():
					var WN: Vector3 = WallHit["normal"]
					if WN.y < 0.55:
						Blocked = true
						HitWallThisStep = true
						SlideNormal = Vector3(WN.x, 0.0, WN.z)
						break

			if Blocked:
				if SlideNormal.length_squared() > 0.001:
					var NFlat: Vector3 = SlideNormal.normalized()
					var SlideVec: Vector3 = StepVec - NFlat * StepVec.dot(NFlat)
					if SlideVec.length_squared() > 0.00001:
						var SlideClear: float = Probe(SlideVec.normalized(), SlideVec.length() + BodyRadius * 0.65)
						if SlideClear >= SlideVec.length() + 0.1:
							StepVec = SlideVec
						else:
							StepVec = Vector3.ZERO
					else:
						StepVec = Vector3.ZERO
				else:
					StepVec = Vector3.ZERO

		if StepVec.length_squared() < 0.000001:
			global_position = Depenetrate(CurPos)
			break

		var CandidatePos: Vector3 = Depenetrate(CurPos + StepVec) if HitWallThisStep else (CurPos + StepVec)
		if SpaceState != null:
			var FloorHit := Floorcheck(SpaceState, CandidatePos, CurPos.y)
			if FloorHit.is_empty():
				break
			CandidatePos.y = (FloorHit["position"] as Vector3).y
		global_position = CandidatePos
		MovedAny = true

	return MovedAny

func Patrol(WalkNext: bool) -> void:
	PatrolWalking = WalkNext
	if PatrolWalking:
		AiTimer = randf_range(1.8, 3.0)
		var AngOff: float = randf_range(0.0, TAU)
		var Rad: float = randf_range(1.8, PatrolRadius)
		PatrolTarget = OriginTransform.origin + Vector3(cos(AngOff) * Rad, 0.0, sin(AngOff) * Rad)
	else:
		AiTimer = randf_range(2.2, 3.8)

func Enteralert(PlPos: Vector3) -> void:
	CurrentAi = AiMode.Alert
	AiTimer = 0.36
	AiElapsed = 0.0
	StuckCount = 0
	StuckCheckTimer = 0.0
	UnreachableSearchTimer = 0.0
	DetourCommitTimer = 0.0
	LastProgressPos = global_position
	var ToPl := Vector3(PlPos.x - global_position.x, 0.0, PlPos.z - global_position.z)
	if ToPl.length_squared() > 0.001:
		Aim(ToPl.normalized(), 0.75)
	Clip(["efn_idle_threat", "efn_look00"], true, false, 0.14)
	Objectcommon.Sfx3d(self, Middle(), Objectcommon.ENEMY_ALERT_STREAM, -1.0, 0.96, 1.08)

func Entertaunt(PlPos: Vector3) -> void:
	CurrentAi = AiMode.Taunt
	AiTimer = randf_range(1.6, 2.2)
	AiElapsed = 0.0
	StuckCount = 0
	UnreachableSearchTimer = 0.0
	var ToPl := Vector3(PlPos.x - global_position.x, 0.0, PlPos.z - global_position.z)
	if ToPl.length_squared() > 0.001:
		Aim(ToPl.normalized(), 0.85)
	Clip(["efn_threat_loop", "efn_idle_threat"], true, true, 0.2)
	Objectcommon.Sfx3d(self, Middle(), Objectcommon.ENEMY_ALERT_STREAM, -2.0, 0.86, 0.96)

func Celebrate(Pl) -> void:
	CurrentAi = AiMode.CelebrateTaunt
	AiTimer = 1.67
	AiElapsed = 0.0
	AttackCooldown = AttackCooldownSec
	if Pl != null and is_instance_valid(Pl):
		var PlPos: Vector3 = Locate(Pl)
		var ToPl := Vector3(PlPos.x - global_position.x, 0.0, PlPos.z - global_position.z)
		Aim(ToPl, 1.2)
	Clip(["efn_atk_success", "efn_threat_loop"], true, false, 0.16)
	Objectcommon.Sfx3d(self, Middle(), Objectcommon.ENEMY_ALERT_STREAM, -1.0, 1.08, 1.18)

func Think(Dt: float) -> void:
	AttackCooldown = maxf(AttackCooldown - Dt, 0.0)
	var Pl = Target()
	var HasPl: bool = (Pl != null)
	var PlPos: Vector3 = Locate(Pl) if HasPl else Vector3.ZERO
	var ToPlXZ: Vector3 = Vector3(PlPos.x - global_position.x, 0.0, PlPos.z - global_position.z) if HasPl else Vector3.ZERO
	var DistXZ: float = ToPlXZ.length()
	var Dy: float = (PlPos.y - global_position.y) if HasPl else 0.0

	match CurrentAi:
		AiMode.IdlePatrol:
			if HasPl and DistXZ <= DetectRange and absf(Dy) <= 9.0 and Visible(Pl, DistXZ):
				Enteralert(PlPos)
				return
			AiTimer -= Dt
			if PatrolWalking:
				var ToPt := Vector3(PatrolTarget.x - global_position.x, 0.0, PatrolTarget.z - global_position.z)
				if ToPt.length() <= 0.75 or AiTimer <= 0.0 or Isenemyblockingahead(ToPt, EnemyFrontStopDist) != null:
					Patrol(false)
					Playidleanim(false, 0.22)
				else:
					var Steer := Navigate(ToPt, Dt)
					if Steer != Vector3.ZERO and Isenemyblockingahead(Steer, EnemyFrontStopDist) == null:
						Aim(Steer, 4.5 * Dt)
						if Stride(Steer, WalkSpeed, Dt):
							Clip(["efn_walk_loop", "efs_walk_loop"], false, true, 0.22)
						else:
							Patrol(false)
					else:
						Patrol(false)
						Playidleanim(false, 0.22)
			else:
				if AiTimer <= 1.35 and LastPlayedClip == "efn_idle_loop" and randf() < 0.35:
					Clip(["efn_look00", "efn_look01"], true, false, 0.22)
				elif LastPlayedClip != "efn_look00" and LastPlayedClip != "efn_look01":
					Playidleanim(false, 0.24)
				elif AnimPlayer != null and not AnimPlayer.is_playing():
					Playidleanim(true, 0.24)
				if AiTimer <= 0.0:
					Patrol(true)

		AiMode.Alert:
			AiTimer -= Dt
			if HasPl:
				Aim(ToPlXZ, 10.0 * Dt)
			if AiTimer <= 0.0:
				if not HasPl or DistXZ > LoseTargetRange:
					CurrentAi = AiMode.IdlePatrol
					Patrol(false)
				elif Dy > HeightUnreachableDelta and DistXZ < 6.0:
					Entertaunt(PlPos)
				else:
					CurrentAi = AiMode.Chase
					LastProgressPos = global_position
					StuckCheckTimer = 0.0
					UnreachableSearchTimer = 0.0

		AiMode.Chase:
			if not HasPl or DistXZ > LoseTargetRange:
				CurrentAi = AiMode.IdlePatrol
				Patrol(false)
				return
			if DistXZ <= AttackRange and absf(Dy) <= 2.3 and AttackCooldown <= 0.0 and Visible(Pl, DistXZ):
				CurrentAi = AiMode.AttackWindup
				AiTimer = 0.55
				AiElapsed = 0.0
				WindupChargeSwitched = false
				StrikeDir = ToPlXZ.normalized() if DistXZ > 0.01 else Vector3(transform.basis.y.x, 0.0, transform.basis.y.z).normalized()
				Clip(["efn_atk_charge_s", "efn_atk_charge_loop"], true, false, 0.10)
				Objectcommon.Sfx3d(self, Middle(), Objectcommon.ENEMY_CHARGE_STREAM, -1.5, 0.96, 1.04)
				return

			if DistXZ <= AttackRange * 0.85 and absf(Dy) <= 2.3:
				BlockedWaitTimer = 0.0
				Aim(ToPlXZ, 8.0 * Dt)
				Playidleanim(false, 0.2)
				return

			if Isenemyblockingahead(ToPlXZ, EnemyFrontStopDist) != null:
				BlockedWaitTimer += Dt
				LastProgressPos = global_position
				StuckCheckTimer = 0.0
				Aim(ToPlXZ, 6.0 * Dt)
				if BlockedWaitTimer >= 0.85:
					Clip(["efn_threat_loop", "efn_idle_loop"], false, true, 0.22)
				else:
					Playidleanim(false, 0.22)
				return
			BlockedWaitTimer = 0.0

			var SteerChase := Navigate(ToPlXZ, Dt)
			if SteerChase != Vector3.ZERO:
				if Isenemyblockingahead(SteerChase, EnemyFrontStopDist) != null:
					Aim(ToPlXZ, 6.0 * Dt)
					Playidleanim(false, 0.22)
					return
				Aim(SteerChase, 7.2 * Dt)
				Stride(SteerChase, ChaseSpeed, Dt)
				Clip(["efn_run_loop", "efs_run_loop", "efn_walk_loop"], false, true, 0.16)
			else:
				Entertaunt(PlPos)
				return

			if Dy > HeightUnreachableDelta:
				UnreachableSearchTimer += Dt
				if UnreachableSearchTimer >= 1.15:
					Entertaunt(PlPos)
					return
			else:
				UnreachableSearchTimer = 0.0

			StuckCheckTimer += Dt
			if StuckCheckTimer >= 0.9:
				var Moved: float = Vector2(global_position.x - LastProgressPos.x, global_position.z - LastProgressPos.z).length()
				LastProgressPos = global_position
				StuckCheckTimer = 0.0
				if Moved < 0.45 and DistXZ > AttackRange:
					StuckCount += 1
					if StuckCount == 1:
						DetourSign = -DetourSign
						DetourCommitTimer = 1.4
					elif StuckCount >= 2 or Dy > HeightUnreachableDelta:
						Entertaunt(PlPos)
				else:
					StuckCount = 0

		AiMode.Taunt:
			AiTimer -= Dt
			if HasPl:
				Aim(ToPlXZ, 6.0 * Dt)
			if AiTimer <= 0.0:
				if HasPl and DistXZ <= LoseTargetRange and Dy <= HeightUnreachableDelta:
					CurrentAi = AiMode.Chase
					LastProgressPos = global_position
					StuckCheckTimer = 0.0
					StuckCount = 0
				elif HasPl and DistXZ <= LoseTargetRange and Dy > HeightUnreachableDelta:
					CurrentAi = AiMode.Chase
					UnreachableSearchTimer = 0.5
					DetourSign = -DetourSign
					DetourCommitTimer = 1.25
				else:
					CurrentAi = AiMode.IdlePatrol
					Patrol(false)

		AiMode.AttackWindup:
			AiTimer -= Dt
			AiElapsed += Dt
			if HasPl and DistXZ > 0.1:
				StrikeDir = ToPlXZ.normalized()
				Aim(StrikeDir, 10.0 * Dt)
			if not WindupChargeSwitched and AiElapsed >= 0.18:
				WindupChargeSwitched = true
				Clip(["efn_atk_charge_loop", "efn_atk_charge_s"], true, true, 0.08)
			if AiTimer <= 0.0:
				CurrentAi = AiMode.AttackStrike
				AiTimer = 0.70
				AiElapsed = 0.0
				StrikeHitAttempted = false
				Clip(["efn_atk_idle", "efs_atk_h_idle"], true, false, 0.06)
				Objectcommon.Sfx3d(self, Middle(), Objectcommon.ENEMY_DASH_STREAM, -1.0, 0.96, 1.06)

		AiMode.AttackStrike:
			AiTimer -= Dt
			AiElapsed += Dt
			if AiElapsed < 0.34 and DistXZ > 2.35 and Isenemyblockingahead(StrikeDir, EnemyMinSeparation) == null:
				Stride(StrikeDir, 3.4, Dt)
			if not StrikeHitAttempted and AiElapsed >= 0.22 and AiElapsed <= 0.44:
				if HasPl and DistXZ <= AttackStrikeRange and absf(Dy) <= 2.4:
					var ConeOk: bool = (DistXZ <= 2.75) or (ToPlXZ.normalized().dot(StrikeDir) >= 0.22)
					if ConeOk:
						StrikeHitAttempted = true
						if not Objectcommon.Vulnerable(Pl):
							if Pl.has_method("Damage") and Pl.Damage(Center()):
								Celebrate(Pl)
								return
			if AiTimer <= 0.0:
				AttackCooldown = AttackCooldownSec
				if HasPl and Dy > HeightUnreachableDelta:
					Entertaunt(PlPos)
				elif HasPl and DistXZ <= LoseTargetRange:
					CurrentAi = AiMode.Chase
				else:
					CurrentAi = AiMode.IdlePatrol
					Patrol(false)

		AiMode.CelebrateTaunt:
			AiTimer -= Dt
			if HasPl:
				Aim(ToPlXZ, 5.0 * Dt)
			if AiTimer <= 0.0:
				if HasPl and DistXZ <= LoseTargetRange:
					CurrentAi = AiMode.Chase
				else:
					CurrentAi = AiMode.IdlePatrol
					Patrol(false)

func Findchain(SegStart: Vector3, SegEnd: Vector3) -> Node3D:
	if not is_inside_tree():
		return null
	var Best: Node3D = null
	var BestDistSq: float = 2.25 * 2.25
	for NodeObj in get_tree().get_nodes_in_group("EggFighterEnemy"):
		if NodeObj == self or not is_instance_valid(NodeObj):
			continue
		if not NodeObj is Node3D:
			continue
		if NodeObj.get("IsFlying") or NodeObj.get("IsRespawning") or not bool(NodeObj.get("HomingTarget")):
			continue
		var OtherBase: Vector3 = (NodeObj as Node3D).global_position
		var Closest: Vector3 = Geometry3D.get_closest_point_to_segment(OtherBase + Vector3(0.0, CenterHeightOffset, 0.0), SegStart, SegEnd)
		if Closest.y < OtherBase.y - 0.8 or Closest.y > OtherBase.y + CenterHeightOffset * 2.2 + 0.8:
			continue
		var Dx: float = Closest.x - OtherBase.x
		var Dz: float = Closest.z - OtherBase.z
		var HorizSq: float = Dx * Dx + Dz * Dz
		if HorizSq <= BestDistSq:
			BestDistSq = HorizSq
			Best = NodeObj as Node3D
	return Best

func Explode(ExplosionPos: Vector3) -> void:
	if IsRespawning:
		return
	if WasBoostLaunched:
		Chainfx(0.75)
		WasBoostLaunched = false
	IsFlying = false
	IsRespawning = true
	CurrentAi = AiMode.Respawning
	HomingTarget = false
	Objectcommon.Unrevive(Meshes)
	Objectcommon.Showmeshes(Meshes, false)
	Objectcommon.Blast(self, ExplosionPos, 1.6)
	var ExplLen: float = Objectcommon.Sfx3d(self, ExplosionPos, Objectcommon.ENEMY_EXPLODE_STREAM, 1.5, 0.94, 1.06)

	var WaitTime: float = maxf(EffectTailTimeSec, ExplLen + EffectTailTimeSec)
	var MyGen: int = ResetGen
	if is_inside_tree():
		get_tree().create_timer(WaitTime).timeout.connect(func():
			if not is_instance_valid(self) or MyGen != ResetGen:
				return
			Respawn(MyGen)
		)

func Respawn(MyGen: int) -> void:
	if MyGen != ResetGen:
		return
	IsFlying = false
	IsRespawning = false
	WasBoostLaunched = false
	BlockedWaitTimer = 0.0
	CurrentAi = AiMode.IdlePatrol
	HomingTarget = true
	transform = OriginTransform
	LastProgressPos = global_position
	StuckCount = 0
	DetourSign = 1.0
	DetourCommitTimer = 0.0
	SteerCacheTimer = 0.0
	SteerCacheDir = Vector3.ZERO
	Objectcommon.Showmeshes(Meshes, true)
	Patrol(false)
	Playidleanim(true, 0.0)
	Objectcommon.Revivefx(self, Meshes, MyGen, func(): return ResetGen)

func Reset() -> void:
	ResetGen += 1
	FlightToken += 1
	IsFlying = false
	IsRespawning = false
	WasBoostLaunched = false
	BlockedWaitTimer = 0.0
	CurrentAi = AiMode.IdlePatrol
	FlightVel = Vector3.ZERO
	HomingTarget = true
	transform = OriginTransform
	LastProgressPos = global_position
	AttackCooldown = 0.0
	AiElapsed = 0.0
	StuckCount = 0
	DetourSign = 1.0
	DetourCommitTimer = 0.0
	SteerCacheTimer = 0.0
	SteerCacheDir = Vector3.ZERO
	UnreachableSearchTimer = 0.0
	Objectcommon.Unrevive(Meshes)
	Objectcommon.Showmeshes(Meshes, true)
	Patrol(false)
	Playidleanim(true, 0.0)
