class_name Playerrail

static var RegionQuery: PhysicsShapeQueryParameters3D = null
static var RegionSphere: SphereShape3D = null

static func Lerp(X: float, Y: float, Z: float) -> float:
	return X + (Y - X) * Z

static func Resolverailnode(LocalNode):
	if not is_instance_valid(LocalNode):
		return null
	if LocalNode is Path3D:
		return LocalNode
	if LocalNode.has_meta("rail_path"):
		var Rp = LocalNode.get_meta("rail_path")
		if is_instance_valid(Rp) and Rp is Path3D:
			return Rp
	var Parent = LocalNode.get_parent()
	if is_instance_valid(Parent) and Parent is Path3D:
		return Parent
	return LocalNode

static func Isvalidpathrail(LocalNode) -> bool:
	return is_instance_valid(LocalNode) and LocalNode is Path3D and LocalNode.curve != null and LocalNode.curve.point_count >= 2 and LocalNode.curve.get_baked_length() > 0.01

static func Pathscale(PathNode: Path3D) -> float:
	var Sx: float = PathNode.global_basis.x.length()
	var Sy: float = PathNode.global_basis.y.length()
	var Sz: float = PathNode.global_basis.z.length()
	return maxf((Sx + Sy + Sz) / 3.0, 0.001)

static func Pathworldframe(PathNode: Path3D, Offset: float) -> Dictionary:
	if PathNode.has_method("Sampleworldframe"):
		return PathNode.Sampleworldframe(Offset)
	var PathCurve: Curve3D = PathNode.curve
	var BakedLen: float = PathCurve.get_baked_length()
	var SOff: float = fposmod(Offset, BakedLen) if PathCurve.closed else clampf(Offset, 0.0, BakedLen)
	var LocalXf: Transform3D = PathCurve.sample_baked_with_rotation(SOff, true, true)
	var WorldCenter: Vector3 = PathNode.to_global(LocalXf.origin)
	var WorldBasis: Basis = (PathNode.global_basis * LocalXf.basis).orthonormalized()
	if not WorldBasis.is_finite():
		WorldBasis = PathNode.global_basis.orthonormalized()
	var WorldFwd: Vector3 = -WorldBasis.z.normalized()
	var WorldUp: Vector3 = WorldBasis.y.normalized()
	var WorldRight: Vector3 = WorldBasis.x.normalized()
	var TopOff: float = 0.2 * PathNode.global_basis.y.length()
	return {
		"origin": WorldCenter + WorldUp * TopOff,
		"center": WorldCenter,
		"forward": WorldFwd,
		"up": WorldUp,
		"right": WorldRight
	}

static func Railtransform(RailNode) -> Transform3D:
	if not is_instance_valid(RailNode):
		return Transform3D.IDENTITY
	if RailNode is Path3D:
		return RailNode.global_transform

	for Child in RailNode.get_children():
		if Child is CollisionShape3D:
			return Child.global_transform

	if RailNode is VisualInstance3D:
		var Aabb = RailNode.get_aabb()
		return RailNode.global_transform * Transform3D(Basis.IDENTITY, Aabb.get_center())
	for Child in RailNode.get_children():
		if Child is VisualInstance3D:
			var Aabb = Child.get_aabb()
			return Child.global_transform * Transform3D(Basis.IDENTITY, Aabb.get_center())

	return RailNode.global_transform

static func Railsize(RailNode) -> Vector3:
	if not is_instance_valid(RailNode):
		return Vector3.ONE
	for Child in RailNode.get_children():
		if Child is CollisionShape3D:
			if Child.shape is BoxShape3D:
				return Child.shape.size
			elif Child.shape is CylinderShape3D:
				return Vector3(Child.shape.radius * 2.0, Child.shape.height, Child.shape.radius * 2.0)
			elif Child.shape is CapsuleShape3D:
				return Vector3(Child.shape.radius * 2.0, Child.shape.height, Child.shape.radius * 2.0)
			elif Child.shape is SphereShape3D:
				return Vector3(Child.shape.radius * 2.0, Child.shape.radius * 2.0, Child.shape.radius * 2.0)

	if RailNode is VisualInstance3D:
		return RailNode.get_aabb().size
	for Child in RailNode.get_children():
		if Child is VisualInstance3D:
			return Child.get_aabb().size

	if RailNode.has_meta("size"):
		return RailNode.get_meta("size")
	return Vector3.ONE

static func Initialize(Player) -> void:
	Player.RailCons = []

