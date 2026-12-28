@tool
extends Baseobject
class_name Pulley

enum PulleyState { Ready, Riding, HoldingTop, returning }

@export var Height: float = 16.0:
	set(Val):
		Height = maxf(Val, 2.0)
		if is_inside_tree():
			var ep := get_node_or_null("EndPoint") as Marker3D
			if ep != null:
				ep.position.y = Height
		Updatevisuals()

@export var PullSpeed: float = 28.0
@export var StartSpeed: float = 10.0
@export var Acceleration: float = 52.0
@export var LaunchSpeed: float = 21.0
@export var LaunchForward: float = 10.5
@export var ReturnSpeed: float = 14.0
@export var ReturnDelay: float = 0.35
@export var TouchRadius: float = 2.2
@export var GrabOffset: Vector3 = Vector3(0.0, -0.36, 0.0)
@export var AllowJumpOff: bool = true

@export var ModelScale: float = 0.35:
	set(Val):
		ModelScale = maxf(Val, 0.05)
		Updatevisuals()

var State: int = PulleyState.Ready
var Progress: float = 0.0
var CurrentSpeed: float = 0.0
var ReturnTimer: float = 0.0
var Rider = null
var InitialHomingTarget: bool = true
var LastEndPos: Vector3 = Vector3(0.0, 16.0, 0.0)

func _ready() -> void:
	if Engine.is_editor_hint():
		Ensureendpoint()
		Updatevisuals()
		return
	super._ready()
	InitialHomingTarget = HomingTarget
	Ensureendpoint()
	Updatevisuals()

func Ensureendpoint() -> Marker3D:
	var Ep := get_node_or_null("EndPoint") as Marker3D
	if Ep == null:
		Ep = Marker3D.new()
		Ep.name = "EndPoint"
		Ep.position = Vector3(0.0, Height, 0.0)
		Ep.gizmo_extents = 1.2
		add_child(Ep)
		if Engine.is_editor_hint() and get_tree() and get_tree().edited_scene_root:
			Ep.owner = get_tree().edited_scene_root
	return Ep

func Endlocal() -> Vector3:
	var Ep := get_node_or_null("EndPoint") as Marker3D
	if Ep != null:
		return Ep.position
	return Vector3(0.0, Height, 0.0)

func _process(_Delta: float) -> void:
	if Engine.is_editor_hint():
		var EpPos := Endlocal()
		if not EpPos.is_equal_approx(LastEndPos):
			LastEndPos = EpPos
			Height = maxf(EpPos.y, 2.0)
			Updatevisuals()

func _physics_process(Delta: float) -> void:
	if Engine.is_editor_hint():
		return

	var EndLocal := Endlocal()
	var TotalLen := maxf(EndLocal.length(), 0.5)

	if State == PulleyState.Riding:
		if Rider == null or not is_instance_valid(Rider) or Rider.State != Constants.State.Pulley or Rider.CustomPulley != self:
			Stoprideaudio(Rider)
			Rider = null
			State = PulleyState.returning
			ReturnTimer = 0.0
	elif State == PulleyState.HoldingTop:
		ReturnTimer -= Delta
		if ReturnTimer <= 0.0:
			State = PulleyState.returning
	elif State == PulleyState.returning:
		Progress = maxf(Progress - ReturnSpeed * Delta, 0.0)
		Updatevisuals()
		if Progress <= 0.001:
			Progress = 0.0
			State = PulleyState.Ready
			HomingTarget = InitialHomingTarget
			Updatevisuals()

	if State != PulleyState.Ready and Progress > TotalLen:
		Progress = TotalLen

func Updatevisuals() -> void:
	var EndLocal := Endlocal()
	var TotalLen := maxf(EndLocal.length(), 0.01)
	var Dir := EndLocal / TotalLen
	var T := clampf(Progress / TotalLen, 0.0, 1.0)
	var HandleLocal := Dir * (TotalLen * T)

	var Handle := get_node_or_null("Handle") as Node3D
	if Handle != null:
		Handle.position = HandleLocal
		Handle.scale = Vector3.ONE * ModelScale

	var Anchor := get_node_or_null("Anchor") as Node3D
	if Anchor != null:
		Anchor.position = EndLocal
		Anchor.scale = Vector3.ONE * ModelScale

	var Rope := get_node_or_null("Rope") as MeshInstance3D
	if Rope != null:
		var RopeStart := HandleLocal + Dir * (2.0 * ModelScale)
		var RopeVec := EndLocal - RopeStart
		var RopeLen := RopeVec.length()
		if RopeLen <= 0.08:
			Rope.visible = false
		else:
			Rope.visible = true
			Rope.position = (RopeStart + EndLocal) * 0.5
			var RopeDir := RopeVec / RopeLen
			var RotBasis := Cframehelpers.Fromtorotation(Vector3.UP, RopeDir)
			Rope.basis = RotBasis * Basis.from_scale(Vector3(ModelScale, RopeLen, ModelScale))

func Radius() -> float:
	return TouchRadius

func Center() -> Vector3:
	var Handle := get_node_or_null("Handle") as Node3D
	if Handle != null:
		return Handle.global_position
	return global_position

func Middle() -> Vector3:
	return Center()

func Touch(Player) -> void:
	if Engine.is_editor_hint():
		return
	if State != PulleyState.Ready:
		return
	if Player == null or not is_instance_valid(Player):
		return
	if Player.State == Constants.State.Pulley or Player.State == Constants.State.Hurt or Player.State == Constants.State.Dead:
		return
	if Player.PulleyGrace == self:
		return

	Grabplayer(Player)

