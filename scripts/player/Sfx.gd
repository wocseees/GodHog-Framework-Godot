class_name Soundmanager

static var UnderwaterBusReady: bool = false
static var MusicBusReady: bool = false

const FallbackSounds := {}

const FadeInSounds := {
	"Grind": 0.14,
	"SpindashCharged": 0.12,
	"Skid": 0.08,
	"Drift": 0.06,
	"TailsFly": 0.10,
	"SuperFly": 0.08,
	"TailsMachRun": 0.10,
	"KnucklesGlide": 0.08,
	"BoostLoop": 0.08
}

const VoiceCooldownsSec := {
	"Jump": 0.35,
	"Homing": 0.45,
	"Boost": 0.85,
}

static func Loadsounds(Player) -> void:
	Unloadsounds(Player)
	Player.SoundSource = Node3D.new()
	Player.SoundSource.name = "SoundSource"
	Player.add_child(Player.SoundSource)
	Player.Sounds = {}
	Player.SoundVolume = {}
	Player.FootstepSounds = {}
	Player.set_meta("_last_underwater_bus", false)
	Player.set_meta("_music_bus_init", false)

	var SoundStreams: Dictionary = Soundmanifest.Getsounds()
	for SName in SoundStreams:
		var Stream = SoundStreams[SName]
		if Stream:
			var PlayerNode = AudioStreamPlayer.new()
			PlayerNode.name = SName
			PlayerNode.stream = Stream
			PlayerNode.set_meta("_target_db", 0.0)
			Player.SoundSource.add_child(PlayerNode)
			Player.Sounds[SName] = PlayerNode
			Player.SoundVolume[SName] = 1.0

	var FootstepStreams: Dictionary = Soundmanifest.Footsteps()
	for MaterialName in FootstepStreams:
		Player.FootstepSounds[MaterialName] = []
		for Stream in FootstepStreams[MaterialName]:
			if Stream:
				var PlayerNode = AudioStreamPlayer.new()
				PlayerNode.name = MaterialName + "_" + Stream.resource_path.get_file().get_basename()
				PlayerNode.stream = Stream
				Player.SoundSource.add_child(PlayerNode)
				Player.FootstepSounds[MaterialName].append(PlayerNode)

	var VoicePlayer := AudioStreamPlayer.new()
	VoicePlayer.name = "VoicePlayer"
	Player.SoundSource.add_child(VoicePlayer)
	Player.set_meta("_voice_player", VoicePlayer)
	Player.set_meta("_voice_cooldowns", {})
	Player.set_meta("_voice_last", {})

static func Unloadsounds(Player) -> void:
	if Player.Sounds != null:
		for V in Player.Sounds.values():
			if is_instance_valid(V):
				V.queue_free()
		Player.Sounds = {}
	if Player.get("FootstepSounds") != null:
		for Arr in Player.FootstepSounds.values():
			for V in Arr:
				if is_instance_valid(V):
					V.queue_free()
		Player.FootstepSounds = {}
	var SoundSource = Player.SoundSource
	if SoundSource != null and is_instance_valid(SoundSource):
		SoundSource.queue_free()
		Player.SoundSource = null
	Player.set_meta("_music_bus_init", false)
	if MusicBusReady:
		Applyboostmusicmix(0.0)

static func Resolvesoundname(Player, SoundName: String) -> String:
	if Player.Sounds.has(SoundName):
		return SoundName
	if FallbackSounds.has(SoundName):
		var Fallback: String = FallbackSounds[SoundName]
		if Player.Sounds.has(Fallback):
			return Fallback
	return ""

static func Killsoundtween(LocalNode: AudioStreamPlayer) -> void:
	if LocalNode != null and LocalNode.has_meta("_fade_tw"):
		var Tw = LocalNode.get_meta("_fade_tw")
		if Tw is Tween and Tw.is_valid():
			Tw.kill()
		LocalNode.remove_meta("_fade_tw")