static func Quit(Player) -> void:
	Player.RailCons = []

static func Railsinregion(Player, Center: Vector3, Radius: float) -> Array:
	var HitRails: Array = []

	var SpaceState: PhysicsDirectSpaceState3D = Player.get_world_3d().direct_space_state
	if SpaceState:
		if RegionQuery == null:
			RegionQuery = PhysicsShapeQueryParameters3D.new()
			RegionSphere = SphereShape3D.new()
			RegionQuery.collision_mask = 4
			RegionQuery.collide_with_areas = true
			RegionQuery.collide_with_bodies = true
		RegionSphere.radius = Radius
		RegionQuery.set_shape(RegionSphere)
		RegionQuery.transform = Transform3D(Basis.IDENTITY, Center)
		var Results = SpaceState.intersect_shape(RegionQuery)
		for Res in Results:
			var Resolved = Resolverailnode(Res.collider)
			if is_instance_valid(Resolved) and not HitRails.has(Resolved):
				HitRails.append(Resolved)

	var RailsInGroup = Player.get_tree().get_nodes_in_group("Rails")
	for LocalNode in RailsInGroup:
		var Resolved = Resolverailnode(LocalNode)
		if not is_instance_valid(Resolved) or HitRails.has(Resolved):
			continue
		if Isvalidpathrail(Resolved):
			var LocalCenter: Vector3 = Resolved.to_local(Center)
			var ClosestLocal: Vector3 = Resolved.curve.get_closest_point(LocalCenter)
			var ClosestWorld: Vector3 = Resolved.to_global(ClosestLocal)
			var Pad: float = Resolved.Topoffset() if Resolved.has_method("Topoffset") else 0.2
			if Center.distance_to(ClosestWorld) <= Radius + Pad:
				HitRails.append(Resolved)
		elif not (Resolved is Path3D):
			if Resolved is Node3D and Resolved.global_position.distance_squared_to(Center) > 400.0:
				continue
			var RSize: Vector3 = Railsize(Resolved)
			var RTransform: Transform3D = Railtransform(Resolved)
			if Collisionhelpers.Testsphererotatedbox(Center, Radius, RTransform, RSize):
				HitRails.append(Resolved)

	return HitRails

static func Touchingrail(Player):
	var Radius: float = Player.P.rad * 2.0 * Player.P.scale
	var Center: Vector3 = Player.Pos + Player.Upvec() * (Player.P.height * 0.5 * Player.P.scale)
	var Rails = Railsinregion(Player, Center, Radius)
	var BestRail = null
	var BestDistSq: float = INF
	for V in Rails:
		if Isvalidpathrail(V):
			var ClosestWorld: Vector3 = V.to_global(V.curve.get_closest_point(V.to_local(Center)))
			var Pad: float = V.Topoffset() if V.has_method("Topoffset") else 0.2
			var DSq: float = Center.distance_squared_to(ClosestWorld)
			if DSq <= (Radius + Pad) * (Radius + Pad) and DSq < BestDistSq:
				BestDistSq = DSq
				BestRail = V
		elif not (V is Path3D):
			var Size: Vector3 = Railsize(V)
			var Rt: Transform3D = Railtransform(V)
			if Collisionhelpers.Testsphererotatedbox(Center, Radius, Rt, Size):
				var DSq: float = Center.distance_squared_to(Rt.origin)
				if DSq < BestDistSq:
					BestDistSq = DSq
					BestRail = V
	return BestRail

static func Getangle(Player):
	if Player.Rail != null and is_instance_valid(Player.Rail):
		if Isvalidpathrail(Player.Rail):
			var Frame: Dictionary = Pathworldframe(Player.Rail, Player.RailPathOffset)
			var Fwd: Vector3 = Frame.forward
			var Up: Vector3 = Frame.up
			var Right: Vector3 = Frame.right
			var PathBasis: Basis = Basis(Right, Up, -Fwd).orthonormalized()
			if Player.RailDir < 0.0:
				PathBasis = (PathBasis * Basis(Vector3.UP, PI)).orthonormalized()
			return Player.Anglefromrbx(PathBasis)

		var RailT: Transform3D = Railtransform(Player.Rail)
		var LocalBasis: Basis = RailT.basis.orthonormalized()
		if Player.RailDir < 0.0:
			LocalBasis = LocalBasis * Basis(Vector3.UP, PI)
		return Player.Anglefromrbx(LocalBasis)
	return Player.Ang

