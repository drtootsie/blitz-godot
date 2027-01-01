extends Node

const SAMPLE_RATE := 22050.0
const POOL_SIZE := 4
const ANNOUNCER_COOLDOWN_SEC := 0.55
const ANNOUNCER_MAX_QUEUE := 4

signal announcer_callout(line: String)

const ANNOUNCER_STINGERS: Dictionary = {
	"HE'S ON FIRE!": [
		{"f0": 440.0, "f1": 880.0, "duration": 0.22, "amp": 0.34, "noise": 0.08},
		{"f0": 554.37, "f1": 1108.73, "duration": 0.22, "amp": 0.26, "noise": 0.06},
		{"f0": 659.25, "f1": 1318.51, "duration": 0.24, "amp": 0.22, "noise": 0.05},
	],
	"BOOM!": [
		{"f0": 180.0, "f1": 52.0, "duration": 0.24, "amp": 0.48, "noise": 0.42},
		{"f0": 360.0, "f1": 120.0, "duration": 0.16, "amp": 0.30, "noise": 0.55},
	],
	"INTERCEPTED!": [
		{"f0": 740.0, "f1": 370.0, "duration": 0.24, "amp": 0.36, "noise": 0.16},
		{"f0": 554.37, "f1": 277.18, "duration": 0.24, "amp": 0.28, "noise": 0.12},
	],
	"FOURTH DOWN!": [
		{"f0": 293.66, "f1": 293.66, "duration": 0.22, "amp": 0.34, "noise": 0.08},
		{"f0": 440.0, "f1": 432.0, "duration": 0.24, "amp": 0.26, "noise": 0.06},
	],
}

var _players: Array[AudioStreamPlayer] = []
var _playbacks: Array[AudioStreamGeneratorPlayback] = []
var _next_voice: int = 0
var _announcer_queue: Array[Dictionary] = []
var _announcer_cooldown: float = 0.0
var last_announcer_line: String = ""
var announcer_history: Array[String] = []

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

func _process(delta: float) -> void:
	if _announcer_cooldown > 0.0:
		_announcer_cooldown = maxf(0.0, _announcer_cooldown - delta)
	if _announcer_cooldown <= 0.0 and not _announcer_queue.is_empty():
		var entry: Dictionary = _announcer_queue.pop_front()
		_play_announcer_entry(entry)

func queue_announcer_callout(line: String, priority: bool = false) -> void:
	var clean: String = line.strip_edges().to_upper()
	if clean.is_empty():
		return
	for existing: Dictionary in _announcer_queue:
		if String(existing.get("line", "")) == clean:
			return
	var entry: Dictionary = {"line": clean}
	if _announcer_cooldown <= 0.0 and _announcer_queue.is_empty():
		_play_announcer_entry(entry)
		return
	if priority:
		_announcer_queue.push_front(entry)
	else:
		_announcer_queue.append(entry)
	while _announcer_queue.size() > ANNOUNCER_MAX_QUEUE:
		_announcer_queue.pop_back()

func play_announcer_stinger(line: String) -> void:
	var clean: String = line.strip_edges().to_upper()
	if clean.is_empty():
		return
	_play_announcer_entry({"line": clean})

func get_announcer_queue_size() -> int:
	return _announcer_queue.size()

func clear_announcer_queue() -> void:
	_announcer_queue.clear()
	_announcer_cooldown = 0.0
	last_announcer_line = ""
	announcer_history.clear()

func _play_announcer_entry(entry: Dictionary) -> void:
	var line: String = String(entry.get("line", ""))
	if line.is_empty():
		return
	last_announcer_line = line
	announcer_history.append(line)
	if announcer_history.size() > 16:
		announcer_history.pop_front()
	_announcer_cooldown = ANNOUNCER_COOLDOWN_SEC
	announcer_callout.emit(line)
	var pitch_var: float = randf_range(0.94, 1.06)
	var template: Array = ANNOUNCER_STINGERS.get(line, [
		{"f0": 392.0, "f1": 587.33, "duration": 0.18, "amp": 0.30, "noise": 0.10},
	])
	var pitched_layers: Array[Dictionary] = []
	for layer_var in template:
		var layer: Dictionary = layer_var
		pitched_layers.append({
			"f0": float(layer.get("f0", 392.0)) * pitch_var,
			"f1": float(layer.get("f1", 392.0)) * pitch_var,
			"duration": float(layer.get("duration", 0.18)),
			"amp": float(layer.get("amp", 0.30)),
			"noise": float(layer.get("noise", 0.08)),
		})
	play_layered(pitched_layers, &"SFX")
