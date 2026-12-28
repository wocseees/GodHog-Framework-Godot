class_name Vectorhelpers

static func Flatten(Vec: Vector3, Normal: Vector3) -> Vector3:
	var Dot = Vec.dot(Normal.normalized())
	return Vec - (Normal.normalized()) * Dot

static func Planeproject(Point: Vector3, Nor: Vector3) -> Vector3:
	var Ptpd = (Nor.normalized()).dot(Point)
	return Point - ((Nor.normalized()) * Ptpd)

static func Angle(From: Vector3, To: Vector3) -> float:
	var Dot = clampf((From.normalized()).dot(To.normalized()), -1.0, 1.0)
	if Dot >= 1.0:
		return 0.0
	elif Dot <= -1.0:
		return PI
	return acos(Dot)

static func Signedangle(From: Vector3, To: Vector3, Up: Vector3) -> float:
	var Right = (Up.normalized()).cross(From).normalized()
	var Dot = clampf((From.normalized()).dot(To.normalized()), -1.0, 1.0)
	var Rdot = sign(Right.dot(To.normalized()))
	if Rdot == 0.0:
		Rdot = 1.0
	if Dot >= 1.0:
		return 0.0
	elif Dot <= -1.0:
		return -PI * Rdot
	return acos(Dot) * Rdot

static func Addx(Vec: Vector3, X: float) -> Vector3:
	return Vec + Vector3(X, 0, 0)

static func Addy(Vec: Vector3, Y: float) -> Vector3:
	return Vec + Vector3(0, Y, 0)

static func Addz(Vec: Vector3, Z: float) -> Vector3:
	return Vec + Vector3(0, 0, Z)

static func Mulx(Vec: Vector3, X: float) -> Vector3:
	return Vec * Vector3(X, 1, 1)

static func Muly(Vec: Vector3, Y: float) -> Vector3:
	return Vec * Vector3(1, Y, 1)

static func Mulz(Vec: Vector3, Z: float) -> Vector3:
	return Vec * Vector3(1, 1, Z)

static func Setx(Vec: Vector3, X: float) -> Vector3:
	return Vector3(X, Vec.y, Vec.z)

static func Sety(Vec: Vector3, Y: float) -> Vector3:
	return Vector3(Vec.x, Y, Vec.z)

static func Setz(Vec: Vector3, Z: float) -> Vector3:
	return Vector3(Vec.x, Vec.y, Z)
