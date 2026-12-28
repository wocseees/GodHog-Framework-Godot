var Main: AudioStreamPlayer
var MainPrev: AudioStreamPlayer
var Overlay: AudioStreamPlayer
var PlayerA: AudioStreamPlayer
var PlayerB: AudioStreamPlayer
var MainId: String = "0"
var MainVolume: float = -1.0
var OverlayId: String = ""
var FadingOut: bool = false
var PauseDucked: bool = false
var OverlayFadingOut: bool = false
var TargetMainDb: float = 0.0
var TargetOverlayDb: float = -40.0
var MainTween: Tween = null
var PrevTween: Tween = null
var OverlayTween: Tween = null

static var StreamCache: Dictionary = {
	"Invincibility": preload("res://assets/audio/music/Invincibility.wav"),
	"SpeedShoes": preload("res://assets/audio/music/Speedshoes.wav"),
	"Grind": preload("res://assets/audio/sound/objects/rail/Grind.wav")
}

func _init(Parent: Node) -> void:
	PlayerA = AudioStreamPlayer.new()
	PlayerA.name = "Music"
	PlayerA.process_mode = Node.PROCESS_MODE_ALWAYS
	PlayerA.finished.connect(Onplayerafinished)
	Parent.add_child(PlayerA)

	PlayerB = AudioStreamPlayer.new()
	PlayerB.name = "MusicCrossfade"
	PlayerB.process_mode = Node.PROCESS_MODE_ALWAYS
	PlayerB.finished.connect(Onplayerbfinished)
	Parent.add_child(PlayerB)

	Main = PlayerA
	MainPrev = PlayerB

	Overlay = AudioStreamPlayer.new()
	Overlay.name = "OverlayMusic"
	Overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	Overlay.finished.connect(Onoverlayfinished)
	Parent.add_child(Overlay)

func Killtween(Tw: Tween) -> void:
	if Tw != null and Tw.is_valid():
		Tw.kill()

func Destroy() -> void:
	Killtween(MainTween)
	MainTween = null
	Killtween(PrevTween)
	PrevTween = null
	Killtween(OverlayTween)
	OverlayTween = null
	if PlayerA != null:
		if PlayerA.finished.is_connected(Onplayerafinished):
			PlayerA.finished.disconnect(Onplayerafinished)
		PlayerA.queue_free()
		PlayerA = null
	if PlayerB != null:
		if PlayerB.finished.is_connected(Onplayerbfinished):
			PlayerB.finished.disconnect(Onplayerbfinished)
		PlayerB.queue_free()
		PlayerB = null
	Main = null
	MainPrev = null
	if Overlay != null:
		if Overlay.finished.is_connected(Onoverlayfinished):
			Overlay.finished.disconnect(Onoverlayfinished)
		Overlay.queue_free()
		Overlay = null

func Onplayerafinished() -> void:
	if PlayerA == Main:
		Loopmainifactive()

func Onplayerbfinished() -> void:
	if PlayerB == Main:
		Loopmainifactive()

func Loopmainifactive() -> void:
	if not FadingOut and not PauseDucked and Main != null and Main.stream != null and MainId != "" and MainId != "0":
		Main.play()

func Onoverlayfinished() -> void:
	if not FadingOut and not PauseDucked and not OverlayFadingOut and Overlay != null and Overlay.stream != null and OverlayId == "Grind":
		Overlay.play()

func Setbus(TargetBus: StringName, OverlayBus: StringName = &"") -> void:
	var ResolvedOverlayBus: StringName = OverlayBus if OverlayBus != &"" else TargetBus
	for Pl in [Main, MainPrev]:
		if Pl != null and Pl.bus != TargetBus:
			Pl.bus = TargetBus
	if Overlay != null and Overlay.bus != ResolvedOverlayBus:
		Overlay.bus = ResolvedOverlayBus

func Getstream(Id: String) -> AudioStream:
	if StreamCache.has(Id):
		return StreamCache[Id]
	var Path: String = Findpath(Id)
	if Path != "" and ResourceLoader.exists(Path):
		var Stream = load(Path)
		if Stream is AudioStreamMP3:
			Stream.loop = true
		StreamCache[Id] = Stream
		return Stream
	StreamCache[Id] = null
	return null

