class_name Tailsballfx

const TAIL_CHAIN_L: Array[String] = ["Tail1_L", "Tail2_L", "Tail3_L", "Tail4_L", "Tail5_L"]
const TAIL_CHAIN_R: Array[String] = ["Tail1_R", "Tail2_R", "Tail3_R", "Tail4_R", "Tail5_R"]

static func Buildfromtailsrig(TailsRig: Node3D) -> Node3D:
	if TailsRig == null or not is_instance_valid(TailsRig):
		return null
	var SrcSkel := TailsRig.find_child("Skeleton3D", true, false) as Skeleton3D
	var BodyMeshNode := TailsRig.find_child("Body", true, false) as MeshInstance3D
	var TailsAp := TailsRig.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if SrcSkel == null or BodyMeshNode == null or BodyMeshNode.mesh == null or BodyMeshNode.mesh.get_surface_count() <= 0:
		return null
	if BodyMeshNode.skin == null:
		return null

	var SrcHipsIdx: int = SrcSkel.find_bone("Hips")
	if SrcHipsIdx < 0:
		return null

	var AncestorRev: Array[String] = []
	var CurAncestor: int = SrcHipsIdx
	while CurAncestor >= 0:
		AncestorRev.append(SrcSkel.get_bone_name(CurAncestor))
		CurAncestor = SrcSkel.get_bone_parent(CurAncestor)

	var OutBoneNames: Array[String] = []
	for I in range(AncestorRev.size() - 1, -1, -1):
		OutBoneNames.append(AncestorRev[I])
	for BName in TAIL_CHAIN_L:
		OutBoneNames.append(BName)
	for BName in TAIL_CHAIN_R:
		OutBoneNames.append(BName)

	var SrcBoneMap: Dictionary = {}
	var KeptBoneSet: Dictionary = {}
	for BName in OutBoneNames:
		var SrcIdx: int = SrcSkel.find_bone(BName)
		if SrcIdx < 0:
			return null
		SrcBoneMap[BName] = SrcIdx
		KeptBoneSet[BName] = true

	var SrcSkin: Skin = BodyMeshNode.skin
	var LeftBindSet: Dictionary = {}
	var RightBindSet: Dictionary = {}
	var SrcBindByName: Dictionary = {}

	for BindIdx in range(SrcSkin.get_bind_count()):
		var BName: String = str(SrcSkin.get_bind_name(BindIdx))
		if BName == "":
			var SBone: int = SrcSkin.get_bind_bone(BindIdx)
			if SBone >= 0:
				BName = SrcSkel.get_bone_name(SBone)
		if KeptBoneSet.has(BName) and not SrcBindByName.has(BName):
			SrcBindByName[BName] = BindIdx
		if BName.begins_with("Tail") and "_L" in BName:
			LeftBindSet[BindIdx] = true
		elif BName.begins_with("Tail") and "_R" in BName:
			RightBindSet[BindIdx] = true

	if LeftBindSet.is_empty() or RightBindSet.is_empty():
		return null

	var OutSkel := Skeleton3D.new()
	OutSkel.name = "TailsBallSkel"
	var OutBoneMap: Dictionary = {}
	var OutSkin := Skin.new()

	for OutIdx in range(OutBoneNames.size()):
		var BName: String = OutBoneNames[OutIdx]
		var SrcIdx: int = int(SrcBoneMap[BName])
		OutSkel.add_bone(BName)
		OutBoneMap[BName] = OutIdx
		if OutIdx == 0:
			OutSkel.set_bone_parent(OutIdx, -1)
			OutSkel.set_bone_rest(OutIdx, SrcSkel.get_bone_global_rest(SrcIdx))
		else:
			var SrcParentIdx: int = SrcSkel.get_bone_parent(SrcIdx)
			var SrcParentName: String = SrcSkel.get_bone_name(SrcParentIdx) if SrcParentIdx >= 0 else ""
			var OutParentIdx: int = int(OutBoneMap[SrcParentName]) if OutBoneMap.has(SrcParentName) else 0
			OutSkel.set_bone_parent(OutIdx, OutParentIdx)
			OutSkel.set_bone_rest(OutIdx, SrcSkel.get_bone_rest(SrcIdx))
		OutSkel.reset_bone_pose(OutIdx)

		var BindPose: Transform3D
		if SrcBindByName.has(BName):
			BindPose = SrcSkin.get_bind_pose(int(SrcBindByName[BName]))
		else:
			BindPose = SrcSkel.get_bone_global_rest(SrcIdx).affine_inverse()
		OutSkin.add_bind(OutIdx, BindPose)

	var HipsOutIdx: int = int(OutBoneMap["Hips"])

	var RemapBindMap: Dictionary = {}
	for BindIdx in range(SrcSkin.get_bind_count()):
		var BName: String = str(SrcSkin.get_bind_name(BindIdx))
		if BName == "":
			var SBone: int = SrcSkin.get_bind_bone(BindIdx)
			if SBone >= 0:
				BName = SrcSkel.get_bone_name(SBone)
		if OutBoneMap.has(BName):
			RemapBindMap[BindIdx] = int(OutBoneMap[BName])

	var SurfArrays: Array = BodyMeshNode.mesh.surface_get_arrays(0)
	var Verts: PackedVector3Array = SurfArrays[Mesh.ARRAY_VERTEX]
	var Normals: PackedVector3Array = SurfArrays[Mesh.ARRAY_NORMAL] if SurfArrays[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
	var Uvs: PackedVector2Array = SurfArrays[Mesh.ARRAY_TEX_UV] if SurfArrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var BonesArr: PackedInt32Array = SurfArrays[Mesh.ARRAY_BONES] if SurfArrays[Mesh.ARRAY_BONES] != null else PackedInt32Array()
	var WeightsArr: PackedFloat32Array = SurfArrays[Mesh.ARRAY_WEIGHTS] if SurfArrays[Mesh.ARRAY_WEIGHTS] != null else PackedFloat32Array()
	var Indices: PackedInt32Array = SurfArrays[Mesh.ARRAY_INDEX] if SurfArrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	if Verts.is_empty() or BonesArr.is_empty() or WeightsArr.is_empty():
		OutSkel.free()
		return null

	var BoneStride: int = floori(float(BonesArr.size()) / float(maxi(Verts.size(), 1)))
	if BoneStride != 4 and BoneStride != 8:
		OutSkel.free()
		return null

	var OutMesh: ArrayMesh = Extractskinnedtailmesh(Verts, Normals, Uvs, BonesArr, WeightsArr, Indices, BoneStride, LeftBindSet, RightBindSet, RemapBindMap, HipsOutIdx)
	if OutMesh == null:
		OutSkel.free()
		return null

	var Mat: Material = BodyMeshNode.get_surface_override_material(0)
	if Mat == null:
		Mat = BodyMeshNode.get_active_material(0)

	var Root := Node3D.new()
	Root.name = "TailsBallTails"
	Root.visible = false
	Root.scale = Vector3(2.55, 2.55, 2.55)

	var Pivot := Node3D.new()
	Pivot.name = "TailsBallPivot"
	Root.add_child(Pivot)

	Pivot.add_child(OutSkel)

	var MeshInst := MeshInstance3D.new()
	MeshInst.name = "TailsBallMesh"
	MeshInst.mesh = OutMesh
	MeshInst.skin = OutSkin
	MeshInst.skeleton = NodePath("..")
	if Mat != null:
		MeshInst.material_override = Mat
	MeshInst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	OutSkel.add_child(MeshInst)

	var TailAp: AnimationPlayer = Buildtailidleplayer(TailsAp, Pivot, OutSkel, KeptBoneSet)
	var FlipY := Basis(Vector3.UP, PI)
	var BaseLocalPos := Vector3(0.0, 0.356, -0.070)
	if TailAp != null:
		TailAp.play(&"TailIdle")
		TailAp.advance(0.0)
		var T1L: int = OutSkel.find_bone("Tail1_L")
		var T1R: int = OutSkel.find_bone("Tail1_R")
		if T1L >= 0 and T1R >= 0:
			BaseLocalPos = (OutSkel.get_bone_global_pose(T1L).origin + OutSkel.get_bone_global_pose(T1R).origin) * 0.5
	OutSkel.transform = Transform3D(FlipY, -(FlipY * BaseLocalPos))

	Root.set_meta("pivot", Pivot)
	Root.set_meta("skel", OutSkel)
	Root.set_meta("ap", TailAp)
	Root.set_meta("anim_bones", Buildboneindexcache(OutSkel))
	return Root

static func Buildboneindexcache(Skel: Skeleton3D) -> Dictionary:
	var Cache: Dictionary = {}
	var LeftIds: Array[int] = []
	var RightIds: Array[int] = []
	for BName in TAIL_CHAIN_L:
		LeftIds.append(Skel.find_bone(BName))
	for BName in TAIL_CHAIN_R:
		RightIds.append(Skel.find_bone(BName))
	Cache["L"] = LeftIds
	Cache["R"] = RightIds
	return Cache

static func Buildtailidleplayer(SrcAp: AnimationPlayer, Pivot: Node3D, OutSkel: Skeleton3D, KeptBoneSet: Dictionary) -> AnimationPlayer:
	if SrcAp == null or not SrcAp.has_animation("Idle"):
		return null
	var SrcIdle: Animation = SrcAp.get_animation("Idle")
	if SrcIdle == null:
		return null

	var TailAnim := Animation.new()
	TailAnim.length = SrcIdle.length
	TailAnim.loop_mode = Animation.LOOP_LINEAR

	for TIdx in range(SrcIdle.get_track_count()):
		var SrcPath: NodePath = SrcIdle.track_get_path(TIdx)
		var BoneSub: String = SrcPath.get_concatenated_subnames()
		if not KeptBoneSet.has(BoneSub):
			continue
		var TType: int = SrcIdle.track_get_type(TIdx)
		if TType != Animation.TYPE_ROTATION_3D and TType != Animation.TYPE_POSITION_3D and TType != Animation.TYPE_SCALE_3D:
			continue
		var DstPath := NodePath(OutSkel.name + ":" + BoneSub)
		var NewTIdx: int = TailAnim.add_track(TType)
		TailAnim.track_set_path(NewTIdx, DstPath)
		TailAnim.track_set_interpolation_type(NewTIdx, SrcIdle.track_get_interpolation_type(TIdx))
		TailAnim.track_set_interpolation_loop_wrap(NewTIdx, SrcIdle.track_get_interpolation_loop_wrap(TIdx))
		var KeyCnt: int = SrcIdle.track_get_key_count(TIdx)
		for K in range(KeyCnt):
			var KTime: float = SrcIdle.track_get_key_time(TIdx, K)
			var KVal: Variant = SrcIdle.track_get_key_value(TIdx, K)
			if TType == Animation.TYPE_ROTATION_3D:
				TailAnim.rotation_track_insert_key(NewTIdx, KTime, KVal)
			elif TType == Animation.TYPE_POSITION_3D:
				TailAnim.position_track_insert_key(NewTIdx, KTime, KVal)
			elif TType == Animation.TYPE_SCALE_3D:
				TailAnim.scale_track_insert_key(NewTIdx, KTime, KVal)

	if TailAnim.get_track_count() == 0:
		return null

	var TailLib := AnimationLibrary.new()
	TailLib.add_animation(&"TailIdle", TailAnim)

	var OutAp := AnimationPlayer.new()
	OutAp.name = "TailAnimPlayer"
	OutAp.callback_mode_process = AnimationPlayer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	Pivot.add_child(OutAp)
	OutAp.root_node = NodePath("..")
	OutAp.add_animation_library(&"", TailLib)
	return OutAp

static func Sideweight(VertIdx: int, BonesArr: PackedInt32Array, WeightsArr: PackedFloat32Array, BoneStride: int, SideBinds: Dictionary) -> float:
	var Total: float = 0.0
	var Base: int = VertIdx * BoneStride
	for K in range(BoneStride):
		var BIdx: int = BonesArr[Base + K]
		if SideBinds.has(BIdx):
			Total += WeightsArr[Base + K]
	return Total

static func Extractskinnedtailmesh(Verts: PackedVector3Array, Normals: PackedVector3Array, Uvs: PackedVector2Array, BonesArr: PackedInt32Array, WeightsArr: PackedFloat32Array, Indices: PackedInt32Array, BoneStride: int, LeftBinds: Dictionary, RightBinds: Dictionary, RemapBindMap: Dictionary, HipsOutIdx: int) -> ArrayMesh:
	var TriSrc: Array[int] = []
	var TriCount: int = floori(float(Indices.size()) / 3.0) if not Indices.is_empty() else floori(float(Verts.size()) / 3.0)
	for T in range(TriCount):
		var I0: int = Indices[T * 3] if not Indices.is_empty() else T * 3
		var I1: int = Indices[T * 3 + 1] if not Indices.is_empty() else T * 3 + 1
		var I2: int = Indices[T * 3 + 2] if not Indices.is_empty() else T * 3 + 2
		var WLeft: float = Sideweight(I0, BonesArr, WeightsArr, BoneStride, LeftBinds) + Sideweight(I1, BonesArr, WeightsArr, BoneStride, LeftBinds) + Sideweight(I2, BonesArr, WeightsArr, BoneStride, LeftBinds)
		var WRight: float = Sideweight(I0, BonesArr, WeightsArr, BoneStride, RightBinds) + Sideweight(I1, BonesArr, WeightsArr, BoneStride, RightBinds) + Sideweight(I2, BonesArr, WeightsArr, BoneStride, RightBinds)
		if WLeft / 3.0 > 0.5 or WRight / 3.0 > 0.5:
			TriSrc.append(I0)
			TriSrc.append(I1)
			TriSrc.append(I2)

	if TriSrc.is_empty():
		return null

	var HasNormals: bool = Normals.size() == Verts.size()
	var HasUvs: bool = Uvs.size() == Verts.size()

	var RemapVert: Dictionary = {}
	var OutVerts := PackedVector3Array()
	var OutNormals := PackedVector3Array()
	var OutUvs := PackedVector2Array()
	var OutBones := PackedInt32Array()
	var OutWeights := PackedFloat32Array()
	var OutIndices := PackedInt32Array()

	for OrigIdx in TriSrc:
		if not RemapVert.has(OrigIdx):
			var NewIdx: int = OutVerts.size()
			RemapVert[OrigIdx] = NewIdx
			OutVerts.append(Verts[OrigIdx])
			OutNormals.append(Normals[OrigIdx].normalized() if HasNormals else Vector3.UP)
			if HasUvs:
				OutUvs.append(Uvs[OrigIdx])

			var Base: int = OrigIdx * BoneStride
			var WSum: float = 0.0
			var MappedW: Array[float] = []
			var MappedB: Array[int] = []
			MappedW.resize(BoneStride)
			MappedB.resize(BoneStride)
			for K in range(BoneStride):
				var SrcB: int = BonesArr[Base + K]
				var SrcW: float = WeightsArr[Base + K]
				if RemapBindMap.has(SrcB) and SrcW > 0.0:
					MappedB[K] = int(RemapBindMap[SrcB])
					MappedW[K] = SrcW
					WSum += SrcW
				else:
					MappedB[K] = HipsOutIdx
					MappedW[K] = 0.0
			if WSum <= 0.0001:
				MappedB[0] = HipsOutIdx
				MappedW[0] = 1.0
				WSum = 1.0
			for K in range(BoneStride):
				OutBones.append(MappedB[K])
				OutWeights.append(MappedW[K] / WSum)

		OutIndices.append(int(RemapVert[OrigIdx]))

	var OutArrays: Array = []
	OutArrays.resize(Mesh.ARRAY_MAX)
	OutArrays[Mesh.ARRAY_VERTEX] = OutVerts
	OutArrays[Mesh.ARRAY_NORMAL] = OutNormals
	if HasUvs:
		OutArrays[Mesh.ARRAY_TEX_UV] = OutUvs
	OutArrays[Mesh.ARRAY_BONES] = OutBones
	OutArrays[Mesh.ARRAY_WEIGHTS] = OutWeights
	OutArrays[Mesh.ARRAY_INDEX] = OutIndices

	var Flags: int = Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if BoneStride == 8 else 0
	var OutMesh := ArrayMesh.new()
	OutMesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, OutArrays, [], {}, Flags)
	return OutMesh

