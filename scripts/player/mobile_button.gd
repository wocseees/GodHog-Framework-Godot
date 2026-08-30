extends Button
@export var action: String = "jump"
var player = null

# ready
func _ready():
	gui_input.connect(_on_gui_input)
	_find_player()

	var font_path = "res://assets/textures/HUD/Fonts/Vipnagorgialla Rg It.otf"
	if ResourceLoader.exists(font_path):
		var font = load(font_path)
		add_theme_font_override("font", font)
		add_theme_font_size_override("font_size", 28)

# find player
func _find_player():
	var p = get_parent()
	while p != null and not p.is_in_group("Player"):
		p = p.get_parent()
	player = p

# process
func _process(_delta):
	if action == "roll" and is_instance_valid(player):
		if player.get("roll_action") != null:
			var act_name = str(player.roll_action).to_upper()
			if text != act_name:
				text = act_name
	elif action == "jump" and is_instance_valid(player):
		if player.get("jump_action") != null:
			var act_name = str(player.jump_action).to_upper()
			if act_name == "HOMINGATTACK":
				act_name = "HOMING"
			if text != act_name:
				text = act_name

# on gui input
func _on_gui_input(event):
	if event is InputEventMouseButton:
		if event.pressed:
			Input.action_press(action)
		else:
			Input.action_release(action)
	elif event is InputEventScreenTouch:
		if event.pressed:
			Input.action_press(action)
		else:
			Input.action_release(action)
