@tool
class_name Railpath
extends Path3D

@export_tool_button("Add Point") var AddPointAction: Callable = Editoraddpoint

@export_range(0.0, 1.0, 0.05) var Smoothness: float = 0.5:
	set(Val):
		Smoothness = clampf(Val, 0.0, 1.0)
		Queuerebuild()

@export var ClosedLoop: bool = false:
	set(Val):
		ClosedLoop = Val
		Queuerebuild()

@export_group("Style")
@export_range(0.05, 1.5, 0.01) var RailRadius: float = 0.2:
	set(Val):
		RailRadius = maxf(Val, 0.05)
		Queuerebuild()

@export_range(4, 16, 1) var RailSides: int = 8:
	set(Val):
		RailSides = clampi(Val, 4, 16)
		Queuerebuild()

@export_range(0.25, 4.0, 0.05) var SegmentLength: float = 1.0:
	set(Val):
		SegmentLength = clampf(Val, 0.25, 4.0)
		Queuerebuild()

@export var RailMaterial: Material = null:
	set(Val):
		RailMaterial = Val
		Queuerebuild()

@export var CastShadow: bool = true:
	set(Val):
		CastShadow = Val
		if MeshInstance != null and is_instance_valid(MeshInstance):
			MeshInstance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if CastShadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

@export_group("Gameplay")
@export var DoBalance: bool = false
@export var TrickPower: float = 0.0
@export var GenerateCollision: bool = true:
	set(Val):
		GenerateCollision = Val
		Queuerebuild()

var MeshInstance: MeshInstance3D = null
var Area: Area3D = null
var ConnectedCurve: Curve3D = null
var RebuildQueued: bool = false
var DefaultMaterial: StandardMaterial3D = null
var LastPointsSig: String = ""
var SyncingCurve: bool = false

func _enter_tree() -> void:
	if not is_in_group("Rails"):
		add_to_group("Rails")
	set_process(Engine.is_editor_hint())
	Connectcurvesignal()
	Queuerebuild()

func _ready() -> void:
	if not is_in_group("Rails"):
		add_to_group("Rails")
	set_process(Engine.is_editor_hint())
	Connectcurvesignal()
	Rebuild()

func _notification(What: int) -> void:
	if What == NOTIFICATION_EXIT_TREE:
		Disconnectcurvesignal()

func _process(_Delta: float) -> void:
	if not Engine.is_editor_hint():
		set_process(false)
		return
	var Pts: Array[Node3D] = Pointnodes()
	if Pts.size() < 2:
		if LastPointsSig != "":
			LastPointsSig = ""
			Queuerebuild()
		return
	var Sig: String = Computepointssignature(Pts)
	if Sig != LastPointsSig:
		LastPointsSig = Sig
		Rebuild()

func _set(Property: StringName, Value: Variant) -> bool:
	if Property == &"curve":
		Disconnectcurvesignal()
		curve = Value
		Connectcurvesignal()
		Queuerebuild()
		return true
	return false

func Editoraddpoint() -> void:
	if not is_inside_tree():
		return
	var Pts: Array[Node3D] = Pointnodes()
	var NextPos: Vector3 = Vector3(0.0, 0.0, -8.0)
	if Pts.size() >= 2:
		var PLast: Vector3 = Pts[Pts.size() - 1].position
		var PPrev: Vector3 = Pts[Pts.size() - 2].position
		var Step: Vector3 = PLast - PPrev
		if Step.length_squared() < 0.25:
			Step = Vector3(0.0, 0.0, -8.0)
		NextPos = PLast + Step
	elif Pts.size() == 1:
		NextPos = Pts[0].position + Vector3(0.0, 0.0, -8.0)
	else:
		NextPos = Vector3.ZERO

	var Marker := Marker3D.new()
	Marker.name = "Point" + str(Pts.size() + 1)
	Marker.position = NextPos
	Marker.gizmo_extents = 0.85
	add_child(Marker)
	var EdRoot: Node = get_tree().edited_scene_root if Engine.is_editor_hint() else owner
	if EdRoot != null:
		Marker.owner = EdRoot
	Rebuild()

func Pointnodes() -> Array[Node3D]:
	var Pts: Array[Node3D] = []
	for Ch in get_children():
		if Ch == MeshInstance or Ch == Area:
			continue
		if Ch.name == "_RailMesh" or Ch.name == "_RailArea":
			continue
		if Ch is Marker3D or (Ch is Node3D and not (Ch is VisualInstance3D) and not (Ch is CollisionObject3D)):
			Pts.append(Ch as Node3D)
	return Pts

