extends Node3D
class_name Playertrail

@export var TrailLifetime: float = 0.35
@export var TrailBrightness: float = 0.75
@export var TrailAlpha: float = 0.9
@export var TrailFadeTime: float = 0.25

var Mat: StandardMaterial3D
var History: Array = []
var TrailMesh: MeshInstance3D
var Imesh: ImmediateMesh
var TrailActive: bool = false
var TrailOrder: Array[int] = []
var BaseColor: Color = Color(0.25, 0.75, 1.0, 1.0)
var Segments: Array = []
var MarkerCount: int = 0

func _ready() -> void:
	Imesh = ImmediateMesh.new()
	TrailMesh = MeshInstance3D.new()
	TrailMesh.mesh = Imesh
	TrailMesh.top_level = true
	TrailMesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(TrailMesh)

	Mat = StandardMaterial3D.new()
	Mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	Mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	Mat.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	Mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	Mat.vertex_color_use_as_albedo = true
	Mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	Mat.no_depth_test = false
	Mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

	TrailMesh.material_override = Mat
	TrailMesh.visible = false

func Setupmarkers(Count: int) -> void:
	MarkerCount = Count
	History.clear()
	TrailOrder.clear()
	for I in range(Count):
		History.append([])
		TrailOrder.append(I)
	if Count > 2:
		TrailOrder.append(0)

func Setupcolor(C: Color) -> void:
	BaseColor = C
	if Mat:
		Mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)

func Addpoints(Positions: Array) -> void:
	if Positions.is_empty():
		return
	if History.size() != Positions.size():
		Setupmarkers(Positions.size())
	var Now: float = Time.get_ticks_msec() * 0.001
	if not TrailActive:
		Archivecurrentsegment(Now)
		for I in range(History.size()):
			History[I].clear()
	TrailActive = true
	for I in range(Positions.size()):
		History[I].append({"Pos": Positions[I], "t": Now})

func Stoptrail() -> void:
	if TrailActive:
		TrailActive = false
		Archivecurrentsegment(Time.get_ticks_msec() * 0.001)
		for I in range(History.size()):
			History[I].clear()

func Clear() -> void:
	TrailActive = false
	for I in range(History.size()):
		History[I].clear()
	Segments.clear()
	if Imesh:
		Imesh.clear_surfaces()
	if TrailMesh:
		TrailMesh.visible = false

func Archivecurrentsegment(Now: float) -> void:
	if History.is_empty():
		return
	var MinPts: int = 9999
	for LocalRing in History:
		MinPts = mini(MinPts, LocalRing.size())
	if MinPts < 2:
		return
	var RingsCopy: Array = []
	for LocalRing in History:
		RingsCopy.append(LocalRing.duplicate())
	Segments.append({"Rings": RingsCopy, "stop_t": Now})
	if Segments.size() > 5:
		Segments.pop_front()

func _process(_Delta: float) -> void:
	if not Imesh or not TrailMesh or MarkerCount == 0:
		return
	Updatetrail()

func Prunerings(Rings: Array, Count: int, Now: float) -> bool:
	if Rings.size() < Count or Count <= 0:
		return false
	var MinLen: int = 9999
	for I in range(Count):
		while Rings[I].size() > 0 and Now - Rings[I][0]["t"] > TrailLifetime:
			Rings[I].pop_front()
		MinLen = mini(MinLen, Rings[I].size())
	if MinLen < 2 or TrailOrder.size() < 2:
		return false
	for K in range(TrailOrder.size() - 1):
		var IdxA: int = TrailOrder[K]
		var IdxB: int = TrailOrder[K + 1]
		if IdxA >= 0 and IdxB >= 0 and IdxA < Count and IdxB < Count:
			return true
	return false

