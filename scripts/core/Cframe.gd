class_name Cframehelpers

static func Fromtorotation(From: Vector3, To: Vector3) -> Basis:
	var F = From.normalized()
	var T = To.normalized()
	var Dot = clampf(F.dot(T), -1.0, 1.0)
	if Dot >= 0.999999:
		return Basis.IDENTITY
	if Dot <= -0.999999:
		var Ortho = Vector3.UP if abs(F.y) < 0.9 else Vector3.RIGHT
		var AxisOpposite = F.cross(Ortho).normalized()
		return Basis(AxisOpposite, PI)
	var Axis = F.cross(T)
	if Axis.length_squared() < 0.000001:
		return Basis.IDENTITY
	var Angle = acos(Dot)
	return Basis(Axis.normalized(), Angle)