static func Position(Player) -> Vector3:
	if not is_instance_valid(Player.Rail):
		return Player.Pos
	if Isvalidpathrail(Player.Rail):
		var Frame: Dictionary = Pathworldframe(Player.Rail, Player.RailPathOffset)
		return Frame.origin

	var RailT: Transform3D = Railtransform(Player.Rail)
	var Size: Vector3 = Railsize(Player.Rail)
	var LocalPos: Vector3 = RailT.affine_inverse() * Player.Pos
	return RailT * Vector3(0.0, Size.y / 2.0, LocalPos.z)

static func Raillookat(Rail, WorldPos: Vector3) -> Vector3:
	if Isvalidpathrail(Rail):
		var Off: float = Rail.curve.get_closest_offset(Rail.to_local(WorldPos))
		var Frame: Dictionary = Pathworldframe(Rail, Off)
		return Frame.forward
	var RailT: Transform3D = Railtransform(Rail)
	return -RailT.basis.z.normalized()

static func Railrightat(Rail, WorldPos: Vector3) -> Vector3:
	if Isvalidpathrail(Rail):
		var Off: float = Rail.curve.get_closest_offset(Rail.to_local(WorldPos))
		var Frame: Dictionary = Pathworldframe(Rail, Off)
		return Frame.right
	var RailT: Transform3D = Railtransform(Rail)
	return RailT.basis.x.normalized()

static func Setrail(Player, Rail, IsSwitch: bool = false) -> void:
	if Player == null or Player.State == Constants.State.Dead or Player.IsFatalHurt or Player.DeathFreeze:
		return
	if Rail != null:
		Rail = Resolverailnode(Rail)
		if not is_instance_valid(Rail) or Player.Rail == Rail:
			return
		var Look: Vector3 = Raillookat(Rail, Player.Pos)
		var DirDot: float = Player.Heading().dot(Look)
		var SpdDot: float = Player.Worldvec(Player.Spd).dot(Look)
		# Use actual travel direction when entering a rail. Facing can lag behind
		# velocity during a slow landing or a change of rails.
		var RailDir: float = sign(SpdDot) if absf(SpdDot) > 0.001 else (sign(DirDot) if absf(DirDot) > 0.001 else 1.0)
		var NewPathOffset: float = 0.0
		if Isvalidpathrail(Rail):
			NewPathOffset = Rail.curve.get_closest_offset(Rail.to_local(Player.Pos))

		if Player.Rail == null:
			Player.Disengage()
			Player.Land()
			Player.State = Constants.State.Rail
			Player.RailDebounce = 15

			Player.Rail = Rail
			Player.RailDir = RailDir
			Player.RailPathOffset = NewPathOffset
			Player.RailBalance = 0.0
			Player.RailTgtBalance = 0.0
			Player.RailBalanceFail = 0.0
			Player.RailOff = Vector3.ZERO
			Player.RailTrick = 0.0
			Player.RailSnd = false
			Player.RailGrace = null
			Player.RailBonusTime = 0

			var PrevPos: Vector3 = Player.Pos
			var PrevSpd: Vector3 = Player.Worldvec(Player.Spd)
			Player.Setangle(Getangle(Player))
			Player.Spd = Player.Localvec(PrevSpd) * Vector3(1.0, 0.0, 0.0)
			if Player.Spd.x < 0.0:
				Player.RailDir = -Player.RailDir
				Player.Setangle(Getangle(Player))
				Player.Spd.x = absf(Player.Spd.x)

			var VerticalSpd: float = Player.Localvec(PrevSpd).y
			if VerticalSpd < -1.5:
				Player.AnimName = "RailLand"
				Soundmanager.Sound(Player, "GrindLand")
			else:
				Player.AnimName = "Rail"
				if VerticalSpd < 0.0:
					Soundmanager.Sound(Player, "GrindLand")

			Player.Pos = Position(Player)
			Player.PrevPos = Player.Pos

			Player.RailSwitchLerp = 0.0
			Player.RailSwitchVisualOff = PrevPos - Player.Pos
			Player.RailSwitchVisualOffStart = PrevPos - Player.Pos
			Player.RailIsSwitching = false

		elif Player.Rail != Rail:
			var OldRight: Vector3 = Railrightat(Player.Rail, Player.Pos)
			var Dot: float = clampf(OldRight.dot(Look), -0.999, 0.999)

			var PrevPos: Vector3 = Player.Pos
			var VisualNow: Vector3 = Player.Pos + Player.RailSwitchVisualOff
			var PrevAngQ: Quaternion = Player.Ang.get_rotation_quaternion()

			Player.Rail = Rail
			Player.RailDir = RailDir
			Player.RailPathOffset = NewPathOffset
			var Balance: float = asin(Dot) * (Player.Spd.x / 10.0)
			Player.RailBalance = clampf(Player.RailBalance - Balance * 1.625, deg_to_rad(-80), deg_to_rad(80))
			Player.RailTgtBalance = clampf(Player.RailTgtBalance + Balance * 1.125, deg_to_rad(-70), deg_to_rad(70))

			Player.Setangle(Getangle(Player))
			Player.Pos = Position(Player)

			if IsSwitch:
				Player.PrevPos = Player.Pos
				Player.RailSwitchPosFrom = PrevPos
				Player.RailSwitchPosTo = Player.Pos
				Player.RailSwitchAngFrom = PrevAngQ
				Player.RailSwitchAngTo = Player.Ang.get_rotation_quaternion()
				Player.RailSwitchLerp = 0.0
				Player.RailSwitchVisualOff = VisualNow - Player.Pos
				Player.RailSwitchVisualOffStart = Player.RailSwitchVisualOff
				Player.RailIsSwitching = true
			elif not Player.RailIsSwitching:
				Player.RailSwitchVisualOff = (PrevPos - Player.Pos) + Player.RailSwitchVisualOff
				Player.RailSwitchVisualOffStart = Player.RailSwitchVisualOff
				Player.PrevPos = Player.Pos
		else:
			return

		if Rail is Railpath:
			Player.RailDoBalance = Rail.DoBalance
		elif Rail.get_parent() and Rail.get_parent().has_node("Balance"):
			Player.RailDoBalance = Rail.get_parent().get_node("Balance").value
		else:
			Player.RailDoBalance = false

	elif Player.Rail != null:
		Player.Rail = null
		Player.RailPathOffset = 0.0
		Player.RailDebounce = 15
		Soundmanager.Stopsfx(Player, "Grind")

