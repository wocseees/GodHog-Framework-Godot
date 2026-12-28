class_name Playercollision

static func Lerp(X: float, Y: float, Z: float) -> float:
	return X + (Y - X) * Z

static func Aligned(Player, Normal: Vector3) -> Basis:
	if Player.Upvec().dot(Normal) < -0.999:
		return Basis(Vector3.RIGHT, PI) * Player.Ang
	var Rot = Cframehelpers.Fromtorotation(Player.Upvec(), Normal)
	return Rot * Player.Ang

static func Alignnormal(Player, Normal: Vector3) -> void:
	Player.Setangle(Aligned(Player, Normal))

static func Velcancel(Vel: Vector3, Normal: Vector3) -> Vector3:
	var Dot = Vel.dot(Normal.normalized())
	if Dot < 0:
		return Vel - (Normal.normalized()) * Dot
	return Vel

static func Localvelcancel(Player, Vel: Vector3, Normal: Vector3) -> Vector3:
	return Player.Localvec(Velcancel(Player.Worldvec(Vel), Normal.normalized()))

# wall
static func Wallray(Player, Y: float, Dir: Vector3, Vel: float) -> Array:
	var Rdir = Dir * Player.P.rad * Player.P.scale
	var From = Player.Pos + Player.Upvec() * Y
	var Fdir = Dir * (Player.P.rad + Vel) * Player.P.scale

	var Result = Collisionhelpers.Raycast(Player.SpaceState, From, Fdir, 1, false, true, "wall")

	if Result.has("hit"):
		return [(Result.position - Rdir) - From, Result.normal, Result.position]
	return [null, null, null]

static func Checkwallattach(Player, Dir: Vector3, Nor: Vector3) -> bool:
	var Ddot = Dir.dot(Nor)
	var Sdot = Player.Worldvec(Player.Spd).dot(Nor)
	var Udot = Player.Upvec().dot(Nor)
	return (Ddot < -0.35 and Sdot < -1.16 and Udot > 0.5)

static func Wallattach(Player, Nor: Vector3) -> void:
	var Fup = Player.P.height * Player.P.scale
	var Fdown = Fup + (Player.P.pos_error * Player.P.scale)
	var Result = Collisionhelpers.Raycast(Player.SpaceState, Player.Pos + Player.Upvec() * Fup, Nor * -Fdown, 1, false, true, "attach")
	if Result.has("hit"):
		Player.Pos = Result.position
		Player.Setangle(Aligned(Player, Result.normal))

static func Wallhit(Player, Nor: Vector3) -> void:
	Player.Spd = Localvelcancel(Player, Player.Spd, Nor)

static func Wallcollide(Player, Y: float, Dir: Vector3, Vel: float, Fattach: bool, Battach: bool) -> bool:
	var Wf = Wallray(Player, Y, Dir, max(Vel, 0))
	var Wb = Wallray(Player, Y, -Dir, max(-Vel, 0))
	var WfPos = Wf[0]
	var WfNor = Wf[1]
	var WbPos = Wb[0]
	var WbNor = Wb[1]

	var DoMove = true
	if WfPos != null and WbPos != null:
		Player.Pos += (WfPos + WbPos) / 2.0
		var Mid = WfNor + WbNor
		if Mid.length() != 0:
			WfNor = Mid.normalized()
		else:
			WfNor = null
		WbNor = null
		DoMove = false
	elif WfPos != null:
		Player.Pos += WfPos
	elif WbPos != null:
		Player.Pos += WbPos

	if WfNor != null:
		if Fattach and Checkwallattach(Player, Dir, WfNor):
			Wallattach(Player, WfNor)
			DoMove = false
		else:
			Wallhit(Player, WfNor)
	if WbNor != null:
		if Battach and Checkwallattach(Player, -Dir, WbNor):
			Wallattach(Player, WbNor)
			DoMove = false
		else:
			Wallhit(Player, WbNor)
	return DoMove