func Computepointssignature(Pts: Array[Node3D]) -> String:
	var Parts: PackedStringArray = PackedStringArray()
	Parts.resize(Pts.size() + 1)
	Parts[0] = str(Smoothness) + "|" + str(ClosedLoop)
	for I in range(Pts.size()):
		var P: Vector3 = Pts[I].position
		var Tz: float = Pts[I].rotation.z
		Parts[I + 1] = "%.3f,%.3f,%.3f,%.3f" % [P.x, P.y, P.z, Tz]
	return ";".join(Parts)

func Synccurvefrompoints(Pts: Array[Node3D]) -> void:
	if Pts.size() < 2:
		return
	SyncingCurve = true
	var C := Curve3D.new()
	C.bake_interval = 0.25
	C.closed = ClosedLoop
	var Count: int = Pts.size()
	var SmoothK: float = Smoothness * 0.42

	for I in range(Count):
		var Cur: Vector3 = Pts[I].position
		var InVec: Vector3 = Vector3.ZERO
		var OutVec: Vector3 = Vector3.ZERO

		if SmoothK > 0.001:
			if ClosedLoop:
				var PrevP: Vector3 = Pts[(I - 1 + Count) % Count].position
				var NextP: Vector3 = Pts[(I + 1) % Count].position
				var Chord: Vector3 = NextP - PrevP
				if Chord.length_squared() > 0.0001:
					var Dir: Vector3 = Chord.normalized()
					var DPrev: float = Cur.distance_to(PrevP)
					var DNext: float = Cur.distance_to(NextP)
					var AvgD: float = (DPrev + DNext) * 0.5
					InVec = -Dir * minf(DPrev, AvgD) * SmoothK
					OutVec = Dir * minf(DNext, AvgD) * SmoothK
			else:
				if I == 0:
					var NextP: Vector3 = Pts[1].position
					OutVec = (NextP - Cur) * (SmoothK * 0.75)
				elif I == Count - 1:
					var PrevP: Vector3 = Pts[Count - 2].position
					InVec = (PrevP - Cur) * (SmoothK * 0.75)
				else:
					var PrevP: Vector3 = Pts[I - 1].position
					var NextP: Vector3 = Pts[I + 1].position
					var Chord: Vector3 = NextP - PrevP
					if Chord.length_squared() > 0.0001:
						var Dir: Vector3 = Chord.normalized()
						var DPrev: float = Cur.distance_to(PrevP)
						var DNext: float = Cur.distance_to(NextP)
						var AvgD: float = (DPrev + DNext) * 0.5
						InVec = -Dir * minf(DPrev, AvgD) * SmoothK
						OutVec = Dir * minf(DNext, AvgD) * SmoothK

		C.add_point(Cur, InVec, OutVec)
		C.set_point_tilt(I, Pts[I].rotation.z)

	Disconnectcurvesignal()
	curve = C
	Connectcurvesignal()
	SyncingCurve = false

func Connectcurvesignal() -> void:
	if ConnectedCurve == curve:
		return
	Disconnectcurvesignal()
	if curve != null:
		ConnectedCurve = curve
		if not ConnectedCurve.changed.is_connected(Oncurvechanged):
			ConnectedCurve.changed.connect(Oncurvechanged)

func Disconnectcurvesignal() -> void:
	if ConnectedCurve != null and is_instance_valid(ConnectedCurve):
		if ConnectedCurve.changed.is_connected(Oncurvechanged):
			ConnectedCurve.changed.disconnect(Oncurvechanged)
	ConnectedCurve = null

func Oncurvechanged() -> void:
	if SyncingCurve:
		return
	Queuerebuild()

func Queuerebuild() -> void:
	if not is_inside_tree():
		return
	if RebuildQueued:
		return
	RebuildQueued = true
	call_deferred("Runqueuedrebuild")

func Runqueuedrebuild() -> void:
	RebuildQueued = false
	if is_inside_tree():
		Rebuild()

func Material() -> Material:
	if RailMaterial != null:
		return RailMaterial
	if DefaultMaterial == null:
		DefaultMaterial = StandardMaterial3D.new()
		DefaultMaterial.albedo_color = Color(0.484398, 0.484398, 0.484398, 1.0)
		DefaultMaterial.metallic = 0.85
		DefaultMaterial.metallic_specular = 0.9
		DefaultMaterial.roughness = 0.2
		DefaultMaterial.clearcoat_enabled = true
		DefaultMaterial.clearcoat = 0.35
		DefaultMaterial.clearcoat_roughness = 0.12
	return DefaultMaterial

func Ensurechildren() -> void:
	MeshInstance = get_node_or_null("_RailMesh") as MeshInstance3D
	if MeshInstance == null:
		MeshInstance = MeshInstance3D.new()
		MeshInstance.name = "_RailMesh"
		add_child(MeshInstance)
	MeshInstance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if CastShadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	Area = get_node_or_null("_RailArea") as Area3D
	if Area == null:
		Area = Area3D.new()
		Area.name = "_RailArea"
		Area.collision_layer = 4
		Area.collision_mask = 0
		Area.monitoring = false
		Area.monitorable = true
		add_child(Area)
	Area.set_meta("rail_path", self)