static func Updatevisual(Player, Dt: float, IsBall: bool, IsSpindash: bool, BlinkHidden: bool) -> void:
	var TailsNode: Node3D = Player.TailsBallNode
	if TailsNode == null or not is_instance_valid(TailsNode):
		return
	var ShouldShow: bool = (Player.CharacterId == "tails") and (IsBall or IsSpindash) and (not BlinkHidden) and (Player.State != Constants.State.Dead) and (Player.State != Constants.State.Hurt) and (Player.State != Constants.State.Transform)
	TailsNode.visible = ShouldShow
	if not ShouldShow:
		return

	var Pivot: Node3D = TailsNode.get_meta("pivot", null) as Node3D
	var OutSkel: Skeleton3D = TailsNode.get_meta("skel", null) as Skeleton3D
	var TailAp: AnimationPlayer = TailsNode.get_meta("ap", null) as AnimationPlayer
	var AnimBones: Dictionary = TailsNode.get_meta("anim_bones", {})
	if Pivot == null or OutSkel == null:
		return

	var TargetScale: float = maxf(Player.TailsBallScale, 0.5)
	TailsNode.scale = Vector3(TargetScale, TargetScale, TargetScale)

	var SpeedMag: float = Player.Spd.length()
	var TargetPitch: float
	var TargetYaw: float = clampf(-Player.LastTurn * 2.6 - Player.Spd.z * deg_to_rad(2.2), deg_to_rad(-32.0), deg_to_rad(32.0))
	var AnimSpd: float
	var WagFreq: float
	var CurvePitch: float
	var CurveYaw: float
	var FlutterAmp: float
	var FlutterRoll: float

	if IsSpindash:
		TailsNode.position = Vector3(0.0, 0.36, -0.04)
		TargetPitch = deg_to_rad(22.0)
		AnimSpd = clampf(1.8 + Player.SpindashSpeed * 0.35 + Player.Spd.x * 0.12, 1.4, 4.5)
		WagFreq = 22.0 + Player.SpindashSpeed * 2.2
		CurvePitch = deg_to_rad(5.0)
		CurveYaw = clampf(TargetYaw * 0.18, deg_to_rad(-10.0), deg_to_rad(10.0))
		FlutterAmp = deg_to_rad(5.5)
		FlutterRoll = deg_to_rad(4.0)
	else:
		TailsNode.position = Vector3(0.0, 0.25, 0.28)
		TargetPitch = deg_to_rad(14.0)
		if not Player.Flag.grounded:
			TargetPitch = clampf(deg_to_rad(15.0) - Player.Spd.y * deg_to_rad(14.5), deg_to_rad(-34.0), deg_to_rad(42.0))
		else:
			TargetPitch = clampf(deg_to_rad(14.0) + SpeedMag * deg_to_rad(0.4), deg_to_rad(10.0), deg_to_rad(24.0))
		AnimSpd = clampf(1.1 + SpeedMag * 0.14, 1.0, 3.6)
		WagFreq = 14.0 + clampf(SpeedMag * 1.4, 0.0, 14.0)
		CurvePitch = clampf(-Player.Spd.y * deg_to_rad(2.2) + SpeedMag * deg_to_rad(0.25), deg_to_rad(-11.0), deg_to_rad(11.0))
		CurveYaw = clampf(TargetYaw * 0.28, deg_to_rad(-12.0), deg_to_rad(12.0))
		FlutterAmp = deg_to_rad(4.5) + clampf(SpeedMag * deg_to_rad(0.22), 0.0, deg_to_rad(4.5))
		FlutterRoll = deg_to_rad(3.5)

	var Damp: float = 1.0 - exp(-15.0 * Dt)
	Player.TailsBallPitch = lerpf(Player.TailsBallPitch, TargetPitch, Damp)
	Player.TailsBallYaw = lerpf(Player.TailsBallYaw, TargetYaw, Damp)
	Player.TailsBallPhase = fmod(Player.TailsBallPhase + Dt * WagFreq, TAU)
	Pivot.rotation = Vector3(-Player.TailsBallPitch, Player.TailsBallYaw, 0.0)

	if TailAp != null:
		if not TailAp.is_playing():
			TailAp.play(&"TailIdle")
		TailAp.advance(Dt * AnimSpd)

	var LeftIds: Array = AnimBones.get("L", [])
	var RightIds: Array = AnimBones.get("R", [])
	Applychaindynamiccurve(OutSkel, LeftIds, -1.0, Player.TailsBallPhase, CurvePitch, CurveYaw, FlutterAmp, FlutterRoll)
	Applychaindynamiccurve(OutSkel, RightIds, 1.0, Player.TailsBallPhase + PI, CurvePitch, CurveYaw, FlutterAmp, FlutterRoll)