static func Colliderails(Player) -> bool:
	if Player == null or Player.State == Constants.State.Dead or Player.IsFatalHurt or Player.DeathFreeze:
		return false
	if Player.RailDebounce <= 0:
		var Rail = Touchingrail(Player)
		if Rail != null:
			Setrail(Player, Rail)
	return Player.State == Constants.State.Rail

static func Grindactive(Player) -> bool:
	return Player.State == Constants.State.Rail and Player.RailSwitchLerp >= 1.0

static func Camstickx(Player) -> float:
	if not Player.has_node("CameraPivot/SpringArm3D/Camera3D"):
		return Player.AppInput.get("stick_x", 0.0)
	var Cam = Player.CameraNode
	if Cam == null:
		return Player.AppInput.get("stick_x", 0.0)
	var CamFwd: Vector3 = Vector3(-Cam.global_basis.z.x, 0.0, -Cam.global_basis.z.z)
	var CamRight: Vector3 = Vector3(Cam.global_basis.x.x, 0.0, Cam.global_basis.x.z)
	if CamFwd.length() > 0.0:
		CamFwd = CamFwd.normalized()
	if CamRight.length() > 0.0:
		CamRight = CamRight.normalized()
	var Sx: float = Player.AppInput.get("stick_x", 0.0)
	var Sy: float = Player.AppInput.get("stick_y", 0.0)
	var World: Vector3 = CamRight * Sx + CamFwd * -Sy
	var Pr: Vector3 = Player.Ang.z
	Pr.y = 0.0
	if Pr.length() > 0.0:
		Pr = Pr.normalized()
	return World.dot(Pr)

static func Findswitchtarget(Player, Origin: Vector3, SwitchDir: Vector3):
	var SpaceState: PhysicsDirectSpaceState3D = Player.get_world_3d().direct_space_state
	if SpaceState != null:
		var HitResult = Collisionhelpers.Raycast(
			SpaceState,
			Origin + SwitchDir * 0.85,
			SwitchDir * 9.0,
			4,
			true
		)
		if HitResult.has("hit") and is_instance_valid(HitResult.hit):
			var Resolved = Resolverailnode(HitResult.hit)
			if is_instance_valid(Resolved) and Resolved != Player.Rail:
				return Resolved

	var BestPath = null
	var BestLat: float = 9.8
	var RailsInGroup = Player.get_tree().get_nodes_in_group("Rails")
	for LocalNode in RailsInGroup:
		var Resolved = Resolverailnode(LocalNode)
		if not Isvalidpathrail(Resolved) or Resolved == Player.Rail:
			continue
		var ClosestOff: float = Resolved.curve.get_closest_offset(Resolved.to_local(Origin))
		var Frame: Dictionary = Pathworldframe(Resolved, ClosestOff)
		var Delta: Vector3 = Frame.center - Origin
		var Lat: float = Delta.dot(SwitchDir)
		if Lat < 0.85 or Lat > BestLat:
			continue
		var PerpDist: float = (Delta - SwitchDir * Lat).length()
		if PerpDist <= 2.4:
			BestLat = Lat
			BestPath = Resolved
	return BestPath

