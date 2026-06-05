class_name CFrameHelpers

# direction rotation basis
static func FromToRotation(from: Vector3, to: Vector3) -> Basis:
	var axis = from.cross(to)
	var angle = VectorHelpers.Angle(from, to)

	if angle <= -PI:
		return Basis(Vector3(0, 0, 1), PI)
	elif axis.length() != 0:
		return Basis(axis.normalized(), angle)
	else:
		return Basis.IDENTITY
