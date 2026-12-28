extends CanvasLayer
class_name Resultsscreen

const RANK_TEXTURES := {
	"S": preload("res://assets/textures/HUD/results/Ranks.png"),
	"A": preload("res://assets/textures/HUD/results/Ranka.png"),
	"B": preload("res://assets/textures/HUD/results/Rankb.png"),
	"C": preload("res://assets/textures/HUD/results/Rankc.png"),
	"D": preload("res://assets/textures/HUD/results/Rankd.png"),
	"E": preload("res://assets/textures/HUD/results/Ranke.png"),
}

@onready var HeaderBar: Control = $Root/HeaderBar
@onready var HeaderFlare: TextureRect = $Root/HeaderBar/HeaderFlare
@onready var TimeRow: Control = $Root/Stats/Rows/TimeRow
@onready var TimeBonusRow: Control = $Root/Stats/Rows/TimeBonusRow
@onready var RingsRow: Control = $Root/Stats/Rows/RingsRow
@onready var RingBonusRow: Control = $Root/Stats/Rows/RingBonusRow
@onready var ScoreRow: Control = $Root/Stats/Rows/ScoreRow
@onready var TotalBar: Control = $Root/TotalBar
@onready var TimeVal: Label = $Root/Stats/Rows/TimeRow/Value
@onready var TimeBonusVal: Label = $Root/Stats/Rows/TimeBonusRow/Value
@onready var RingsVal: Label = $Root/Stats/Rows/RingsRow/Value
@onready var RingBonusVal: Label = $Root/Stats/Rows/RingBonusRow/Value
@onready var ScoreVal: Label = $Root/Stats/Rows/ScoreRow/Value
@onready var TotalVal: Label = $Root/TotalBar/Value
@onready var RankLabel: TextureRect = $Root/RankHolder/RankLabel
@onready var RankBadge: TextureRect = $Root/RankHolder/RankBadge
@onready var RankFlare: TextureRect = $Root/RankHolder/RankFlare
@onready var ButtonsBox: HBoxContainer = $Root/Buttons
@onready var RetryBtn: Button = $Root/Buttons/RetryBtn
@onready var MenuBtn: Button = $Root/Buttons/MenuBtn

var AnimTime: float = 0.0
var TargetTime: float = 0.0
var TargetTimeBonus: int = 0
var TargetRings: int = 0
var TargetRingBonus: int = 0
var TargetScore: int = 0
var TargetTotal: int = 0
var CurrentRank: String = "E"
var Active: bool = false

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	if RetryBtn != null:
		RetryBtn.pressed.connect(Retry)
	if MenuBtn != null:
		MenuBtn.pressed.connect(Menu)
	visible = false

func Show(StageTime: float, StageRings: int, StageScore: int, TimeBonus: int, RingBonus: int, TotalScore: int, RankLetter: String, _Player = null) -> void:
	visible = true
	Active = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	TargetTime = maxf(StageTime, 0.0)
	TargetRings = maxi(StageRings, 0)
	TargetScore = maxi(StageScore, 0)
	TargetTimeBonus = maxi(TimeBonus, 0)
	TargetRingBonus = maxi(RingBonus, 0)
	TargetTotal = maxi(TotalScore, 0)
	CurrentRank = RankLetter if RANK_TEXTURES.has(RankLetter) else "E"

	if HeaderBar != null:
		HeaderBar.modulate.a = 0.0
		HeaderBar.position.x = -560.0
	if HeaderFlare != null:
		HeaderFlare.modulate.a = 0.0
		HeaderFlare.scale = Vector2(0.3, 0.3)
		HeaderFlare.pivot_offset = HeaderFlare.size * 0.5

	for Row in [TimeRow, TimeBonusRow, RingsRow, RingBonusRow, ScoreRow]:
		if Row != null:
			Row.modulate.a = 0.0
			Row.position.x += 120.0

	if TotalBar != null:
		TotalBar.modulate.a = 0.0
	if RankLabel != null:
		RankLabel.modulate.a = 0.0
	if RankBadge != null:
		RankBadge.texture = RANK_TEXTURES[CurrentRank]
		RankBadge.modulate.a = 0.0
		RankBadge.scale = Vector2.ONE * 3.0
		RankBadge.pivot_offset = RankBadge.size * 0.5
	if RankFlare != null:
		RankFlare.modulate.a = 0.0
		RankFlare.scale = Vector2(0.2, 0.2)
		RankFlare.pivot_offset = RankFlare.size * 0.5
	if ButtonsBox != null:
		ButtonsBox.modulate.a = 0.0

	TimeVal.text = "00:00:00"
	TimeBonusVal.text = ""
	RingsVal.text = ""
	RingBonusVal.text = ""
	ScoreVal.text = ""
	TotalVal.text = ""

	Playseq()