static func Checkswitch(Player) -> bool:
	if Player.RailIsSwitching:
		return false
	if Player.get("RailSwitchCooldown") != null and Player.RailSwitchCooldown > 0.0:
		return false
	var CamStick: float = Camstickx(Player)
	if Player.Rail != null and absf(CamStick) > 0.675 and Player.Spd.x != 0.0:
		var AlongPos: Vector3
		var SwitchDir: Vector3
		var SwitchRight: bool
		if Isvalidpathrail(Player.Rail):
			var Frame: Dictionary = Pathworldframe(Player.Rail, Player.RailPathOffset)
			AlongPos = Frame.center
			var LateralSign: float = sign(CamStick) * sign(Player.Spd.x)
			SwitchDir = Player.Ang.z.normalized() * LateralSign
			SwitchRight = LateralSign > 0.0
		else:
			var Dir: float = sign(CamStick) * sign(Player.Spd.x) * Player.RailDir
			var RailT: Transform3D = Railtransform(Player.Rail)
			var LocalPos: Vector3 = RailT.affine_inverse() * Player.Pos
			AlongPos = RailT * Vector3(0.0, 0.0, LocalPos.z)
			SwitchDir = RailT.basis.x.normalized() * Dir
			SwitchRight = (Dir * sign(Player.RailDir)) > 0.0

		var TargetRail = Findswitchtarget(Player, AlongPos, SwitchDir)
		if TargetRail != null:
			var PrevPos: Vector3 = Player.Pos
			Setrail(Player, TargetRail, true)
			Player.RailGrace = null
			Player.RailOff = PrevPos - Player.Pos
			Player.RailSwitchCooldown = 0.0
			if SwitchRight:
				Player.AnimName = "RailSwitchRight"
			else:
				Player.AnimName = "RailSwitchLeft"
			Player.ResetAnim = true
			if absf(Player.Spd.x) >= 8.0:
				Player.Award(200)
			return true
	return false

static func Checktrick(Player) -> bool:
	if (Player.Spd.x * Player.RailDir) > 0.0 and Player.Rail != null:
		var Trick: float = 0.0
		if Player.Rail is Railpath and Player.Rail.TrickPower > 0.0:
			Trick = Player.Rail.TrickPower
		elif Player.Rail.has_meta("Trick"):
			Trick = Player.Rail.get_meta("Trick")
		else:
			return false

		Trick = minf((Trick * absf(Player.Spd.x) / 15.0) - 0.5, 1.0)
		if Trick < 0.0:
			return false

		Player.Award(mini(500 + int(floor(Trick * 300.0)) * 10, 3500))

		if Trick > 0.675:
			Player.AnimName = "TrickRail1"
		elif Trick > 0.425:
			Player.AnimName = "TrickRail2"
		elif Trick > 0.1:
			Player.AnimName = "TrickRail3"
		else:
			Player.AnimName = "TrickRail4"
		Player.RailTrick = 0.35 + Trick * 1.125

		Setrail(Player, null)
		Player.RailDebounce = 30
		Player.State = Constants.State.Airborne
		Player.Flag.air_kick = true
		if Player.Spd.x < 0.0:
			Player.Turn(PI)
			Player.Spd *= -1.0
		Player.Spd *= (1.0 + Player.RailTrick * 0.35)
		return true
	return false