func Samplelocalframe(Offset: float) -> Transform3D:
	var BakedLen: float = curve.get_baked_length()
	var SOff: float = fposmod(Offset, BakedLen) if curve.closed else clampf(Offset, 0.0, BakedLen)
	var Xf: Transform3D = curve.sample_baked_with_rotation(SOff, true, true)
	var B: Basis = Xf.basis.orthonormalized()
	if not B.is_finite():
		B = Basis.IDENTITY
	return Transform3D(B, Xf.origin)

func Rebuild() -> void:
	Ensurechildren()
	var Pts: Array[Node3D] = Pointnodes()
	if Pts.size() >= 2:
		LastPointsSig = Computepointssignature(Pts)
		Synccurvefrompoints(Pts)
	else:
		Connectcurvesignal()
		if curve != null:
			curve.closed = ClosedLoop

	if curve == null or curve.point_count < 2:
		MeshInstance.mesh = null
		Clearcollision()
		return

	var BakedLen: float = curve.get_baked_length()
	if BakedLen <= 0.01:
		MeshInstance.mesh = null
		Clearcollision()
		return

	Buildmesh(BakedLen)
	if GenerateCollision:
		Buildcollision(BakedLen)
	else:
		Clearcollision()

func Buildmesh(BakedLen: float) -> void:
	var StepCount: int = clampi(int(ceilf(BakedLen / SegmentLength)), 2, 512)
	var Sides: int = RailSides
	var Closed: bool = curve.closed
	var RingCount: int = StepCount if Closed else (StepCount + 1)
	var AngleOffset: float = (PI * 0.25) if Sides == 4 else 0.0
	var R: float = RailRadius * (1.4142135 if Sides == 4 else 1.0)

	var St := SurfaceTool.new()
	St.begin(Mesh.PRIMITIVE_TRIANGLES)

	var RingsPos: Array = []
	var RingsNrm: Array = []
	var RingsV: Array[float] = []

	for I in range(RingCount):
		var T: float = float(I) / float(StepCount)
		var Off: float = T * BakedLen
		var Xf: Transform3D = Samplelocalframe(Off)
		var PosRing: PackedVector3Array = PackedVector3Array()
		var NrmRing: PackedVector3Array = PackedVector3Array()
		PosRing.resize(Sides)
		NrmRing.resize(Sides)
		for S in range(Sides):
			var Ang: float = AngleOffset + (float(S) / float(Sides)) * TAU
			var LocalN: Vector3 = (Xf.basis.x * cos(Ang) + Xf.basis.y * sin(Ang)).normalized()
			PosRing[S] = Xf.origin + LocalN * R
			NrmRing[S] = LocalN
		RingsPos.append(PosRing)
		RingsNrm.append(NrmRing)
		RingsV.append(Off)

	var SegTotal: int = StepCount
	for I in range(SegTotal):
		var NextI: int = (I + 1) % RingCount
		var P0: PackedVector3Array = RingsPos[I]
		var P1: PackedVector3Array = RingsPos[NextI]
		var N0: PackedVector3Array = RingsNrm[I]
		var N1: PackedVector3Array = RingsNrm[NextI]
		var V0: float = RingsV[I]
		var V1: float = BakedLen if (Closed and NextI == 0) else RingsV[NextI]

		for S in range(Sides):
			var Ns: int = (S + 1) % Sides
			var U0: float = float(S) / float(Sides)
			var U1: float = float(S + 1) / float(Sides)

			var A: Vector3 = P0[S]
			var B: Vector3 = P0[Ns]
			var C: Vector3 = P1[Ns]
			var D: Vector3 = P1[S]

			var Na: Vector3 = N0[S]
			var Nb: Vector3 = N0[Ns]
			var Nc: Vector3 = N1[Ns]
			var Nd: Vector3 = N1[S]

			St.set_normal(Na)
			St.set_uv(Vector2(U0, V0))
			St.add_vertex(A)

			St.set_normal(Nb)
			St.set_uv(Vector2(U1, V0))
			St.add_vertex(B)

			St.set_normal(Nc)
			St.set_uv(Vector2(U1, V1))
			St.add_vertex(C)

			St.set_normal(Na)
			St.set_uv(Vector2(U0, V0))
			St.add_vertex(A)

			St.set_normal(Nc)
			St.set_uv(Vector2(U1, V1))
			St.add_vertex(C)

			St.set_normal(Nd)
			St.set_uv(Vector2(U0, V1))
			St.add_vertex(D)

	if not Closed:
		var StartXf: Transform3D = Samplelocalframe(0.0)
		var StartRing: PackedVector3Array = RingsPos[0]
		var StartN: Vector3 = StartXf.basis.z.normalized()
		for S in range(Sides):
			var Ns: int = (S + 1) % Sides
			St.set_normal(StartN)
			St.set_uv(Vector2(0.5, 0.5))
			St.add_vertex(StartXf.origin)
			St.set_normal(StartN)
			St.set_uv(Vector2(1.0, 0.0))
			St.add_vertex(StartRing[Ns])
			St.set_normal(StartN)
			St.set_uv(Vector2(0.0, 0.0))
			St.add_vertex(StartRing[S])

		var EndXf: Transform3D = Samplelocalframe(BakedLen)
		var EndRing: PackedVector3Array = RingsPos[RingCount - 1]
		var EndN: Vector3 = -EndXf.basis.z.normalized()
		for S in range(Sides):
			var Ns: int = (S + 1) % Sides
			St.set_normal(EndN)
			St.set_uv(Vector2(0.5, 0.5))
			St.add_vertex(EndXf.origin)
			St.set_normal(EndN)
			St.set_uv(Vector2(0.0, 0.0))
			St.add_vertex(EndRing[S])
			St.set_normal(EndN)
			St.set_uv(Vector2(1.0, 0.0))
			St.add_vertex(EndRing[Ns])

	var ArrMesh: ArrayMesh = St.commit()
	MeshInstance.mesh = ArrMesh
	MeshInstance.material_override = Material()

