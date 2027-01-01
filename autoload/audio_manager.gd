extends Node

const SAMPLE_RATE := 22050.0
const POOL_SIZE := 4

var _players: Array[AudioStreamPlayer] = []
var _playbacks: Array[AudioStreamGeneratorPlayback] = []
var _next_voice: int = 0

func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_ensure_audio_buses()
	for i in range(POOL_SIZE):
		var player := AudioStreamPlayer.new()
		var gen := AudioStreamGenerator.new()
		gen.mix_rate = SAMPLE_RATE
		gen.buffer_length = 0.25
		player.stream = gen
		player.volume_db = -8.0
		player.bus = &"SFX"
		add_child(player)
		player.play()
		var pb := player.get_stream_playback() as AudioStreamGeneratorPlayback
		_players.append(player)
		_playbacks.append(pb)

func _ensure_audio_buses() -> void:
	for bus_name in [&"SFX", &"UI"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, &"Master")

func _acquire_playback(bus_name: StringName = &"SFX") -> AudioStreamGeneratorPlayback:
	if _playbacks.is_empty():
		return null
	var idx := _next_voice % _playbacks.size()
	_next_voice += 1
	_players[idx].bus = bus_name
	return _playbacks[idx]

func play_tone(freq_start: float, freq_end: float, duration: float, amp: float = 0.35, noise_mix: float = 0.0, bus_name: StringName = &"SFX") -> void:
	var pb := _acquire_playback(bus_name)
	if pb == null:
		return
	var frames := mini(int(SAMPLE_RATE * duration), pb.get_frames_available())
	if frames <= 0:
		return
	var phase := 0.0
	for i in range(frames):
		var t := float(i) / float(frames)
		var freq := lerpf(freq_start, freq_end, t)
		var env := (1.0 - t) * amp
		phase += TAU * freq / SAMPLE_RATE
		var osc := sin(phase)
		var sample := osc * (1.0 - noise_mix) + randf_range(-1.0, 1.0) * noise_mix
		var val := clampf(sample * env, -1.0, 1.0)
		pb.push_frame(Vector2(val, val))

## Mixes multiple simultaneous synth layers into a single buffer so impacts and fanfares layer cleanly.
func play_layered(layers: Array[Dictionary], bus_name: StringName = &"SFX") -> void:
	var pb := _acquire_playback(bus_name)
	if pb == null or layers.is_empty():
		return
	var max_dur := 0.0
	for layer in layers:
		max_dur = maxf(max_dur, float(layer.get("duration", 0.1)))
	var total_frames := mini(int(SAMPLE_RATE * max_dur), pb.get_frames_available())
	if total_frames <= 0:
		return
	var phases: Array[float] = []
	phases.resize(layers.size())
	phases.fill(0.0)
	for i in range(total_frames):
		var sum := 0.0
		for li in range(layers.size()):
			var layer := layers[li]
			var dur := float(layer.get("duration", 0.1))
			var layer_frames := int(SAMPLE_RATE * dur)
			if i >= layer_frames or layer_frames <= 0:
				continue
			var t := float(i) / float(layer_frames)
			var f0 := float(layer.get("f0", 220.0))
			var f1 := float(layer.get("f1", f0))
			var amp := float(layer.get("amp", 0.3))
			var noise_mix := float(layer.get("noise", 0.0))
			var freq := lerpf(f0, f1, t)
			var env := (1.0 - t) * amp
			phases[li] += TAU * freq / SAMPLE_RATE
			var osc := sin(phases[li])
			var sample := osc * (1.0 - noise_mix) + randf_range(-1.0, 1.0) * noise_mix
			sum += sample * env
		var val := clampf(sum, -1.0, 1.0)
		pb.push_frame(Vector2(val, val))

func play_ui_move() -> void:
	var p := randf_range(0.96, 1.04)
	play_tone(520.0 * p, 640.0 * p, 0.05, 0.20, 0.0, &"UI")

func play_ui_confirm() -> void:
	play_tone(660.0, 990.0, 0.09, 0.28, 0.0, &"UI")

func play_whistle() -> void:
	play_tone(2400.0, 2600.0, 0.16, 0.25, 0.12, &"SFX")

func play_pass() -> void:
	var p := randf_range(0.94, 1.06)
	play_tone(320.0 * p, 880.0 * p, 0.12, 0.25, 0.20, &"SFX")

func play_tackle() -> void:
	play_tackle_crunch()

func play_tackle_crunch() -> void:
	var p := randf_range(0.92, 1.08)
	play_layered([
		{"f0": 140.0 * p, "f1": 38.0, "duration": 0.22, "amp": 0.52, "noise": 0.50},
		{"f0": 620.0 * p, "f1": 180.0, "duration": 0.08, "amp": 0.30, "noise": 0.85},
	], &"SFX")

func play_heavy_hit() -> void:
	var p := randf_range(0.90, 1.06)
	play_layered([
		{"f0": 95.0 * p, "f1": 28.0, "duration": 0.28, "amp": 0.62, "noise": 0.35},
		{"f0": 240.0 * p, "f1": 55.0, "duration": 0.18, "amp": 0.45, "noise": 0.65},
		{"f0": 920.0 * p, "f1": 210.0, "duration": 0.09, "amp": 0.38, "noise": 0.90},
	], &"SFX")

func play_crowd_roar() -> void:
	play_layered([
		{"f0": 150.0, "f1": 245.0, "duration": 0.46, "amp": 0.32, "noise": 0.94},
		{"f0": 290.0, "f1": 380.0, "duration": 0.38, "amp": 0.18, "noise": 0.85},
	], &"SFX")

func play_fumble_stinger() -> void:
	play_layered([
		{"f0": 520.0, "f1": 220.0, "duration": 0.24, "amp": 0.34, "noise": 0.25},
		{"f0": 390.0, "f1": 165.0, "duration": 0.24, "amp": 0.22, "noise": 0.10},
	], &"SFX")

func play_turnover_stinger() -> void:
	play_layered([
		{"f0": 620.0, "f1": 310.0, "duration": 0.30, "amp": 0.38, "noise": 0.20},
		{"f0": 465.0, "f1": 232.0, "duration": 0.30, "amp": 0.28, "noise": 0.12},
		{"f0": 185.0, "f1": 92.0, "duration": 0.32, "amp": 0.35, "noise": 0.45},
	], &"SFX")

func play_on_fire() -> void:
	play_tone(330.0, 990.0, 0.26, 0.34, 0.12, &"SFX")

func play_swat() -> void:
	var p := randf_range(0.93, 1.07)
	play_tone(480.0 * p, 260.0 * p, 0.09, 0.28, 0.70, &"SFX")

func play_touchdown() -> void:
	play_layered([
		{"f0": 440.0, "f1": 880.0, "duration": 0.28, "amp": 0.34, "noise": 0.05},
		{"f0": 160.0, "f1": 240.0, "duration": 0.42, "amp": 0.30, "noise": 0.92},
	], &"SFX")
