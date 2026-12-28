class_name Dseobjectmanager
extends Node

var Objects: Array = []
var UpdateOscTime: float = 0.0
var PlayerRef = null

static var Instance = null

func _ready() -> void:
	Instance = self
	add_to_group("DSEObjectManager")
	call_deferred("Registerinitialobjects")

func _exit_tree() -> void:
	if Instance == self:
		Instance = null
	Objects.clear()
	PlayerRef = null

func Registerinitialobjects() -> void:
	if not is_inside_tree():
		return
	for Obj in get_tree().get_nodes_in_group("DSE_Object"):
		Registerobject(Obj)

func _physics_process(_Delta: float) -> void:
	Updateall()
	var Player = Getplayer()
	if Player:
		Touch(Player)

func Getplayer():
	if is_instance_valid(PlayerRef) and PlayerRef.is_inside_tree():
		return PlayerRef
	PlayerRef = get_tree().get_first_node_in_group("Player")
	return PlayerRef

func Registerobject(Obj) -> void:
	if is_instance_valid(Obj) and not Objects.has(Obj):
		Objects.append(Obj)

func Unregisterobject(Obj) -> void:
	Objects.erase(Obj)

func Touch(Player) -> void:
	if Player == null or not is_instance_valid(Player):
		return
	if Player.State == Constants.State.Dead or Player.IsFatalHurt or Player.DeathFreeze:
		return
	if Objects.is_empty():
		Registerinitialobjects()
		if Objects.is_empty():
			return

	var PlayerMiddle: Vector3 = Player.Middle()
	var PlayerPos: Vector3 = Player.global_position
	var HasMagnet: bool = (Player.get("Shield") == "Magnet") or bool(Player.get("IsSuperSonic"))
	var BoostAttract: bool = bool(Player.get("IsBoosting"))

	for I in range(Objects.size() - 1, -1, -1):
		if I >= Objects.size():
			continue
		var V = Objects[I]
		if not is_instance_valid(V) or not V.is_inside_tree():
			continue
		if not V is Baseobject:
			continue

		if V is Ring and not V.Collected:
			if V.AttractPlayer == null:
				var DistSq: float = V.global_position.distance_squared_to(PlayerMiddle)
				if (HasMagnet and DistSq < 100.0) or (BoostAttract and DistSq < 64.0):
					V.AttractPlayer = Player

		if V is Itembox:
			if V.Broken or not V.HomingTarget or V.Debounce > 0:
				continue
			if V.Isplayerstandingonbox(Player):
				V.Touch(Player, true)
				continue

		var MaxDist: float = V.Radius()
		var Center: Vector3 = V.Center()
		var PPoint: Vector3 = PlayerPos if V is Dashpanel else PlayerMiddle
		if Center.distance_squared_to(PPoint) <= MaxDist * MaxDist:
			V.Touch(Player)

func Updateall() -> void:
	var HasInvalid := false
	for V in Objects:
		if not is_instance_valid(V):
			HasInvalid = true
			continue
		if (V is Ring and V.AttractPlayer != null) or (V is Homingtest and not V.HomingTarget):
			V.Update(UpdateOscTime)
	UpdateOscTime += 1.0
	if HasInvalid:
		Objects = Objects.filter(func(O): return is_instance_valid(O))

func Drawall(Dt: float) -> void:
	for V in Objects:
		if is_instance_valid(V):
			V.Draw(Dt)

func Nearest(Pos: Vector3, MaxDist: float, CondInit: Callable = Callable(), cond_dist: Callable = Callable()):
	var NearestObj = null
	var NearestDisSq: float = MaxDist * MaxDist
	var MaxDistSq: float = MaxDist * MaxDist

	for V in Objects:
		if not is_instance_valid(V) or not V is Baseobject or V.Root == null:
			continue
		if CondInit.is_valid() and not CondInit.call(V):
			continue

		var TargetPos: Vector3 = V.Middle() if V.has_method("Middle") else V.Root.global_position
		var DisSq: float = TargetPos.distance_squared_to(Pos)
		if DisSq <= MaxDistSq and DisSq <= NearestDisSq:
			if not cond_dist.is_valid() or cond_dist.call(V):
				NearestDisSq = DisSq
				NearestObj = V

	return NearestObj

func Nearestdot(Pos: Vector3, Dir: Vector3, MaxDist: float, MaxDot: float, W1: float, W2: float, CondInit: Callable = Callable(), cond_dist: Callable = Callable()):
	var BestObj = null
	var BestScore: float = -INF
	var MaxDistSq: float = MaxDist * MaxDist

	for V in Objects:
		if not is_instance_valid(V) or not V is Baseobject or V.Root == null:
			continue
		if CondInit.is_valid() and not CondInit.call(V):
			continue

		var TargetPos: Vector3 = V.Middle() if V.has_method("Middle") else V.Root.global_position
		var Dif: Vector3 = TargetPos - Pos
		var DisSq: float = Dif.length_squared()
		if DisSq > MaxDistSq:
			continue
		var Dis: float = sqrt(DisSq)
		var UnitDif: Vector3 = Dif / Dis if Dis > 0.0001 else Vector3.ZERO
		var Dot: float = UnitDif.dot(Dir)
		if Dot >= MaxDot:
			if not cond_dist.is_valid() or cond_dist.call(V):
				var ScoreVal: float = ((1.0 - (Dis / MaxDist)) * W1) + (Dot * W2)
				if ScoreVal > BestScore:
					BestScore = ScoreVal
					BestObj = V

	return BestObj