static func Findnextpathrail(Player, EndCenter: Vector3, TravelDir: Vector3, Visited: Array):
	var SpaceState: PhysicsDirectSpaceState3D = Player.get_world_3d().direct_space_state
	if SpaceState != null:
		var HitResult = Collisionhelpers.Raycast(
			SpaceState,
			EndCenter + TravelDir * 0.25,
			TravelDir * 2.25,
			4,
			true
		)
		if HitResult.has("hit") and is_instance_valid(HitResult.hit):
			var Resolved = Resolverailnode(HitResult.hit)
			if is_instance_valid(Resolved) and Resolved != Player.Rail and not Visited.has(Resolved):
				return Resolved

	var BestNext = null
	var BestDist: float = 2.0
	var RailsInGroup = Player.get_tree().get_nodes_in_group("Rails")
	for LocalNode in RailsInGroup:
		var Resolved = Resolverailnode(LocalNode)
		if not Isvalidpathrail(Resolved) or Resolved == Player.Rail or Visited.has(Resolved):
			continue
		var Off: float = Resolved.curve.get_closest_offset(Resolved.to_local(EndCenter))
		var Frame: Dictionary = Pathworldframe(Resolved, Off)
		var D: float = EndCenter.distance_to(Frame.center)
		if D < BestDist and (Frame.center - EndCenter).dot(TravelDir) >= -0.25:
			BestDist = D
			BestNext = Resolved
	return BestNext

static func Checkwall(Player, FromPos: Vector3, MoveVec: Vector3) -> Dictionary:
	if Player == null or Player.SpaceState == null:
		return {}
	var Dist: float = MoveVec.length()
	if Dist <= 0.001:
		return {}
	var Dir: Vector3 = MoveVec / Dist
	var Rad: float = Player.P.rad * Player.P.scale
	var Hit = Collisionhelpers.Raycast(Player.SpaceState, FromPos, Dir * (Dist + Rad + 0.35), 1, false, true, "rail_wall")
	if not Hit.has("hit"):
		return {}
	var Nor: Vector3 = Hit.normal
	if absf(Nor.dot(Dir)) < 0.35:
		return {}
	return Hit

# Reverse direction and push slightly off the wall normal so grinding never clips through solid walls
static func Bouncewall(Player, WallHit: Dictionary, PathScale: float = 0.0, BakedLen: float = 0.0) -> void:
	var Nor: Vector3 = WallHit.normal
	var Rad: float = Player.P.rad * Player.P.scale
	Player.Pos = Vector3(WallHit.position.x + Nor.x * (Rad + 0.12), Player.Pos.y, WallHit.position.z + Nor.z * (Rad + 0.12))
	Player.RailDir = -Player.RailDir
	var BounceSpd: float = maxf(absf(Player.Spd.x) * 0.75, Player.P.jog_speed)
	Player.Spd.x = BounceSpd
	Player.Setangle(Getangle(Player))
	if PathScale > 0.001 and BakedLen > 0.001:
		var PushOff: float = (BounceSpd * Player.P.scale * Player.RailDir) / PathScale
		Player.RailPathOffset = clampf(Player.RailPathOffset + PushOff, 0.0, BakedLen)
		Player.Pos = Position(Player)
		Player.Ang = Getangle(Player)

