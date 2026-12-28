extends CanvasLayer
class_name Sunflare

@export var SunPath: NodePath = NodePath("../Sky3D/SunLight")
@export var MaxIntensity: float = 0.78
@export var FadeStartDot: float = 0.25

var Rect: ColorRect = null
var Mat: ShaderMaterial = null
var SunNode: DirectionalLight3D = null
var Strength: float = 0.0

func _ready() -> void:
	layer = 5
	SunNode = get_node_or_null(SunPath) as DirectionalLight3D
	Rect = ColorRect.new()
	Rect.name = "FlareRect"
	Rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	Mat = ShaderMaterial.new()
	Mat.shader = preload("res://assets/shaders/Sunflare.gdshader")
	Rect.material = Mat
	add_child(Rect)

func _process(Delta: float) -> void:
	if Mat == null or not is_inside_tree():
		return
	var Cam := get_viewport().get_camera_3d()
	if Cam == null or SunNode == null or not is_instance_valid(SunNode):
		Strength = lerpf(Strength, 0.0, clampf(Delta * 8.0, 0.0, 1.0))
		Mat.set_shader_parameter("sun_strength", Strength)
		return

	# SunLight shines along -Z, so the sun disk is in direction +Z
	var ToSun: Vector3 = SunNode.global_basis.z.normalized()
	var CamFwd: Vector3 = (-Cam.global_basis.z).normalized()
	var Align: float = CamFwd.dot(ToSun)
	var TargetStrength: float = 0.0
	if Align > FadeStartDot:
		var SunPos: Vector3 = Cam.global_position + ToSun * 500.0
		var ScreenPos: Vector2 = Cam.unproject_position(SunPos)
		var VpSize: Vector2 = get_viewport().get_visible_rect().size
		if VpSize.x > 1.0 and VpSize.y > 1.0:
			var Uv := ScreenPos / VpSize
			Mat.set_shader_parameter("sun_uv", Uv)
			Mat.set_shader_parameter("aspect", Vector2(VpSize.x / VpSize.y, 1.0))
			var EdgeFade := clampf(1.25 - maxf(absf(Uv.x - 0.5), absf(Uv.y - 0.5)) * 1.4, 0.0, 1.0)
			TargetStrength = clampf((Align - FadeStartDot) / (1.0 - FadeStartDot), 0.0, 1.0) * EdgeFade * MaxIntensity
	Strength = lerpf(Strength, TargetStrength, clampf(Delta * 10.0, 0.0, 1.0))
	Mat.set_shader_parameter("sun_strength", Strength)
