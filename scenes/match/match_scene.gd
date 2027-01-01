extends Node3D

# 3D Field coordinates:
# X: -27.0 (left sideline) to +27.0 (right sideline)
# Z: 0.0 (own goal line) to -100.0 (opponent goal line); endzones at +10 and -110.
const FIELD_HALF_W := 27.0
const TWO_MINUTE_THRESHOLD := 15.0
const YARD_SCALE := 0.036 # Converts 2D px/s (~350) to 3D yards/s (~12.6 yds/s -> authentic NFL Blitz/Street pace)
const RADIUS_SCALE := 0.075 # Preserves 3D tackle & catch collision radii
const PLAYER_RIG_SCENE := preload("res://scenes/match/player_rig.tscn")

class PlayDiagram extends Control:
	var play_spec: Dictionary = {}
	var is_offense: bool = true

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color8(16, 48, 28), true)
		draw_rect(r, Color(1, 1, 1, 0.2), false, 1.5)
		var los_y := size.y * 0.72 if is_offense else size.y * 0.34
		draw_line(Vector2(6.0, los_y), Vector2(size.x - 6.0, los_y), Color(1, 1, 1, 0.45), 1.5)
		var accent: Color = play_spec.get("color", Color8(250, 204, 21))
		if is_offense:
			var starts: Array[Vector2] = [
				Vector2(size.x * 0.50, los_y + 10.0),
				Vector2(size.x * 0.16, los_y + 4.0),
				Vector2(size.x * 0.84, los_y + 4.0),
				Vector2(size.x * 0.36, los_y + 5.0),
				Vector2(size.x * 0.62, los_y + 12.0),
			]
			var routes: Dictionary = play_spec.get("routes", {})
			for idx in range(1, 5):
				var pts := PackedVector2Array([starts[idx]])
				var wps: Array = routes.get(idx, [])
				var scale_x := (size.x - 24.0) / 44.0
				var scale_y := (los_y - 8.0) / 42.0
				for wp in wps:
					var v: Vector2 = wp
					var pt := starts[idx] + Vector2(v.x * scale_x, -v.y * scale_y)
					pt.x = clampf(pt.x, 8.0, size.x - 8.0)
					pt.y = clampf(pt.y, 6.0, size.y - 6.0)
					pts.append(pt)
				if pts.size() >= 2:
					var col := accent if idx <= 2 else Color8(250, 204, 21)
					draw_polyline(pts, col, 2.2, true)
					var tip := pts[pts.size() - 1]
					var prev := pts[pts.size() - 2]
					var dir := (tip - prev).normalized()
					var perp := Vector2(-dir.y, dir.x)
					draw_line(tip, tip - dir * 5.0 + perp * 3.5, col, 2.0)
					draw_line(tip, tip - dir * 5.0 - perp * 3.5, col, 2.0)
			for s in starts:
				draw_circle(s, 3.2, Color8(248, 250, 252))
		else:
			var d_starts: Array[Vector2] = [
				Vector2(size.x * 0.42, los_y - 4.0),
				Vector2(size.x * 0.58, los_y - 4.0),
				Vector2(size.x * 0.20, los_y - 12.0),
				Vector2(size.x * 0.80, los_y - 12.0),
				Vector2(size.x * 0.50, los_y - 22.0),
			]
			var diag := String(play_spec.get("diagram", "blitz_man"))
			for i in range(d_starts.size()):
				var p0 := d_starts[i]
				if diag == "cover_2" and i >= 2:
					draw_circle(Vector2(p0.x, size.y * 0.24), 10.0, Color(accent.r, accent.g, accent.b, 0.25))
					draw_arc(Vector2(p0.x, size.y * 0.24), 10.0, 0.0, TAU, 16, accent, 1.8)
				elif diag == "all_out_zero":
					draw_line(p0, Vector2(size.x * 0.5, size.y * 0.84), accent, 2.4)
				elif diag == "zone_blitz":
					if i == 1:
						draw_circle(Vector2(p0.x, size.y * 0.28), 8.5, Color(accent.r, accent.g, accent.b, 0.25))
						draw_arc(Vector2(p0.x, size.y * 0.28), 8.5, 0.0, TAU, 16, accent, 1.8)
					elif i == 4 or i == 0:
						draw_line(p0, Vector2(size.x * 0.5, size.y * 0.82), accent, 2.2)
					else:
						draw_line(p0, p0 + Vector2(0.0, 12.0), Color8(148, 163, 184), 1.6)
				elif diag == "goal_line":
					if i <= 3:
						draw_line(p0, Vector2(p0.x, size.y * 0.78), accent, 2.3)
					else:
						draw_line(p0, Vector2(size.x * 0.5, los_y + 6.0), accent, 2.0)
				elif diag == "robber":
					if i == 4:
						draw_circle(Vector2(size.x * 0.5, los_y + 4.0), 7.5, Color(accent.r, accent.g, accent.b, 0.3))
						draw_arc(Vector2(size.x * 0.5, los_y + 4.0), 7.5, 0.0, TAU, 14, accent, 1.8)
					elif i >= 2:
						draw_circle(Vector2(p0.x, size.y * 0.24), 9.0, Color(accent.r, accent.g, accent.b, 0.22))
						draw_arc(Vector2(p0.x, size.y * 0.24), 9.0, 0.0, TAU, 14, accent, 1.6)
					else:
						draw_line(p0, Vector2(size.x * 0.5, size.y * 0.76), accent, 2.0)
				elif diag == "all_out" and i < 3:
					draw_line(p0, Vector2(size.x * 0.5, size.y * 0.80), accent, 2.2)
				elif diag == "spy" and i == 4:
					draw_line(p0, Vector2(size.x * 0.5, los_y + 10.0), accent, 2.2)
				elif i == 0:
					draw_line(p0, Vector2(size.x * 0.5, size.y * 0.78), accent, 2.2)
				else:
					draw_line(p0, p0 + Vector2(0.0, 12.0), Color8(148, 163, 184), 1.6)
				draw_circle(p0, 3.2, accent)

enum Phase { PRE_SNAP, LIVE_PLAY, PLAY_OVER, MATCH_OVER, FG_KICK, PAT_CHOICE, KICK_RETURN }

var phase: Phase = Phase.PRE_SNAP
var is_player_offense: bool = true
var quarter: int = 1
var quarter_clock: float = 35.0
var clock_stopped: bool = false
var _two_min_warned_q2: bool = false
var _two_min_warned_q4: bool = false
var _urgency_banner: PanelContainer
var _urgency_label: Label
var _urgency_flash_timer: float = 0.0
var player_score: int = 0
var cpu_score: int = 0
var down: int = 1
var los_yard: float = 20.0
var first_down_yard: float = 50.0
var selected_off_play: int = BlitzData.OffensePlayId.DA_BOMB
var selected_def_play: int = BlitzData.DefensePlayId.MAN_BLITZ
var cpu_off_play: int = BlitzData.OffensePlayId.DA_BOMB
var _user_play_history: Array[String] = []
var _ai_def_mode: String = "BALANCED"

var turbo: float = 100.0
var blitz_meter: float = 0.0
var super_blitz_timer: float = 0.0
var mega_dive_timer: float = 0.0
var _blitz_label: Label
var _blitz_bar: ProgressBar
var gamebreaker: float = 0.0
var gamebreaker_active: float = 0.0
var on_fire_streak: int = 0
var on_fire_timer: float = 0.0
var sig_cooldown: float = 0.0
var sig_timer: float = 0.0
var juke_timer: float = 0.0
var is_diving_offense: bool = false
var dive_vel: Vector3 = Vector3.ZERO
var shake_trauma: float = 0.0
var shake_strength: float = 1.0
var reduce_flashing: bool = false
var _cam_base_pos: Vector3 = Vector3.ZERO
var _cam_base_init: bool = false
var play_timer: float = 0.0
var phase_delay: float = 0.0
var hit_stop_timer: float = 0.0
var explosive_used_this_play: bool = false
var cpu_throw_timer: float = 1.6
var user_def_idx: int = 0
var _fire_trail_timer: float = 0.0
var _buffered_juke: float = 0.0
var _buffered_pass: float = 0.0
var _buffered_switch: float = 0.0
var _spin_burst_timer: float = 0.0
var _swat_timer: float = 0.0
var _hurdle_timer: float = 0.0
var _shove_timer: float = 0.0
var _play_flipped: bool = false
var _pending_pat: bool = false
var _is_two_pt_attempt: bool = false
var _fg_is_pat: bool = false
var _fg_cursor: float = 0.0
var _fg_dir: float = 1.0
var _fg_flying: bool = false
var _fg_flight_t: float = 0.0
var _fg_good: bool = false
var _fg_start_pos: Vector3 = Vector3.ZERO
var _fg_end_pos: Vector3 = Vector3.ZERO
var _fg_panel: PanelContainer
var _fg_bar: ProgressBar
var _fg_label: Label
var _pat_panel: PanelContainer
var _pat_kick_btn: Button
var _pat_two_btn: Button
var _celebrating_td: bool = false
var _kick_is_punt: bool = false
var _kick_in_air: bool = false
var _kick_flight_t: float = 0.0
var _kick_flight_dur: float = 1.15
var _kick_start_pos: Vector3 = Vector3.ZERO
var _kick_end_pos: Vector3 = Vector3.ZERO
var _kick_catch_yard: float = 5.0
var _pending_kickoff: bool = false
var _pending_kickoff_to_player: bool = true
var match_return_yds: int = 0
var last_return_yds: int = 0
var _first_down_pulsed_this_play: bool = false
var _jumbotron_flash_timer: float = 0.0
var _fd_flash_timer: float = 0.0
var match_pass_yds: int = 0
var match_rush_yds: int = 0
var match_sacks: int = 0
var match_tds: int = 0
var _jumbotron_ticker_timer: float = 0.0
var _jumbotron_ticker_idx: int = 0
var _endzone_banners: Array[Label3D] = []
var match_fumbles_forced: int = 0
var match_turnovers: int = 0
var match_late_hits: int = 0
var match_big_plays: int = 0
var match_tokens_earned: int = 0
var _pass_thrown_this_play: bool = false
var _box_score_grid: GridContainer
var _mvp_label: Label
var _tokens_earned_label: Label
var match_longest_td: int = 0
var _pass_origin_yard: float = 20.0
var _p2_juke_timer: float = 0.0
var _p2_dive_vel: Vector3 = Vector3.ZERO
var _route_preview_mesh: MeshInstance3D
var _route_preview_imm: ImmediateMesh
var _route_preview_mat: StandardMaterial3D
var _preview_play_id: int = 0
var _late_hit_combo: int = 0
var _screen_flash_rect: ColorRect
var _screen_flash_timer: float = 0.0
var _camera_fov_punch: float = 0.0
var _turbo_dust_timer: float = 0.0
var _fireball_trail_timer: float = 0.0

var offense: Array[Dictionary] = []
var defense: Array[Dictionary] = []
var ball: Dictionary = {
	"pos": Vector3.ZERO,
	"vel": Vector3.ZERO,
	"start_pos": Vector3.ZERO,
	"end_pos": Vector3.ZERO,
	"flight_t": 0.0,
	"flight_dur": 0.6,
	"in_air": false,
	"loose": false,
	"carrier_team": "offense",
	"carrier_idx": 0,
	"target_idx": -1,
}

var _arch_spec: Dictionary
var _opp_spec: Dictionary
var _los_marker: MeshInstance3D
var _fd_marker: MeshInstance3D
var _ball_mesh: MeshInstance3D
var _ball_shadow: MeshInstance3D
var _pass_arc_mesh: MeshInstance3D
var _pass_arc_imm: ImmediateMesh
var _pass_arc_mat: StandardMaterial3D
var _pass_target_ring: Node3D
var _pass_target_mat: StandardMaterial3D
var _crowd_multimesh: MultiMeshInstance3D
var _crowd_base_positions: Array[Vector3] = []
var _crowd_excitement: float = 0.0
var _flying_helmets: Array[Dictionary] = []
var _shockwave_rings: Array[Dictionary] = []
var _jumbotron_label: Label3D
var _jumbotron_border: MeshInstance3D
var _jumbotron_border_mat: StandardMaterial3D
var _weather_preset_id: int = BlitzData.WeatherPreset.CLEAR
var _wind_x: float = 0.0
var _weather_particles: CPUParticles3D
var _badge_labels: Array[Label] = []

const PRACTICE_STEPS: Array[Dictionary] = [
	{"id": "snap", "title": "PRACTICE 1/5: SNAP THE BALL", "prompt": "Pick a play and press [A / SPACE] to hike!"},
	{"id": "pass", "title": "PRACTICE 2/5: THROW A PASS", "prompt": "Press [A], [X], or [Y] to pass to an open WR!"},
	{"id": "spin_hurdle", "title": "PRACTICE 3/5: SPIN / HURDLE", "prompt": "Press [B / E] to spin juke or [Y / TAB] to hurdle!"},
	{"id": "dive_tackle", "title": "PRACTICE 4/5: DIVE TACKLE", "prompt": "On defense, press [B / E] to dive tackle the carrier!"},
	{"id": "fg_kick", "title": "PRACTICE 5/5: FIELD GOAL KICK", "prompt": "Press [X / Q] on 4th down to kick a Field Goal!"},
]
var _practice_step_idx: int = 0
var _practice_complete: bool = false
var _practice_panel: PanelContainer
var _practice_title_label: Label
var _practice_prompt_label: Label

@onready var field_root: Node3D = $FieldRoot
@onready var actors_root: Node3D = $ActorsRoot
@onready var camera: Camera3D = $Camera3D
@onready var receiver_overlay: Control = %ReceiverOverlay
@onready var score_label: Label = %ScoreLabel
@onready var down_label: Label = %DownLabel
@onready var turbo_bar: ProgressBar = %TurboBar
@onready var gb_bar: ProgressBar = %GamebreakerBar
@onready var callout_label: Label = %CalloutLabel
@onready var controls_label: Label = %ControlsLabel
@onready var playbook_panel: PanelContainer = %PlaybookPanel
@onready var play_buttons_box: Container = %PlayButtons
@onready var end_panel: PanelContainer = %EndPanel
@onready var end_label: Label = %EndLabel
@onready var end_button: Button = %EndButton
@onready var pause_panel: PanelContainer = %PausePanel
@onready var pause_main_vbox: VBoxContainer = $HUD/PausePanel/VBox
@onready var resume_button: Button = %ResumeButton
@onready var restart_button: Button = %RestartButton
@onready var controls_button: Button = %ControlsButton
@onready var rumble_button: Button = %RumbleButton
@onready var quit_run_button: Button = %QuitRunButton
@onready var controls_sub_panel: VBoxContainer = %ControlsSubPanel
@onready var controls_back_button: Button = %ControlsBackButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_flip_input()
	_ensure_playbook_scroll()
	_arch_spec = GameState.get_effective_archetype(GameState.selected_archetype)
	_opp_spec = GameState.get_current_opponent().duplicate()
	if not GameState.is_two_player:
		var diff_spec: Dictionary = GameState.get_difficulty_spec()
		_opp_spec["defense_speed"] = float(_opp_spec.get("defense_speed", 250.0)) * float(diff_spec.get("def_speed_mult", 1.0))
		_opp_spec["rush_mult"] = float(_opp_spec.get("rush_mult", 1.0)) * float(diff_spec.get("rush_mult", 1.0))
	_build_3d_stadium()
	_build_ball_and_badges()
	_build_kick_and_pat_ui()
	_build_practice_ui()
	_build_box_score_ui()
	_build_urgency_banner_ui()
	_build_blitz_meter_ui()
	end_panel.visible = false
	pause_panel.visible = false
	end_button.pressed.connect(_on_end_continue)
	resume_button.pressed.connect(_toggle_pause)
	restart_button.pressed.connect(_restart_match)
	controls_button.pressed.connect(func() -> void: _show_pause_controls(true))
	rumble_button.pressed.connect(_toggle_rumble)
	controls_back_button.pressed.connect(func() -> void: _show_pause_controls(false))
	quit_run_button.pressed.connect(func() -> void:
		get_tree().paused = false
		GameState.request_screen("title")
	)
	_wire_pause_focus_neighbors()
	_refresh_rumble_button()
	_setup_play()

func _ensure_flip_input() -> void:
	if InputMap.has_action("action_flip"):
		return
	InputMap.add_action("action_flip")
	for k in [KEY_Q, KEY_E]:
		var ev := InputEventKey.new()
		ev.keycode = k
		InputMap.action_add_event("action_flip", ev)
	for b in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
		var jev := InputEventJoypadButton.new()
		jev.button_index = b
		InputMap.action_add_event("action_flip", jev)

func _rumble(weak: float, strong: float, duration: float) -> void:
	if not GameState.rumble_enabled:
		return
	for pad_id in Input.get_connected_joypads():
		Input.start_joy_vibration(pad_id, clampf(weak, 0.0, 1.0), clampf(strong, 0.0, 1.0), duration)

func _build_kick_and_pat_ui() -> void:
	var hud := get_node("HUD")
	_fg_panel = PanelContainer.new()
	_fg_panel.visible = false
	_fg_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_fg_panel.offset_left = -220.0
	_fg_panel.offset_top = -170.0
	_fg_panel.offset_right = 220.0
	_fg_panel.offset_bottom = -60.0
	var fg_box := VBoxContainer.new()
	fg_box.add_theme_constant_override("separation", 8)
	_fg_label = Label.new()
	_fg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fg_label.text = "FIELD GOAL KICK! PRESS [A] IN THE CENTER!"
	_fg_bar = ProgressBar.new()
	_fg_bar.custom_minimum_size = Vector2(380, 24)
	_fg_bar.max_value = 100.0
	_fg_bar.show_percentage = false
	fg_box.add_child(_fg_label)
	fg_box.add_child(_fg_bar)
	_fg_panel.add_child(fg_box)
	hud.add_child(_fg_panel)

	_pat_panel = PanelContainer.new()
	_pat_panel.visible = false
	_pat_panel.set_anchors_preset(Control.PRESET_CENTER)
	_pat_panel.offset_left = -210.0
	_pat_panel.offset_top = -80.0
	_pat_panel.offset_right = 210.0
	_pat_panel.offset_bottom = 80.0
	var pat_box := VBoxContainer.new()
	pat_box.add_theme_constant_override("separation", 10)
	var pat_title := Label.new()
	pat_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pat_title.text = "EXTRA POINT CHOICE"
	pat_box.add_child(pat_title)
	_pat_kick_btn = Button.new()
	_pat_kick_btn.text = "[A] PAT KICK (+1 PT)"
	_pat_kick_btn.pressed.connect(func() -> void:
		_pat_panel.visible = false
		los_yard = 85.0
		_start_fg_kick(true)
	)
	_pat_two_btn = Button.new()
	_pat_two_btn.text = "[B] 2-PT BLITZ (+2 PTS)"
	_pat_two_btn.pressed.connect(func() -> void:
		_pat_panel.visible = false
		is_player_offense = true
		_is_two_pt_attempt = true
		los_yard = 95.0
		down = 1
		first_down_yard = 100.0
		_setup_play()
	)
	pat_box.add_child(_pat_kick_btn)
	pat_box.add_child(_pat_two_btn)
	_pat_panel.add_child(pat_box)
	hud.add_child(_pat_panel)

func _build_box_score_ui() -> void:
	end_panel.offset_left = -360.0
	end_panel.offset_top = -230.0
	end_panel.offset_right = 360.0
	end_panel.offset_bottom = 230.0
	var vbox := end_panel.get_node_or_null("VBox") as VBoxContainer
	if vbox == null:
		return
	var btn_idx: int = end_button.get_index()

	_box_score_grid = GridContainer.new()
	_box_score_grid.columns = 4
	_box_score_grid.add_theme_constant_override("h_separation", 20)
	_box_score_grid.add_theme_constant_override("v_separation", 8)
	_box_score_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(_box_score_grid)
	vbox.move_child(_box_score_grid, btn_idx)

	_mvp_label = Label.new()
	_mvp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mvp_label.add_theme_font_size_override("font_size", 18)
	_mvp_label.add_theme_color_override("font_color", Color8(56, 189, 248))
	_mvp_label.text = "MVP: QB #7"
	vbox.add_child(_mvp_label)
	vbox.move_child(_mvp_label, btn_idx + 1)

	_tokens_earned_label = Label.new()
	_tokens_earned_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tokens_earned_label.add_theme_font_size_override("font_size", 20)
	_tokens_earned_label.add_theme_color_override("font_color", Color8(250, 204, 21))
	_tokens_earned_label.text = "TROPHY TOKENS EARNED: +0"
	vbox.add_child(_tokens_earned_label)
	vbox.move_child(_tokens_earned_label, btn_idx + 2)

func _build_urgency_banner_ui() -> void:
	var hud := get_node("HUD")
	_urgency_banner = PanelContainer.new()
	_urgency_banner.visible = false
	_urgency_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_urgency_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_urgency_banner.offset_left = -220.0
	_urgency_banner.offset_top = 86.0
	_urgency_banner.offset_right = 220.0
	_urgency_banner.offset_bottom = 114.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.45, 0.06, 0.08, 0.90)
	sb.border_color = Color8(250, 204, 21)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	_urgency_banner.add_theme_stylebox_override("panel", sb)
	_urgency_label = Label.new()
	_urgency_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_urgency_label.add_theme_font_size_override("font_size", 14)
	_urgency_label.add_theme_color_override("font_color", Color8(250, 204, 21))
	_urgency_label.text = "2-MIN DRILL • HURRY UP!"
	_urgency_banner.add_child(_urgency_label)
	hud.add_child(_urgency_banner)