static func Run(Player) -> void:
	if Player.Flag.grounded and Player.FloorNode != null and Player.FloorLast != null:
		var PrevWorld = Player.FloorLast * Player.FloorOff
		var NewWorldTransform: Transform3D
		if is_instance_valid(Player.FloorNode):
			NewWorldTransform = Player.FloorNode.global_transform * Player.FloorOff
		else:
			NewWorldTransform = PrevWorld
			Player.FloorNode = null
		var RtRot = Cframehelpers.Fromtorotation(PrevWorld.basis.x, NewWorldTransform.basis.x)
		Player.FloorMove = NewWorldTransform.origin - PrevWorld.origin
		Player.Pos += Player.FloorMove
		Player.Setangle(RtRot * Player.Ang)

	for I in range(4):
		var PrevMid = Player.Middle()

		var HeightScale = 0.8 if (Player.State == Constants.State.Roll) else 1.0
		var Heights = [
			Player.P.height * 0.85 * Player.P.scale * HeightScale,
			Player.P.height * 1.25 * Player.P.scale * HeightScale,
			Player.P.height * 1.95 * Player.P.scale * HeightScale,
		]

		var Xmove = true
		var Zmove = true
		for Idx in range(Heights.size()):
			var V = Heights[Idx]
			if Wallcollide(Player, V, Player.Heading(), Player.Spd.x, (Player.Flag.grounded or (Player.Spd.y <= 0)) and (Idx == 0), false) == false:
				Xmove = false
			if Wallcollide(Player, V, Player.Rightvec(), Player.Spd.z, false, false) == false:
				Zmove = false

		if Xmove:
			Player.Pos += Player.Heading() * Player.Spd.x * Player.P.scale
		if Zmove:
			Player.Pos += Player.Rightvec() * Player.Spd.z * Player.P.scale

		var Cup = Player.P.height * Player.P.scale
		var Cdown = Cup

		if Player.Spd.y > 0:
			Cdown += Player.Spd.y * Player.P.scale
		elif Player.Spd.y < 0:
			Cup += Player.Spd.y * Player.P.scale

		var CFrom = Player.Pos + Player.Upvec() * Cup
		var CDir = Player.Upvec() * Cdown
		var CResult = Collisionhelpers.Raycast(Player.SpaceState, CFrom, CDir, 1, false, true, "ceil")

		if CResult.has("hit"):
			if Player.Flag.grounded:
				Player.Flag.ceiling_clip = CResult.normal.dot(Player.Gravity.normalized()) > 0.9
			else:
				Player.Pos = CResult.position - (Player.Upvec() * (Player.P.height * 2 * Player.P.scale))
				Player.Spd = Localvelcancel(Player, Player.Spd, CResult.normal)
				Player.Flag.ceiling_clip = false
		else:
			Player.Flag.ceiling_clip = false

		var PosError = (Player.P.pos_error * Player.P.scale) if Player.Flag.grounded else 0.0
		var Fup = Player.P.height * Player.P.scale
		var Fdown = -(Fup + PosError)

		if Player.Spd.y < 0:
			Fdown += Player.Spd.y * Player.P.scale
		elif Player.Spd.y > 0:
			Fup += Player.Spd.y * Player.P.scale

		var FFrom = Player.Pos + Player.Upvec() * Fup
		var FDir = Player.Upvec() * Fdown
		var FResult = Collisionhelpers.Raycast(Player.SpaceState, FFrom, FDir, 1, false, true, "floor")

		var HitValid = FResult.has("hit")
		var WaterRunHit: bool = false
		# Treat the water plane as solid ground while boosting or moving above 85% boost speed
		if not HitValid and Player.get("WaterSurfaceY") != null:
			var CanWaterRun: bool = bool(Player.get("IsBoosting"))
			var HSpeed: float = Vector2(Player.Spd.x, Player.Spd.z).length()
			var MinWaterSpd: float = float(Player.get("BoostSpeed")) * 0.85 if Player.get("BoostSpeed") != null else 1.8
			if CanWaterRun or HSpeed >= MinWaterSpd:
				var SurfY: float = float(Player.WaterSurfaceY)
				var InWaterXZ: bool = false
				if Player.get("WaterHasBounds") and Player.WaterAabb.size.length_squared() > 0.0:
					var Grown: AABB = Player.WaterAabb.grow(0.5)
					InWaterXZ = (Player.Pos.x >= Grown.position.x and Player.Pos.x <= Grown.end.x and Player.Pos.z >= Grown.position.z and Player.Pos.z <= Grown.end.z)
				elif Player.has_method("Pointinwater"):
					InWaterXZ = Player.Pointinwater(Vector3(Player.Pos.x, SurfY - 0.15, Player.Pos.z))
				var VerticalSpd: float = Player.Worldvec(Player.Spd).y
				if InWaterXZ and VerticalSpd <= 0.15 and Player.Pos.y <= SurfY + 0.45 and Player.Pos.y >= SurfY - 1.25:
					HitValid = true
					WaterRunHit = true
					FResult = {"hit": Player.get("FloorNode"), "position": Vector3(Player.Pos.x, SurfY, Player.Pos.z), "normal": Vector3.UP, "shape": -1}
		if HitValid and not WaterRunHit:
			var Drop = false
			var Nor = FResult.normal

			if Player.Flag.grounded:
				if Player.Upvec().dot(Nor) < 0.3:
					Drop = true
				elif Nor.dot(-Player.Gravity.normalized()) < 0.4:
					var StickMin = Player.LoopStickSpeed if "LoopStickSpeed" in Player else 1.16
					var IsLoopAssist = Player.get("LoopAssist") == true
					if not IsLoopAssist:
						if ((Player.Spd.x * Player.Spd.x) + (Player.Spd.z * Player.Spd.z)) < (StickMin * StickMin):
							Drop = true
					else:
						if ((Player.Spd.x * Player.Spd.x) + (Player.Spd.z * Player.Spd.z)) < (StickMin * 0.5 * StickMin * 0.5):
							Drop = true
			else:
				var NextSpd = Vectorhelpers.Flatten(Player.Worldvec(Player.Spd), Nor)
				var NextAng = Aligned(Player, Nor)
				var NextLspd = (NextAng.inverse() * NextSpd) * Vector3(1, 0, 1)
				if Nor.dot(-Player.Gravity.normalized()) < 0.4:
					var StickMin = Player.LoopStickSpeed if "LoopStickSpeed" in Player else 1.16
					var IsLoopAssist = Player.get("LoopAssist") == true
					if not IsLoopAssist:
						if NextLspd.length() < StickMin:
							Drop = true
					else:
						if NextLspd.length() < StickMin * 0.5:
							Drop = true

			if Drop:
				Player.Spd = Localvelcancel(Player, Player.Spd, Nor)
				Player.Pos = FResult.position
				HitValid = false

		if HitValid:
			Player.Pos = FResult.position
			Player.FloorNode = FResult.hit if not WaterRunHit else null
			Player.FloorShapeIdx = FResult.get("shape", -1)
			Player.Flag["water_run"] = WaterRunHit

			if not Player.Flag.grounded:
				Player.Spd = Vectorhelpers.Flatten(Player.Worldvec(Player.Spd), FResult.normal)

				Player.Flag.grounded = true
				Alignnormal(Player, FResult.normal)

				Player.Spd = Player.Localvec(Player.Spd)
			else:
				Player.Flag.grounded = true
				Alignnormal(Player, FResult.normal)

			Player.Spd.y = 0
		else:
			Player.Pos += Player.Upvec() * Player.Spd.y * Player.P.scale
			Player.Flag.grounded = false
			Player.Flag["water_run"] = false
			Player.FloorNode = null

		var NewMid = Player.Middle()
		if NewMid != PrevMid:
			var NewAdd = (NewMid - PrevMid).normalized() * (Player.P.rad * Player.P.scale)
			var NewEnd = NewMid
			var ClipResult = Collisionhelpers.Raycast(Player.SpaceState, PrevMid, NewEnd - PrevMid, 1, false, true, "clip")
			if ClipResult.has("hit"):
				Player.Pos += (ClipResult.position - NewAdd) - NewMid
				Player.Spd = Localvelcancel(Player, Player.Spd * 0.8, ClipResult.normal)
			else:
				break
		else:
			break

	if Player.Flag.grounded and Player.FloorNode != null:
		if is_instance_valid(Player.FloorNode):
			Player.FloorOff = Player.FloorNode.global_transform.inverse() * Transform3D(Player.Ang, Player.Pos)
			Player.FloorLast = Player.FloorNode.global_transform
			if Player.FloorMove == null:
				Player.FloorMove = Vector3.ZERO
		else:
			Player.FloorNode = null
			Player.FloorOff = Transform3D.IDENTITY
			Player.FloorLast = null
			Player.Usefloormove()
	else:
		Player.FloorNode = null
		Player.FloorOff = Transform3D.IDENTITY
		Player.FloorLast = null
		Player.Usefloormove()

	Player.Gspd = Player.Worldvec(Player.Spd)