func Clearcollision() -> void:
	if Area == null or not is_instance_valid(Area):
		return
	for Ch in Area.get_children():
		Area.remove_child(Ch)
		Ch.queue_free()

func Buildcollision(BakedLen: float) -> void:
	Clearcollision()
	if Area == null:
		return
	var ColStep: float = maxf(SegmentLength * 1.5, 1.25)
	var SegCount: int = clampi(int(ceilf(BakedLen / ColStep)), 1, 256)
	var ColWidth: float = maxf(RailRadius * 2.5, 0.45)

	for I in range(SegCount):
		var O0: float = (float(I) / float(SegCount)) * BakedLen
		var O1: float = (float(I + 1) / float(SegCount)) * BakedLen
		var Mid: float = (O0 + O1) * 0.5
		var Xf0: Transform3D = Samplelocalframe(O0)
		var Xf1: Transform3D = Samplelocalframe(O1)
		var XfMid: Transform3D = Samplelocalframe(Mid)

		var Chord: Vector3 = Xf1.origin - Xf0.origin
		var ChordLen: float = maxf(Chord.length(), 0.25)
		var Fwd: Vector3 = Chord.normalized() if Chord.length_squared() > 0.0001 else -XfMid.basis.z.normalized()
		var Up: Vector3 = XfMid.basis.y.normalized()
		if absf(Fwd.dot(Up)) > 0.99:
			Up = Vector3.UP if absf(Fwd.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
		var SegBasis: Basis = Basis.looking_at(Fwd, Up).orthonormalized()

		var Col := CollisionShape3D.new()
		Col.name = "Seg" + str(I)
		var Box := BoxShape3D.new()
		Box.size = Vector3(ColWidth, ColWidth, ChordLen + 0.12)
		Col.shape = Box
		Col.transform = Transform3D(SegBasis, (Xf0.origin + Xf1.origin) * 0.5)
		Area.add_child(Col)

func Topoffset() -> float:
	return RailRadius * global_basis.y.length()

func Worldclosestoffset(WorldPos: Vector3) -> float:
	if curve == null or curve.point_count < 2:
		return 0.0
	return curve.get_closest_offset(to_local(WorldPos))

func Sampleworldframe(Offset: float) -> Dictionary:
	if curve == null or curve.point_count < 2:
		return {
			"origin": global_position,
			"center": global_position,
			"forward": -global_basis.z.normalized(),
			"up": global_basis.y.normalized(),
			"right": global_basis.x.normalized()
		}
	var LocalXf: Transform3D = Samplelocalframe(Offset)
	var WorldCenter: Vector3 = to_global(LocalXf.origin)
	var WorldBasis: Basis = (global_basis * LocalXf.basis).orthonormalized()
	var WorldFwd: Vector3 = -WorldBasis.z.normalized()
	var WorldUp: Vector3 = WorldBasis.y.normalized()
	var WorldRight: Vector3 = WorldBasis.x.normalized()
	var TopOff: float = Topoffset()
	return {
		"origin": WorldCenter + WorldUp * TopOff,
		"center": WorldCenter,
		"forward": WorldFwd,
		"up": WorldUp,
		"right": WorldRight
	}