func Setpaused(Paused: bool) -> void:
	if FadingOut:
		return
	PauseDucked = Paused
	if Paused:
		Killtween(MainTween)
		Killtween(PrevTween)
		Killtween(OverlayTween)
		if MainPrev != null and MainPrev.playing:
			if MainPrev.is_inside_tree():
				var PrevNode := MainPrev
				PrevTween = PrevNode.create_tween()
				PrevTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
				PrevTween.tween_property(PrevNode, "volume_db", -42.0, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
				PrevTween.tween_callback(func():
					if is_instance_valid(PrevNode):
						PrevNode.stop()
				)
			else:
				MainPrev.stop()
		if Main != null and Main.playing:
			if Main.is_inside_tree():
				MainTween = Main.create_tween()
				MainTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
				MainTween.tween_property(Main, "volume_db", -40.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
				MainTween.tween_callback(func():
					if PauseDucked and is_instance_valid(Main):
						Main.stream_paused = true
				)
			else:
				Main.stream_paused = true
		if Overlay != null and Overlay.playing:
			if Overlay.is_inside_tree():
				OverlayTween = Overlay.create_tween()
				OverlayTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
				OverlayTween.tween_property(Overlay, "volume_db", -42.0, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
				OverlayTween.tween_callback(func():
					if PauseDucked and is_instance_valid(Overlay):
						Overlay.stream_paused = true
				)
			else:
				Overlay.stream_paused = true
	else:
		Killtween(MainTween)
		Killtween(OverlayTween)
		if Main != null and Main.stream != null and MainId != "" and MainId != "0":
			Main.stream_paused = false
			if not Main.playing:
				Main.volume_db = -40.0
				Main.play()
			if Main.is_inside_tree():
				MainTween = Main.create_tween()
				MainTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
				MainTween.tween_property(Main, "volume_db", TargetMainDb, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			else:
				Main.volume_db = TargetMainDb
		if Overlay != null and Overlay.stream != null and OverlayId != "" and not OverlayFadingOut:
			Overlay.stream_paused = false
			if not Overlay.playing:
				Overlay.volume_db = -42.0
				Overlay.play()
			if Overlay.is_inside_tree():
				OverlayTween = Overlay.create_tween()
				OverlayTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
				OverlayTween.tween_property(Overlay, "volume_db", TargetOverlayDb, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			else:
				Overlay.volume_db = TargetOverlayDb

func Fadeout(Duration: float = 0.5) -> void:
	if FadingOut:
		return
	FadingOut = true
	Killtween(MainTween)
	Killtween(PrevTween)
	Killtween(OverlayTween)
	if Overlay != null and Overlay.playing:
		if Overlay.is_inside_tree():
			var Ov := Overlay
			OverlayTween = Ov.create_tween()
			OverlayTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			OverlayTween.tween_property(Ov, "volume_db", -42.0, minf(Duration, 0.25)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			OverlayTween.tween_callback(func():
				if is_instance_valid(Ov):
					Ov.stop()
			)
		else:
			Overlay.stop()
	if MainPrev != null and MainPrev.playing:
		if MainPrev.is_inside_tree():
			var Mp := MainPrev
			PrevTween = Mp.create_tween()
			PrevTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			PrevTween.tween_property(Mp, "volume_db", -42.0, minf(Duration, 0.25)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			PrevTween.tween_callback(func():
				if is_instance_valid(Mp):
					Mp.stop()
			)
		else:
			MainPrev.stop()
	if Main != null and Main.playing:
		if Main.is_inside_tree():
			var M := Main
			MainTween = M.create_tween()
			MainTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			MainTween.tween_property(M, "volume_db", -42.0, Duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			MainTween.tween_callback(func():
				if is_instance_valid(M):
					M.stop()
			)
		else:
			Main.stop()

func Update(Id: String, Volume: float, Reset: bool) -> void:
	if FadingOut or PauseDucked:
		return
	if Id == "Grind":
		var TargetOvDb: float = linear_to_db(maxf(Volume, 0.0001))
		TargetOverlayDb = TargetOvDb
		if OverlayId != "Grind" or OverlayFadingOut:
			Killtween(OverlayTween)
			OverlayFadingOut = false
			var Stream = Getstream(Id)
			if Stream and Overlay != null:
				if not Overlay.playing:
					Overlay.stream = Stream
					Overlay.volume_db = -32.0
					Overlay.stream_paused = false
					Overlay.play()
				OverlayId = "Grind"
				if Overlay.is_inside_tree():
					OverlayTween = Overlay.create_tween()
					OverlayTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
					OverlayTween.tween_property(Overlay, "volume_db", TargetOvDb, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				else:
					Overlay.volume_db = TargetOvDb
		elif Overlay != null and (OverlayTween == null or not OverlayTween.is_valid()):
			Overlay.volume_db = move_toward(Overlay.volume_db, TargetOvDb, 1.2)
		return

	if OverlayId != "" and Id != "Grind" and not OverlayFadingOut:
		OverlayFadingOut = true
		Killtween(OverlayTween)
		if Overlay != null and Overlay.playing and Overlay.is_inside_tree():
			OverlayTween = Overlay.create_tween()
			OverlayTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			OverlayTween.tween_property(Overlay, "volume_db", -42.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			OverlayTween.tween_callback(func():
				if is_instance_valid(Overlay) and OverlayFadingOut:
					Overlay.stop()
					Overlay.stream = null
					OverlayId = ""
					OverlayFadingOut = false
			)
		else:
			if Overlay != null:
				Overlay.stop()
				Overlay.stream = null
			OverlayId = ""
			OverlayFadingOut = false

	if Id != MainId or Reset:
		var TargetDb: float = linear_to_db(maxf(Volume, 0.0001))
		var IsInitialStart: bool = (MainId == "0" or Main == null or not Main.playing)
		Killtween(MainTween)
		Killtween(PrevTween)
		if not IsInitialStart:
			if MainPrev != null and MainPrev.playing:
				MainPrev.stop()
			var PrevActive := Main
			Main = MainPrev
			MainPrev = PrevActive
			if MainPrev != null and MainPrev.playing:
				if MainPrev.is_inside_tree():
					var FadingNode := MainPrev
					PrevTween = FadingNode.create_tween()
					PrevTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
					PrevTween.tween_property(FadingNode, "volume_db", -42.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
					PrevTween.tween_callback(func():
						if is_instance_valid(FadingNode):
							FadingNode.stop()
					)
				else:
					MainPrev.stop()
		var Stream = Getstream(Id)
		MainId = Id
		MainVolume = Volume
		TargetMainDb = TargetDb
		if Stream and Main != null:
			Main.stream = Stream
			Main.stream_paused = false
			Main.volume_db = -38.0 if IsInitialStart else -36.0
			Main.play()
			if Main.is_inside_tree():
				MainTween = Main.create_tween()
				MainTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
				MainTween.tween_property(Main, "volume_db", TargetMainDb, 1.0 if IsInitialStart else 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			else:
				Main.volume_db = TargetMainDb
	elif Volume != MainVolume:
		MainVolume = Volume
		TargetMainDb = linear_to_db(maxf(Volume, 0.0001))
		if Main != null:
			Killtween(MainTween)
			if Main.is_inside_tree():
				MainTween = Main.create_tween()
				MainTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
				MainTween.tween_property(Main, "volume_db", TargetMainDb, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			else:
				Main.volume_db = TargetMainDb

func Findpath(Id: String) -> String:
	if Id == "Grind":
		var GrindPath: String = "res://assets/audio/sound/objects/rail/Grind.wav"
		if ResourceLoader.exists(GrindPath):
			return GrindPath
	var CleanId: String = Id.strip_edges()
	var LowerId: String = CleanId[0].to_upper() + CleanId.substr(1).to_lower() if CleanId.length() > 0 else ""
	for Candidate in [CleanId, LowerId]:
		if Candidate == "":
			continue
		for Ext in [".ogg", ".mp3", ".wav"]:
			var Path: String = "res://assets/audio/music/" + Candidate + Ext
			if ResourceLoader.exists(Path):
				return Path
	return ""
