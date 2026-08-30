class_name VectorHelpers

# flatten to plane
static func Flatten(vec: Vector3, normal: Vector3) -> Vector3:
	var dot = vec.dot(normal.normalized())
	return vec - (normal.normalized()) * dot

# project onto plane
static func PlaneProject(point: Vector3, nor: Vector3) -> Vector3:
	var ptpd = (nor.normalized()).dot(point)
	return point - ((nor.normalized()) * ptpd)

static func Angle(from: Vector3, to: Vector3) -> float:
	var dot = clampf((from.normalized()).dot(to.normalized()), -1.0, 1.0)
	if dot >= 1.0:
		return 0.0
	elif dot <= -1.0:
		return PI
	return acos(dot)

static func SignedAngle(from: Vector3, to: Vector3, up: Vector3) -> float:
	var right = (up.normalized()).cross(from).normalized()
	var dot = clampf((from.normalized()).dot(to.normalized()), -1.0, 1.0)
	var rdot = sign(right.dot(to.normalized()))
	if rdot == 0.0:
		rdot = 1.0
	if dot >= 1.0:
		return 0.0
	elif dot <= -1.0:
		return -PI * rdot
	return acos(dot) * rdot

# component add
static func AddX(vec: Vector3, x: float) -> Vector3:
	return vec + Vector3(x, 0, 0)

static func AddY(vec: Vector3, y: float) -> Vector3:
	return vec + Vector3(0, y, 0)

static func AddZ(vec: Vector3, z: float) -> Vector3:
	return vec + Vector3(0, 0, z)

# component multiply
static func MulX(vec: Vector3, x: float) -> Vector3:
	return vec * Vector3(x, 1, 1)

static func MulY(vec: Vector3, y: float) -> Vector3:
	return vec * Vector3(1, y, 1)

static func MulZ(vec: Vector3, z: float) -> Vector3:
	return vec * Vector3(1, 1, z)

# component set
static func SetX(vec: Vector3, x: float) -> Vector3:
	return Vector3(x, vec.y, vec.z)

static func SetY(vec: Vector3, y: float) -> Vector3:
	return Vector3(vec.x, y, vec.z)

static func SetZ(vec: Vector3, z: float) -> Vector3:
	return Vector3(vec.x, vec.y, z)
