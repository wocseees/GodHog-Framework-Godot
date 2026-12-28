extends Control

var Phase: float = 0.0
const CYCLE := 2.6
const SIDES := 4

func _process(Delta: float) -> void:
	Phase = fmod(Phase + Delta / CYCLE, 1.0)
	queue_redraw()

func Easeoutcubic(T: float) -> float:
	var U := 1.0 - clampf(T, 0.0, 1.0)
	return 1.0 - U * U * U

func Easeincubic(T: float) -> float:
	var U := clampf(T, 0.0, 1.0)
	return U * U * U

func _draw() -> void:
	var Center := size * 0.5 + Vector2(0.0, 2.0)
	var Radius := minf(size.x, size.y) * 0.36
	var Height := minf(size.x, size.y) * 0.72
	var TipBase := Center + Vector2(0.0, -Height * 0.56)
	var RingY := Center.y + Height * 0.34
	var Tilt := 0.28

	# 0.00-0.42 assemble, 0.42-0.72 spin/hold, 0.72-1.00 split & fade
	var Scatter := 0.0
	var Alpha := 1.0
	if Phase < 0.42:
		var T := Easeoutcubic(Phase / 0.42)
		Scatter = (1.0 - T) * 1.0
		Alpha = clampf(T * 1.25, 0.0, 1.0)
	elif Phase > 0.72:
		var T := Easeincubic((Phase - 0.72) / 0.28)
		Scatter = T * 0.95
		Alpha = clampf(1.0 - T * 0.85, 0.0, 1.0)

	var Spin := Phase * TAU * 1.25
	var LightDir := Vector3(-0.55, 0.45, 0.7).normalized()
	var Faces: Array = []

	for I in range(SIDES):
		var A0 := Spin + float(I) * TAU / float(SIDES)
		var A1 := Spin + float(I + 1) * TAU / float(SIDES)
		var Amid := (A0 + A1) * 0.5

		var P0 := Vector3(cos(A0) * Radius, 0.0, sin(A0) * Radius)
		var P1 := Vector3(cos(A1) * Radius, 0.0, sin(A1) * Radius)
		var Apex := Vector3(0.0, -Height * 0.90, 0.0)

		var OutDir := Vector3(cos(Amid), -0.35, sin(Amid)).normalized()
		var Offset3 := OutDir * (Scatter * Radius * 1.45)

		var Q0 := P0 + Offset3
		var Q1 := P1 + Offset3
		var Qa := Apex + Offset3 + Vector3(0.0, -Scatter * 8.0, 0.0)

		var S0 := Vector2(Center.x + Q0.x, RingY + Q0.y + Q0.z * Tilt)
		var S1 := Vector2(Center.x + Q1.x, RingY + Q1.y + Q1.z * Tilt)
		var Sa := Vector2(TipBase.x + Qa.x, TipBase.y + (Qa.y + Height * 0.90) + Qa.z * Tilt)

		var Normal := (Q1 - Q0).cross(Qa - Q0).normalized()
		if Normal.z < 0.0:
			Normal = -Normal
		var Shade := clampf(Normal.dot(LightDir) * 0.55 + 0.52, 0.22, 1.0)
		var Col := Color(0.24, 0.62, 0.86).lerp(Color(0.92, 0.97, 1.0), Shade)
		Col.a = Alpha * lerpf(0.72, 0.98, Shade)
		var Depth := (Q0.z + Q1.z + Qa.z) / 3.0
		Faces.append({"pts": PackedVector2Array([Sa, S0, S1]), "col": Col, "z": Depth, "edge": Color(0.78, 0.94, 1.0, Alpha * 0.72)})

	# Base rim piece that snaps underneath as the cone forms
	var BasePts := PackedVector2Array()
	var BaseOff := Vector2(0.0, Scatter * 12.0)
	for I in range(SIDES):
		var A := Spin + float(I) * TAU / float(SIDES)
		BasePts.append(Vector2(Center.x + cos(A) * Radius, RingY + sin(A) * Radius * Tilt) + BaseOff)
	Faces.append({"pts": BasePts, "col": Color(0.18, 0.48, 0.72, Alpha * 0.42), "z": -Radius * 0.35, "edge": Color(0.60, 0.88, 1.0, Alpha * 0.5)})

	Faces.sort_custom(func(A, B): return A["z"] < B["z"])
	for F in Faces:
		draw_colored_polygon(F["pts"], F["col"])
		var EdgePts: PackedVector2Array = F["pts"].duplicate()
		EdgePts.append(F["pts"][0])
		draw_polyline(EdgePts, F["edge"], 1.2, true)
