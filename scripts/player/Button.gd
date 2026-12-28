extends Button
@export var Action: String = "jump"
var Player = null

func _ready():
	gui_input.connect(Onguiinput)
	Findplayer()

	var FontPath = "res://assets/textures/HUD/Fonts/Vipnagorgiallargit.otf"
	if ResourceLoader.exists(FontPath):
		var LocalFont = load(FontPath)
		add_theme_font_override("font", LocalFont)
		add_theme_font_size_override("font_size", 28)

func Findplayer():
	var P = get_parent()
	while P != null and not P.is_in_group("Player"):
		P = P.get_parent()
	Player = P

func _process(_Delta):
	if Action == "roll" and is_instance_valid(Player):
		if Player.get("RollAction") != null:
			var ActName = str(Player.RollAction).to_upper()
			if text != ActName:
				text = ActName
	elif Action == "jump" and is_instance_valid(Player):
		if Player.get("JumpAction") != null:
			var ActName = str(Player.JumpAction).to_upper()
			if ActName == "HOMINGATTACK":
				ActName = "HOMING"
			if text != ActName:
				text = ActName

func Onguiinput(Event):
	if Event is InputEventMouseButton:
		if Event.pressed:
			Input.action_press(Action)
		else:
			Input.action_release(Action)
	elif Event is InputEventScreenTouch:
		if Event.pressed:
			Input.action_press(Action)
		else:
			Input.action_release(Action)