func is_two_minute_drill() -> bool:
	return (quarter == 2 or quarter == 4 or quarter >= 5) and quarter_clock <= TWO_MINUTE_THRESHOLD

func _trigger_two_minute_warning() -> void:
	clock_stopped = true
	_urgency_flash_timer = 2.5
	_flash_jumbotron(Color8(248, 113, 113))
	AudioManager.play_whistle()
	_show_callout("2-MINUTE WARNING!")

func _handle_out_of_bounds(pos: Vector3) -> void:
	clock_stopped = true
	var new_yard := maxf(5.0, _z_to_yard(pos.z))
	los_yard = new_yard
	AudioManager.play_whistle()
	if los_yard >= first_down_yard:
		down = 1
		first_down_yard = minf(100.0, los_yard + BlitzData.FIRST_DOWN_YARDS)
		_pulse_first_down()
		_end_play("OUT OF BOUNDS! FIRST DOWN!")
	else:
		down += 1
		if down > 4:
			_flip_possession("OUT OF BOUNDS! TURNOVER ON DOWNS!")
		else:
			_end_play("OUT OF BOUNDS! CLOCK STOPPED!")

func _build_blitz_meter_ui() -> void:
	var meters_box := get_node_or_null("HUD/TopBar/MetersBox") as VBoxContainer
	if meters_box == null:
		return
	_blitz_label = Label.new()
	_blitz_label.add_theme_font_size_override("font_size", 12)
	_blitz_label.text = "BLITZ METER [X SUPER / B MEGA]"
	meters_box.add_child(_blitz_label)
	_blitz_bar = ProgressBar.new()
	_blitz_bar.custom_minimum_size = Vector2(0, 14)
	_blitz_bar.max_value = 100.0
	_blitz_bar.show_percentage = false
	meters_box.add_child(_blitz_bar)

func _add_blitz_charge(amount: float) -> void:
	blitz_meter = clampf(blitz_meter + maxf(0.0, amount), 0.0, 100.0)

func _activate_super_blitz() -> bool:
	if blitz_meter < 100.0:
		return false
	blitz_meter = 0.0
	super_blitz_timer = 5.0
	turbo = 100.0
	var origin: Vector3 = offense[int(ball["carrier_idx"])]["pos"] if (is_player_offense and not offense.is_empty()) else (defense[user_def_idx]["pos"] if not defense.is_empty() else Vector3.ZERO)
	_spawn_impact_burst(origin, Color8(250, 204, 21), 28, true)
	_spawn_shockwave_ring(origin, Color8(250, 204, 21))
	_flash_jumbotron(Color8(250, 204, 21))
	_flash_screen(Color8(250, 204, 21))
	_apply_impact_feel(0.65, 0.06, 3.5)
	AudioManager.play_on_fire()
	_show_callout("SUPER BLITZ!")
	return true

func _activate_mega_dive(move_3d: Vector3 = Vector3.ZERO) -> bool:
	if blitz_meter < 100.0:
		return false
	blitz_meter = 0.0
	mega_dive_timer = 0.55
	juke_timer = 0.55
	turbo = 100.0
	var spd := _get_user_speed(true)
	var fallback_dir := Vector3(0.0, 0.0, -1.0 if is_player_offense else 1.0)
	var d_dir := move_3d if move_3d.length() > 0.1 else fallback_dir
	dive_vel = d_dir.normalized() * (spd * 1.65)
	if is_player_offense:
		is_diving_offense = true
	var origin: Vector3 = offense[int(ball["carrier_idx"])]["pos"] if (is_player_offense and not offense.is_empty()) else (defense[user_def_idx]["pos"] if not defense.is_empty() else Vector3.ZERO)
	_spawn_impact_burst(origin, Color8(56, 189, 248), 24, true)
	_spawn_shockwave_ring(origin, Color8(56, 189, 248))
	AudioManager.play_pass()
	_rumble(0.6, 0.85, 0.22)
	_show_callout("MEGA DIVE!")
	return true

func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused and controls_sub_panel.visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("action_juke")):
		_show_pause_controls(false)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("action_pause") and phase != Phase.MATCH_OVER:
		_toggle_pause()
	elif phase == Phase.FG_KICK and not _fg_flying and (event.is_action_pressed("action_pass") or event.is_action_pressed("action_juke") or event.is_action_pressed("action_signature")):
		_lock_fg_kick()
	elif phase == Phase.PRE_SNAP and is_player_offense and event.is_action_pressed("action_flip"):
		_play_flipped = not _play_flipped
		_update_route_preview(_preview_play_id)
		AudioManager.play_ui_move()
		_show_callout("PLAY FLIPPED!" if _play_flipped else "STANDARD SET!")
	elif phase == Phase.PRE_SNAP and is_player_offense and (down == 4 or (GameState.is_practice_mode and _practice_step_idx == 4)) and event.is_action_pressed("action_signature"):
		if GameState.is_practice_mode and _practice_step_idx == 4:
			_start_fg_kick(false)
		elif los_yard >= 40.0:
			_attempt_field_goal()
		else:
			_attempt_punt()
	elif phase == Phase.PRE_SNAP and event.is_action_pressed("action_switch") and play_buttons_box.get_child_count() > 0:
		_cycle_pre_snap_audible(1)

func _cycle_pre_snap_audible(step: int = 1) -> void:
	var count := play_buttons_box.get_child_count()
	if phase != Phase.PRE_SNAP or count <= 0:
		return
	var next_idx := posmod(_preview_play_id + step, count)
	_preview_play_id = next_idx
	if is_player_offense:
		selected_off_play = next_idx
	else:
		selected_def_play = next_idx
	var btn := play_buttons_box.get_child(next_idx) as Button
	if btn != null:
		btn.grab_focus()
	_update_route_preview(next_idx)
	var play_spec: Dictionary = BlitzData.get_offense_play(next_idx) if is_player_offense else BlitzData.get_defense_play(next_idx)
	AudioManager.play_ui_move()
	_show_callout("AUDIBLE: %s!" % String(play_spec.get("name", "PLAY")))

func _classify_play_type(play_id: int) -> String:
	var spec: Dictionary = BlitzData.get_offense_play(play_id)
	var tag := String(spec.get("tag", "PASS"))
	if tag == "RUN":
		return "RUN"
	if tag == "TRICK":
		return "TRICK"
	return "PASS"

func _record_user_play(play_id: int) -> void:
	_user_play_history.append(_classify_play_type(play_id))
	while _user_play_history.size() > 3:
		_user_play_history.pop_front()
	_ai_def_mode = _get_ai_defense_tendency()

func _get_ai_defense_tendency() -> String:
	if _user_play_history.size() < 2:
		return "BALANCED"
	var pass_cnt := 0
	var run_cnt := 0
	var trick_cnt := 0
	for t: String in _user_play_history:
		if t == "PASS":
			pass_cnt += 1
		elif t == "RUN":
			run_cnt += 1
		elif t == "TRICK":
			trick_cnt += 1
	if pass_cnt >= 2:
		return "BLITZ_PASS"
	if run_cnt >= 2:
		return "STACK_BOX"
	if trick_cnt >= 2:
		return "CONTAIN_TRICK"
	return "BALANCED"

func _attempt_field_goal() -> void:
	if phase != Phase.PRE_SNAP or not is_player_offense or down != 4:
		return
	_start_fg_kick(false)

func _start_fg_kick(is_pat: bool) -> void:
	_complete_practice_step("fg_kick")
	playbook_panel.visible = false
	phase = Phase.FG_KICK
	_fg_is_pat = is_pat
	_fg_cursor = 0.0
	_fg_dir = 1.0
	_fg_flying = false
	_fg_flight_t = 0.0
	_fg_panel.visible = true
	_fg_label.text = ("PAT KICK (+1)! PRESS [A] NEAR 50%!" if is_pat else "FIELD GOAL (+3)! PRESS [A] NEAR 50%!")
	_show_callout("PAT KICK!" if is_pat else "FIELD GOAL!")

func _lock_fg_kick() -> void:
	_fg_flying = true
	_fg_flight_t = 0.0
	_fg_panel.visible = false
	var acc := absf(_fg_cursor - 0.5) * 2.0
	var sweet := 0.58 if GameState.has_relic(BlitzData.RelicId.GIANT_GOALPOSTS) else 0.42
	_fg_good = acc <= sweet and los_yard >= 38.0
	_fg_start_pos = Vector3(0.0, 0.5, _yard_to_z(los_yard))
	var wide_x := (_fg_cursor - 0.5) * (10.0 if _fg_good else 26.0) + _wind_x * 1.4
	_fg_end_pos = Vector3(wide_x, 7.5, -104.0)
	AudioManager.play_pass()
	_rumble(0.4, 0.65, 0.16)

func _step_fg_kick(delta: float) -> void:
	if not _fg_flying:
		_fg_cursor += _fg_dir * delta * 2.2
		if _fg_cursor >= 1.0:
			_fg_cursor = 1.0
			_fg_dir = -1.0
		elif _fg_cursor <= 0.0:
			_fg_cursor = 0.0
			_fg_dir = 1.0
		_fg_bar.value = _fg_cursor * 100.0
		return
	_fg_flight_t += delta / 1.05
	var t := clampf(_fg_flight_t, 0.0, 1.0)
	var pos := _fg_start_pos.lerp(_fg_end_pos, t)
	pos.y += sin(t * PI) * 10.5
	ball["pos"] = pos
	if t >= 1.0:
		if _fg_good:
			var pts := 1 if _fg_is_pat else 3
			player_score += pts
			AudioManager.play_touchdown()
			AudioManager.trigger_crowd_swell(0.70)
			AudioManager.play_crowd_roar()
			_flash_jumbotron(Color8(250, 204, 21))
			_rumble(0.6, 0.9, 0.28)
			if quarter >= 5:
				_finish_match()
			else:
				_pending_kickoff = true
				_pending_kickoff_to_player = false
				_flip_possession("PAT GOOD! +1 PT" if _fg_is_pat else "FIELD GOAL GOOD! +3 PTS")
		else:
			AudioManager.play_whistle()
			_flip_possession("NO GOOD! WIDE!" if los_yard >= 38.0 else "FIELD GOAL SHORT! TURNOVER!")

func _get_effective_shake_scale() -> float:
	return 0.2 if GameState.reduced_screen_shake else 1.0

func _build_practice_ui() -> void:
	var hud := get_node("HUD")
	_practice_panel = PanelContainer.new()
	_practice_panel.visible = GameState.is_practice_mode
	_practice_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_practice_panel.offset_left = -430.0
	_practice_panel.offset_top = 86.0
	_practice_panel.offset_right = -20.0
	_practice_panel.offset_bottom = 178.0
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	_practice_title_label = Label.new()
	_practice_title_label.add_theme_font_size_override("font_size", 18)
	_practice_title_label.add_theme_color_override("font_color", Color8(250, 204, 21))
	_practice_prompt_label = Label.new()
	_practice_prompt_label.add_theme_font_size_override("font_size", 14)
	_practice_prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_practice_title_label)
	box.add_child(_practice_prompt_label)
	_practice_panel.add_child(box)
	hud.add_child(_practice_panel)
	_refresh_practice_ui()

func _refresh_practice_ui() -> void:
	if _practice_panel == null:
		return
	_practice_panel.visible = GameState.is_practice_mode
	if not GameState.is_practice_mode:
		return
	if _practice_complete or _practice_step_idx >= PRACTICE_STEPS.size():
		_practice_title_label.text = "PRACTICE COMPLETE!"
		_practice_prompt_label.text = "Free Sandbox: experiment with plays, spins, and kicks! [START] to Quit."
		return
	var step: Dictionary = PRACTICE_STEPS[_practice_step_idx]
	_practice_title_label.text = String(step.get("title", "PRACTICE"))
	_practice_prompt_label.text = String(step.get("prompt", ""))

func _complete_practice_step(step_id: String) -> void:
	if not GameState.is_practice_mode or _practice_complete:
		return
	if _practice_step_idx >= PRACTICE_STEPS.size():
		return
	var cur_id: String = String(PRACTICE_STEPS[_practice_step_idx].get("id", ""))
	if cur_id != step_id:
		return
	_practice_step_idx += 1
	AudioManager.play_ui_confirm()
	if _practice_step_idx >= PRACTICE_STEPS.size():
		_practice_complete = true
		_show_callout("PRACTICE COMPLETE!")
	else:
		var next_id: String = String(PRACTICE_STEPS[_practice_step_idx].get("id", ""))
		if next_id == "dive_tackle" and is_player_offense:
			_flip_possession("DRILL: DIVE TACKLE!")
		elif next_id == "fg_kick":
			is_player_offense = true
			down = 4
			los_yard = maxf(los_yard, 55.0)
			_setup_play()
	_refresh_practice_ui()

func _toggle_pause() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused
	pause_panel.visible = paused
	if paused:
		_show_pause_controls(false)
		_refresh_rumble_button()
		resume_button.grab_focus()
	elif phase == Phase.PRE_SNAP and play_buttons_box.get_child_count() > 0:
		var btn := play_buttons_box.get_child(0) as Button
		if btn != null:
			btn.grab_focus()

func _wire_pause_focus_neighbors() -> void:
	var btns: Array[Button] = [resume_button, restart_button, controls_button, rumble_button, quit_run_button]
	for i in range(btns.size()):
		var prev_btn: Button = btns[(i - 1 + btns.size()) % btns.size()]
		var next_btn: Button = btns[(i + 1) % btns.size()]
		btns[i].focus_neighbor_top = btns[i].get_path_to(prev_btn)
		btns[i].focus_neighbor_bottom = btns[i].get_path_to(next_btn)

func _show_pause_controls(show_controls: bool) -> void:
	pause_main_vbox.visible = not show_controls
	controls_sub_panel.visible = show_controls
	if show_controls:
		controls_back_button.grab_focus()
	else:
		resume_button.grab_focus()

func _refresh_rumble_button() -> void:
	rumble_button.text = "RUMBLE: %s" % ("ON" if GameState.rumble_enabled else "OFF")

func _toggle_rumble() -> void:
	GameState.rumble_enabled = not GameState.rumble_enabled
	GameState.save_meta()
	_refresh_rumble_button()
	AudioManager.play_ui_confirm()

func _restart_match() -> void:
	get_tree().paused = false
	AudioManager.play_ui_confirm()
	GameState.request_screen("match")

func _make_mat(col: Color, unshaded: bool = false, emission_energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if emission_energy > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emission_energy
	return m

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, col: Color, unshaded: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.material_override = _make_mat(col, unshaded)
	mi.position = pos
	parent.add_child(mi)
	return mi

func _add_field_label(text: String, pos: Vector3, yaw_deg: float, font_size: int, col: Color) -> void:
	var lbl := Label3D.new()
	lbl.text = text
	lbl.font_size = font_size
	lbl.pixel_size = 0.035
	lbl.modulate = col
	lbl.outline_size = 8
	lbl.outline_modulate = Color(0, 0, 0, 0.75)
	lbl.position = pos
	lbl.rotation_degrees = Vector3(-90.0, yaw_deg, 0.0)
	field_root.add_child(lbl)

func _build_3d_stadium() -> void:
	# Stadium surround apron & dark concourse
	_add_box(field_root, Vector3(96.0, 1.0, 168.0), Vector3(0, -0.58, -50.0), Color8(15, 23, 42))
	# Saturated alternating 5-yard emerald turf bands (NFL Blitz 2000 style)
	for i in range(20):
		var col := Color8(14, 124, 52) if i % 2 == 0 else Color8(20, 152, 66)
		_add_box(field_root, Vector3(FIELD_HALF_W * 2.0, 0.2, 5.0), Vector3(0, -0.1, -2.5 - float(i) * 5.0), col)
	# Endzones + team text
	_add_box(field_root, Vector3(FIELD_HALF_W * 2.0, 0.2, 10.0), Vector3(0, -0.1, 5.0), _arch_spec["color"].darkened(0.32))
	_add_box(field_root, Vector3(FIELD_HALF_W * 2.0, 0.2, 10.0), Vector3(0, -0.1, -105.0), _opp_spec["color"].darkened(0.25))
	_add_field_label(String(_arch_spec["name"]), Vector3(0.0, 0.03, 5.0), 0.0, 88, Color(1, 1, 1, 0.92))
	_add_field_label(String(_opp_spec["name"]), Vector3(0.0, 0.03, -105.0), 180.0, 88, Color(1, 1, 1, 0.92))

	# Crisp 5-yard & 10-yard lines + hash marks + painted yard numbers (10-50)
	for i in range(21):
		var z_line := -float(i) * 5.0
		var is_ten := (i % 2 == 0)
		var line_w := 0.30 if is_ten else 0.14
		var line_a := 0.92 if is_ten else 0.55
		_add_box(field_root, Vector3(FIELD_HALF_W * 2.0, 0.04, line_w), Vector3(0, 0.02, z_line), Color(1, 1, 1, line_a), true)
		if is_ten and i > 0 and i < 20:
			var ten_idx := i / 2
			var num := ten_idx * 10 if ten_idx <= 5 else (10 - ten_idx) * 10
			var num_str := "%d" % num
			_add_field_label(num_str, Vector3(-FIELD_HALF_W + 4.5, 0.03, z_line), -90.0, 56, Color(1, 1, 1, 0.88))
			_add_field_label(num_str, Vector3(FIELD_HALF_W - 4.5, 0.03, z_line), 90.0, 56, Color(1, 1, 1, 0.88))
	for y_step in range(1, 50):
		var z_hash := -float(y_step) * 2.0
		_add_box(field_root, Vector3(0.7, 0.03, 0.14), Vector3(-5.0, 0.02, z_hash), Color(1, 1, 1, 0.55), true)
		_add_box(field_root, Vector3(0.7, 0.03, 0.14), Vector3(5.0, 0.02, z_hash), Color(1, 1, 1, 0.55), true)

	# Sideline white borders & padded walls
	_add_box(field_root, Vector3(0.45, 0.04, 120.0), Vector3(-FIELD_HALF_W, 0.02, -50.0), Color(1, 1, 1, 0.9), true)
	_add_box(field_root, Vector3(0.45, 0.04, 120.0), Vector3(FIELD_HALF_W, 0.02, -50.0), Color(1, 1, 1, 0.9), true)
	_add_box(field_root, Vector3(0.8, 1.3, 122.0), Vector3(-FIELD_HALF_W - 1.4, 0.65, -50.0), _arch_spec["color"].darkened(0.45))
	_add_box(field_root, Vector3(0.8, 1.3, 122.0), Vector3(FIELD_HALF_W + 1.4, 0.65, -50.0), _arch_spec["color"].darkened(0.45))

	# Tiered Stadium Bleachers (Left, Right, North & South Endzones)
	for tier in range(4):
		var y_t := 1.4 + float(tier) * 1.8
		var x_off := FIELD_HALF_W + 4.8 + float(tier) * 2.6
		var tier_col := Color8(30, 41, 59) if tier % 2 == 0 else Color8(42, 54, 74)
		_add_box(field_root, Vector3(2.6, 1.8, 128.0), Vector3(-x_off, y_t, -50.0), tier_col)
		_add_box(field_root, Vector3(2.6, 1.8, 128.0), Vector3(x_off, y_t, -50.0), tier_col)
		var z_north := -116.0 - float(tier) * 2.6
		var z_south := 16.0 + float(tier) * 2.6
		_add_box(field_root, Vector3(54.0, 1.8, 2.6), Vector3(0.0, y_t, z_north), tier_col)
		_add_box(field_root, Vector3(54.0, 1.8, 2.6), Vector3(0.0, y_t, z_south), tier_col)

	# MultiMesh Animated Crowd
	_build_stadium_crowd()

	# 4 Corner Stadium Floodlight Towers
	for corner in [
		Vector3(-33.0, 0.0, 14.0),
		Vector3(33.0, 0.0, 14.0),
		Vector3(-33.0, 0.0, -114.0),
		Vector3(33.0, 0.0, -114.0),
	]:
		_build_floodlight_tower(corner)

	# Stadium Jumbotron above North Endzone
	_add_box(field_root, Vector3(24.0, 8.5, 1.4), Vector3(0.0, 14.5, -123.5), Color8(15, 23, 42))
	_jumbotron_border = _add_box(field_root, Vector3(25.2, 9.5, 1.0), Vector3(0.0, 14.5, -124.0), _arch_spec["color"], true)
	_jumbotron_border_mat = _jumbotron_border.material_override as StandardMaterial3D
	_jumbotron_label = Label3D.new()
	_jumbotron_label.text = "BLITZ ARENA\n0 - 0"
	_jumbotron_label.font_size = 64
	_jumbotron_label.pixel_size = 0.042
	_jumbotron_label.modulate = Color8(250, 204, 21)
	_jumbotron_label.outline_size = 10
	_jumbotron_label.outline_modulate = Color(0, 0, 0, 0.9)
	_jumbotron_label.position = Vector3(0.0, 14.5, -122.7)
	field_root.add_child(_jumbotron_label)

	# Endzone Team Banners (South = Player/Home, North = Opponent)
	_endzone_banners.clear()
	for banner_spec: Dictionary in [
		{"z": 12.2, "rot_y": 0.0, "text": String(_arch_spec["name"]), "col": _arch_spec["color"]},
		{"z": -112.2, "rot_y": 0.0, "text": String(_opp_spec["name"]), "col": _opp_spec["color"]},
	]:
		var bz: float = float(banner_spec["z"])
		_add_box(field_root, Vector3(30.0, 2.4, 0.4), Vector3(0.0, 1.4, bz), Color8(15, 23, 42))
		var blbl := Label3D.new()
		blbl.text = String(banner_spec["text"])
		blbl.font_size = 68
		blbl.pixel_size = 0.036
		blbl.modulate = banner_spec["col"]
		blbl.outline_size = 8
		blbl.outline_modulate = Color(0, 0, 0, 0.95)
		blbl.position = Vector3(0.0, 1.4, bz + (0.35 if bz < 0.0 else -0.35))
		blbl.rotation_degrees.y = 0.0 if bz < 0.0 else 180.0
		field_root.add_child(blbl)
		_endzone_banners.append(blbl)

	# Endzone Corner Pylons
	for px in [-FIELD_HALF_W, FIELD_HALF_W]:
		for pz in [0.0, -100.0]:
			_add_box(field_root, Vector3(0.35, 0.9, 0.35), Vector3(px, 0.45, pz), Color8(249, 115, 22), true)

	# 3D Yellow Upright Goalposts
	_build_goalpost(Vector3(0, 0, 9.5), false)
	var giant := GameState.has_relic(BlitzData.RelicId.GIANT_GOALPOSTS)
	_build_goalpost(Vector3(0, 0, -90.0 if giant else -108.0), giant)

	# LOS & 30-yd First Down laser lines
	_los_marker = _add_box(field_root, Vector3(FIELD_HALF_W * 2.0, 0.06, 0.42), Vector3(0, 0.04, -20.0), Color8(56, 189, 248), true)
	_fd_marker = _add_box(field_root, Vector3(FIELD_HALF_W * 2.0, 0.06, 0.48), Vector3(0, 0.04, -50.0), Color8(250, 204, 21), true)

func _build_stadium_crowd() -> void:
	_crowd_base_positions.clear()
	for tier in range(4):
		var y_t := 2.7 + float(tier) * 1.8
		var x_off := FIELD_HALF_W + 4.8 + float(tier) * 2.6
		for z_step in range(-110, 12, 3):
			if randf() < 0.85:
				_crowd_base_positions.append(Vector3(-x_off + randf_range(-0.5, 0.5), y_t, float(z_step) + randf_range(-0.6, 0.6)))
			if randf() < 0.85:
				_crowd_base_positions.append(Vector3(x_off + randf_range(-0.5, 0.5), y_t, float(z_step) + randf_range(-0.6, 0.6)))
		var z_north := -116.0 - float(tier) * 2.6
		for x_step in range(-22, 24, 3):
			if randf() < 0.85:
				_crowd_base_positions.append(Vector3(float(x_step) + randf_range(-0.5, 0.5), y_t, z_north))

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var box := BoxMesh.new()
	box.size = Vector3(0.75, 1.05, 0.65)
	mm.mesh = box
	mm.instance_count = _crowd_base_positions.size()

	var palette: Array[Color] = [
		_arch_spec["color"],
		_opp_spec["color"],
		Color8(248, 250, 252),
		Color8(250, 204, 21),
		Color8(148, 163, 184),
	]
	for i in range(_crowd_base_positions.size()):
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, _crowd_base_positions[i]))
		mm.set_instance_color(i, palette[i % palette.size()])

	_crowd_multimesh = MultiMeshInstance3D.new()
	_crowd_multimesh.multimesh = mm
	var cmat := StandardMaterial3D.new()
	cmat.vertex_color_use_as_albedo = true
	_crowd_multimesh.material_override = cmat
	field_root.add_child(_crowd_multimesh)