static func Sound(Player, Name: String) -> void:
	var Resolved: String = Resolvesoundname(Player, Name)
	if Resolved != "":
		var LocalNode: AudioStreamPlayer = Player.Sounds[Resolved]
		if not is_instance_valid(LocalNode):
			return
		Killsoundtween(LocalNode)
		var TargetDb: float = float(LocalNode.get_meta("_target_db", 0.0))
		if FadeInSounds.has(Resolved) and LocalNode.is_inside_tree():
			LocalNode.volume_db = -30.0
			LocalNode.play()
			var Tw := LocalNode.create_tween()
			Tw.tween_property(LocalNode, "volume_db", TargetDb, float(FadeInSounds[Resolved])).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			LocalNode.set_meta("_fade_tw", Tw)
		else:
			LocalNode.volume_db = TargetDb
			LocalNode.play()
	else:
		push_warning("PlaySound called with unknown sound name '" + Name + "'")

static func Stopsfx(Player, Name: String, FadeDuration: float = 0.18) -> void:
	var Resolved: String = Resolvesoundname(Player, Name)
	if Resolved != "":
		var LocalNode: AudioStreamPlayer = Player.Sounds[Resolved]
		if not is_instance_valid(LocalNode):
			return
		Killsoundtween(LocalNode)
		if LocalNode.playing and FadeDuration > 0.0 and LocalNode.is_inside_tree():
			var Tw := LocalNode.create_tween()
			Tw.tween_property(LocalNode, "volume_db", -42.0, FadeDuration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			Tw.tween_callback(func():
				if is_instance_valid(LocalNode):
					LocalNode.stop()
			)
			LocalNode.set_meta("_fade_tw", Tw)
		else:
			LocalNode.stop()

static func Stopallsounds(Player, KeepNames: Array = []) -> void:
	if Player == null or not is_instance_valid(Player):
		return
	if Player.get("Sounds") != null:
		for Key in Player.Sounds.keys():
			if KeepNames.has(str(Key)):
				continue
			var LocalNode = Player.Sounds[Key]
			if LocalNode != null and is_instance_valid(LocalNode):
				Killsoundtween(LocalNode)
				LocalNode.stop()
				if LocalNode.has_meta("_target_db"):
					LocalNode.volume_db = float(LocalNode.get_meta("_target_db", 0.0))
	if Player.get("FootstepSounds") != null:
		for Arr in Player.FootstepSounds.values():
			for LocalNode in Arr:
				if LocalNode != null and is_instance_valid(LocalNode):
					Killsoundtween(LocalNode)
					LocalNode.stop()
	var Vp: AudioStreamPlayer = Player.get_meta("_voice_player", null) as AudioStreamPlayer
	if Vp != null and is_instance_valid(Vp):
		Vp.stop()
	var SoundSource = Player.get("SoundSource")
	if SoundSource != null and is_instance_valid(SoundSource):
		for Child in SoundSource.get_children():
			if Child is AudioStreamPlayer:
				if KeepNames.has(str(Child.name)):
					continue
				Killsoundtween(Child)
				Child.stop()
				if Child.has_meta("_target_db"):
					Child.volume_db = float(Child.get_meta("_target_db", 0.0))
	if "BoostMusicBlend" in Player:
		Player.BoostMusicBlend = 0.0
	Applyboostmusicmix(0.0)

static func Setsoundvolume(Player, Name: String, Vol: float) -> void:
	var Resolved: String = Resolvesoundname(Player, Name)
	if Resolved != "":
		var LocalNode: AudioStreamPlayer = Player.Sounds[Resolved]
		if not is_instance_valid(LocalNode):
			return
		var BaseVol: float = Player.SoundVolume.get(Resolved, 1.0)
		var TargetDb: float = linear_to_db(maxf(BaseVol * Vol, 0.0001))
		LocalNode.set_meta("_target_db", TargetDb)
		LocalNode.volume_db = TargetDb

static func Setsoundpitch(Player, Name: String, Pitch: float) -> void:
	var Resolved: String = Resolvesoundname(Player, Name)
	if Resolved != "":
		Player.Sounds[Resolved].pitch_scale = Pitch

static func Footstep(Player, LocalMaterial: String) -> void:
	if not Player.FootstepSounds.has(LocalMaterial):
		return
	var Variants = Player.FootstepSounds[LocalMaterial]
	if Variants.is_empty():
		return
	var LocalNode: AudioStreamPlayer = Variants[randi() % Variants.size()]
	LocalNode.volume_db = linear_to_db(0.7)
	LocalNode.pitch_scale = randf_range(0.9, 1.1)
	LocalNode.play()

static func Voice(Player, Category: String, ForceInterrupt: bool = false) -> void:
	if Player == null:
		return
	var Vp: AudioStreamPlayer = Player.get_meta("_voice_player", null) as AudioStreamPlayer
	if Vp == null or not is_instance_valid(Vp):
		return
	if not ForceInterrupt and Vp.playing:
		return

	var CharKey: String = str(Player.CharacterId) if "CharacterId" in Player else "sonic"
	if CharKey == "super_sonic" or CharKey == "":
		CharKey = "sonic"
	var Voices: Dictionary = Soundmanifest.Voices()
	if not Voices.has(CharKey):
		CharKey = "sonic"
	var Bank: Dictionary = Voices.get(CharKey, {})
	if not Bank.has(Category):
		return
	var Streams: Array = Bank[Category]
	if Streams.is_empty():
		return

	var NowSec: float = Time.get_ticks_msec() * 0.001
	var Cd: float = float(VoiceCooldownsSec.get(Category, 0.0))
	var Cds: Dictionary = Player.get_meta("_voice_cooldowns", {})
	if not ForceInterrupt and Cd > 0.0 and Cds.has(Category):
		if NowSec - float(Cds[Category]) < Cd:
			return
	Cds[Category] = NowSec
	Player.set_meta("_voice_cooldowns", Cds)

	var LastMap: Dictionary = Player.get_meta("_voice_last", {})
	var LastIdx: int = int(LastMap.get(Category, -1))
	var ChosenIdx: int = randi() % Streams.size()
	if Streams.size() > 1 and ChosenIdx == LastIdx:
		ChosenIdx = (ChosenIdx + 1 + (randi() % (Streams.size() - 1))) % Streams.size()
	LastMap[Category] = ChosenIdx
	Player.set_meta("_voice_last", LastMap)

	var ChosenStream: AudioStream = Streams[ChosenIdx] as AudioStream
	if ChosenStream == null:
		return
	Vp.stop()
	Vp.stream = ChosenStream
	Vp.volume_db = linear_to_db(0.95)
	Vp.play()

static func Ensureunderwaterbus() -> void:
	if UnderwaterBusReady:
		return
	for I in range(AudioServer.bus_count):
		if AudioServer.get_bus_name(I) == &"Underwater":
			UnderwaterBusReady = true
			return
	var Idx: int = AudioServer.bus_count
	AudioServer.add_bus(Idx)
	AudioServer.set_bus_name(Idx, "Underwater")
	AudioServer.set_bus_send(Idx, "Master")
	AudioServer.set_bus_volume_db(Idx, linear_to_db(0.5))
	var Lpf := AudioEffectLowPassFilter.new()
	Lpf.cutoff_hz = 600.0
	Lpf.resonance = 0.7
	AudioServer.add_bus_effect(Idx, Lpf)
	var Reverb := AudioEffectReverb.new()
	Reverb.room_size = 0.85
	Reverb.damping = 0.7
	Reverb.wet = 0.35
	Reverb.dry = 0.65
	AudioServer.add_bus_effect(Idx, Reverb)
	UnderwaterBusReady = true

static func Ensuremusicbus() -> void:
	if MusicBusReady:
		return
	for I in range(AudioServer.bus_count):
		if AudioServer.get_bus_name(I) == &"Music":
			MusicBusReady = true
			return
	var Idx: int = AudioServer.bus_count
	AudioServer.add_bus(Idx)
	AudioServer.set_bus_name(Idx, "Music")
	AudioServer.set_bus_send(Idx, "Master")
	AudioServer.set_bus_volume_db(Idx, -1.8)
	var Eq := AudioEffectEQ6.new()
	for BandIdx in range(6):
		Eq.set_band_gain_db(BandIdx, 0.0)
	AudioServer.add_bus_effect(Idx, Eq)
	var Stereo := AudioEffectStereoEnhance.new()
	Stereo.pan_pullout = 1.0
	Stereo.surround = 0.0
	AudioServer.add_bus_effect(Idx, Stereo)
	var Lim := AudioEffectLimiter.new()
	Lim.ceiling_db = -0.8
	Lim.threshold_db = -1.5
	Lim.soft_clip_db = 2.0
	AudioServer.add_bus_effect(Idx, Lim)
	MusicBusReady = true

static func Applyboostmusicmix(Mix: float, PeakGainDb: float = 0.0) -> void:
	Ensuremusicbus()
	var BusIdx: int = AudioServer.get_bus_index(&"Music")
	if BusIdx < 0:
		return
	var M: float = clampf(Mix, 0.0, 1.0)
	AudioServer.set_bus_volume_db(BusIdx, lerpf(-1.8, clampf(PeakGainDb, -1.8, 0.5), M))
	var FxCount: int = AudioServer.get_bus_effect_count(BusIdx)
	if FxCount > 0:
		var Eq := AudioServer.get_bus_effect(BusIdx, 0) as AudioEffectEQ6
		if Eq != null:
			Eq.set_band_gain_db(0, 1.2 * M)
			Eq.set_band_gain_db(1, 1.4 * M)
			Eq.set_band_gain_db(2, -0.4 * M)
			Eq.set_band_gain_db(3, 0.2 * M)
			Eq.set_band_gain_db(4, 0.0 * M)
			Eq.set_band_gain_db(5, -0.8 * M)
	if FxCount > 1:
		var Stereo := AudioServer.get_bus_effect(BusIdx, 1) as AudioEffectStereoEnhance
		if Stereo != null:
			Stereo.pan_pullout = lerpf(1.0, 1.10, M)
			Stereo.surround = lerpf(0.0, 0.05, M)

static func Updateboostaudio(Player, Dt: float) -> void:
	Ensuremusicbus()
	var WantBoost: bool = Player.IsBoosting and (not bool(Player.Flag.get("underwater", false))) and (not Player.DeathFreeze) and Player.State != Constants.State.Dead
	var TargetMix: float = 1.0 if WantBoost else 0.0
	var Rate: float = 12.0 if WantBoost else 4.5
	Player.BoostMusicBlend = lerpf(Player.BoostMusicBlend, TargetMix, 1.0 - exp(-Rate * Dt))
	if Player.BoostMusicBlend < 0.002 and not WantBoost:
		Player.BoostMusicBlend = 0.0
	Applyboostmusicmix(Player.BoostMusicBlend, Player.BoostMusicGainDb)

static func Updatesource(Player) -> void:
	var IsUnderwater: bool = Player.Flag.get("underwater", false)
	var PrevUnderwater: bool = Player.get_meta("_last_underwater_bus", false)
	var MusicInit: bool = Player.get_meta("_music_bus_init", false)
	if IsUnderwater == PrevUnderwater and MusicInit:
		return
	Player.set_meta("_last_underwater_bus", IsUnderwater)
	Player.set_meta("_music_bus_init", true)
	Ensureunderwaterbus()
	Ensuremusicbus()
	var SfxBus: StringName = &"Underwater" if IsUnderwater else &"Master"
	var MusicMainBus: StringName = &"Underwater" if IsUnderwater else &"Music"
	var SoundSource = Player.SoundSource
	if SoundSource != null and is_instance_valid(SoundSource):
		for Child in SoundSource.get_children():
			if Child is AudioStreamPlayer and Child.bus != SfxBus:
				Child.bus = SfxBus
	if Player.MusicManager != null and Player.MusicManager.has_method("Setbus"):
		Player.MusicManager.Setbus(MusicMainBus, SfxBus)
	elif Player.MusicManager != null and Player.MusicManager.Main != null:
		if Player.MusicManager.Main.bus != MusicMainBus:
			Player.MusicManager.Main.bus = MusicMainBus
		if Player.MusicManager.Overlay != null and Player.MusicManager.Overlay.bus != SfxBus:
			Player.MusicManager.Overlay.bus = SfxBus