func Playseq() -> void:
	var Tw := create_tween()

	# 1. RESULTS header slides in top-left with white flare flash (matches 0:03 in video)
	Tw.set_parallel(true)
	if HeaderBar != null:
		Tw.tween_property(HeaderBar, "modulate:a", 1.0, 0.22)
		Tw.tween_property(HeaderBar, "position:x", 28.0, 0.36).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	if HeaderFlare != null:
		Tw.tween_property(HeaderFlare, "modulate:a", 0.95, 0.14).set_delay(0.18)
		Tw.tween_property(HeaderFlare, "scale", Vector2(2.1, 1.4), 0.32).set_delay(0.18)
		Tw.tween_property(HeaderFlare, "modulate:a", 0.0, 0.28).set_delay(0.32)

	# 2. Blue stat bars appear staggered (TIME first, then remaining rows slide in)
	var Rows := [TimeRow, TimeBonusRow, RingsRow, RingBonusRow, ScoreRow]
	var Delay: float = 0.18
	for Row in Rows:
		if Row != null:
			var EndX: float = Row.position.x - 120.0
			Tw.tween_property(Row, "modulate:a", 1.0, 0.18).set_delay(Delay)
			Tw.tween_property(Row, "position:x", EndX, 0.28).set_delay(Delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		Delay += 0.11

	# 3. Populate TIME immediately, then count up all values and expand TOTAL bar
	Tw.set_parallel(false)
	Tw.tween_callback(func():
		if TimeVal != null:
			TimeVal.text = Formattime(TargetTime)
	)
	Tw.tween_property(TotalBar, "modulate:a", 1.0, 0.24)
	Tw.tween_method(Updatetally, 0.0, 1.0, 0.72).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# 4. Lower-left RANK S/A/B/C/D/E slams in next to Sonic with flare sweep
	Tw.set_parallel(true)
	if RankLabel != null:
		Tw.tween_property(RankLabel, "modulate:a", 1.0, 0.18)
	if RankBadge != null:
		Tw.tween_property(RankBadge, "modulate:a", 1.0, 0.12)
		Tw.tween_property(RankBadge, "scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if RankFlare != null:
		Tw.tween_property(RankFlare, "modulate:a", 0.95, 0.12)
		Tw.tween_property(RankFlare, "scale", Vector2(2.4, 2.2), 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		Tw.tween_property(RankFlare, "modulate:a", 0.0, 0.42).set_delay(0.16)

	# 5. Reveal Retry / Menu buttons
	Tw.set_parallel(false)
	if ButtonsBox != null:
		Tw.tween_property(ButtonsBox, "modulate:a", 1.0, 0.25)

func Formattime(Sec: float) -> String:
	var TotalCenti := floori(Sec * 100.0)
	var Millis := TotalCenti % 100
	var Secs := int(float(TotalCenti) / 100.0) % 60
	var Mins := int(float(TotalCenti) / 6000.0)
	return "%02d:%02d:%02d" % [Mins, Secs, Millis]

func Updatetally(T: float) -> void:
	if TimeVal != null:
		TimeVal.text = Formattime(TargetTime)
	if TimeBonusVal != null:
		TimeBonusVal.text = str(int(round(TargetTimeBonus * T)))
	if RingsVal != null:
		RingsVal.text = "%03d" % int(round(TargetRings * T))
	if RingBonusVal != null:
		RingBonusVal.text = str(int(round(TargetRingBonus * T)))
	if ScoreVal != null:
		ScoreVal.text = "%08d" % int(round(TargetScore * T))
	if TotalVal != null:
		TotalVal.text = "%08d" % int(round(TargetTotal * T))

func _process(Delta: float) -> void:
	if not Active:
		return
	AnimTime += Delta
	if RankBadge != null and RankBadge.modulate.a >= 0.99:
		var Pulse := 1.0 + sin(AnimTime * 4.5) * 0.032
		RankBadge.scale = Vector2.ONE * Pulse

func _unhandled_input(Event: InputEvent) -> void:
	if not Active:
		return
	if Event is InputEventKey and Event.pressed and not Event.echo:
		if Event.keycode == KEY_R or Event.keycode == KEY_ENTER or Event.keycode == KEY_SPACE:
			Retry()
		elif Event.keycode == KEY_ESCAPE:
			Menu()

func Retry() -> void:
	Active = false
	Engine.time_scale = 1.0
	var Gm := get_node_or_null("/root/GameManager")
	if Gm != null and Gm.has_method("Clearcheckpoint"):
		Gm.Clearcheckpoint()
	if is_inside_tree():
		get_tree().reload_current_scene()

func Menu() -> void:
	Active = false
	Engine.time_scale = 1.0
	var Gm := get_node_or_null("/root/GameManager")
	if Gm != null and Gm.has_method("Clearcheckpoint"):
		Gm.Clearcheckpoint()
	if is_inside_tree():
		get_tree().change_scene_to_file("res://scenes/title/Main.tscn")