func Drawringsegment(Rings: Array, Count: int, Now: float, FadeMult: float) -> bool:
	if not Prunerings(Rings, Count, Now):
		return false

	var Emitted := false
	for K in range(TrailOrder.size() - 1):
		var IdxA: int = TrailOrder[K]
		var IdxB: int = TrailOrder[K + 1]
		if IdxA >= Count or IdxB >= Count or IdxA < 0 or IdxB < 0:
			continue

		var HistA: Array = Rings[IdxA]
		var HistB: Array = Rings[IdxB]
		var Pts: int = mini(HistA.size(), HistB.size())

		for J in range(Pts - 1):
			Emitted = true
			var Age0: float = clampf((Now - HistA[J]["t"]) / TrailLifetime, 0.0, 1.0)
			var Age1: float = clampf((Now - HistA[J + 1]["t"]) / TrailLifetime, 0.0, 1.0)

			var Head0: float = clampf(Age0 / 0.08, 0.35, 1.0)
			var Head1: float = clampf(Age1 / 0.08, 0.35, 1.0)
			var A0Alpha: float = TrailAlpha * pow(1.0 - Age0, 1.35) * Head0 * FadeMult
			var A1Alpha: float = TrailAlpha * pow(1.0 - Age1, 1.35) * Head1 * FadeMult

			var Col0 := Color(
				clampf(BaseColor.r * TrailBrightness, 0.0, 1.0),
				clampf(BaseColor.g * TrailBrightness, 0.0, 1.0),
				clampf(BaseColor.b * TrailBrightness, 0.0, 1.0),
				A0Alpha
			)
			var Col1 := Color(
				clampf(BaseColor.r * TrailBrightness, 0.0, 1.0),
				clampf(BaseColor.g * TrailBrightness, 0.0, 1.0),
				clampf(BaseColor.b * TrailBrightness, 0.0, 1.0),
				A1Alpha
			)

			var A0: Vector3 = HistA[J]["Pos"]
			var A1: Vector3 = HistA[J + 1]["Pos"]
			var B0: Vector3 = HistB[J]["Pos"]
			var B1: Vector3 = HistB[J + 1]["Pos"]

			Imesh.surface_set_color(Col0)
			Imesh.surface_add_vertex(A0)
			Imesh.surface_set_color(Col1)
			Imesh.surface_add_vertex(A1)
			Imesh.surface_set_color(Col0)
			Imesh.surface_add_vertex(B0)

			Imesh.surface_set_color(Col1)
			Imesh.surface_add_vertex(A1)
			Imesh.surface_set_color(Col1)
			Imesh.surface_add_vertex(B1)
			Imesh.surface_set_color(Col0)
			Imesh.surface_add_vertex(B0)

	return Emitted

func Updatetrail() -> void:
	var Now: float = Time.get_ticks_msec() * 0.001
	var Count: int = History.size()

	Imesh.clear_surfaces()
	if Count == 0 or TrailOrder.size() < 2:
		TrailMesh.visible = false
		return

	var HasActive := false
	if TrailActive:
		HasActive = Prunerings(History, Count, Now)

	var AliveSegments: Array = []
	for Seg in Segments:
		var Elapsed: float = Now - float(Seg["stop_t"])
		var FadeMult: float = 1.0 - (Elapsed / maxf(TrailFadeTime, 0.01))
		if FadeMult > 0.0 and Prunerings(Seg["Rings"], Count, Now):
			AliveSegments.append(Seg)
	Segments = AliveSegments

	if not HasActive and Segments.is_empty():
		TrailMesh.visible = false
		return

	TrailMesh.visible = true
	Imesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)

	if HasActive:
		Drawringsegment(History, Count, Now, 1.0)

	var Kept: Array = []
	for Seg in Segments:
		var Elapsed: float = Now - float(Seg["stop_t"])
		var FadeMult: float = clampf(1.0 - (Elapsed / maxf(TrailFadeTime, 0.01)), 0.0, 1.0)
		if FadeMult > 0.0 and Drawringsegment(Seg["Rings"], Count, Now, FadeMult):
			Kept.append(Seg)
	Segments = Kept

	Imesh.surface_end()