func _build_floodlight_tower(base_pos: Vector3) -> void:
	_add_box(field_root, Vector3(1.1, 22.0, 1.1), base_pos + Vector3(0, 11.0, 0), Color8(71, 85, 105))
	var head := _add_box(field_root, Vector3(5.6, 2.8, 1.4), base_pos + Vector3(0, 22.5, 0), Color8(248, 250, 252), true)
	head.look_at_from_position(base_pos + Vector3(0, 22.5, 0), Vector3(0, 0, -50.0), Vector3.UP)
	var light := OmniLight3D.new()
	light.position = base_pos + Vector3(0, 21.0, 0)
	light.light_color = Color(0.95, 0.97, 1.0)
	light.light_energy = 2.6
	light.omni_range = 68.0
	field_root.add_child(light)

func _build_goalpost(base_pos: Vector3, giant: bool) -> void:
	var post_col := Color8(250, 204, 21)
	var w := 8.0 if giant else 4.8
	var h := 9.0 if giant else 6.0
	_add_box(field_root, Vector3(0.35, 3.0, 0.35), base_pos + Vector3(0, 1.5, 0), post_col, true)
	_add_box(field_root, Vector3(w, 0.35, 0.35), base_pos + Vector3(0, 3.0, 0), post_col, true)
	_add_box(field_root, Vector3(0.3, h, 0.3), base_pos + Vector3(-w * 0.5, 3.0 + h * 0.5, 0), post_col, true)
	_add_box(field_root, Vector3(0.3, h, 0.3), base_pos + Vector3(w * 0.5, 3.0 + h * 0.5, 0), post_col, true)

func _build_ball_and_badges() -> void:
	_ball_mesh = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.44
	sm.height = 0.88
	_ball_mesh.mesh = sm
	_ball_mesh.scale = Vector3(0.82, 0.82, 1.58)
	_ball_mesh.material_override = _make_mat(Color8(255, 255, 0), true, 0.65) if GameState.high_contrast_visuals else _make_mat(Color8(194, 88, 12))
	actors_root.add_child(_ball_mesh)

	var laces := MeshInstance3D.new()
	var lbox := BoxMesh.new()
	lbox.size = Vector3(0.16, 0.10, 0.42)
	laces.mesh = lbox
	laces.material_override = _make_mat(Color(1, 1, 1), true)
	laces.position = Vector3(0, 0.40, 0)
	_ball_mesh.add_child(laces)

	_ball_shadow = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.55
	cm.bottom_radius = 0.55
	cm.height = 0.04
	_ball_shadow.mesh = cm
	_ball_shadow.material_override = _make_mat(Color(0, 0, 0, 0.5), true)
	actors_root.add_child(_ball_shadow)

	# Pass-Arc Trajectory Ribbon (ImmediateMesh)
	_pass_arc_imm = ImmediateMesh.new()
	_pass_arc_mesh = MeshInstance3D.new()
	_pass_arc_mesh.mesh = _pass_arc_imm
	_pass_arc_mat = _make_mat(Color8(56, 189, 248), true, 2.2)
	_pass_arc_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_pass_arc_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_pass_arc_mesh.material_override = _pass_arc_mat
	_pass_arc_mesh.visible = false
	actors_root.add_child(_pass_arc_mesh)

	# Pass Landing Target Ring + X on Turf
	_pass_target_ring = Node3D.new()
	_pass_target_mat = _make_mat(Color8(56, 189, 248), true, 2.4)
	_pass_target_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var ring_m := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 1.5
	torus.outer_radius = 2.15
	ring_m.mesh = torus
	ring_m.material_override = _pass_target_mat
	_pass_target_ring.add_child(ring_m)
	for angle in [45.0, -45.0]:
		var bar := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(2.4, 0.06, 0.24)
		bar.mesh = bm
		bar.material_override = _pass_target_mat
		bar.rotation_degrees.y = angle
		_pass_target_ring.add_child(bar)
	_pass_target_ring.visible = false
	actors_root.add_child(_pass_target_ring)

	for i in range(3):
		var lbl := Label.new()
		lbl.add_theme_font_size_override("font_size", 22)
		lbl.add_theme_color_override("font_color", Color8(250, 204, 21))
		lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		lbl.add_theme_constant_override("outline_size", 5)
		var pill := StyleBoxFlat.new()
		pill.bg_color = Color(0.05, 0.08, 0.14, 0.88)
		pill.border_color = Color(1.0, 1.0, 1.0, 0.30)
		pill.set_border_width_all(2)
		pill.set_corner_radius_all(6)
		pill.content_margin_left = 8.0
		pill.content_margin_right = 8.0
		pill.content_margin_top = 2.0
		pill.content_margin_bottom = 2.0
		lbl.add_theme_stylebox_override("normal", pill)
		lbl.visible = false
		receiver_overlay.add_child(lbl)
		_badge_labels.append(lbl)

	# 3D Pre-Snap Route Preview Mesh
	_route_preview_imm = ImmediateMesh.new()
	_route_preview_mesh = MeshInstance3D.new()
	_route_preview_mesh.mesh = _route_preview_imm
	_route_preview_mat = _make_mat(Color8(250, 204, 21), true, 2.0)
	_route_preview_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_route_preview_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_route_preview_mesh.material_override = _route_preview_mat
	_route_preview_mesh.visible = false
	field_root.add_child(_route_preview_mesh)

	# Screen-Edge Impact Flash Overlay
	_screen_flash_rect = ColorRect.new()
	_screen_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_screen_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_flash_rect.color = Color(1.0, 0.85, 0.2, 0.0)
	receiver_overlay.add_child(_screen_flash_rect)

	_build_stadium_weather()

func _build_stadium_weather() -> void:
	var preset_id: int = int(_opp_spec.get("weather", BlitzData.WeatherPreset.CLEAR))
	_apply_stadium_weather_preset(preset_id)

func _apply_stadium_weather_preset(preset_id: int) -> void:
	_weather_preset_id = preset_id
	var w: Dictionary = BlitzData.get_weather_preset(preset_id)
	_wind_x = float(w.get("wind_x", 0.0))

	var world_env := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env != null and world_env.environment != null:
		var env := world_env.environment
		env.ambient_light_color = w.get("ambient_color", Color(0.75, 0.84, 0.96))
		env.ambient_light_energy = float(w.get("ambient_energy", 0.95))
		env.fog_enabled = bool(w.get("fog_enabled", false))
		env.fog_light_color = w.get("fog_color", Color(0.65, 0.78, 0.95))
		env.fog_density = float(w.get("fog_density", 0.0))
	var sun := get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun != null:
		sun.light_energy = float(w.get("light_energy", 1.45))

	if _weather_particles != null and is_instance_valid(_weather_particles):
		_weather_particles.queue_free()
		_weather_particles = null

	var is_boss := bool(_opp_spec.get("is_boss", false))
	if preset_id == BlitzData.WeatherPreset.SNOW:
		var snow := CPUParticles3D.new()
		snow.position = Vector3(0.0, 22.0, -50.0)
		snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		snow.emission_box_extents = Vector3(28.0, 1.0, 62.0)
		snow.amount = 140
		snow.lifetime = 3.2
		snow.direction = Vector3(_wind_x * 0.12, -1.0, 0.05)
		snow.spread = 15.0
		snow.initial_velocity_min = 4.0
		snow.initial_velocity_max = 7.0
		snow.gravity = Vector3(_wind_x * 0.35, -1.5, 0.0)
		var bm := BoxMesh.new()
		bm.size = Vector3(0.22, 0.22, 0.22)
		snow.mesh = bm
		snow.material_override = _make_mat(Color(0.92, 0.96, 1.0, 0.85), true)
		field_root.add_child(snow)
		_weather_particles = snow
	elif preset_id == BlitzData.WeatherPreset.RAIN:
		var rain := CPUParticles3D.new()
		rain.position = Vector3(0.0, 22.0, -50.0)
		rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		rain.emission_box_extents = Vector3(28.0, 1.0, 62.0)
		rain.amount = 180
		rain.lifetime = 1.2
		rain.direction = Vector3(_wind_x * 0.08, -1.0, 0.0)
		rain.spread = 6.0
		rain.initial_velocity_min = 18.0
		rain.initial_velocity_max = 24.0
		rain.gravity = Vector3(_wind_x * 0.8, -12.0, 0.0)
		var rm := BoxMesh.new()
		rm.size = Vector3(0.06, 0.75, 0.06)
		rain.mesh = rm
		rain.material_override = _make_mat(Color(0.65, 0.82, 1.0, 0.65), true)
		field_root.add_child(rain)
		_weather_particles = rain
	elif is_boss:
		var embers := CPUParticles3D.new()
		embers.position = Vector3(0.0, 2.0, -50.0)
		embers.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		embers.emission_box_extents = Vector3(26.0, 1.0, 58.0)
		embers.amount = 90
		embers.lifetime = 2.6
		embers.direction = Vector3(0.0, 1.0, 0.0)
		embers.spread = 28.0
		embers.initial_velocity_min = 3.0
		embers.initial_velocity_max = 6.5
		embers.gravity = Vector3(0.0, 1.2, 0.0)
		var em := BoxMesh.new()
		em.size = Vector3(0.18, 0.18, 0.18)
		embers.mesh = em
		embers.material_override = _make_mat(Color8(249, 115, 22), true, 2.4)
		field_root.add_child(embers)
		_weather_particles = embers

func _ensure_playbook_scroll() -> void:
	if playbook_panel == null or play_buttons_box == null:
		return
	if play_buttons_box.get_parent() == playbook_panel:
		var scroll := ScrollContainer.new()
		scroll.follow_focus = true
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.custom_minimum_size = Vector2(900.0, 218.0)
		playbook_panel.remove_child(play_buttons_box)
		playbook_panel.add_child(scroll)
		scroll.add_child(play_buttons_box)

func _create_player_node(col: Color) -> Node3D:
	var rig: Node3D = PLAYER_RIG_SCENE.instantiate()
	actors_root.add_child(rig)
	rig.call("set_team_color", col)
	return rig