func Grabplayer(Player) -> void:
	Player.Disengage()
	if Player.has_method("Uncurl"):
		Player.Uncurl()

	Rider = Player
	State = PulleyState.Riding
	Progress = 0.0
	CurrentSpeed = StartSpeed
	HomingTarget = false

	Player.CustomPulley = self
	Player.State = Constants.State.Pulley
	Player.Flag.grounded = false
	Player.Flag.air_kick = false
	Player.Spd = Vector3.ZERO
	Player.Gspd = Vector3.ZERO

	var Fwd := Worldforward()
	var UprightBasis := Basis.looking_at(Fwd, Vector3.UP)
	Player.Setangle(Player.Anglefromrbx(UprightBasis))

	var HandlePos := Center()
	Player.Pos = HandlePos + GrabOffset
	Player.PrevPos = Player.Pos
	Player.RenderPos = Player.Pos
	Player.global_position = Player.Pos
	Player.VisAng = Player.Angletorbx(Player.Ang).orthonormalized()
	Player.VisualRailBalance = 0.0
	Player.RailSwitchVisualOff = Vector3.ZERO
	Player.RailSwitchLerp = 1.0
	Player.RailIsSwitching = false
	if Player.Visual != null:
		Player.Visual.global_transform = Transform3D(Player.VisAng, Player.RenderPos + Player.VisAng.y * Player.Characteryoff())

	Player.AnimName = "PulleyStart"
	Player.ResetAnim = true

	Soundmanager.Sound(Player, "Pulley")
	Updatevisuals()

func Stepplayer(Player) -> bool:
	if State != PulleyState.Riding or Rider != Player:
		return false

	var Dt := 1.0 / float(Constants.Framerate)
	var EndLocal := Endlocal()
	var TotalLen := maxf(EndLocal.length(), 0.5)

	CurrentSpeed = move_toward(CurrentSpeed, PullSpeed, Acceleration * Dt)
	Progress += CurrentSpeed * Dt

	if Progress >= TotalLen:
		Progress = TotalLen
		Updatevisuals()
		Launchplayer(Player)
		return false

	Updatevisuals()

	var HandlePos := Center()
	var PullDir := (to_global(EndLocal) - global_position).normalized()
	Player.Pos = HandlePos + GrabOffset
	Player.Gspd = PullDir * CurrentSpeed
	Player.Spd = Player.Localvec(Player.Gspd) / (float(Constants.Framerate) * Player.P.scale)
	Player.Flag.grounded = false
	return true

func Launchplayer(Player) -> void:
	Stoprideaudio(Player)
	Rider = null
	State = PulleyState.HoldingTop
	ReturnTimer = ReturnDelay

	var EndLocal := Endlocal()
	var PullDir := (to_global(EndLocal) - global_position).normalized()
	var Fwd := Worldforward()

	var WorldVel := PullDir * LaunchSpeed + Fwd * LaunchForward
	var UprightBasis := Basis.looking_at(Fwd, Vector3.UP)
	Player.Setangle(Player.Anglefromrbx(UprightBasis))
	Player.Pos = Center() + GrabOffset
	Player.PrevPos = Player.Pos
	Player.Spd = Player.Localvec(WorldVel) / (float(Constants.Framerate) * Player.P.scale)
	Player.Gspd = WorldVel

	Player.CustomPulley = null
	Player.PulleyGrace = self
	Player.PulleyGraceTimer = 20
	Player.State = Constants.State.Airborne
	Player.Flag.grounded = false
	Player.Flag.air_kick = true
	Player.SpringTimer = 14.0
	Player.AnimName = "PulleyEnd"
	Player.ResetAnim = true

	Soundmanager.Sound(Player, "Jump")

func Jumpoff(Player) -> void:
	if Rider != Player:
		return
	Stoprideaudio(Player)
	Rider = null
	State = PulleyState.returning
	ReturnTimer = 0.0

	var Fwd := Worldforward()
	Player.CustomPulley = null
	Player.PulleyGrace = self
	Player.PulleyGraceTimer = 18
	Player.State = Constants.State.Airborne
	Player.Flag.grounded = false
	Player.Flag.air_kick = true
	Player.Curl()
	Player.Spd.y = maxf(Player.Spd.y, Player.P.jmp_y_spd)
	Player.Spd.x = maxf(Player.Spd.x, 1.4)
	Player.Gspd = Player.Worldvec(Player.Spd * (float(Constants.Framerate) * Player.P.scale)) + Fwd * 2.0
	Player.AnimName = "Roll"
	Player.ResetAnim = true

	Soundmanager.Sound(Player, "Jump")

func Releaseplayer(Player, PlayEndAnim: bool = false) -> void:
	if Rider != Player:
		return
	Stoprideaudio(Player)
	Rider = null
	State = PulleyState.returning
	ReturnTimer = 0.0
	if Player != null and is_instance_valid(Player):
		Player.CustomPulley = null
		Player.PulleyGrace = self
		Player.PulleyGraceTimer = 16
		if PlayEndAnim:
			Player.AnimName = "PulleyEnd"
			Player.ResetAnim = true

func Stoprideaudio(Player) -> void:
	if Player != null and is_instance_valid(Player):
		Soundmanager.Stopsfx(Player, "Pulley")

func Worldforward() -> Vector3:
	var Fwd := -global_basis.z
	Fwd.y = 0.0
	if Fwd.length_squared() < 0.0001:
		return Vector3.FORWARD
	return Fwd.normalized()