static func Movement(Player) -> bool:
	if Player.Rail == null or not is_instance_valid(Player.Rail):
		Setrail(Player, null)
		return true

	var Crouch: bool = bool(Player.get("IsBoosting"))

	var Weight: float = Player.P.weight * 0.45 if Player.Flag.underwater else Player.P.weight
	var Gravity: float = (Player.Localvec(Player.Gravity) * Weight).x

	if sign(Gravity) == sign(Player.Spd.x):
		Gravity *= (1.125 + (absf(Player.Spd.x) / 8.0))
	else:
		Gravity *= (0.5 / (1.0 + (absf(Player.Spd.x) / 3.5))) * (0.75 if Crouch else 1.0)

	var Off: float = Player.RailBalance - Player.RailTgtBalance
	Player.RailTgtBalance *= 0.875

	var DragFactor: float
	if Player.RailDoBalance:
		DragFactor = 0.5 + (1.0 - cos(clampf(Off, -PI / 2.0, PI / 2.0))) * 3.125
	else:
		DragFactor = 0.95

	Player.Spd.x += Gravity
	Player.Spd.x += Player.Spd.x * Player.P.air_resist * (0.675 if Crouch else 0.875) * DragFactor

	if absf(Player.Dotp) > 0.95:
		Player.Spd.x = maxf(Player.Spd.x, Player.P.jog_speed)
	else:
		Player.Spd.x = maxf(Player.Spd.x, Player.P.jog_speed * 0.85)

	if absf(Player.Spd.x) >= 8.0:
		Player.RailBonusTime += 1
		if Player.RailBonusTime >= 60:
			Player.Award(1000 if (Player.Spd.x < 0.0) else 700)
			Player.RailBonusTime = 0
	else:
		Player.RailBonusTime = maxi(Player.RailBonusTime - 2, 0)

	var StickX: float = Camstickx(Player)
	if Grindactive(Player) and Player.RailDoBalance:
		var BalDrag: float = Lerp(cos(Player.RailTgtBalance), 1.0, 0.25)
		Player.RailBalance *= Lerp(1.0, 0.9675 if Crouch else 0.825, BalDrag)

		var AdjustForce: float
		if sign(Player.RailBalance) == sign(StickX):
			AdjustForce = cos(Player.RailBalance) * 1.2125
		else:
			AdjustForce = 1.6125 + absf(Player.RailBalance / 1.35)
		AdjustForce *= 0.8975 if Crouch else 1.0

		Player.RailBalance += StickX * AdjustForce * deg_to_rad(3.5 + absf(Player.Spd.x) / 2.825)
		if sign(StickX) == sign(Player.RailTgtBalance):
			var BalOff: float = Player.RailTgtBalance - Player.RailBalance
			Player.RailBalance += BalOff * absf(StickX) * absf(sin(Player.RailTgtBalance)) * 0.15
	else:
		Player.RailBalance = Lerp(Player.RailBalance, StickX * deg_to_rad(35.0), 0.1)

	Player.RailOff *= 0.95

	if absf(Player.RailBalance - Player.RailTgtBalance) >= deg_to_rad(25.0):
		Player.RailBalanceFail = minf(Player.RailBalanceFail + 0.1, 1.0)
	else:
		Player.RailBalanceFail = maxf(Player.RailBalanceFail - 0.04, 0.0)

	var NewSnd: bool = Grindactive(Player)
	if NewSnd:
		if not Player.RailSnd:
			Soundmanager.Sound(Player, "Grind")
	else:
		if Player.RailSnd:
			Soundmanager.Stopsfx(Player, "Grind")
	Player.RailSnd = NewSnd

	if Player.AnimName == "RailSwitchLeft" or Player.AnimName == "RailSwitchRight":
		if Player.ResetAnim or (Animationmanager.Currentanim(Player) == Player.AnimName and not Animationmanager.Isclipfinished(Player, 0.02)):
			pass
		else:
			Player.RailSwitchLerp = 1.0
			Player.RailIsSwitching = false
			Player.AnimName = "RailCrouch" if Crouch else "Rail"
			Player.AnimSpeed = Player.Spd.x
	elif Grindactive(Player) or not Player.RailIsSwitching:
		if Player.AnimName != "RailLand":
			if Crouch:
				Player.AnimName = "RailCrouch"
				Player.AnimSpeed = Player.Spd.x
			elif Player.RailBalanceFail >= 0.3 and Player.RailDoBalance:
				Player.AnimName = "RailBalance"
			else:
				Player.AnimName = "Rail"
				Player.AnimSpeed = Player.Spd.x
	else:
		var LocOff: Vector3 = Player.Angletorbx(Player.Ang).inverse() * Player.RailSwitchVisualOffStart
		var SwitchX: float = LocOff.x * sign(Player.RailDir)
		if SwitchX > 0.0:
			Player.AnimName = "RailSwitchRight"
		elif SwitchX < 0.0:
			Player.AnimName = "RailSwitchLeft"

	if Isvalidpathrail(Player.Rail):
		var PathNode: Path3D = Player.Rail
		var PathCurve: Curve3D = PathNode.curve
		var BakedLen: float = PathCurve.get_baked_length()
		var PathScale: float = Pathscale(PathNode)

		if Player.RailGrace != null:
			var GraceMoveVec: Vector3 = Player.Worldvec(Player.Spd) * Player.P.scale
			var GraceWallHit: Dictionary = Checkwall(Player, Player.Pos + Player.Upvec() * (Player.P.height * Player.P.scale), GraceMoveVec)
			if GraceWallHit.has("hit"):
				Bouncewall(Player, GraceWallHit)
				return false
			Player.Pos += GraceMoveVec
			Player.RailGrace = max(Player.RailGrace - 1, 0)
			if Player.RailGrace <= 0:
				Setrail(Player, null)
				return true
			return false

		var StepDist: float = (Player.Spd.x * Player.P.scale * Player.RailDir) / PathScale
		var TravelVec: Vector3 = (Player.Heading() * sign(Player.Spd.x)) * absf(Player.Spd.x * Player.P.scale)
		var WallHit: Dictionary = Checkwall(Player, Player.Pos + Player.Upvec() * (Player.P.height * Player.P.scale), TravelVec)
		if WallHit.has("hit"):
			Bouncewall(Player, WallHit, PathScale, BakedLen)
			return false
		Player.RailPathOffset += StepDist

		if PathCurve.closed:
			Player.RailPathOffset = fposmod(Player.RailPathOffset, BakedLen)
			Player.Pos = Position(Player)
			Player.Ang = Getangle(Player)
			return false

		if Player.RailPathOffset < 0.0 or Player.RailPathOffset > BakedLen:
			var Overflow: float = -Player.RailPathOffset if Player.RailPathOffset < 0.0 else (Player.RailPathOffset - BakedLen)
			var EndOff: float = 0.0 if Player.RailPathOffset < 0.0 else BakedLen
			Player.RailPathOffset = EndOff
			var EndFrame: Dictionary = Pathworldframe(PathNode, EndOff)
			Player.Pos = EndFrame.origin
			Player.Ang = Getangle(Player)
			var TravelDir: Vector3 = (Player.Heading() * sign(Player.Spd.x)).normalized()
			var Visited: Array = [Player.Rail]
			var NextRail = Findnextpathrail(Player, EndFrame.center, TravelDir, Visited)
			if NextRail != null:
				Setrail(Player, NextRail, false)
				if Isvalidpathrail(Player.Rail):
					var NextScale: float = Pathscale(Player.Rail)
					var NextLen: float = Player.Rail.curve.get_baked_length()
					var Extra: float = (Overflow * PathScale * sign(Player.Spd.x) * Player.RailDir) / NextScale
					Player.RailPathOffset = clampf(Player.RailPathOffset + Extra, 0.0, NextLen)
					Player.Pos = Position(Player)
					Player.Ang = Getangle(Player)
			else:
				if Checktrick(Player):
					return true
				Player.Pos += TravelDir * (Overflow * PathScale)
				Player.RailGrace = 1 + int(floor(absf(Player.Spd.x) / 3.5))
		else:
			Player.Pos = Position(Player)
			Player.Ang = Getangle(Player)

		return false

	var BoxMoveVec: Vector3 = Player.Worldvec(Player.Spd) * Player.P.scale
	var BoxWallHit: Dictionary = Checkwall(Player, Player.Pos + Player.Upvec() * (Player.P.height * Player.P.scale), BoxMoveVec)
	if BoxWallHit.has("hit"):
		Bouncewall(Player, BoxWallHit)
		return false

	Player.Pos += BoxMoveVec

	if Player.RailGrace != null:
		Player.RailGrace = max(Player.RailGrace - 1, 0)
		if Player.RailGrace <= 0:
			Setrail(Player, null)
			return true
	else:
		var VisitedBoxRails: Array = [Player.Rail]
		var BoxSteps: int = 0
		var MaxBoxSteps: int = 8

		while BoxSteps < MaxBoxSteps:
			BoxSteps += 1
			if not is_instance_valid(Player.Rail):
				Setrail(Player, null)
				return true
			if Isvalidpathrail(Player.Rail):
				break

			Player.Pos = Position(Player)
			Player.Ang = Getangle(Player)

			var Dir: float = Player.RailDir * sign(Player.Spd.x)
			var RailT: Transform3D = Railtransform(Player.Rail)
			var Size: Vector3 = Railsize(Player.Rail)
			var LocalPos: Vector3 = RailT.affine_inverse() * Player.Pos

			if Player.Spd.x != 0.0 and (LocalPos.z * -Dir) > Size.z / 2.0:
				var RayStart: Vector3 = RailT.origin
				var RayDir: Vector3 = -RailT.basis.z.normalized() * ((Size.z / 2.0) + 1.0) * Dir
				var HitResult = Collisionhelpers.Raycast(
					Player.get_world_3d().direct_space_state,
					RayStart,
					RayDir,
					4,
					true
				)
				if HitResult.has("hit") and is_instance_valid(HitResult.hit):
					var Resolved = Resolverailnode(HitResult.hit)
					if is_instance_valid(Resolved) and Resolved != Player.Rail and not VisitedBoxRails.has(Resolved):
						VisitedBoxRails.append(Resolved)
						Setrail(Player, Resolved, false)
						continue
				Player.RailGrace = 1 + int(floor(absf(Player.Spd.x) / 3.5))
				break
			else:
				break

	return false