func _rebuild_playbook() -> void:
	for child in play_buttons_box.get_children():
		child.queue_free()
	var first_btn: Button = null
	var table: Array[Dictionary] = BlitzData.OFFENSE_PLAYS if is_player_offense else BlitzData.DEFENSE_PLAYS
	for play in table:
		var pid: int = int(play["id"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(215, 104)
		var vbox := VBoxContainer.new()
		vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		vbox.offset_left = 8.0
		vbox.offset_right = -8.0
		vbox.offset_top = 4.0
		vbox.offset_bottom = -4.0
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(vbox)

		var diag := PlayDiagram.new()
		diag.play_spec = play
		diag.is_offense = is_player_offense
		diag.custom_minimum_size = Vector2(196, 54)
		diag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(diag)

		var lbl := Label.new()
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", play["color"])
		lbl.text = "%s [%s]\n%s" % [play["name"], play["tag"], play["desc"]]
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(lbl)

		btn.focus_entered.connect(func() -> void:
			_preview_play_id = pid
			_update_route_preview(pid)
		)
		btn.mouse_entered.connect(func() -> void:
			_preview_play_id = pid
			_update_route_preview(pid)
		)
		btn.pressed.connect(func() -> void:
			if is_player_offense:
				selected_off_play = pid
			else:
				selected_def_play = pid
			_snap_ball()
		)
		play_buttons_box.add_child(btn)
		if first_btn == null:
			first_btn = btn
	if first_btn != null:
		first_btn.grab_focus()

func _yard_to_z(yard: float) -> float:
	if is_player_offense:
		return -clampf(yard, 0.0, 100.0)
	return -(100.0 - clampf(yard, 0.0, 100.0))

func _z_to_yard(z: float) -> float:
	if is_player_offense:
		return clampf(-z, 0.0, 100.0)
	return clampf(100.0 + z, 0.0, 100.0)

func _clear_actors() -> void:
	for p in offense:
		if p.has("node") and is_instance_valid(p["node"]):
			p["node"].queue_free()
	for d in defense:
		if d.has("node") and is_instance_valid(d["node"]):
			d["node"].queue_free()
	for fh in _flying_helmets:
		if fh.has("node") and is_instance_valid(fh["node"]):
			fh["node"].queue_free()
	_flying_helmets.clear()
	for sr in _shockwave_rings:
		if sr.has("node") and is_instance_valid(sr["node"]):
			sr["node"].queue_free()
	_shockwave_rings.clear()
	offense.clear()
	defense.clear()

func _setup_play() -> void:
	phase = Phase.PRE_SNAP
	playbook_panel.visible = true
	explosive_used_this_play = false
	_pass_thrown_this_play = false
	is_diving_offense = false
	_celebrating_td = false
	_first_down_pulsed_this_play = false
	_buffered_juke = 0.0
	_buffered_pass = 0.0
	_buffered_switch = 0.0
	_spin_burst_timer = 0.0
	_swat_timer = 0.0
	_hurdle_timer = 0.0
	_shove_timer = 0.0
	_p2_juke_timer = 0.0
	_p2_dive_vel = Vector3.ZERO
	_late_hit_combo = 0
	play_timer = 0.0
	dive_vel = Vector3.ZERO
	juke_timer = 0.0
	cpu_throw_timer = randf_range(1.2, 2.1)
	cpu_off_play = randi_range(0, BlitzData.OFFENSE_PLAYS.size() - 1)
	user_def_idx = 0
	_rebuild_playbook()
	_clear_actors()

	var los_z := _yard_to_z(los_yard)
	var fd_z := _yard_to_z(first_down_yard)
	_los_marker.position.z = los_z
	_fd_marker.position.z = fd_z
	_ai_def_mode = _get_ai_defense_tendency()
	if is_player_offense and _ai_def_mode != "BALANCED":
		var mode_msg := "DEF READ: BLITZING PASS!" if _ai_def_mode == "BLITZ_PASS" else ("DEF READ: STACKING BOX!" if _ai_def_mode == "STACK_BOX" else "DEF READ: SPY CONTAIN!")
		_show_callout(mode_msg)

	var dir := -1.0 if is_player_offense else 1.0 # -Z is player's downfield
	var off_col: Color = _arch_spec["color"] if is_player_offense else _opp_spec["color"]
	var def_col: Color = _opp_spec["color"] if is_player_offense else _arch_spec["color"]

	var off_spawns: Array[Dictionary] = [
		{"pos": Vector3(0.0, 0.0, los_z - 3.8 * dir), "role": "QB", "tag": "QB", "num": 7},
		{"pos": Vector3(-13.5, 0.0, los_z - 1.0 * dir), "role": "WR1", "tag": "[A]", "num": 81},
		{"pos": Vector3(13.5, 0.0, los_z - 1.0 * dir), "role": "WR2", "tag": "[Y]", "num": 88},
		{"pos": Vector3(-6.0, 0.0, los_z - 1.8 * dir), "role": "TE", "tag": "[B]", "num": 84},
		{"pos": Vector3(5.0, 0.0, los_z - 5.2 * dir), "role": "RB", "tag": "RB", "num": 34},
	]
	var off_nums: Array[int] = [12, 81, 88, 84, 24]
	for idx in range(off_spawns.size()):
		var sp: Dictionary = off_spawns[idx]
		var rig := _create_player_node(off_col)
		rig.call("set_jersey_number", int(sp["num"]))
		rig.position = sp["pos"]
		offense.append({"pos": sp["pos"], "spawn": sp["pos"], "wp_idx": 0, "vel": Vector3.ZERO, "knockback_vel": Vector3.ZERO, "knockback_timer": 0.0, "role": sp["role"], "tag": sp["tag"], "num": int(sp["num"]), "stun": 0.0, "node": rig})

	var def_spawns: Array[Vector3] = [
		Vector3(-2.5, 0.0, los_z + 2.6 * dir),
		Vector3(2.5, 0.0, los_z + 2.6 * dir),
		Vector3(-13.0, 0.0, los_z + 5.8 * dir),
		Vector3(13.0, 0.0, los_z + 5.8 * dir),
		Vector3(0.0, 0.0, los_z + 12.0 * dir),
	]
	var def_nums: Array[int] = [99, 52, 21, 27, 42]
	for di in range(def_spawns.size()):
		var dpos := def_spawns[di]
		var rig := _create_player_node(def_col)
		rig.call("set_jersey_number", def_nums[di])
		rig.position = dpos
		defense.append({"pos": dpos, "spawn": dpos, "vel": Vector3.ZERO, "knockback_vel": Vector3.ZERO, "knockback_timer": 0.0, "num": def_nums[di], "stun": 0.0, "node": rig})

	ball["pos"] = offense[0]["pos"] + Vector3(0, 1.3, 0)
	ball["vel"] = Vector3.ZERO
	ball["in_air"] = false
	ball["loose"] = false
	ball["carrier_team"] = "offense"
	ball["carrier_idx"] = 0
	ball["target_idx"] = -1

	_sync_visuals(0.0)
	_update_route_preview(selected_off_play if is_player_offense else selected_def_play)
	_update_hud()
	AudioManager.set_crowd_ambience_active(true)
	AudioManager.set_crowd_situation(down, los_yard, _crowd_excitement)
	if down == 4:
		AudioManager.queue_announcer_callout("FOURTH DOWN!")

func _update_route_preview(play_id: int) -> void:
	if _route_preview_mesh == null or _route_preview_imm == null:
		return
	if phase != Phase.PRE_SNAP or not is_player_offense or offense.size() < 5:
		_route_preview_mesh.visible = false
		return
	var play_spec := BlitzData.get_offense_play(play_id)
	var routes: Dictionary = play_spec.get("routes", {})
	var accent: Color = play_spec.get("color", Color8(250, 204, 21))
	_route_preview_mat.albedo_color = Color(accent.r, accent.g, accent.b, 0.85)
	_route_preview_mat.emission = accent
	_route_preview_imm.clear_surfaces()
	_route_preview_imm.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for idx in range(1, 5):
		var wps: Array = routes.get(idx, [])
		if wps.is_empty():
			continue
		var pts: Array[Vector3] = [Vector3(offense[idx]["spawn"].x, 0.10, offense[idx]["spawn"].z)]
		for wp in wps:
			var v: Vector2 = wp
			var flip_x := -v.x if _play_flipped else v.x
			var pt := _clamp_to_field(offense[idx]["spawn"] + Vector3(flip_x, 0.0, -v.y))
			pt.y = 0.10
			pts.append(pt)
		for s in range(pts.size() - 1):
			var a := pts[s]
			var b := pts[s + 1]
			var dir := (b - a)
			dir.y = 0.0
			if dir.length() < 0.05:
				continue
			var perp := Vector3(-dir.z, 0.0, dir.x).normalized() * 0.22
			_route_preview_imm.surface_add_vertex(a - perp)
			_route_preview_imm.surface_add_vertex(a + perp)
			_route_preview_imm.surface_add_vertex(b + perp)
			_route_preview_imm.surface_add_vertex(a - perp)
			_route_preview_imm.surface_add_vertex(b + perp)
			_route_preview_imm.surface_add_vertex(b - perp)
		# Arrowhead at route end
		if pts.size() >= 2:
			var tip := pts[pts.size() - 1]
			var prev := pts[pts.size() - 2]
			var f := (tip - prev)
			f.y = 0.0
			if f.length() > 0.05:
				f = f.normalized()
				var side := Vector3(-f.z, 0.0, f.x) * 0.75
				_route_preview_imm.surface_add_vertex(tip + f * 1.1)
				_route_preview_imm.surface_add_vertex(tip - f * 0.2 - side)
				_route_preview_imm.surface_add_vertex(tip - f * 0.2 + side)
	_route_preview_imm.surface_end()
	_route_preview_mesh.visible = true

func _snap_ball() -> void:
	if phase != Phase.PRE_SNAP:
		return
	if is_player_offense:
		_record_user_play(selected_off_play)
	phase = Phase.LIVE_PLAY
	clock_stopped = false
	playbook_panel.visible = false
	if _route_preview_mesh != null:
		_route_preview_mesh.visible = false
	AudioManager.play_whistle()
	_show_callout("HIKE!" if is_player_offense else "BLITZ 'EM!")
	_complete_practice_step("snap")

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	if _urgency_flash_timer > 0.0:
		_urgency_flash_timer = maxf(0.0, _urgency_flash_timer - delta)
	if sig_cooldown > 0.0:
		sig_cooldown = maxf(0.0, sig_cooldown - delta)
	if sig_timer > 0.0:
		sig_timer = maxf(0.0, sig_timer - delta)
	if super_blitz_timer > 0.0:
		super_blitz_timer = maxf(0.0, super_blitz_timer - delta)
	if mega_dive_timer > 0.0:
		mega_dive_timer = maxf(0.0, mega_dive_timer - delta)
	if gamebreaker_active > 0.0:
		gamebreaker_active = maxf(0.0, gamebreaker_active - delta)
	if on_fire_timer > 0.0:
		on_fire_timer = maxf(0.0, on_fire_timer - delta)
	if juke_timer > 0.0:
		juke_timer = maxf(0.0, juke_timer - delta)
	if _spin_burst_timer > 0.0:
		_spin_burst_timer = maxf(0.0, _spin_burst_timer - delta)
	if _swat_timer > 0.0:
		_swat_timer = maxf(0.0, _swat_timer - delta)
	if _hurdle_timer > 0.0:
		_hurdle_timer = maxf(0.0, _hurdle_timer - delta)
	if _shove_timer > 0.0:
		_shove_timer = maxf(0.0, _shove_timer - delta)
	if _p2_juke_timer > 0.0:
		_p2_juke_timer = maxf(0.0, _p2_juke_timer - delta)
	if _buffered_juke > 0.0:
		_buffered_juke = maxf(0.0, _buffered_juke - delta)
	if _buffered_pass > 0.0:
		_buffered_pass = maxf(0.0, _buffered_pass - delta)
	if _buffered_switch > 0.0:
		_buffered_switch = maxf(0.0, _buffered_switch - delta)

	if Input.is_action_just_pressed("action_juke"):
		_buffered_juke = 0.14
	if Input.is_action_just_pressed("action_pass"):
		_buffered_pass = 0.14
	if Input.is_action_just_pressed("action_switch"):
		_buffered_switch = 0.14

	if _jumbotron_flash_timer > 0.0:
		_jumbotron_flash_timer = maxf(0.0, _jumbotron_flash_timer - delta)
		if _jumbotron_flash_timer <= 0.0 and _jumbotron_border_mat != null:
			_jumbotron_border_mat.albedo_color = _arch_spec["color"]
			_jumbotron_border_mat.emission_enabled = false
			_jumbotron_border.scale = Vector3.ONE
	_jumbotron_ticker_timer += delta
	if _jumbotron_ticker_timer >= 3.0:
		_jumbotron_ticker_timer = 0.0
		_jumbotron_ticker_idx = (_jumbotron_ticker_idx + 1) % 3
	if _fd_flash_timer > 0.0:
		_fd_flash_timer = maxf(0.0, _fd_flash_timer - delta)
		var fd_mat := _fd_marker.material_override as StandardMaterial3D
		if _fd_flash_timer <= 0.0 and fd_mat != null:
			fd_mat.albedo_color = Color8(250, 204, 21)
			fd_mat.emission_enabled = false
			_fd_marker.scale = Vector3.ONE
	if _screen_flash_timer > 0.0 and _screen_flash_rect != null:
		_screen_flash_timer = maxf(0.0, _screen_flash_timer - delta)
		var sc: Color = _screen_flash_rect.color
		sc.a = (_screen_flash_timer / 0.25) * 0.24
		_screen_flash_rect.color = sc
	if _camera_fov_punch > 0.0:
		_camera_fov_punch = maxf(0.0, _camera_fov_punch - delta * 18.0)

	if shake_trauma > 0.0:
		shake_trauma = maxf(0.0, shake_trauma - delta * 2.2)

	if hit_stop_timer > 0.0:
		hit_stop_timer = maxf(0.0, hit_stop_timer - delta)
		_sync_visuals(0.0)
		return

	if phase == Phase.LIVE_PLAY:
		_step_live_play(delta)
	elif phase == Phase.KICK_RETURN:
		_step_kick_return(delta)
	elif phase == Phase.PLAY_OVER:
		_step_post_whistle(delta)
	elif phase == Phase.FG_KICK:
		_step_fg_kick(delta)

	_sync_visuals(delta)
	_update_hud()

func _spawn_impact_burst(pos: Vector3, spark_col: Color, count: int = 22, big: bool = false) -> void:
	# Turf dust + bright impact sparks (CPUParticles3D works reliably in GL Compatibility)
	for pass_idx in range(2):
		var p := CPUParticles3D.new()
		p.position = pos + Vector3(0.0, 0.7, 0.0)
		p.emitting = true
		p.one_shot = true
		p.explosiveness = 0.95
		p.amount = count if pass_idx == 0 else maxi(10, count / 2)
		p.lifetime = 0.65 if big else 0.45
		p.direction = Vector3(0.0, 1.0, 0.0)
		p.spread = 80.0
		p.initial_velocity_min = 6.0 if big else 4.0
		p.initial_velocity_max = 16.0 if big else 10.5
		p.gravity = Vector3(0.0, -24.0, 0.0)
		p.scale_amount_min = 0.7
		p.scale_amount_max = 1.5 if big else 1.1
		var bm := BoxMesh.new()
		bm.size = Vector3(0.24, 0.24, 0.24) if pass_idx == 0 else Vector3(0.32, 0.32, 0.32)
		p.mesh = bm
		var col := spark_col if pass_idx == 0 else Color8(101, 67, 33)
		p.material_override = _make_mat(col, pass_idx == 0, 2.0 if pass_idx == 0 else 0.0)
		actors_root.add_child(p)
		get_tree().create_timer(p.lifetime + 0.15).timeout.connect(func() -> void:
			if is_instance_valid(p):
				p.queue_free()
		)

func _knock_off_helmet(player_dict: Dictionary, team_col: Color, impulse: Vector3) -> void:
	var rig: Node3D = player_dict["node"]
	rig.call("set_helmet_visible", false)
	var h := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.36
	sm.height = 0.70
	h.mesh = sm
	h.material_override = _make_mat(team_col)
	h.position = player_dict["pos"] + Vector3(0.0, 1.9, 0.0)
	actors_root.add_child(h)
	_flying_helmets.append({
		"node": h,
		"vel": impulse + Vector3(randf_range(-4.0, 4.0), randf_range(9.0, 13.5), randf_range(-4.0, 4.0)),
		"spin": Vector3(randf_range(8.0, 15.0), randf_range(6.0, 12.0), randf_range(8.0, 15.0)),
	})

func _step_flying_helmets(delta: float) -> void:
	for i in range(_flying_helmets.size() - 1, -1, -1):
		var fh: Dictionary = _flying_helmets[i]
		var n: MeshInstance3D = fh["node"]
		if not is_instance_valid(n):
			_flying_helmets.remove_at(i)
			continue
		var v: Vector3 = fh["vel"]
		v.y -= 26.0 * delta
		n.position += v * delta
		if n.position.y <= 0.36:
			n.position.y = 0.36
			v.y = absf(v.y) * 0.42
			v.x *= 0.75
			v.z *= 0.75
		fh["vel"] = v
		n.rotation += fh["spin"] * delta

func _step_knockbacks(delta: float) -> void:
	for group in [offense, defense]:
		for p in group:
			var kt: float = float(p.get("knockback_timer", 0.0))
			if kt > 0.0:
				p["knockback_timer"] = maxf(0.0, kt - delta)
				var kv: Vector3 = p["knockback_vel"]
				p["pos"] = _clamp_to_field(p["pos"] + kv * delta)
				p["knockback_vel"] = kv.lerp(Vector3.ZERO, minf(1.0, delta * 5.5))
				p["vel"] = p["knockback_vel"]

func _spawn_shockwave_ring(pos: Vector3, col: Color) -> void:
	var mi := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.8
	torus.outer_radius = 1.25
	mi.mesh = torus
	var mat := _make_mat(Color(col.r, col.g, col.b, 0.9), true, 2.4)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	mi.position = Vector3(pos.x, 0.12, pos.z)
	actors_root.add_child(mi)
	_shockwave_rings.append({"node": mi, "mat": mat, "t": 0.0, "col": col})

func _step_shockwave_rings(delta: float) -> void:
	for i in range(_shockwave_rings.size() - 1, -1, -1):
		var sr: Dictionary = _shockwave_rings[i]
		var n: MeshInstance3D = sr["node"]
		if not is_instance_valid(n):
			_shockwave_rings.remove_at(i)
			continue
		var t: float = float(sr["t"]) + delta
		sr["t"] = t
		var frac := t / 0.42
		if frac >= 1.0:
			n.queue_free()
			_shockwave_rings.remove_at(i)
			continue
		var sc := 1.0 + frac * 5.5
		n.scale = Vector3(sc, 1.0, sc)
		var mat: StandardMaterial3D = sr["mat"]
		var col: Color = sr["col"]
		mat.albedo_color = Color(col.r, col.g, col.b, (1.0 - frac) * 0.85)

func _get_camera_move_3d(move_2d: Vector2) -> Vector3:
	if is_player_offense:
		return Vector3(move_2d.x, 0.0, move_2d.y)
	# Defense camera faces +Z (180 deg yaw), so screen-left/up map to +X/+Z
	return Vector3(-move_2d.x, 0.0, -move_2d.y)

func _step_post_whistle(delta: float) -> void:
	phase_delay -= delta
	_step_knockbacks(delta)
	_step_flying_helmets(delta)
	_step_shockwave_rings(delta)

	var move_2d := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var move_3d := _get_camera_move_3d(move_2d)
	var actor: Dictionary = offense[int(ball["carrier_idx"])] if is_player_offense else defense[user_def_idx]
	if _buffered_juke > 0.0 and juke_timer <= 0.0:
		_buffered_juke = 0.0
		juke_timer = 0.45
		var dir := move_3d if move_3d.length() > 0.1 else Vector3(0, 0, -1.0 if is_player_offense else 1.0)
		dive_vel = dir.normalized() * 44.0
		AudioManager.play_pass()
		if not is_player_offense:
			_complete_practice_step("dive_tackle")

	var target_vel := dive_vel if juke_timer > 0.1 else move_3d * 26.0
	var cur_vel: Vector3 = actor["vel"]
	var vel := target_vel if juke_timer > 0.1 else cur_vel.lerp(target_vel, minf(1.0, delta * 18.0))
	var next_pos := _clamp_to_field(actor["pos"] + vel * delta)
	if juke_timer > 0.05:
		var p := clampf(juke_timer / 0.45, 0.0, 1.0)
		next_pos.y = sin(p * PI) * 1.65
	else:
		next_pos.y = 0.0
	actor["vel"] = vel
	actor["pos"] = next_pos

	if juke_timer > 0.0 or Input.is_action_pressed("action_turbo"):
		var opponents := defense if is_player_offense else offense
		var opp_col: Color = _opp_spec["color"] if is_player_offense else _arch_spec["color"]
		for opp in opponents:
			if bool(opp.get("late_hit", false)):
				continue
			if Vector3(actor["pos"].x, 0.0, actor["pos"].z).distance_to(Vector3(opp["pos"].x, 0.0, opp["pos"].z)) <= 3.5:
				opp["late_hit"] = true
				opp["stun"] = 2.2
				var hit_dir: Vector3 = opp["pos"] - actor["pos"]
				hit_dir.y = 0.0
				var impulse: Vector3 = hit_dir.normalized() * 24.0 if hit_dir.length() > 0.1 else Vector3(0, 0, -24.0)
				opp["knockback_vel"] = impulse
				opp["knockback_timer"] = 0.45
				opp["node"].call("trigger_hit_flash")
				_knock_off_helmet(opp, opp_col, impulse * 0.4)
				_spawn_impact_burst(opp["pos"], Color8(239, 68, 68), 32, true)
				_spawn_shockwave_ring(opp["pos"], Color8(239, 68, 68))
				_crowd_excitement = 1.0
				_late_hit_combo += 1
				match_late_hits += 1
				GameState.total_late_hits += 1
				GameState.save_meta()
				_apply_impact_feel(0.90, 0.09)
				_flash_screen(Color8(239, 68, 68))
				AudioManager.play_heavy_hit()
				_rumble(0.80, 0.95, 0.28)
				if _late_hit_combo >= 3:
					_show_callout("DOGPILE x%d! UNSTOPPABLE!" % _late_hit_combo)
				elif _late_hit_combo == 2:
					_show_callout("LATE HIT x2! BODY SLAM!")
				else:
					_show_callout("LATE HIT! NO FLAGS ALLOWED!")

	if phase_delay <= 0.0:
		if _pending_pat:
			_pending_pat = false
			phase = Phase.PAT_CHOICE
			_pat_panel.visible = true
			_pat_kick_btn.grab_focus()
		elif _pending_kickoff:
			_pending_kickoff = false
			_start_kickoff(_pending_kickoff_to_player, false, randf_range(2.0, 12.0))
		else:
			_setup_play()

func _step_live_play(delta: float) -> void:
	play_timer += delta
	quarter_clock -= delta
	_crowd_excitement = maxf(0.0, _crowd_excitement - delta * 0.45)
	_step_flying_helmets(delta)
	_step_knockbacks(delta)
	_step_shockwave_rings(delta)
	if on_fire_timer > 0.0 or GameState.has_relic(BlitzData.RelicId.PERMANENT_ON_FIRE):
		_fire_trail_timer -= delta
		if _fire_trail_timer <= 0.0:
			_fire_trail_timer = 0.10
			_spawn_impact_burst(ball["pos"] - Vector3(0, 0.8, 0), Color8(249, 115, 22), 6, false)
	elif Input.is_action_pressed("action_turbo") and turbo > 0.0:
		_turbo_dust_timer -= delta
		if _turbo_dust_timer <= 0.0:
			_turbo_dust_timer = 0.12
			var carrier_p: Vector3 = offense[int(ball["carrier_idx"])]["pos"] if is_player_offense else defense[user_def_idx]["pos"]
			_spawn_impact_burst(carrier_p - Vector3(0, 0.4, 0), Color8(148, 163, 184), 4, false)
	if quarter_clock <= 0.0:
		_advance_quarter()
		if phase == Phase.MATCH_OVER:
			return
	elif quarter == 2 and not _two_min_warned_q2 and quarter_clock <= TWO_MINUTE_THRESHOLD:
		_two_min_warned_q2 = true
		_trigger_two_minute_warning()
	elif quarter == 4 and not _two_min_warned_q4 and quarter_clock <= TWO_MINUTE_THRESHOLD:
		_two_min_warned_q4 = true
		_trigger_two_minute_warning()

	var move_2d := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var move_3d := _get_camera_move_3d(move_2d)
	var using_turbo := Input.is_action_pressed("action_turbo")
	if GameState.has_relic(BlitzData.RelicId.PERMANENT_ON_FIRE) or gamebreaker_active > 0.0 or on_fire_timer > 0.0 or super_blitz_timer > 0.0:
		turbo = 100.0
		using_turbo = true
	elif using_turbo and turbo > 0.0:
		turbo = maxf(0.0, turbo - delta * 32.0)
	elif GameState.active_curse != BlitzData.CurseId.GLASS_CANNON:
		using_turbo = false
		turbo = minf(100.0, turbo + delta * 18.0)
	else:
		using_turbo = false

	if super_blitz_timer <= 0.0:
		_add_blitz_charge(delta * 6.5)

	if Input.is_action_just_pressed("action_signature"):
		if blitz_meter >= 100.0:
			_activate_super_blitz()
		elif gamebreaker >= 100.0:
			gamebreaker = 0.0
			gamebreaker_active = 6.0
			add_trauma(0.70)
			AudioManager.play_touchdown()
			AudioManager.trigger_crowd_swell(0.55)
			_show_callout("GAMEBREAKER ACTIVATED!")
		elif sig_cooldown <= 0.0:
			var cd := float(_arch_spec["signature_cooldown"])
			if GameState.has_duo(BlitzData.DuoRelicId.PINBALL_FORTRESS):
				cd *= 0.65
			sig_cooldown = cd
			sig_timer = float(_arch_spec["signature_duration"])
			add_trauma(0.55)
			_show_callout(String(_arch_spec["signature_name"]) + "!")
			if int(_arch_spec["id"]) == BlitzData.ArchetypeId.ENFORCER or int(_arch_spec["id"]) == BlitzData.ArchetypeId.IRON_LEGEND:
				var origin: Vector3 = offense[int(ball["carrier_idx"])]["pos"] if is_player_offense else defense[user_def_idx]["pos"]
				_blast_group(defense if is_player_offense else offense, origin, 14.0)

	if is_player_offense:
		_step_player_offense(delta, move_3d, using_turbo)
	else:
		_step_player_defense(delta, move_3d, using_turbo)

func _get_user_speed(using_turbo: bool) -> float:
	var spd: float = float(_arch_spec["turbo_speed"] if using_turbo else _arch_spec["base_speed"]) * YARD_SCALE
	if GameState.has_relic(BlitzData.RelicId.PERMANENT_ON_FIRE):
		spd *= 1.18
	if GameState.has_duo(BlitzData.DuoRelicId.WARP_INFERNO) and on_fire_timer > 0.0:
		spd *= 1.30
	elif on_fire_timer > 0.0:
		spd *= 1.22
	if GameState.active_curse == BlitzData.CurseId.SUDDEN_DEATH:
		spd *= 1.25
	if sig_timer > 0.0 or gamebreaker_active > 0.0:
		spd *= 1.25
	if super_blitz_timer > 0.0:
		spd *= 1.32
	if GameState.active_halftime_chaos == BlitzData.HalftimeChaosId.LOW_GRAVITY:
		spd *= 1.20
	return spd

func _get_separation_force(group: Array[Dictionary], idx: int, min_dist: float = 2.4) -> Vector3:
	var push := Vector3.ZERO
	var me: Vector3 = group[idx]["pos"]
	for j in range(group.size()):
		if j == idx:
			continue
		var diff: Vector3 = me - group[j]["pos"]
		diff.y = 0.0
		var d: float = diff.length()
		if d > 0.01 and d < min_dist:
			push += diff.normalized() * ((min_dist - d) / min_dist)
	return push

func _find_nearest_opponent(pos: Vector3, opponents: Array[Dictionary]) -> int:
	var best_i := -1
	var best_d := 99999.0
	for i in range(opponents.size()):
		if float(opponents[i]["stun"]) > 0.0:
			continue
		var d := pos.distance_to(opponents[i]["pos"])
		if d < best_d:
			best_d = d
			best_i = i
	return best_i

func _step_player_offense(delta: float, move_3d: Vector3, using_turbo: bool) -> void:
	var c_idx: int = int(ball["carrier_idx"])
	var spd := _get_user_speed(using_turbo)

	if _buffered_juke > 0.0 and juke_timer <= 0.0:
		_buffered_juke = 0.0
		if blitz_meter >= 100.0 and _activate_mega_dive(move_3d):
			return
		if not bool(ball["in_air"]) and not bool(ball["loose"]) and c_idx == 0 and _z_to_yard(offense[0]["pos"].z) <= los_yard + 2.0:
			_throw_pass(3)
			return
		juke_timer = 0.45
		if bool(ball["in_air"]):
			is_diving_offense = true
			AudioManager.play_pass()
			_show_callout("DIVING CATCH!")
		elif using_turbo:
			is_diving_offense = true
			var d_dir := move_3d if move_3d.length() > 0.1 else Vector3(0.0, 0.0, -1.0)
			dive_vel = d_dir.normalized() * (spd * 1.40)
			AudioManager.play_pass()
			_show_callout("AIRBORNE DIVE!")
		else:
			is_diving_offense = false
			_spin_burst_timer = 0.28
			AudioManager.play_ui_move()
			_show_callout("SPIN JUKE!")
			_complete_practice_step("spin_hurdle")

	if juke_timer <= 0.0:
		is_diving_offense = false

	if not bool(ball["in_air"]) and not bool(ball["loose"]) and String(ball["carrier_team"]) == "offense":
		var carrier: Dictionary = offense[c_idx]
		var spin_mult := 1.24 if _spin_burst_timer > 0.0 else (1.16 if _hurdle_timer > 0.0 else 1.0)
		var target_vel := dive_vel if (is_diving_offense and juke_timer > 0.08) else move_3d * (spd * spin_mult)
		var cur_vel: Vector3 = carrier["vel"]
		var step_vel := target_vel if (is_diving_offense and juke_timer > 0.08) else cur_vel.lerp(target_vel, minf(1.0, delta * 18.0))
		var pos: Vector3 = _clamp_to_field(carrier["pos"] + step_vel * delta)
		if is_diving_offense and juke_timer > 0.05:
			pos.y = sin(clampf(juke_timer / 0.45, 0.0, 1.0) * PI) * 1.45
		elif _hurdle_timer > 0.0:
			pos.y = sin(clampf(_hurdle_timer / 0.38, 0.0, 1.0) * PI) * 2.15
		else:
			pos.y = 0.0
		if absf(pos.x) >= FIELD_HALF_W - 1.2:
			if GameState.has_relic(BlitzData.RelicId.BUMPER_WALLS):
				pos.z -= 1.8
			elif GameState.active_halftime_chaos == BlitzData.HalftimeChaosId.BUMPER_TURF:
				pos.x = clampf(pos.x + (-3.0 if pos.x > 0 else 3.0), -FIELD_HALF_W + 1.5, FIELD_HALF_W - 1.5)
				_blast_group(defense, pos, 9.0)
			elif is_two_minute_drill() and absf(pos.x) >= FIELD_HALF_W - 1.05:
				carrier["pos"] = pos
				ball["pos"] = pos + Vector3(0, 1.3, 0)
				_handle_out_of_bounds(pos)
				return
		carrier["vel"] = step_vel
		carrier["pos"] = pos
		ball["pos"] = pos + Vector3(0, 1.3, 0)

		if c_idx == 0 and _z_to_yard(pos.z) <= los_yard + 4.0:
			if _buffered_pass > 0.0:
				_buffered_pass = 0.0
				_throw_pass(1)
			elif _buffered_switch > 0.0:
				_buffered_switch = 0.0
				_throw_pass(2)
		else:
			if _buffered_pass > 0.0:
				_buffered_pass = 0.0
				_throw_lateral()
			elif _buffered_switch > 0.0 and _hurdle_timer <= 0.0 and juke_timer <= 0.0:
				_buffered_switch = 0.0
				if using_turbo:
					var stiff_i := _find_nearest_opponent(pos, defense)
					if stiff_i >= 0 and defense[stiff_i]["pos"].distance_to(pos) <= 3.8:
						var sd: Dictionary = defense[stiff_i]
						var s_dir: Vector3 = (sd["pos"] - pos)
						s_dir.y = 0.0
						sd["knockback_vel"] = (s_dir.normalized() if s_dir.length() > 0.05 else Vector3(0, 0, -1)) * 22.0
						sd["knockback_timer"] = 0.36
						sd["stun"] = 1.1
						sd["node"].call("trigger_hit_flash")
						offense[c_idx]["node"].call("trigger_stiff_arm")
						_spawn_impact_burst(sd["pos"], Color8(250, 204, 21), 18, true)
						shake_trauma = maxf(shake_trauma, 0.45)
						AudioManager.play_tackle()
						_rumble(0.45, 0.70, 0.18)
						_show_callout("STIFF ARM!")
					else:
						_hurdle_timer = 0.38
						AudioManager.play_ui_move()
						_show_callout("HURDLE!")
				else:
					_hurdle_timer = 0.38
					AudioManager.play_ui_move()
					_show_callout("HURDLE!")

	var qb_past_los := _z_to_yard(offense[0]["pos"].z) > los_yard + 1.5
	var base_off_spd: float = float(_arch_spec["base_speed"]) * YARD_SCALE * 0.90
	for i in range(1, offense.size()):
		if i == c_idx and not bool(ball["in_air"]) and not bool(ball["loose"]):
			continue
		var p: Dictionary = offense[i]
		if float(p["stun"]) > 0.0:
			p["stun"] = maxf(0.0, float(p["stun"]) - delta)
			p["vel"] = Vector3.ZERO
			continue
		var desired_dir := Vector3.ZERO
		if bool(ball["loose"]):
			desired_dir = (Vector3(ball["pos"].x, 0.0, ball["pos"].z) - p["pos"]).normalized()
		elif bool(ball["in_air"]) and i == int(ball["target_idx"]):
			var to_end: Vector3 = (Vector3(ball["end_pos"].x, 0.0, ball["end_pos"].z) - Vector3(p["pos"])).normalized()
			desired_dir = (to_end * 0.55 + move_3d * 0.45).normalized() if move_3d.length() > 0.1 else to_end
		elif c_idx != 0 and not bool(ball["in_air"]):
			# Downfield blocking after catch
			var blk_i := _find_nearest_opponent(p["pos"], defense)
			if blk_i >= 0:
				var d_opp: Dictionary = defense[blk_i]
				desired_dir = (d_opp["pos"] - p["pos"]).normalized()
				if p["pos"].distance_to(d_opp["pos"]) <= 2.1:
					d_opp["stun"] = 0.55
					_spawn_impact_burst((p["pos"] + d_opp["pos"]) * 0.5, Color8(250, 204, 21), 8, false)
		elif i == 3 and c_idx == 0 and not qb_past_los and play_timer < 1.0:
			# TE chip-block on nearby pass rusher before releasing
			var chip_i := _find_nearest_opponent(offense[0]["pos"], defense)
			if chip_i >= 0 and defense[chip_i]["pos"].distance_to(offense[0]["pos"]) < 6.5:
				var chip_r: Dictionary = defense[chip_i]
				desired_dir = (chip_r["pos"] - p["pos"]).normalized()
				if p["pos"].distance_to(chip_r["pos"]) <= 2.1:
					chip_r["stun"] = 0.70
					_spawn_impact_burst((p["pos"] + chip_r["pos"]) * 0.5, Color8(250, 204, 21), 10, false)
			else:
				desired_dir = _get_waypoint_route_dir(selected_off_play, p, i, -1.0)
		elif i == 4 and c_idx == 0 and not qb_past_los and play_timer < 2.6:
			# RB pass-protection trench block
			var rusher_i := _find_nearest_opponent(offense[0]["pos"], defense)
			if rusher_i >= 0 and defense[rusher_i]["pos"].distance_to(offense[0]["pos"]) < 14.0:
				var rusher: Dictionary = defense[rusher_i]
				desired_dir = (rusher["pos"] - p["pos"]).normalized()
				if p["pos"].distance_to(rusher["pos"]) <= 2.2:
					if randf() < 0.30 and float(rusher.get("knockback_timer", 0.0)) <= 0.0:
						var pk_dir: Vector3 = (rusher["pos"] - p["pos"]).normalized()
						rusher["knockback_vel"] = pk_dir * 16.0
						rusher["knockback_timer"] = 0.35
						rusher["stun"] = 1.4
						rusher["node"].call("trigger_hit_flash")
						_spawn_impact_burst((p["pos"] + rusher["pos"]) * 0.5, Color8(250, 204, 21), 16, true)
						_show_callout("PANCAKE BLOCK!")
					else:
						rusher["stun"] = 0.65
						_spawn_impact_burst((p["pos"] + rusher["pos"]) * 0.5, Color8(250, 204, 21), 10, false)
			else:
				desired_dir = _get_waypoint_route_dir(selected_off_play, p, i, -1.0)
		else:
			desired_dir = _get_waypoint_route_dir(selected_off_play, p, i, -1.0)

		desired_dir = (desired_dir + _get_separation_force(offense, i) * 0.65).normalized()
		var target_spd := base_off_spd * (1.35 if (bool(ball["in_air"]) and is_diving_offense and i == int(ball["target_idx"])) else 1.0)
		var r_vel: Vector3 = desired_dir * target_spd
		p["vel"] = r_vel
		p["pos"] = _clamp_to_field(p["pos"] + r_vel * delta)

	_step_ball_flight_and_fumble(delta)
	if phase != Phase.LIVE_PLAY:
		return

	var def_speed: float = float(_opp_spec["defense_speed"]) * YARD_SCALE
	if GameState.active_curse == BlitzData.CurseId.BLOOD_PACT:
		def_speed *= 1.35
	var def_tackle_r: float = float(_opp_spec["tackle_radius"]) * RADIUS_SCALE
	var ball_flat: Vector3 = Vector3(ball["pos"].x, 0.0, ball["pos"].z)
	var play_open: bool = bool(ball["in_air"]) or bool(ball["loose"]) or c_idx != 0 or qb_past_los
	var pursuit_target: Vector3 = Vector3(ball["end_pos"].x, 0.0, ball["end_pos"].z) if bool(ball["in_air"]) else ball_flat

	var p2_move_2d := Input.get_vector("p2_move_left", "p2_move_right", "p2_move_up", "p2_move_down") if GameState.is_two_player else Vector2.ZERO
	var p2_move_3d := Vector3(-p2_move_2d.x, 0.0, -p2_move_2d.y)
	if GameState.is_two_player:
		if Input.is_action_just_pressed("p2_switch"):
			var best_sw := 0
			var best_sw_d := 99999.0
			for si in range(defense.size()):
				var sd: float = defense[si]["pos"].distance_to(ball_flat)
				if sd < best_sw_d and si != user_def_idx:
					best_sw_d = sd
					best_sw = si
			user_def_idx = best_sw
			defense[user_def_idx]["node"].call("trigger_switch_pulse")
		if Input.is_action_just_pressed("p2_juke") and _p2_juke_timer <= 0.0:
			_p2_juke_timer = 0.40
			var p2_d: Vector3 = p2_move_3d if p2_move_3d.length() > 0.1 else (ball_flat - defense[user_def_idx]["pos"]).normalized()
			_p2_dive_vel = p2_d.normalized() * 44.0

	for di in range(defense.size()):
		var d: Dictionary = defense[di]
		if float(d["stun"]) > 0.0:
			d["stun"] = maxf(0.0, float(d["stun"]) - delta)
			d["vel"] = Vector3.ZERO
			continue
		if GameState.is_two_player and di == user_def_idx:
			var p2_spd := def_speed * (1.35 if Input.is_action_pressed("p2_turbo") else 1.05)
			var p2_vel := _p2_dive_vel if _p2_juke_timer > 0.1 else p2_move_3d * p2_spd
			d["vel"] = p2_vel
			d["pos"] = _clamp_to_field(d["pos"] + p2_vel * delta)
			if not bool(ball["in_air"]) and not bool(ball["loose"]) and gamebreaker_active <= 0.0 and d["pos"].distance_to(ball_flat) <= def_tackle_r * (1.35 if _p2_juke_timer > 0.0 else 1.0):
				_handle_tackle(d, _p2_juke_timer > 0.0)
				return
			continue
		var d_target := pursuit_target
		var spd_mult := 1.0
		if not play_open:
			if _ai_def_mode == "BLITZ_PASS":
				if di <= 2:
					var lane_x := float(di - 1) * 1.3
					d_target = ball_flat + Vector3(lane_x, 0.0, 0.0)
					spd_mult = 1.04
				elif di == 3:
					d_target = offense[1]["pos"] + Vector3(0.0, 0.0, -2.6)
					spd_mult = 0.94
				else:
					var los_z := _yard_to_z(los_yard)
					d_target = Vector3(clampf(ball_flat.x * 0.5, -10.0, 10.0), 0.0, minf(los_z - 16.0, ball_flat.z - 13.0))
					spd_mult = 0.95
			elif _ai_def_mode == "STACK_BOX":
				if di <= 3:
					d_target = ball_flat + Vector3(float(di - 1) * 1.1, 0.0, 0.0)
					spd_mult = 1.02
				else:
					var los_z := _yard_to_z(los_yard)
					d_target = Vector3(ball_flat.x * 0.4, 0.0, los_z - 7.0)
					spd_mult = 0.96
			elif _ai_def_mode == "CONTAIN_TRICK":
				if di <= 1:
					d_target = ball_flat + Vector3(-1.8 if di == 0 else 1.8, 0.0, 0.0)
					spd_mult = 0.96
				elif di == 4:
					var los_z := _yard_to_z(los_yard)
					d_target = Vector3(ball_flat.x, 0.0, los_z - 4.0)
					spd_mult = 0.98
				else:
					var wr_idx := 1 if di == 2 else 2
					d_target = offense[wr_idx]["pos"] + Vector3(0.0, 0.0, -3.2)
					spd_mult = 0.92
			elif di <= 1:
				# Pass rushers attack QB with slight lane offset
				var lane_x := -1.4 if di == 0 else 1.4
				d_target = ball_flat + Vector3(lane_x, 0.0, 0.0)
				spd_mult = 0.94
			elif di == 2 or di == 3:
				# Corners shadow WR1 / WR2 with a 3.6-yd cushion
				var wr_idx := 1 if di == 2 else 2
				d_target = offense[wr_idx]["pos"] + Vector3(0.0, 0.0, -3.6)
				spd_mult = 0.90
			else:
				# Safety roams deep middle
				var los_z := _yard_to_z(los_yard)
				d_target = Vector3(clampf(ball_flat.x * 0.5, -10.0, 10.0), 0.0, minf(los_z - 15.0, ball_flat.z - 12.0))
				spd_mult = 0.92
		else:
			# Pursuit angle: lead the ball carrier slightly
			var carrier_vel: Vector3 = offense[c_idx]["vel"] if c_idx < offense.size() else Vector3.ZERO
			d_target = pursuit_target + Vector3(carrier_vel.x, 0.0, carrier_vel.z) * 0.18

		var to_t: Vector3 = d_target - d["pos"]
		to_t.y = 0.0
		var move_dir: Vector3 = to_t.normalized() if to_t.length() > 0.25 else Vector3.ZERO
		move_dir = (move_dir + _get_separation_force(defense, di, 2.2) * 0.7).normalized()
		var d_vel: Vector3 = move_dir * (def_speed * spd_mult)
		d["vel"] = d_vel
		d["pos"] = _clamp_to_field(d["pos"] + d_vel * delta)

		if not bool(ball["in_air"]) and not bool(ball["loose"]) and gamebreaker_active <= 0.0 and d["pos"].distance_to(ball_flat) <= def_tackle_r:
			if GameState.has_relic(BlitzData.RelicId.EXPLOSIVE_TACKLES) and not explosive_used_this_play:
				explosive_used_this_play = true
				var blast_r := 15.0 if GameState.has_duo(BlitzData.DuoRelicId.SHOCKWAVE_BLITZ) else 11.5
				_blast_group(defense, ball_flat, blast_r)
				_show_callout("SHOCKWAVE BLITZ!" if GameState.has_duo(BlitzData.DuoRelicId.SHOCKWAVE_BLITZ) else "EXPLOSIVE BREAK!")
				continue
			var break_chance := clampf(float(_arch_spec["tackle_force"]) * 0.22 + (0.48 if juke_timer > 0.0 else 0.0) + (0.25 if on_fire_timer > 0.0 else 0.0) + (0.15 if using_turbo else 0.0), 0.12, 0.85)
			if randf() < break_chance:
				var push_dir: Vector3 = (d["pos"] - ball_flat)
				push_dir.y = 0.0
				var stiff_arm := (using_turbo and juke_timer <= 0.0)
				d["knockback_vel"] = (push_dir.normalized() if push_dir.length() > 0.05 else Vector3(0, 0, -1)) * (22.0 if stiff_arm else 16.0)
				d["knockback_timer"] = 0.36 if stiff_arm else 0.32
				d["stun"] = 1.15 if stiff_arm else 0.95
				d["node"].call("trigger_hit_flash")
				_spawn_impact_burst(d["pos"], Color8(250, 204, 21) if stiff_arm else Color8(56, 189, 248), 18, stiff_arm)
				shake_trauma = maxf(shake_trauma, 0.45)
				AudioManager.play_tackle()
				_show_callout("SPIN EVADE!" if juke_timer > 0.0 else ("STIFF ARM!" if stiff_arm else "BROKEN TACKLE!"))
				continue
			if randf() < 0.16:
				_trigger_fumble(ball_flat)
				return
			_handle_tackle(d)
			return

	var td_yard := 90.0 if GameState.has_relic(BlitzData.RelicId.GIANT_GOALPOSTS) else 100.0
	if not bool(ball["in_air"]) and not bool(ball["loose"]) and not _first_down_pulsed_this_play and _z_to_yard(ball["pos"].z) >= first_down_yard and first_down_yard < td_yard:
		_first_down_pulsed_this_play = true
		_pulse_first_down()
		_flash_jumbotron(Color8(250, 204, 21))
	if not bool(ball["in_air"]) and not bool(ball["loose"]) and _z_to_yard(ball["pos"].z) >= td_yard:
		_score_touchdown(true)

func _step_player_defense(delta: float, move_3d: Vector3, using_turbo: bool) -> void:
	if _buffered_switch > 0.0:
		_buffered_switch = 0.0
		var best_i := 0
		var best_d := 99999.0
		var target_ref := Vector3(ball["end_pos"].x, 0.0, ball["end_pos"].z) if bool(ball["in_air"]) else Vector3(ball["pos"].x, 0.0, ball["pos"].z)
		for i in range(defense.size()):
			var dist: float = defense[i]["pos"].distance_to(target_ref)
			if dist < best_d and i != user_def_idx:
				best_d = dist
				best_i = i
		user_def_idx = best_i
		defense[user_def_idx]["node"].call("trigger_switch_pulse")
		AudioManager.play_ui_move()

	if _buffered_pass > 0.0:
		if bool(ball["in_air"]) and _swat_timer <= 0.0:
			_buffered_pass = 0.0
			_swat_timer = 0.35
			juke_timer = maxf(juke_timer, 0.30)
			var swat_dir: Vector3 = (Vector3(ball["end_pos"].x, 0.0, ball["end_pos"].z) - defense[user_def_idx]["pos"])
			swat_dir.y = 0.0
			dive_vel = (swat_dir.normalized() if swat_dir.length() > 0.1 else Vector3(0.0, 0.0, 1.0)) * 38.0
			AudioManager.play_swat()
			_show_callout("PASS SWAT!")
		elif not bool(ball["in_air"]) and not bool(ball["loose"]) and _shove_timer <= 0.0 and juke_timer <= 0.0:
			_buffered_pass = 0.0
			_shove_timer = 0.24
			var shove_dir: Vector3 = move_3d if move_3d.length() > 0.1 else (Vector3(ball["pos"].x, 0.0, ball["pos"].z) - defense[user_def_idx]["pos"])
			shove_dir.y = 0.0
			dive_vel = (shove_dir.normalized() if shove_dir.length() > 0.05 else Vector3(0.0, 0.0, 1.0)) * 34.0
			AudioManager.play_ui_move()
			_show_callout("POWER SHOVE!")

	if _buffered_juke > 0.0 and juke_timer <= 0.0:
		_buffered_juke = 0.0
		if blitz_meter >= 100.0 and _activate_mega_dive(move_3d):
			pass
		else:
			juke_timer = 0.40
			var dir: Vector3 = move_3d if move_3d.length() > 0.1 else (Vector3(ball["pos"].x, 0.0, ball["pos"].z) - defense[user_def_idx]["pos"])
			dir.y = 0.0
			dive_vel = (dir.normalized() if dir.length() > 0.05 else Vector3(0.0, 0.0, 1.0)) * 44.0
			AudioManager.play_pass()
			_show_callout("DIVE TACKLE!")

	var spd := _get_user_speed(using_turbo)
	var ball_flat := Vector3(ball["pos"].x, 0.0, ball["pos"].z)
	var c_idx: int = int(ball["carrier_idx"])
	var qb_past_los := _z_to_yard(offense[0]["pos"].z) > los_yard + 1.5
	var play_open: bool = bool(ball["in_air"]) or bool(ball["loose"]) or c_idx != 0 or qb_past_los

	for i in range(defense.size()):
		var d: Dictionary = defense[i]
		if float(d["stun"]) > 0.0:
			d["stun"] = maxf(0.0, float(d["stun"]) - delta)
			d["vel"] = Vector3.ZERO
			continue
		if i == user_def_idx:
			var lunging := juke_timer > 0.1 or _shove_timer > 0.0
			var target_vel := dive_vel if lunging else move_3d * spd
			var cur_vel: Vector3 = d["vel"]
			var vel := target_vel if lunging else cur_vel.lerp(target_vel, minf(1.0, delta * 18.0))
			var next_pos := _clamp_to_field(d["pos"] + vel * delta)
			if juke_timer > 0.05:
				var dp := clampf(juke_timer / 0.40, 0.0, 1.0)
				next_pos.y = sin(dp * PI) * 1.60
			else:
				next_pos.y = 0.0
			d["vel"] = vel
			d["pos"] = next_pos
		else:
			var ai_target := Vector3(ball["end_pos"].x, 0.0, ball["end_pos"].z) if bool(ball["in_air"]) else ball_flat
			if not play_open:
				if selected_def_play == BlitzData.DefensePlayId.COVER_2_ZONE and i >= 2:
					ai_target = offense[mini(i - 1, offense.size() - 1)]["pos"] + Vector3(0.0, 0.0, 2.5)
				elif selected_def_play == BlitzData.DefensePlayId.PREVENT_DEEP and i >= 2:
					ai_target = Vector3(offense[mini(i - 1, offense.size() - 1)]["pos"].x, 0.0, _yard_to_z(los_yard) + 16.0)
				elif selected_def_play == BlitzData.DefensePlayId.GOAL_LINE_STUFF and i <= 2:
					ai_target = ball_flat
				elif selected_def_play == BlitzData.DefensePlayId.ALL_OUT_ZERO:
					ai_target = ball_flat
				elif selected_def_play == BlitzData.DefensePlayId.ZONE_BLITZ:
					if i == 1:
						ai_target = Vector3(offense[1]["pos"].x, 0.0, _yard_to_z(los_yard) + 7.0)
					elif i == 4 or i == 0:
						ai_target = ball_flat
					else:
						ai_target = offense[mini(i - 1, offense.size() - 1)]["pos"] + Vector3(0.0, 0.0, 2.5)
				elif selected_def_play == BlitzData.DefensePlayId.GOAL_LINE_STAND and i <= 3:
					ai_target = ball_flat
				elif selected_def_play == BlitzData.DefensePlayId.ROBBER_TRAP:
					if i == 4:
						ai_target = Vector3(ball_flat.x, 0.0, _yard_to_z(los_yard) + 5.5)
					elif i >= 2:
						ai_target = offense[mini(i - 1, offense.size() - 1)]["pos"] + Vector3(0.0, 0.0, 3.0)
				elif i >= 2 and i <= 3:
					ai_target = offense[i - 1]["pos"] + Vector3(0.0, 0.0, 2.5)
			var ai_dir: Vector3 = (ai_target - d["pos"]).normalized()
			ai_dir = (ai_dir + _get_separation_force(defense, i, 2.2) * 0.7).normalized()
			var ai_vel: Vector3 = ai_dir * (spd * 0.80)
			d["vel"] = ai_vel
			d["pos"] = _clamp_to_field(d["pos"] + ai_vel * delta)

	if not bool(ball["in_air"]) and not bool(ball["loose"]):
		var qb: Dictionary = offense[c_idx]
		if GameState.is_two_player:
			var p2_m := Input.get_vector("p2_move_left", "p2_move_right", "p2_move_up", "p2_move_down")
			var p2_dir := Vector3(p2_m.x, 0.0, p2_m.y)
			var p2_spd := float(_opp_spec["defense_speed"]) * YARD_SCALE * (1.35 if Input.is_action_pressed("p2_turbo") else 1.05)
			var p2_vel := p2_dir * p2_spd
			qb["vel"] = p2_vel
			qb["pos"] = _clamp_to_field(qb["pos"] + p2_vel * delta)
			if c_idx == 0:
				if Input.is_action_just_pressed("p2_pass"):
					_throw_pass(1)
				elif Input.is_action_just_pressed("p2_switch"):
					_throw_pass(2)
				elif Input.is_action_just_pressed("p2_juke"):
					_throw_pass(3)
		elif c_idx == 0:
			if cpu_off_play == BlitzData.OffensePlayId.QB_SWEEP:
				var sweep_v := Vector3(-0.45, 0.0, 1.0).normalized() * float(_opp_spec["defense_speed"]) * YARD_SCALE
				qb["vel"] = sweep_v
				qb["pos"] = _clamp_to_field(qb["pos"] + sweep_v * delta)
			else:
				cpu_throw_timer -= delta
				var drop_v := Vector3(sin(play_timer * 3.0) * 0.4, 0.0, -0.7) * 10.0
				qb["vel"] = drop_v
				qb["pos"] = _clamp_to_field(qb["pos"] + drop_v * delta)
				if cpu_throw_timer <= 0.0:
					_throw_pass(randi_range(1, 3))
		else:
			var run_v := Vector3(sin(play_timer * 2.2) * 0.25, 0.0, 1.0).normalized() * float(_opp_spec["defense_speed"]) * YARD_SCALE
			qb["vel"] = run_v
			qb["pos"] = _clamp_to_field(qb["pos"] + run_v * delta)
		ball["pos"] = qb["pos"] + Vector3(0, 1.3, 0)

	for i in range(1, offense.size()):
		if i == c_idx and not bool(ball["in_air"]) and not bool(ball["loose"]):
			continue
		var route_dir := _get_waypoint_route_dir(cpu_off_play, offense[i], i, 1.0)
		route_dir = (route_dir + _get_separation_force(offense, i, 2.2) * 0.6).normalized()
		var r_vel := route_dir * 18.0
		offense[i]["vel"] = r_vel
		offense[i]["pos"] = _clamp_to_field(offense[i]["pos"] + r_vel * delta)

	_step_ball_flight_and_fumble(delta)
	if phase != Phase.LIVE_PLAY:
		return

	var target_pos := Vector3(ball["pos"].x, 0.0, ball["pos"].z)
	for i in range(defense.size()):
		var d: Dictionary = defense[i]
		var is_user_dive := (i == user_def_idx and juke_timer > 0.0)
		var is_user_shove := (i == user_def_idx and _shove_timer > 0.0)
		var is_big_hit := is_user_dive or is_user_shove or (i == user_def_idx and using_turbo)
		var tr: float = float(_arch_spec["tackle_radius"]) * RADIUS_SCALE * (1.42 if is_user_dive else (1.30 if is_user_shove else 1.0))
		if not bool(ball["in_air"]) and not bool(ball["loose"]) and d["pos"].distance_to(target_pos) <= tr:
			if is_user_dive and randf() < 0.35:
				_trigger_fumble(target_pos)
				return
			_handle_tackle(d, is_big_hit)
			return

	if not bool(ball["in_air"]) and not bool(ball["loose"]) and _z_to_yard(ball["pos"].z) >= 100.0:
		_score_touchdown(false)

func _step_ball_flight_and_fumble(delta: float) -> void:
	if bool(ball["loose"]):
		var lpos: Vector3 = ball["pos"]
		var lvel: Vector3 = ball.get("loose_vel", Vector3.ZERO)
		lvel.y -= 28.0 * delta
		lpos += lvel * delta
		if lpos.y <= 0.45:
			lpos.y = 0.45
			lvel.y = absf(lvel.y) * 0.58
			lvel.x *= 0.82
			lvel.z *= 0.82
		if absf(lpos.x) >= FIELD_HALF_W - 0.8:
			lvel.x = -lvel.x * 0.7
			lpos.x = clampf(lpos.x, -FIELD_HALF_W + 0.9, FIELD_HALF_W - 0.9)
		lpos.z = clampf(lpos.z, -106.0, 6.0)
		ball["pos"] = lpos
		ball["loose_vel"] = lvel
		var b_flat := Vector3(lpos.x, 0.0, lpos.z)
		for i in range(offense.size()):
			if b_flat.distance_to(offense[i]["pos"]) <= 2.4 and float(offense[i]["stun"]) <= 0.0:
				ball["loose"] = false
				ball["carrier_team"] = "offense"
				ball["carrier_idx"] = i
				_show_callout("OFFENSE RECOVERS!")
				return
		for i in range(defense.size()):
			if b_flat.distance_to(defense[i]["pos"]) <= 2.4 and float(defense[i]["stun"]) <= 0.0:
				ball["loose"] = false
				_flip_possession("TURNOVER! FUMBLE RECOVERED!")
				return
		return

	if not bool(ball["in_air"]):
		return

	ball["flight_t"] = float(ball["flight_t"]) + delta
	var frac := clampf(float(ball["flight_t"]) / maxf(0.1, float(ball["flight_dur"])), 0.0, 1.0)
	var peak := 9.0 if GameState.active_halftime_chaos == BlitzData.HalftimeChaosId.LOW_GRAVITY else 5.5
	var bpos: Vector3 = ball["pos"]
	var bvel: Vector3 = ball["vel"]
	if is_player_offense and GameState.has_relic(BlitzData.RelicId.MAGNETIC_BALL):
		var tidx: int = int(ball["target_idx"])
		if tidx >= 0 and tidx < offense.size():
			var to_wr: Vector3 = (offense[tidx]["pos"] - Vector3(bpos.x, 0, bpos.z)).normalized()
			bvel = bvel.lerp(to_wr * bvel.length(), delta * 7.5)
			ball["end_pos"] = _clamp_to_field(offense[tidx]["pos"])
	bpos.x += bvel.x * delta
	bpos.z += bvel.z * delta
	bpos.y = 1.4 + sin(frac * PI) * peak

	if absf(bpos.x) >= FIELD_HALF_W - 0.5:
		if (is_player_offense and GameState.has_relic(BlitzData.RelicId.BUMPER_WALLS)) or GameState.active_halftime_chaos == BlitzData.HalftimeChaosId.BUMPER_TURF:
			bvel.x = -bvel.x
			bpos.x = clampf(bpos.x, -FIELD_HALF_W + 0.8, FIELD_HALF_W - 0.8)
		else:
			on_fire_streak = 0
			ball["in_air"] = false
			clock_stopped = true
			_end_play("INCOMPLETE! CLOCK STOPPED!")
			return
	ball["pos"] = bpos
	ball["vel"] = bvel

	var b_flat := Vector3(bpos.x, 0.0, bpos.z)
	var catch_r: float = float(_arch_spec["catch_radius"]) * RADIUS_SCALE if is_player_offense else 2.5
	if is_player_offense and GameState.has_relic(BlitzData.RelicId.MAGNETIC_BALL):
		catch_r *= 1.65
	if is_player_offense and (on_fire_timer > 0.0 or GameState.has_relic(BlitzData.RelicId.PERMANENT_ON_FIRE)):
		catch_r *= 1.15
		_fireball_trail_timer -= delta
		if _fireball_trail_timer <= 0.0:
			_fireball_trail_timer = 0.05
			_spawn_impact_burst(bpos - Vector3(0, 0.6, 0), Color8(249, 115, 22), 5, false)
	if is_player_offense and is_diving_offense and juke_timer > 0.0:
		catch_r *= 1.45

	if frac > 0.35 and bpos.y < 2.8:
		var contesting_wr := -1
		for wi in range(1, offense.size()):
			if b_flat.distance_to(offense[wi]["pos"]) <= catch_r:
				contesting_wr = wi
				break
		for di in range(defense.size()):
			var d: Dictionary = defense[di]
			if float(d["stun"]) > 0.0:
				continue
			var swat_r := 2.75 if (not is_player_offense and di == user_def_idx and _swat_timer > 0.0) else 1.9
			if b_flat.distance_to(d["pos"]) <= swat_r:
				# Jump-ball contest when WR and DB arrive together
				if contesting_wr >= 1:
					var wr_power := 0.52 + (0.20 if (is_player_offense and on_fire_timer > 0.0) else 0.0) + (0.18 if (is_player_offense and is_diving_offense) else 0.0) - (0.22 if (not is_player_offense and di == user_def_idx and _swat_timer > 0.0) else 0.0)
					if randf() < wr_power:
						ball["in_air"] = false
						ball["pos"].y = 1.3
						ball["carrier_idx"] = contesting_wr
						if is_player_offense:
							match_pass_yds += maxi(0, roundi(_z_to_yard(offense[contesting_wr]["pos"].z) - _pass_origin_yard))
							_register_big_play("JUMP-BALL CATCH!")
						else:
							_show_callout("JUMP-BALL CATCH!")
						_spawn_impact_burst(offense[contesting_wr]["pos"], Color8(56, 189, 248), 20, true)
						AudioManager.play_ui_confirm()
						return
				ball["in_air"] = false
				ball["pos"].y = 1.3
				if randf() < 0.28:
					_spawn_impact_burst(b_flat, Color8(239, 68, 68), 26, true)
					_crowd_excitement = 0.9
					_flash_jumbotron(Color8(239, 68, 68))
					AudioManager.play_turnover_stinger()
					AudioManager.play_crowd_roar()
					AudioManager.queue_announcer_callout("INTERCEPTED!", true)
					_flip_possession("INTERCEPTED!")
				else:
					on_fire_streak = 0
					ball["in_air"] = false
					clock_stopped = true
					_spawn_impact_burst(b_flat, Color8(250, 204, 21), 18, false)
					AudioManager.play_swat()
					_end_play("PASS DEFLECTED! INCOMPLETE!")
				return

	for i in range(1, offense.size()):
		if b_flat.distance_to(offense[i]["pos"]) <= catch_r:
			ball["in_air"] = false
			ball["pos"].y = 1.3
			ball["carrier_idx"] = i
			_spawn_impact_burst(offense[i]["pos"], Color8(56, 189, 248), 16, false)
			_crowd_excitement = 0.65
			if is_player_offense:
				match_pass_yds += maxi(0, roundi(_z_to_yard(offense[i]["pos"].z) - _pass_origin_yard))
				_register_big_play("CAUGHT!")
			else:
				_show_callout("CAUGHT!")
			AudioManager.play_ui_confirm()
			return

func _get_waypoint_route_dir(play_id: int, player_dict: Dictionary, idx: int, z_dir: float) -> Vector3:
	var play_spec := BlitzData.get_offense_play(play_id)
	var routes: Dictionary = play_spec.get("routes", {})
	var wps: Array = routes.get(idx, [])
	if wps.is_empty():
		return Vector3(cos(play_timer * 2.2 + float(idx) * 1.7) * 0.55, 0.0, z_dir * 0.5).normalized()
	var wp_idx: int = int(player_dict.get("wp_idx", 0))
	if wp_idx >= wps.size():
		# Scramble/weave across the field to stay open instead of running out of bounds
		return Vector3(cos(play_timer * 2.4 + float(idx) * 1.9), 0.0, z_dir * 0.35).normalized()
	var wp: Vector2 = wps[wp_idx]
	var spawn: Vector3 = player_dict["spawn"]
	var flip_x := -wp.x if (is_player_offense and _play_flipped) else wp.x
	var target := _clamp_to_field(spawn + Vector3(flip_x, 0.0, wp.y * z_dir))
	var to_target := target - Vector3(player_dict["pos"].x, 0.0, player_dict["pos"].z)
	if to_target.length() <= 1.6:
		player_dict["wp_idx"] = wp_idx + 1
	if to_target.length() < 0.1:
		return Vector3(0.0, 0.0, z_dir)
	return to_target.normalized()

func _throw_pass(target_idx: int) -> void:
	target_idx = clampi(target_idx, 1, offense.size() - 1)
	_pass_thrown_this_play = true
	AudioManager.play_pass()
	if is_player_offense and GameState.has_relic(BlitzData.RelicId.TELEPORT_PASS):
		ball["in_air"] = false
		ball["carrier_idx"] = target_idx
		ball["pos"] = offense[target_idx]["pos"] + Vector3(0, 1.3, 0)
		_spawn_impact_burst(offense[target_idx]["pos"], Color8(168, 85, 247), 24, true)
		if GameState.has_duo(BlitzData.DuoRelicId.WARP_INFERNO):
			on_fire_timer = 8.0
			_show_callout("WARP INFERNO!")
		else:
			_show_callout("TELEPORT CATCH!")
		return
	var from_flat := Vector3(ball["pos"].x, 0.0, ball["pos"].z)
	var wr_pos: Vector3 = offense[target_idx]["pos"]
	var wr_vel: Vector3 = offense[target_idx]["vel"]
	var pass_spd: float = (float(_arch_spec["pass_speed"]) if is_player_offense else 680.0) * YARD_SCALE
	if is_player_offense and (on_fire_timer > 0.0 or GameState.has_relic(BlitzData.RelicId.PERMANENT_ON_FIRE)):
		pass_spd *= 1.20
	if is_player_offense and GameState.active_curse == BlitzData.CurseId.BLOOD_PACT:
		pass_spd *= 1.30
	var est_dur := clampf(from_flat.distance_to(wr_pos) / maxf(1.0, pass_spd), 0.25, 0.95)
	var lead: Vector3 = wr_vel * (est_dur * 0.65)
	if lead.length() < 0.5:
		lead = Vector3(0.0, 0.0, -2.5 if is_player_offense else 2.5)
	var to_flat: Vector3 = _clamp_to_field(wr_pos + lead)
	var dist := from_flat.distance_to(to_flat)
	if dist >= 18.0 and absf(_wind_x) > 0.01:
		to_flat = _clamp_to_field(to_flat + Vector3(_wind_x * (dist / 25.0), 0.0, 0.0))
		dist = from_flat.distance_to(to_flat)
	ball["in_air"] = true
	ball["target_idx"] = target_idx
	ball["start_pos"] = ball["pos"]
	_pass_origin_yard = _z_to_yard(ball["pos"].z)
	ball["end_pos"] = to_flat
	ball["flight_t"] = 0.0
	ball["flight_dur"] = maxf(0.55, dist / maxf(18.0, pass_spd))
	ball["vel"] = (to_flat - from_flat).normalized() * pass_spd
	_show_callout("PASS AWAY!")
	_complete_practice_step("pass")

func _throw_lateral() -> void:
	var c_idx: int = int(ball["carrier_idx"])
	var carrier_pos: Vector3 = offense[c_idx]["pos"]
	var best_i := -1
	var best_d := 99999.0
	for i in range(offense.size()):
		if i == c_idx or float(offense[i]["stun"]) > 0.0:
			continue
		var d: float = carrier_pos.distance_to(offense[i]["pos"])
		if d < best_d:
			best_d = d
			best_i = i
	if best_i < 0:
		return
	var target_pos: Vector3 = offense[best_i]["pos"]
	var to_flat: Vector3 = _clamp_to_field(target_pos + offense[best_i]["vel"] * 0.25)
	var from_flat := Vector3(ball["pos"].x, 0.0, ball["pos"].z)
	var lat_spd := 28.0
	ball["in_air"] = true
	ball["target_idx"] = best_i
	ball["start_pos"] = ball["pos"]
	_pass_origin_yard = _z_to_yard(ball["pos"].z)
	ball["end_pos"] = to_flat
	ball["flight_t"] = 0.0
	ball["flight_dur"] = clampf(from_flat.distance_to(to_flat) / lat_spd, 0.20, 0.65)
	ball["vel"] = (to_flat - from_flat).normalized() * lat_spd
	AudioManager.play_pass()
	_show_callout("LATERAL!")

func _trigger_fumble(at_pos: Vector3) -> void:
	ball["loose"] = true
	ball["in_air"] = false
	if not is_player_offense:
		match_fumbles_forced += 1
	ball["pos"] = at_pos + Vector3(0.0, 1.4, 0.0)
	ball["loose_vel"] = Vector3(randf_range(-10.0, 10.0), randf_range(9.0, 14.0), randf_range(-10.0, 10.0))
	var c_idx: int = int(ball["carrier_idx"])
	if c_idx < offense.size():
		var carrier: Dictionary = offense[c_idx]
		var col: Color = _arch_spec["color"] if is_player_offense else _opp_spec["color"]
		carrier["stun"] = 1.4
		carrier["node"].call("trigger_hit_flash")
		_knock_off_helmet(carrier, col, Vector3(0, 0, 8.0 if is_player_offense else -8.0))
	_spawn_impact_burst(at_pos, Color8(250, 204, 21), 34, true)
	_spawn_shockwave_ring(at_pos, Color8(250, 204, 21))
	_crowd_excitement = 1.0
	_apply_impact_feel(0.85, 0.09)
	_flash_jumbotron(Color8(239, 68, 68))
	AudioManager.play_heavy_hit()
	AudioManager.play_fumble_stinger()
	_show_callout("FUMBLE! LOOSE BALL!")

func _blast_group(group: Array[Dictionary], origin: Vector3, radius: float) -> void:
	_apply_impact_feel(0.75, 0.06)
	_spawn_impact_burst(origin, Color8(250, 204, 21), 30, true)
	_spawn_shockwave_ring(origin, Color8(250, 204, 21))
	AudioManager.play_heavy_hit()
	for p in group:
		var offset: Vector3 = p["pos"] - origin
		offset.y = 0.0
		if offset.length() <= radius:
			var push_dir := offset.normalized() if offset.length() > 0.05 else Vector3(0, 0, -1)
			p["knockback_vel"] = push_dir * 22.0
			p["knockback_timer"] = 0.35
			p["stun"] = 1.5
			p["node"].call("trigger_hit_flash")

func _handle_tackle(tackler: Dictionary = {}, big_hit: bool = false) -> void:
	_apply_impact_feel(0.95 if big_hit else 0.75, 0.11 if big_hit else 0.08, 5.5 if big_hit else 2.5)
	_crowd_excitement = 0.95 if big_hit else 0.8
	if big_hit:
		AudioManager.play_heavy_hit()
	else:
		AudioManager.play_tackle()
	_rumble(0.85 if big_hit else 0.55, 1.0 if big_hit else 0.80, 0.32 if big_hit else 0.22)

	var c_idx: int = int(ball["carrier_idx"])
	if c_idx < offense.size():
		var carrier: Dictionary = offense[c_idx]
		var hit_dir := Vector3(0, 0, 1.0 if is_player_offense else -1.0)
		if not tackler.is_empty():
			var d: Vector3 = carrier["pos"] - tackler["pos"]
			d.y = 0.0
			if d.length() > 0.05:
				hit_dir = d.normalized()
			tackler["knockback_vel"] = hit_dir * (12.0 if big_hit else 10.0)
			tackler["knockback_timer"] = 0.25 if big_hit else 0.22
		carrier["knockback_vel"] = hit_dir * (28.0 if big_hit else 20.0)
		carrier["knockback_timer"] = 0.45 if big_hit else 0.38
		carrier["stun"] = 1.9 if big_hit else 1.6
		carrier["node"].call("trigger_hit_flash")
		_spawn_impact_burst(carrier["pos"], Color8(239, 68, 68) if big_hit else Color8(250, 204, 21), 32 if big_hit else 24, true)
		_spawn_shockwave_ring(carrier["pos"], Color8(239, 68, 68) if big_hit else Color8(250, 204, 21))
		if big_hit or randf() < 0.45:
			var c_col: Color = _arch_spec["color"] if is_player_offense else _opp_spec["color"]
			_knock_off_helmet(carrier, c_col, hit_dir * (14.0 if big_hit else 10.0))

	var old_los := los_yard
	var new_yard := _z_to_yard(ball["pos"].z)
	var gained := roundi(new_yard - old_los)
	if is_player_offense and not _pass_thrown_this_play and gained > 0:
		match_rush_yds += gained
	var is_sack := (c_idx == 0 and (new_yard < old_los - 0.5 or gained <= -1))
	var is_tfl := (c_idx != 0 and gained <= -1)
	los_yard = maxf(5.0, new_yard)
	var gain_tag := ("+%d YDS!" % gained) if gained > 0 else (("%d YDS!" % gained) if gained < 0 else "NO GAIN!")
	if los_yard >= first_down_yard:
		down = 1
		first_down_yard = minf(100.0, los_yard + BlitzData.FIRST_DOWN_YARDS)
		_pulse_first_down()
		_flash_jumbotron(Color8(250, 204, 21))
		AudioManager.play_crowd_roar()
		_end_play("%s FIRST DOWN! (B: LATE HIT!)" % gain_tag)
	else:
		down += 1
		if down > 4:
			_flash_jumbotron(Color8(56, 189, 248))
			AudioManager.play_turnover_stinger()
			AudioManager.play_crowd_roar()
			_end_play("TURNOVER ON DOWNS!")
			_flip_possession("TURNOVER ON DOWNS!")
		elif is_sack:
			if not is_player_offense:
				match_sacks += 1
			_apply_impact_feel(0.35, 0.04, 6.5)
			_flash_jumbotron(Color8(249, 115, 22))
			AudioManager.play_crowd_roar()
			if not is_player_offense and big_hit:
				_end_play("SACK! CRUSHED! %s" % gain_tag)
			else:
				_end_play("SACK! %s (B: LATE HIT!)" % gain_tag)
		elif is_tfl:
			_apply_impact_feel(0.25, 0.03, 4.5)
			_flash_jumbotron(Color8(249, 115, 22))
			AudioManager.play_crowd_roar()
			if not is_player_offense and big_hit:
				_end_play("TFL! CRUSHED! %s" % gain_tag)
			else:
				_end_play("TFL! %s (B: LATE HIT!)" % gain_tag)
		elif big_hit and not is_player_offense:
			AudioManager.queue_announcer_callout("BOOM!")
			_end_play("CRUSHED! %s (B: LATE HIT!)" % gain_tag)
		else:
			_end_play("TACKLED! %s (B: LATE HIT!)" % gain_tag)

func _flip_possession(msg: String) -> void:
	if "TURNOVER" in msg or "INTERCEPT" in msg:
		match_turnovers += 1
	_is_two_pt_attempt = false
	_play_flipped = false
	is_player_offense = not is_player_offense
	down = 1
	los_yard = 20.0
	first_down_yard = 50.0
	_end_play(msg)

func _register_big_play(default_msg: String) -> void:
	match_big_plays += 1
	on_fire_streak += 1
	_boost_crowd(0.75)
	_add_blitz_charge(25.0)
	if not _first_down_pulsed_this_play and _z_to_yard(ball["pos"].z) >= first_down_yard:
		_first_down_pulsed_this_play = true
		_pulse_first_down()
	AudioManager.trigger_crowd_swell(0.45)
	if on_fire_streak >= 3 and on_fire_timer <= 0.0:
		on_fire_timer = 12.0
		on_fire_streak = 0
		AudioManager.play_on_fire()
		AudioManager.queue_announcer_callout("HE'S ON FIRE!", true)
		_flash_jumbotron(Color8(249, 115, 22))
		_show_callout("HE'S ON FIRE!")
	else:
		_flash_jumbotron(Color8(56, 189, 248))
		_show_callout(default_msg)

func _boost_crowd(amount: float) -> void:
	_crowd_excitement = clampf(maxf(_crowd_excitement, amount), 0.0, 1.0)

func _get_crowd_jump_amplitude() -> float:
	var fire_active: bool = on_fire_timer > 0.0 or GameState.has_relic(BlitzData.RelicId.PERMANENT_ON_FIRE)
	return 0.12 + (_crowd_excitement * 0.85) + (0.30 if fire_active else 0.0)

func _spawn_td_fireworks(td_pos: Vector3) -> int:
	var firework_cols: Array[Color] = [
		Color8(250, 204, 21),
		_arch_spec["color"],
		Color8(56, 189, 248),
		Color8(248, 250, 252),
	]
	var offsets: Array[Vector3] = [
		Vector3(0.0, 1.8, 0.0),
		Vector3(-6.5, 2.8, -2.0),
		Vector3(6.5, 2.8, -2.0),
		Vector3(0.0, 4.0, -4.0),
	]
	var spawned := 0
	for i in range(firework_cols.size()):
		var fw := CPUParticles3D.new()
		fw.name = "TDFirework_%d" % i
		fw.position = td_pos + offsets[i]
		fw.emitting = true
		fw.one_shot = true
		fw.explosiveness = 0.92
		fw.amount = 34
		fw.lifetime = 0.95
		fw.direction = Vector3(0.0, 1.0, 0.0)
		fw.spread = 65.0
		fw.initial_velocity_min = 9.0
		fw.initial_velocity_max = 19.0
		fw.gravity = Vector3(0.0, -14.0, 0.0)
		fw.scale_amount_min = 0.8
		fw.scale_amount_max = 1.6
		var bm := BoxMesh.new()
		bm.size = Vector3(0.28, 0.28, 0.28)
		fw.mesh = bm
		fw.material_override = _make_mat(firework_cols[i], true, 2.4)
		actors_root.add_child(fw)
		spawned += 1
		get_tree().create_timer(fw.lifetime + 0.2).timeout.connect(func() -> void:
			if is_instance_valid(fw):
				fw.queue_free()
		)
	return spawned

func _score_touchdown(for_player: bool) -> void:
	match_tds += 1
	shake_trauma = 0.95
	_camera_fov_punch = 6.0
	_boost_crowd(1.0)
	_celebrating_td = true
	_flash_jumbotron(Color8(250, 204, 21))
	var td_pos: Vector3 = ball["pos"]
	_spawn_td_fireworks(td_pos)
	AudioManager.play_touchdown()
	AudioManager.trigger_crowd_swell(0.70)
	_rumble(0.65, 0.95, 0.36)
	if for_player and _is_two_pt_attempt:
		_is_two_pt_attempt = false
		player_score += 2
		_flash_screen(Color8(250, 204, 21))
		_flip_possession("2-PT CONVERSION GOOD! +2 PTS")
		return
	if for_player:
		if not _pass_thrown_this_play:
			match_rush_yds += maxi(0, roundi(100.0 - los_yard))
		var td_yards: int = maxi(1, roundi(100.0 - los_yard))
		match_longest_td = maxi(match_longest_td, td_yards)
	var pts := 9 if (for_player and GameState.has_duo(BlitzData.DuoRelicId.PINBALL_FORTRESS)) else (6 if for_player else 7)
	if for_player and GameState.has_relic(BlitzData.RelicId.GIANT_GOALPOSTS) and not GameState.has_duo(BlitzData.DuoRelicId.PINBALL_FORTRESS):
		pts += 2
	if for_player and GameState.active_curse == BlitzData.CurseId.BLOOD_PACT:
		pts += 3
	if GameState.active_halftime_chaos == BlitzData.HalftimeChaosId.GOLDEN_BALL or (for_player and (gamebreaker_active > 0.0 or GameState.active_curse == BlitzData.CurseId.GLASS_CANNON)):
		pts *= 2
	if for_player:
		player_score += pts
		GameState.total_touchdowns += 1
		gamebreaker = minf(100.0, gamebreaker + 35.0)
		_add_blitz_charge(30.0)
	else:
		cpu_score += pts

	is_player_offense = not for_player
	down = 1
	los_yard = 20.0
	first_down_yard = 50.0
	if GameState.active_curse == BlitzData.CurseId.SUDDEN_DEATH:
		_finish_match()
	elif quarter >= 5:
		_finish_match()
	elif (player_score >= BlitzData.MATCH_TARGET_SCORE or cpu_score >= BlitzData.MATCH_TARGET_SCORE) and quarter >= 2:
		_finish_match()
	else:
		_flash_screen(Color8(250, 204, 21))
		if for_player:
			_pending_pat = true
		else:
			_pending_kickoff = true
			_pending_kickoff_to_player = true
		var td_tag := "TOUCHDOWN DIVE! +%d PTS" % pts if (for_player and is_diving_offense and juke_timer > 0.0) else "TOUCHDOWN! +%d PTS" % pts
		_end_play(td_tag)

func _end_play(msg: String) -> void:
	if _is_two_pt_attempt and is_player_offense:
		_is_two_pt_attempt = false
		is_player_offense = false
		down = 1
		los_yard = 20.0
		first_down_yard = 50.0
		phase = Phase.PLAY_OVER
		phase_delay = 2.1
		_show_callout("2-PT FAILED! TURNOVER!")
		return
	phase = Phase.PLAY_OVER
	phase_delay = 2.35
	_show_callout(msg)

func _advance_quarter() -> void:
	if GameState.is_practice_mode:
		quarter = 1
		quarter_clock = 99.0
		return
	quarter += 1
	quarter_clock = 35.0
	if quarter == 2:
		_show_callout("2ND QUARTER!")
	elif quarter == 3:
		var chaos_pool: Array[int] = [
			BlitzData.HalftimeChaosId.GOLDEN_BALL,
			BlitzData.HalftimeChaosId.LOW_GRAVITY,
			BlitzData.HalftimeChaosId.BUMPER_TURF,
		]
		chaos_pool.shuffle()
		GameState.active_halftime_chaos = chaos_pool[0]
		var spec: Dictionary = BlitzData.HALFTIME_CHAOS[GameState.active_halftime_chaos]
		_show_callout("HALFTIME CHAOS: " + String(spec["name"]))
	elif quarter == 4:
		_show_callout("4TH QUARTER! CRUNCH TIME!")
	elif quarter > 4:
		if player_score == cpu_score:
			quarter = maxi(5, quarter)
			quarter_clock = 35.0
			clock_stopped = true
			_flash_jumbotron(Color8(250, 204, 21))
			AudioManager.play_crowd_roar()
			_show_callout("OVERTIME! NEXT SCORE WINS!")
		else:
			_finish_match()

func _compute_mvp_summary() -> Dictionary:
	var arch_name: String = String(_arch_spec.get("name", "CAPTAIN"))
	var qb_score: int = match_pass_yds + match_big_plays * 15
	var rb_score: int = match_rush_yds * 2 + match_big_plays * 10
	var def_score: int = match_sacks * 35 + match_fumbles_forced * 30 + match_turnovers * 25 + match_late_hits * 15
	if def_score >= qb_score and def_score >= rb_score and def_score > 0:
		return {
			"name": "LB #52 (%s)" % arch_name,
			"stat_line": "%d SACKS, %d TURNOVERS, %d LATE HITS" % [match_sacks, match_turnovers, match_late_hits],
			"score": def_score,
		}
	if rb_score > qb_score:
		return {
			"name": "RB #24 (%s)" % arch_name,
			"stat_line": "%d RUSH YDS, %d BIG PLAYS" % [match_rush_yds, match_big_plays],
			"score": rb_score,
		}
	return {
		"name": "QB #7 (%s)" % arch_name,
		"stat_line": "%d PASS YDS, %d BIG PLAYS" % [match_pass_yds, match_big_plays],
		"score": qb_score,
	}

func _finish_match() -> void:
	phase = Phase.MATCH_OVER
	playbook_panel.visible = false
	var won := player_score >= cpu_score
	var pre_tokens: int = GameState.trophy_tokens
	if not GameState.is_two_player:
		GameState.advance_round(won)
	match_tokens_earned = GameState.trophy_tokens - pre_tokens
	if not GameState.is_two_player:
		GameState.record_match_result(player_score, match_sacks, match_longest_td, won, GameState.is_run_complete())
	end_panel.visible = true
	var title_str := ""
	if GameState.is_two_player:
		title_str = "P1 WINS! %d - %d" % [player_score, cpu_score] if won else "P2 WINS! %d - %d" % [cpu_score, player_score]
	elif won:
		title_str = "CHAMPIONS! %d - %d" % [player_score, cpu_score] if GameState.is_run_complete() else "VICTORY! %d - %d" % [player_score, cpu_score]
	else:
		title_str = "DEFEAT  %d - %d" % [player_score, cpu_score]
	end_label.text = "%s\nPASS YDS: %d  |  RUSH YDS: %d  |  RET YDS: %d  |  SACKS: %d  |  TURNOVERS: %d  |  LATE HITS: %d" % [
		title_str,
		match_pass_yds,
		match_rush_yds,
		match_return_yds,
		match_sacks,
		match_turnovers,
		match_late_hits,
	]
	if _box_score_grid != null:
		for child in _box_score_grid.get_children():
			child.queue_free()
		var rows: Array[Array] = [
			["PASSING YDS", str(match_pass_yds), "RUSHING YDS", str(match_rush_yds)],
			["SACKS", str(match_sacks), "TURNOVERS", str(match_turnovers)],
			["FUMBLES FORCED", str(match_fumbles_forced), "LATE HITS", str(match_late_hits)],
		]
		for row: Array in rows:
			for ci in range(row.size()):
				var lbl := Label.new()
				lbl.text = String(row[ci])
				lbl.add_theme_font_size_override("font_size", 15)
				lbl.add_theme_color_override("font_color", Color8(148, 163, 184) if ci % 2 == 0 else Color8(248, 250, 252))
				_box_score_grid.add_child(lbl)
	if _mvp_label != null:
		var mvp: Dictionary = _compute_mvp_summary()
		_mvp_label.text = "MATCH MVP: %s  —  %s" % [String(mvp["name"]), String(mvp["stat_line"])]
	if _tokens_earned_label != null:
		_tokens_earned_label.text = "TROPHY TOKENS EARNED: +%d  (TOTAL: %d)" % [match_tokens_earned, GameState.trophy_tokens]
	end_button.grab_focus()

func _on_end_continue() -> void:
	AudioManager.play_ui_confirm()
	if GameState.is_two_player:
		GameState.is_two_player = false
		GameState.request_screen("title")
	elif player_score >= cpu_score:
		GameState.request_screen("title" if GameState.is_run_complete() else "relic_draft")
	else:
		GameState.request_screen("title")

func _clamp_to_field(pos: Vector3) -> Vector3:
	return Vector3(
		clampf(pos.x, -FIELD_HALF_W + 1.0, FIELD_HALF_W - 1.0),
		0.0,
		clampf(pos.z, -108.0, 8.0)
	)

func add_trauma(amount: float) -> void:
	shake_trauma = minf(shake_trauma + maxf(0.0, amount), 1.0)

func trigger_hit_stop(duration: float) -> void:
	hit_stop_timer = maxf(hit_stop_timer, maxf(0.0, duration))

func _apply_impact_feel(trauma_amount: float, hit_stop_dur: float, fov_punch: float = 0.0) -> void:
	add_trauma(trauma_amount)
	trigger_hit_stop(hit_stop_dur)
	if fov_punch > 0.0:
		_camera_fov_punch = maxf(_camera_fov_punch, fov_punch)

func _flash_screen(col: Color) -> void:
	if _screen_flash_rect == null or reduce_flashing:
		return
	_screen_flash_timer = 0.25
	_screen_flash_rect.color = Color(col.r, col.g, col.b, 0.24)

func _flash_jumbotron(col: Color) -> void:
	if _jumbotron_border_mat == null or _jumbotron_border == null:
		return
	_jumbotron_flash_timer = 0.65
	_jumbotron_border_mat.albedo_color = col
	_jumbotron_border_mat.emission_enabled = true
	_jumbotron_border_mat.emission = col
	_jumbotron_border_mat.emission_energy_multiplier = 2.6
	_jumbotron_border.scale = Vector3(1.06, 1.08, 1.0)

func _pulse_first_down() -> void:
	if _fd_marker == null:
		return
	var fd_mat := _fd_marker.material_override as StandardMaterial3D
	if fd_mat == null:
		return
	_fd_flash_timer = 0.55
	fd_mat.albedo_color = Color8(254, 240, 138)
	fd_mat.emission_enabled = true
	fd_mat.emission = Color8(250, 204, 21)
	fd_mat.emission_energy_multiplier = 2.8
	_fd_marker.scale = Vector3(1.0, 1.0, 2.4)

func _get_callout_color(text: String) -> Color:
	var upper := text.to_upper()
	if "TOUCHDOWN" in upper or "FIRST DOWN" in upper or "ON FIRE" in upper or "GAMEBREAKER" in upper or "HALFTIME" in upper or "OVERTIME" in upper or "2-PT" in upper or "FIELD GOAL" in upper or "PAT GOOD" in upper or "KICKOFF RETURN" in upper or "PUNT RETURN" in upper or "SUPER BLITZ" in upper:
		return Color8(250, 204, 21)
	if "CRUSHED" in upper or "SACK" in upper or "TFL" in upper or "FUMBLE" in upper or "LATE HIT" in upper or "INTERCEPTED" in upper or "TACKLED" in upper or "TURNOVER" in upper or "SHOVE" in upper or "DOGPILE" in upper:
		return Color8(248, 113, 113)
	if "SPIN" in upper or "EVADE" in upper or "BROKEN TACKLE" in upper or "DIVING" in upper or "CAUGHT" in upper or "PASS" in upper or "TELEPORT" in upper or "WARP" in upper or "SWAT" in upper or "HURDLE" in upper or "STIFF ARM" in upper or "LATERAL" in upper or "TOUCHBACK" in upper or "MEGA DIVE" in upper:
		return Color8(56, 189, 248)
	return Color8(248, 250, 252)

func _attempt_punt() -> void:
	if phase != Phase.PRE_SNAP or not is_player_offense or down != 4:
		return
	_start_kickoff(false, true, randf_range(5.0, 18.0))

func _start_kickoff(player_receives: bool, is_punt: bool = false, landing_yard: float = 5.0) -> void:
	is_player_offense = player_receives
	phase = Phase.KICK_RETURN
	playbook_panel.visible = false
	if _route_preview_mesh != null:
		_route_preview_mesh.visible = false
	_kick_is_punt = is_punt
	_kick_in_air = true
	_kick_flight_t = 0.0
	_kick_flight_dur = 1.05 if is_punt else 1.20
	last_return_yds = 0
	down = 1
	_celebrating_td = false
	_clear_actors()

	var off_col: Color = _arch_spec["color"] if is_player_offense else _opp_spec["color"]
	var def_col: Color = _opp_spec["color"] if is_player_offense else _arch_spec["color"]
	var dir := -1.0 if is_player_offense else 1.0
	var catch_z := 2.0 if landing_yard <= 0.0 and is_player_offense else (-102.0 if landing_yard <= 0.0 else _yard_to_z(landing_yard))
	var ret_pos := Vector3(0.0, 0.0, catch_z)

	var wedge_offsets: Array[Vector3] = [
		Vector3(0.0, 0.0, 0.0),
		Vector3(-6.0, 0.0, 10.0 * dir),
		Vector3(6.0, 0.0, 10.0 * dir),
		Vector3(-12.0, 0.0, 16.0 * dir),
		Vector3(12.0, 0.0, 16.0 * dir),
	]
	for i in range(wedge_offsets.size()):
		var p_pos := _clamp_to_field(ret_pos + wedge_offsets[i])
		var rig := _create_player_node(off_col)
		rig.position = p_pos
		offense.append({"pos": p_pos, "spawn": p_pos, "wp_idx": 0, "vel": Vector3.ZERO, "knockback_vel": Vector3.ZERO, "knockback_timer": 0.0, "role": "KR" if i == 0 else "WEDGE", "tag": "KR", "stun": 0.0, "node": rig})

	var kick_yard := clampf(los_yard, 15.0, 75.0) if is_punt else 65.0
	var kick_z := _yard_to_z(kick_yard)
	for i in range(5):
		var dx := (float(i) - 2.0) * 7.5
		var d_pos := _clamp_to_field(Vector3(dx, 0.0, kick_z))
		var rig := _create_player_node(def_col)
		rig.position = d_pos
		defense.append({"pos": d_pos, "spawn": d_pos, "wp_idx": 0, "vel": Vector3.ZERO, "knockback_vel": Vector3.ZERO, "knockback_timer": 0.0, "stun": 0.0, "node": rig})

	_kick_start_pos = Vector3(0.0, 1.2, kick_z)
	_kick_end_pos = Vector3(ret_pos.x, 1.3, catch_z)
	_kick_catch_yard = maxf(0.0, landing_yard)
	ball["pos"] = _kick_start_pos
	ball["vel"] = (_kick_end_pos - _kick_start_pos) / _kick_flight_dur
	ball["start_pos"] = _kick_start_pos
	ball["end_pos"] = _kick_end_pos
	ball["in_air"] = true
	ball["loose"] = false
	ball["carrier_team"] = "offense"
	ball["carrier_idx"] = 0
	ball["target_idx"] = 0

	AudioManager.play_pass()
	_show_callout("PUNT RETURN!" if is_punt else "KICKOFF RETURN!")

func _trigger_touchback() -> void:
	_kick_in_air = false
	ball["in_air"] = false
	los_yard = 20.0
	down = 1
	first_down_yard = 50.0
	last_return_yds = 0
	AudioManager.play_whistle()
	_end_play("TOUCHBACK! BALL ON 20")

func _step_kick_return(delta: float) -> void:
	_step_flying_helmets(delta)
	_step_knockbacks(delta)
	_step_shockwave_rings(delta)
	if offense.is_empty():
		return
	var returner: Dictionary = offense[0]

	if _kick_in_air:
		_kick_flight_t += delta / maxf(0.2, _kick_flight_dur)
		var t := clampf(_kick_flight_t, 0.0, 1.0)
		var bpos := _kick_start_pos.lerp(_kick_end_pos, t)
		bpos.y = 1.2 + sin(t * PI) * 11.5
		ball["pos"] = bpos
		ball["flight_t"] = t * _kick_flight_dur
		ball["flight_dur"] = _kick_flight_dur
		for d in defense:
			var d_pos_val: Vector3 = d["pos"]
			var d_dir: Vector3 = (Vector3(_kick_end_pos.x, 0.0, _kick_end_pos.z) - d_pos_val).normalized()
			d["vel"] = d_dir * 13.0
			d["pos"] = _clamp_to_field(d_pos_val + d["vel"] * delta)
		if t >= 1.0:
			_kick_in_air = false
			ball["in_air"] = false
			var in_endzone := (_kick_end_pos.z >= 0.0) if is_player_offense else (_kick_end_pos.z <= -100.0)
			if in_endzone:
				_trigger_touchback()
				return
			_kick_catch_yard = _z_to_yard(returner["pos"].z)
			ball["pos"] = returner["pos"] + Vector3(0.0, 1.3, 0.0)
			AudioManager.play_ui_confirm()
		return

	quarter_clock -= delta
	if quarter_clock <= 0.0:
		_advance_quarter()
		if phase == Phase.MATCH_OVER:
			return

	var move_2d := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var move_3d := _get_camera_move_3d(move_2d)
	var using_turbo := Input.is_action_pressed("action_turbo") and turbo > 0.0
	var spd := _get_user_speed(using_turbo)
	var ret_vel := move_3d * spd if is_player_offense else Vector3(sin(play_timer * 2.2) * 0.3, 0.0, 1.0).normalized() * (float(_opp_spec["defense_speed"]) * YARD_SCALE * 1.1)
	if is_player_offense and move_3d.length() < 0.05:
		ret_vel = Vector3.ZERO
	returner["vel"] = ret_vel
	returner["pos"] = _clamp_to_field(returner["pos"] + ret_vel * delta)
	ball["pos"] = returner["pos"] + Vector3(0.0, 1.3, 0.0)

	# Receiving wedge AI: blockers seek nearest coverage defender and pancake/stun them
	for wi in range(1, offense.size()):
		var w: Dictionary = offense[wi]
		if float(w["stun"]) > 0.0:
			w["stun"] = maxf(0.0, float(w["stun"]) - delta)
			continue
		var tgt_i := _find_nearest_opponent(w["pos"], defense)
		if tgt_i >= 0:
			var cov: Dictionary = defense[tgt_i]
			var w_dir: Vector3 = (cov["pos"] - w["pos"]).normalized()
			w["vel"] = w_dir * (spd * 0.92)
			w["pos"] = _clamp_to_field(w["pos"] + w["vel"] * delta)
			if w["pos"].distance_to(cov["pos"]) <= 2.2:
				cov["stun"] = 0.85
				_spawn_impact_burst((w["pos"] + cov["pos"]) * 0.5, Color8(250, 204, 21), 10, false)

	# Coverage defenders pursue returner
	var ret_flat := Vector3(returner["pos"].x, 0.0, returner["pos"].z)
	var def_spd := float(_opp_spec["defense_speed"]) * YARD_SCALE * 0.95
	for di in range(defense.size()):
		var d: Dictionary = defense[di]
		if float(d["stun"]) > 0.0:
			d["stun"] = maxf(0.0, float(d["stun"]) - delta)
			d["vel"] = Vector3.ZERO
			continue
		var d_pos_val: Vector3 = d["pos"]
		var d_dir: Vector3 = (ret_flat - d_pos_val).normalized()
		d["vel"] = d_dir * def_spd
		d["pos"] = _clamp_to_field(d_pos_val + d["vel"] * delta)
		if d["pos"].distance_to(ret_flat) <= 2.1:
			var end_yard := _z_to_yard(returner["pos"].z)
			last_return_yds = maxi(0, roundi(end_yard - _kick_catch_yard))
			match_return_yds += last_return_yds
			los_yard = clampf(end_yard, 5.0, 99.0)
			down = 1
			first_down_yard = minf(100.0, los_yard + BlitzData.FIRST_DOWN_YARDS)
			_apply_impact_feel(0.70, 0.08)
			AudioManager.play_tackle()
			_end_play(("%s +%d YDS!" % ["PUNT RETURN!" if _kick_is_punt else "KICKOFF RETURN!", last_return_yds]))
			return

	if _z_to_yard(returner["pos"].z) >= 100.0:
		last_return_yds = maxi(0, roundi(100.0 - _kick_catch_yard))
		match_return_yds += last_return_yds
		_score_touchdown(is_player_offense)

func _show_callout(text: String) -> void:
	callout_label.text = text
	callout_label.add_theme_color_override("font_color", _get_callout_color(text))
	callout_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	callout_label.add_theme_constant_override("outline_size", 6)
	var is_major := ("TOUCHDOWN" in text or "SACK" in text or "TFL" in text or "CRUSHED" in text or "ON FIRE" in text or "INTERCEPTED" in text or "OVERTIME" in text)
	callout_label.pivot_offset = callout_label.size * 0.5
	callout_label.scale = Vector2(1.55, 1.55) if is_major else Vector2(1.32, 1.32)
	var tw := create_tween()
	tw.tween_property(callout_label, "scale", Vector2.ONE, 0.25 if is_major else 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _sync_visuals(delta: float) -> void:
	var fire_active: bool = (on_fire_timer > 0.0 or GameState.has_relic(BlitzData.RelicId.PERMANENT_ON_FIRE))
	for i in range(offense.size()):
		var p: Dictionary = offense[i]
		var rig: Node3D = p["node"]
		rig.position = p["pos"]
		var is_c := (not bool(ball["in_air"]) and not bool(ball["loose"]) and String(ball["carrier_team"]) == "offense" and int(ball["carrier_idx"]) == i)
		var is_target_dive := (is_player_offense and is_diving_offense and juke_timer > 0.05 and ((bool(ball["in_air"]) and i == int(ball["target_idx"])) or is_c))
		var spinning := (is_player_offense and is_c and not is_diving_offense and juke_timer > 0.0 and phase == Phase.LIVE_PLAY)
		var diving := is_target_dive or (is_player_offense and is_c and phase == Phase.PLAY_OVER and juke_timer > 0.05)
		rig.call("set_ring_visible", is_c)
		if is_c:
			var c_col := Color8(255, 255, 0) if GameState.high_contrast_visuals else (Color8(249, 115, 22) if fire_active else Color8(250, 204, 21))
			rig.call("set_ring_color", c_col)
		rig.call("update_anim", delta, p["vel"], float(p["stun"]) > 0.0, diving, spinning, is_c and fire_active, _celebrating_td and is_c, is_c and _hurdle_timer > 0.0, false, is_player_offense and is_c and turbo <= 20.0)

	for i in range(defense.size()):
		var d: Dictionary = defense[i]
		var rig: Node3D = d["node"]
		rig.position = d["pos"]
		var is_user := (not is_player_offense and i == user_def_idx)
		var is_blitz_danger: bool = (is_player_offense and phase == Phase.LIVE_PLAY and int(ball["carrier_idx"]) == 0 and not bool(ball["in_air"]) and float(d["stun"]) <= 0.0 and d["pos"].distance_to(offense[0]["pos"]) <= 5.5)
		var diving := (is_user and juke_timer > 0.05)
		rig.call("set_ring_visible", is_user or is_blitz_danger)
		if is_user:
			var u_col := Color8(0, 255, 255) if GameState.high_contrast_visuals else (Color8(249, 115, 22) if fire_active else Color8(34, 211, 238))
			rig.call("set_ring_color", u_col)
		elif is_blitz_danger:
			rig.call("set_ring_color", Color8(255, 0, 255) if GameState.high_contrast_visuals else Color8(239, 68, 68))
		rig.call("update_anim", delta, d["vel"], float(d["stun"]) > 0.0, diving, false, is_user and fire_active, false, false, is_user and _shove_timer > 0.0, is_user and turbo <= 20.0)

	var bpos: Vector3 = ball["pos"]
	_ball_mesh.position = bpos
	if bool(ball["in_air"]):
		var bvel: Vector3 = ball["vel"]
		if bvel.length() > 0.1:
			var yaw := atan2(-bvel.x, -bvel.z)
			var frac := clampf(float(ball["flight_t"]) / maxf(0.1, float(ball["flight_dur"])), 0.0, 1.0)
			var pitch := cos(frac * PI) * 0.55
			_ball_mesh.rotation = Vector3(pitch, yaw, _ball_mesh.rotation.z + delta * 26.0)
	elif bool(ball["loose"]):
		_ball_mesh.rotation += Vector3(delta * 12.0, delta * 9.0, delta * 15.0)
	else:
		_ball_mesh.rotation = Vector3(0.0, 0.0, 0.0)
	_ball_shadow.position = Vector3(bpos.x, 0.03, bpos.z)

	# Pass-Arc Trail + Turf Landing Target Ring
	var show_arc := bool(ball["in_air"])
	_pass_arc_mesh.visible = show_arc
	_pass_target_ring.visible = show_arc
	if show_arc:
		var end_pos: Vector3 = ball["end_pos"]
		var ring_col := Color8(56, 189, 248) if is_player_offense else Color8(239, 68, 68)
		_pass_arc_mat.albedo_color = Color(ring_col.r, ring_col.g, ring_col.b, 0.78)
		_pass_arc_mat.emission = ring_col
		_pass_target_mat.albedo_color = Color(ring_col.r, ring_col.g, ring_col.b, 0.88)
		_pass_target_mat.emission = ring_col

		_pass_target_ring.position = Vector3(end_pos.x, 0.06, end_pos.z)
		var pulse := 1.0 + 0.18 * sin(Time.get_ticks_msec() * 0.016)
		_pass_target_ring.scale = Vector3(pulse, 1.0, pulse)
		_pass_target_ring.rotation.y += delta * 2.5

		_pass_arc_imm.clear_surfaces()
		_pass_arc_imm.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		var start_p: Vector3 = ball["start_pos"]
		var peak := 9.0 if GameState.active_halftime_chaos == BlitzData.HalftimeChaosId.LOW_GRAVITY else 5.5
		var cur_frac := clampf(float(ball["flight_t"]) / maxf(0.1, float(ball["flight_dur"])), 0.0, 1.0)
		var segs := 18
		for s in range(segs + 1):
			var t := lerpf(cur_frac, 1.0, float(s) / float(segs))
			var pt := Vector3(
				lerpf(start_p.x, end_pos.x, t),
				1.4 + sin(t * PI) * peak,
				lerpf(start_p.z, end_pos.z, t)
			)
			var hw := 0.44 * (1.0 - 0.40 * (float(s) / float(segs)))
			_pass_arc_imm.surface_add_vertex(pt + Vector3(-hw, 0.0, 0.0))
			_pass_arc_imm.surface_add_vertex(pt + Vector3(hw, 0.0, 0.0))
		_pass_arc_imm.surface_end()
		# Vertical fin + drop-beacon to turf target for unmistakable 3D depth
		_pass_arc_imm.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for s in range(segs + 1):
			var t := lerpf(cur_frac, 1.0, float(s) / float(segs))
			var pt := Vector3(
				lerpf(start_p.x, end_pos.x, t),
				1.4 + sin(t * PI) * peak,
				lerpf(start_p.z, end_pos.z, t)
			)
			var vh := 0.34 * (1.0 - 0.40 * (float(s) / float(segs)))
			_pass_arc_imm.surface_add_vertex(pt + Vector3(0.0, -vh, 0.0))
			_pass_arc_imm.surface_add_vertex(pt + Vector3(0.0, vh, 0.0))
		_pass_arc_imm.surface_end()
		_pass_arc_imm.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		_pass_arc_imm.surface_add_vertex(Vector3(bpos.x - 0.14, 0.06, bpos.z))
		_pass_arc_imm.surface_add_vertex(Vector3(bpos.x + 0.14, 0.06, bpos.z))
		_pass_arc_imm.surface_add_vertex(Vector3(bpos.x - 0.08, bpos.y, bpos.z))
		_pass_arc_imm.surface_add_vertex(Vector3(bpos.x + 0.08, bpos.y, bpos.z))
		_pass_arc_imm.surface_end()

	# Animate stadium crowd
	if _crowd_multimesh != null and _crowd_multimesh.multimesh != null:
		var mm := _crowd_multimesh.multimesh
		var t_sec := Time.get_ticks_msec() * 0.001
		var amp := _get_crowd_jump_amplitude()
		var freq := 4.0 + _crowd_excitement * 10.0
		for ci in range(_crowd_base_positions.size()):
			var bp := _crowd_base_positions[ci]
			var bob := absf(sin(t_sec * freq + float(ci) * 0.55 + bp.z * 0.12)) * amp
			mm.set_instance_transform(ci, Transform3D(Basis.IDENTITY, bp + Vector3(0.0, bob, 0.0)))

	# 3D Behind-the-QB Punchy Blitz Chase Camera with Dynamic Pass-Flight Zoom
	var focus := Vector3(bpos.x * 0.45, 1.4, bpos.z)
	var cam_offset := Vector3(0.0, 8.6, 11.4) if is_player_offense else Vector3(0.0, 8.6, -11.4)
	var target_fov := 65.0
	if bool(ball["in_air"]):
		var tidx: int = clampi(int(ball["target_idx"]), 0, offense.size() - 1)
		var tpos: Vector3 = offense[tidx]["pos"]
		focus = focus.lerp(Vector3(tpos.x * 0.45, 1.4, tpos.z), 0.38)
		cam_offset += Vector3(0.0, 3.8, 4.8 if is_player_offense else -4.8)
		target_fov = 70.0
	elif fire_active:
		target_fov = 67.0
	var target_cam := focus + cam_offset
	if is_player_offense:
		target_cam.z = minf(target_cam.z, 8.2)
	if not _cam_base_init:
		_cam_base_pos = target_cam
		_cam_base_init = true
	elif delta > 0.0:
		var cam_t := 1.0 - exp(-10.0 * delta)
		var fov_t := 1.0 - exp(-8.8 * delta)
		_cam_base_pos = _cam_base_pos.lerp(target_cam, cam_t)
		camera.fov = lerpf(camera.fov, target_fov - _camera_fov_punch, fov_t)
	var shake_offset := Vector3.ZERO
	if shake_trauma > 0.0:
		var mag := shake_trauma * shake_trauma * 1.1 * shake_strength * _get_effective_shake_scale()
		shake_offset = Vector3(randf_range(-mag, mag), randf_range(-mag, mag), 0.0)
	camera.position = _cam_base_pos + shake_offset
	camera.look_at(focus + Vector3(0, 0, -9.5 if is_player_offense else 9.5), Vector3.UP)

	# Project WR [A]/[Y]/[B] icon badges to screen (color-coded by openness + off-screen edge arrows)
	var show_badges := (phase == Phase.LIVE_PLAY and is_player_offense and int(ball["carrier_idx"]) == 0 and not bool(ball["in_air"]))
	var vp_size := get_viewport().get_visible_rect().size
	if vp_size.x < 10.0:
		vp_size = Vector2(1280.0, 720.0)
	for i in range(3):
		var lbl := _badge_labels[i]
		var wr_idx := i + 1
		if show_badges and wr_idx < offense.size():
			var wr_pos: Vector3 = offense[wr_idx]["pos"]
			var wpos: Vector3 = wr_pos + Vector3(0, 3.0, 0)
			var nearest_d := 999.0
			for d in defense:
				if float(d["stun"]) <= 0.0:
					nearest_d = minf(nearest_d, wr_pos.distance_to(d["pos"]))
			var badge_col := Color8(74, 222, 128) if nearest_d > 4.5 else (Color8(250, 204, 21) if nearest_d > 2.8 else Color8(248, 113, 113))
			lbl.add_theme_color_override("font_color", badge_col)
			var base_tag := String(offense[wr_idx]["tag"])
			var screen_pos := camera.unproject_position(wpos)
			if camera.is_position_behind(wpos):
				screen_pos = Vector2(vp_size.x - screen_pos.x, vp_size.y - 36.0)
			var clamped_x := clampf(screen_pos.x - 14.0, 24.0, vp_size.x - 64.0)
			var clamped_y := clampf(screen_pos.y - 12.0, 88.0, vp_size.y - 36.0)
			var off_screen := (absf(clamped_x - (screen_pos.x - 14.0)) > 2.0 or absf(clamped_y - (screen_pos.y - 12.0)) > 2.0 or camera.is_position_behind(wpos))
			if off_screen:
				var arrow := "^" if clamped_y <= 90.0 else ("<" if clamped_x <= 26.0 else ">")
				lbl.text = "%s%s" % [arrow, base_tag]
			else:
				lbl.text = base_tag
			lbl.position = Vector2(clamped_x, clamped_y)
			lbl.visible = true
			continue
		lbl.visible = false

func _get_jumbotron_ticker_line() -> String:
	if _jumbotron_ticker_idx == 1:
		return "LEAD PASSING: %d YDS  |  PRESSURE: %d SACKS" % [match_pass_yds, match_sacks]
	if _jumbotron_ticker_idx == 2:
		var status := "ON FIRE!" if (on_fire_timer > 0.0 or GameState.has_relic(BlitzData.RelicId.PERMANENT_ON_FIRE)) else "BLITZ ARENA LIVE"
		return "TD TRACKER: %d TDS  |  %s" % [match_tds, status]
	return "PASS YDS: %d  •  SACKS: %d  •  TDS: %d" % [match_pass_yds, match_sacks, match_tds]

	# Jumbotron update
func _update_hud() -> void:
	var poss_tag := "OFFENSE" if is_player_offense else "DEFENSE"
	var q_tag := "OT" if quarter >= 5 else ("Q%d" % mini(quarter, 4))
	var stop_tag := " [STOP]" if clock_stopped else ""
	score_label.text = "%s %d  -  %d %s   |   %s %02ds%s  [%s]" % [
		_arch_spec["name"],
		player_score,
		cpu_score,
		_opp_spec["name"],
		q_tag,
		ceili(maxf(0.0, quarter_clock)),
		stop_tag,
		poss_tag,
	]
	if _urgency_banner != null and _urgency_label != null:
		var show_urg := is_two_minute_drill() or quarter >= 5 or _urgency_flash_timer > 0.0
		_urgency_banner.visible = show_urg
		if show_urg:
			if quarter >= 5:
				_urgency_label.text = "SUDDEN DEATH OT • NEXT SCORE WINS!"
			elif clock_stopped:
				_urgency_label.text = "2-MIN DRILL • CLOCK STOPPED!"
			else:
				_urgency_label.text = "2-MIN DRILL • HURRY UP!"
	var to_go := maxi(1, roundi(first_down_yard - los_yard))
	var fg_hint := ("  |  [X] FG (+3)" if los_yard >= 40.0 else "  |  [X] PUNT") if (phase == Phase.PRE_SNAP and is_player_offense and down == 4) else ""
	down_label.text = "DOWN %d  •  %d YDS TO GO  •  BALL ON %d%s" % [down, to_go, roundi(los_yard), fg_hint]
	controls_label.text = "[A/Y/B] PASS  [B] SPIN/DIVE  [Y] HURDLE/STIFF  [A] LATERAL  [X] SIG  [RT] TURBO" if is_player_offense else "[B] DIVE TACKLE  [A] SHOVE/SWAT  [Y] SWITCH  [X] SIG  [RT] TURBO"
	turbo_bar.value = turbo
	gb_bar.value = gamebreaker
	if _blitz_bar != null:
		_blitz_bar.value = blitz_meter
	if _blitz_label != null:
		if super_blitz_timer > 0.0:
			_blitz_label.text = "SUPER BLITZ ACTIVE!"
		elif blitz_meter >= 100.0:
			_blitz_label.text = "BLITZ FULL! [X] SUPER BLITZ  [B] MEGA DIVE"
		else:
			_blitz_label.text = "BLITZ METER [X SUPER / B MEGA]"
	if _jumbotron_label != null:
		var fire_tag := "  •  ON FIRE!" if (on_fire_timer > 0.0 or GameState.has_relic(BlitzData.RelicId.PERMANENT_ON_FIRE)) else ""
		_jumbotron_label.text = "%s  %d  -  %d  %s\nQ%d  %02ds%s\n%s" % [
			_arch_spec["name"],
			player_score,
			cpu_score,
			_opp_spec["name"],
			mini(quarter, 4),
			ceili(maxf(0.0, quarter_clock)),
			fire_tag,
			_get_jumbotron_ticker_line(),
		]
