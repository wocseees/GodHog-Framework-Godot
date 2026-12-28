extends Control

@export var TargetScenePath: String = "res://scenes/levels/Level.tscn"

@onready var AppProgressBar: ProgressBar = find_child("ProgressBar", true, false)
@onready var TipLabel: Label = find_child("TipLabel", true, false)
@onready var StatusLabel: Label = find_child("StatusLabel", true, false)
@onready var RingIcon: Control = find_child("RingIcon", true, false)
@onready var CenterBox: Control = find_child("CenterContainer", true, false)
@onready var FadeRect: ColorRect = find_child("FadeRect", true, false)

var ProgressArray: Array = []
var LoadComplete: bool = false
var TipTimer: float = 0.0
var TipIndex: int = 0
var MinLoadTime: float = 0.6
var ElapsedTime: float = 0.0

const Tips := [
	"Press SPACE when the target reticle appears to perform a Homing Attack.",
	"Hold Boost to run across water, fill your speed, and clear wide gaps.",
	"Collect 50 Rings as Sonic, Tails, or Knuckles to trigger a Super transformation.",
	"Super Tails gets infinite flight with boost and a Ring magnet.",
	"Super Knuckles can boost while gliding and trigger a shockwave on hard landings.",
	"Jump onto grind rails to ride sparks — hitting a wall bounces you back the other way.",
	"Hold CTRL while moving at high speed to drift around tight corners.",
	"Clear the Goal Ring quickly with high Score and Rings to earn an S Rank."
]

func _ready() -> void:
	TipIndex = randi() % Tips.size()
	if TipLabel:
		TipLabel.text = Tips[TipIndex]
		TipLabel.modulate.a = 0.0
	if CenterBox:
		CenterBox.modulate.a = 0.0
	if FadeRect:
		FadeRect.visible = true
		FadeRect.modulate.a = 1.0

	if DisplayServer.get_name() != "headless":
		ResourceLoader.load_threaded_request(TargetScenePath)
	Playintro()

func Playintro() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var Tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if FadeRect:
		Tw.tween_property(FadeRect, "modulate:a", 0.0, 0.4)
	if CenterBox:
		Tw.tween_property(CenterBox, "modulate:a", 1.0, 0.45).set_delay(0.08)
	if TipLabel:
		Tw.tween_property(TipLabel, "modulate:a", 1.0, 0.5).set_delay(0.15)
	if RingIcon:
		RingIcon.pivot_offset = RingIcon.size * 0.5

func _process(Delta: float) -> void:
	ElapsedTime += Delta
	TipTimer += Delta
	if TipTimer >= 3.5 and TipLabel:
		TipTimer = 0.0
		TipIndex = (TipIndex + 1) % Tips.size()
		var LocalTween = create_tween()
		LocalTween.tween_property(TipLabel, "modulate:a", 0.0, 0.25)
		LocalTween.tween_callback(func(): TipLabel.text = Tips[TipIndex])
		LocalTween.tween_property(TipLabel, "modulate:a", 1.0, 0.25)

	if LoadComplete or DisplayServer.get_name() == "headless":
		return

	var Status = ResourceLoader.load_threaded_get_status(TargetScenePath, ProgressArray)
	if Status == ResourceLoader.THREAD_LOAD_FAILED or Status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		LoadComplete = true
		Finishloading()
		return
	var Progress = 0.0
	if ProgressArray.size() > 0:
		Progress = ProgressArray[0] * 100.0

	var ArtificialProgress = clampf((ElapsedTime / MinLoadTime) * 100.0, 0.0, 100.0)
	var TargetProgress = minf(Progress, ArtificialProgress) if Progress > 0.0 else ArtificialProgress

	if Status == ResourceLoader.THREAD_LOAD_LOADED:
		TargetProgress = ArtificialProgress

	if AppProgressBar:
		AppProgressBar.value = lerpf(AppProgressBar.value, TargetProgress, 1.0 - exp(-Delta * 10.0))

	var BarFull = not AppProgressBar or AppProgressBar.value > 99.0
	if Status == ResourceLoader.THREAD_LOAD_LOADED and ElapsedTime >= MinLoadTime and BarFull:
		LoadComplete = true
		if AppProgressBar:
			AppProgressBar.value = 100.0
		Finishloading()

func Finishloading() -> void:
	var LocalTween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	if FadeRect:
		FadeRect.visible = true
		LocalTween.tween_property(FadeRect, "modulate:a", 1.0, 0.35)
	LocalTween.tween_callback(func():
		var LocalPackedScene = ResourceLoader.load_threaded_get(TargetScenePath)
		if LocalPackedScene:
			get_tree().change_scene_to_packed(LocalPackedScene)
		else:
			get_tree().change_scene_to_file(TargetScenePath)
	)

func _exit_tree() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var Status := ResourceLoader.load_threaded_get_status(TargetScenePath)
	if Status == ResourceLoader.THREAD_LOAD_LOADED:
		ResourceLoader.load_threaded_get(TargetScenePath)