static func Applychaindynamiccurve(OutSkel: Skeleton3D, BoneIds: Array, SideSign: float, Phase: float, CurvePitch: float, CurveYaw: float, FlutterAmp: float, FlutterRoll: float) -> void:
	var SkelBasisInv: Basis = OutSkel.transform.basis.inverse()
	var SkelRightAxis: Vector3 = SkelBasisInv * Vector3.RIGHT
	var SkelUpAxis: Vector3 = SkelBasisInv * Vector3.UP
	var SkelBackAxis: Vector3 = SkelBasisInv * Vector3.BACK
	var Count: int = BoneIds.size()
	for I in range(Count):
		var BIdx: int = int(BoneIds[I])
		if BIdx < 0:
			continue
		var Frac: float = float(I + 1) / float(maxi(Count, 1))
		var Wave: float = sin(Phase - float(I) * 0.55)
		var CoWave: float = cos(Phase - float(I) * 0.55)
		var SegPitch: float = CurvePitch * Frac + Wave * FlutterAmp * Frac
		var SegYaw: float = CurveYaw * Frac + CoWave * FlutterAmp * 0.65 * SideSign * Frac
		var SegRoll: float = Wave * FlutterRoll * SideSign * Frac

		var BParent: int = OutSkel.get_bone_parent(BIdx)
		var ParentBasisInv: Basis = OutSkel.get_bone_global_pose(BParent).basis.inverse() if BParent >= 0 else Basis.IDENTITY
		var LocalPitchAxis: Vector3 = (ParentBasisInv * SkelRightAxis).normalized()
		var LocalYawAxis: Vector3 = (ParentBasisInv * SkelUpAxis).normalized()
		var LocalRollAxis: Vector3 = (ParentBasisInv * SkelBackAxis).normalized()

		var AnimQuat: Quaternion = OutSkel.get_bone_pose_rotation(BIdx)
		var DeltaQ: Quaternion = (Quaternion(LocalYawAxis, SegYaw) * Quaternion(LocalPitchAxis, -SegPitch) * Quaternion(LocalRollAxis, SegRoll)).normalized()
		OutSkel.set_bone_pose_rotation(BIdx, (DeltaQ * AnimQuat).normalized())
