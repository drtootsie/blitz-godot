extends Node

var _player: AudioStreamPlayer
var _generator: AudioStreamGenerator
var _playback: AudioStreamGeneratorPlayback
var _sample_rate: float = 22050.0

func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_player = AudioStreamPlayer.new()
	_generator = AudioStreamGenerator.new()
	_generator.mix_rate = _sample_rate
	_generator.buffer_length = 0.25
	_player.stream = _generator
	_player.volume_db = -8.0
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback

func play_tone(freq_start: float, freq_end: float, duration: float, amp: float = 0.35, noise_mix: float = 0.0) -> void:
	if _playback == null:
		return
	var frames := int(_sample_rate * duration)
	var avail := _playback.get_frames_available()
	frames = mini(frames, avail)
	if frames <= 0:
		return
	var phase := 0.0
	for i in range(frames):
		var t := float(i) / float(frames)
		var freq := lerpf(freq_start, freq_end, t)
		var env := (1.0 - t) * amp
		phase += TAU * freq / _sample_rate
		var osc := sin(phase)
		var sample := osc * (1.0 - noise_mix) + randf_range(-1.0, 1.0) * noise_mix
		var val := clampf(sample * env, -1.0, 1.0)
		_playback.push_frame(Vector2(val, val))

func play_ui_move() -> void:
	play_tone(520.0, 640.0, 0.05, 0.20)

func play_ui_confirm() -> void:
	play_tone(660.0, 990.0, 0.09, 0.28)

func play_whistle() -> void:
	play_tone(2400.0, 2600.0, 0.16, 0.25, 0.12)

func play_pass() -> void:
	play_tone(320.0, 880.0, 0.12, 0.25, 0.20)

func play_tackle() -> void:
	play_tackle_crunch()

func play_tackle_crunch() -> void:
	if _playback == null:
		return
	# Layered heavy sub-thud + crisp pad crack
	play_tone(140.0, 38.0, 0.22, 0.55, 0.55)
	play_tone(620.0, 180.0, 0.08, 0.30, 0.85)

func play_crowd_roar() -> void:
	if _playback == null:
		return
	play_tone(160.0, 240.0, 0.42, 0.32, 0.92)

func play_fumble_stinger() -> void:
	if _playback == null:
		return
	play_tone(520.0, 220.0, 0.24, 0.38, 0.25)

func play_on_fire() -> void:
	if _playback == null:
		return
	play_tone(330.0, 990.0, 0.26, 0.34, 0.12)

func play_swat() -> void:
	if _playback == null:
		return
	play_tone(480.0, 260.0, 0.09, 0.28, 0.70)

func play_touchdown() -> void:
	play_tone(440.0, 880.0, 0.28, 0.35, 0.05)
	play_crowd_roar()
