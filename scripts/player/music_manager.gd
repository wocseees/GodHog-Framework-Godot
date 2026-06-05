var main: AudioStreamPlayer
var overlay: AudioStreamPlayer
var main_id: String = "0"
var main_volume: float = 0.0
var overlay_id: String = ""

# init
func _init(parent: Node):
	main = AudioStreamPlayer.new()
	main.name = "Music"
	main.finished.connect(_on_main_finished)
	parent.add_child(main)

	overlay = AudioStreamPlayer.new()
	overlay.name = "OverlayMusic"
	overlay.finished.connect(_on_overlay_finished)
	parent.add_child(overlay)

# destroy
func Destroy():
	if main != null:
		main.finished.disconnect(_on_main_finished)
		main.queue_free()
		main = null
	if overlay != null:
		overlay.finished.disconnect(_on_overlay_finished)
		overlay.queue_free()
		overlay = null

# on main finished
func _on_main_finished():
	if main_id == "Invincibility" or main_id == "SpeedShoes":
		main.play()

# on overlay finished
func _on_overlay_finished():
	if overlay_id == "Grind":
		overlay.play()

# update
func Update(id: String, volume: float, reset: bool):
	if id == "Grind":
		if overlay_id != "Grind":
			overlay.stop()
			var path = _find_path(id)
			if path != "":
				var stream = load(path)
				if stream:
					overlay.stream = stream
					overlay_id = "Grind"
					overlay.play()
		overlay.volume_db = linear_to_db(max(volume, 0.0001))
		return

	if overlay_id != "" and id != "Grind":
		overlay.stop()
		overlay.stream = null
		overlay_id = ""

	if id != main_id or reset:
		main.stop()
		var path = _find_path(id)
		if path != "":
			var stream = load(path)
			if stream:
				main.stream = stream
				main_id = id
				main.play()
			else:
				main_id = id
		else:
			main_id = id

	if volume != main_volume:
		main.volume_db = linear_to_db(max(volume, 0.0001))
		main_volume = volume

# find path
func _find_path(id: String) -> String:
	if id == "Grind":
		var grind_path = "res://assets/audio/sound/objects/rail/Grind.wav"
		if ResourceLoader.exists(grind_path):
			return grind_path
	for ext in [".ogg", ".mp3", ".wav"]:
		var path = "res://assets/audio/music/" + id + ext
		if ResourceLoader.exists(path):
			return path
	return ""
