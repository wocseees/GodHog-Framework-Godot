class_name CFrameHelpers

static func FromToRotation(from: Vector3, to: Vector3) -> Basis:
	var f = from.normalized()
	var t = to.normalized()
	var dot = clampf(f.dot(t), -1.0, 1.0)
	if dot >= 0.999999:
		return Basis.IDENTITY
	if dot <= -0.999999:
		var ortho = Vector3.UP if abs(f.y) < 0.9 else Vector3.RIGHT
		var axis_opposite = f.cross(ortho).normalized()
		return Basis(axis_opposite, PI)
	var axis = f.cross(t)
	if axis.length_squared() < 0.000001:
		return Basis.IDENTITY
	var angle = acos(dot)
	return Basis(axis.normalized(), angle)
