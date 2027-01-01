extends Control

@onready var play_button: Button = %PlayButton
@onready var quit_button: Button = %QuitButton
@onready var stats_label: Label = %StatsLabel
var _versus_button: Button
var _settings_button: Button
var _practice_button: Button
var _options_button: Button
var _options_backdrop: ColorRect
var _options_panel: PanelContainer
var _difficulty_button: Button
var _rumble_button: Button
var _close_options_button: Button
var _trophy_button: Button

func _ready() -> void:
	stats_label.text = "TROPHY TOKENS: %d   |   RUNS WON: %d   |   TOTAL TDS: %d" % [
		GameState.trophy_tokens,
		GameState.runs_won,
		GameState.total_touchdowns,
	]
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	_versus_button = Button.new()
	_versus_button.custom_minimum_size = Vector2(360, 52)
	_versus_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_versus_button.add_theme_font_size_override("font_size", 20)
	_versus_button.text = "2P COUCH VERSUS (2ND CONTROLLER)"
	_versus_button.pressed.connect(_on_versus_pressed)
	var center_box := play_button.get_parent()
	center_box.add_child(_versus_button)
	center_box.move_child(_versus_button, play_button.get_index() + 1)

	_settings_button = Button.new()
	_settings_button.custom_minimum_size = Vector2(360, 52)
	_settings_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_settings_button.add_theme_font_size_override("font_size", 20)
	_settings_button.text = "CONTROLS & ACCESSIBILITY"
	_settings_button.pressed.connect(_on_settings_pressed)
	center_box.add_child(_settings_button)
	center_box.move_child(_settings_button, _versus_button.get_index() + 1)

	_practice_button = Button.new()
	_practice_button.custom_minimum_size = Vector2(360, 52)
	_practice_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_practice_button.add_theme_font_size_override("font_size", 20)
	_practice_button.text = "PRACTICE / TUTORIAL"
	_practice_button.pressed.connect(_on_practice_pressed)
	center_box.add_child(_practice_button)
	center_box.move_child(_practice_button, _settings_button.get_index() + 1)

	_options_button = Button.new()
	_options_button.custom_minimum_size = Vector2(360, 52)
	_options_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_options_button.add_theme_font_size_override("font_size", 20)
	_options_button.text = "OPTIONS & CONTROLS"
	_options_button.pressed.connect(_open_options)
	center_box.add_child(_options_button)
	center_box.move_child(_options_button, _practice_button.get_index() + 1)

	_trophy_button = Button.new()
	_trophy_button.custom_minimum_size = Vector2(360, 52)
	_trophy_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_trophy_button.add_theme_font_size_override("font_size", 20)
	_trophy_button.text = "CAREER & TROPHY ROOM"
	_trophy_button.pressed.connect(_on_trophy_pressed)
	center_box.add_child(_trophy_button)
	center_box.move_child(_trophy_button, _options_button.get_index() + 1)

	_build_options_modal()
	play_button.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if _options_panel != null and _options_panel.visible:
		if event.is_action_pressed("ui_cancel"):
			_close_options()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_left") and _difficulty_button.has_focus():
			_cycle_difficulty(-1)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_right") and _difficulty_button.has_focus():
			_cycle_difficulty(1)
			get_viewport().set_input_as_handled()

func _build_options_modal() -> void:
	_options_backdrop = ColorRect.new()
	_options_backdrop.visible = false
	_options_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_options_backdrop.color = Color(0.02, 0.04, 0.08, 0.82)
	add_child(_options_backdrop)

	_options_panel = PanelContainer.new()
	_options_panel.visible = false
	_options_panel.set_anchors_preset(Control.PRESET_CENTER)
	_options_panel.offset_left = -380.0
	_options_panel.offset_top = -270.0
	_options_panel.offset_right = 380.0
	_options_panel.offset_bottom = 270.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.12, 0.22, 0.98)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color8(56, 189, 248)
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	_options_panel.add_theme_stylebox_override("panel", style)
	add_child(_options_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	_options_panel.add_child(vbox)

	var header := Label.new()
	header.text = "OPTIONS & CONTROLS"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 28)
	header.add_theme_color_override("font_color", Color8(250, 204, 21))
	vbox.add_child(header)

	_difficulty_button = Button.new()
	_difficulty_button.custom_minimum_size = Vector2(0, 48)
	_difficulty_button.add_theme_font_size_override("font_size", 18)
	_difficulty_button.pressed.connect(func() -> void: _cycle_difficulty(1))
	vbox.add_child(_difficulty_button)

	_rumble_button = Button.new()
	_rumble_button.custom_minimum_size = Vector2(0, 48)
	_rumble_button.add_theme_font_size_override("font_size", 18)
	_rumble_button.pressed.connect(_toggle_rumble)
	vbox.add_child(_rumble_button)

	var controls_box := PanelContainer.new()
	var cstyle := StyleBoxFlat.new()
	cstyle.bg_color = Color(0.05, 0.08, 0.14, 0.9)
	cstyle.corner_radius_top_left = 6
	cstyle.corner_radius_top_right = 6
	cstyle.corner_radius_bottom_left = 6
	cstyle.corner_radius_bottom_right = 6
	cstyle.content_margin_left = 16
	cstyle.content_margin_right = 16
	cstyle.content_margin_top = 12
	cstyle.content_margin_bottom = 12
	controls_box.add_theme_stylebox_override("panel", cstyle)
	vbox.add_child(controls_box)

	var controls_vbox := VBoxContainer.new()
	controls_vbox.add_theme_constant_override("separation", 6)
	controls_box.add_child(controls_vbox)

	var ctrl_title := Label.new()
	ctrl_title.text = "GAMEPAD & KEYBOARD CONTROLS"
	ctrl_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ctrl_title.add_theme_font_size_override("font_size", 17)
	ctrl_title.add_theme_color_override("font_color", Color8(56, 189, 248))
	controls_vbox.add_child(ctrl_title)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 6)
	controls_vbox.add_child(grid)

	var bindings: Array[Array] = [
		["MOVE / STEER", "L-STICK / D-PAD / WASD"],
		["SNAP / PASS / SWITCH DEF", "A / SPACE / ENTER"],
		["JUKE / SPIN / BIG-HIT DIVE", "B / SHIFT"],
		["SIGNATURE / POWER SHOVE", "X / F"],
		["HURDLE / LATERAL / SWAT", "Y / R"],
		["TURBO SPRINT", "RT / LT / CTRL"],
		["FLIP PLAYBOOK", "LB / RB / Q / E"],
	]
	for pair: Array in bindings:
		var action_lbl := Label.new()
		action_lbl.text = String(pair[0])
		action_lbl.add_theme_font_size_override("font_size", 14)
		action_lbl.add_theme_color_override("font_color", Color8(226, 232, 240))
		grid.add_child(action_lbl)
		var key_lbl := Label.new()
		key_lbl.text = String(pair[1])
		key_lbl.add_theme_font_size_override("font_size", 14)
		key_lbl.add_theme_color_override("font_color", Color8(250, 204, 21))
		grid.add_child(key_lbl)

	_close_options_button = Button.new()
	_close_options_button.custom_minimum_size = Vector2(240, 46)
	_close_options_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_close_options_button.add_theme_font_size_override("font_size", 18)
	_close_options_button.text = "CLOSE  [B / ESC]"
	_close_options_button.pressed.connect(_close_options)
	vbox.add_child(_close_options_button)

	_difficulty_button.focus_neighbor_bottom = _rumble_button.get_path()
	_difficulty_button.focus_neighbor_top = _close_options_button.get_path()
	_rumble_button.focus_neighbor_top = _difficulty_button.get_path()
	_rumble_button.focus_neighbor_bottom = _close_options_button.get_path()
	_close_options_button.focus_neighbor_top = _rumble_button.get_path()
	_close_options_button.focus_neighbor_bottom = _difficulty_button.get_path()

	_refresh_options_labels()

func _refresh_options_labels() -> void:
	var diff_spec: Dictionary = GameState.get_difficulty_spec()
	var diff_name: String = String(diff_spec.get("name", "PRO"))
	var diff_desc: String = String(diff_spec.get("desc", ""))
	if _difficulty_button != null:
		_difficulty_button.text = "DIFFICULTY: %s  (< / >)  —  %s" % [diff_name, diff_desc]
	if _rumble_button != null:
		_rumble_button.text = "CONTROLLER RUMBLE: %s" % ("ON" if GameState.rumble_enabled else "OFF")

func _open_options() -> void:
	AudioManager.play_ui_confirm()
	_refresh_options_labels()
	_options_backdrop.visible = true
	_options_panel.visible = true
	_difficulty_button.grab_focus()

func _close_options() -> void:
	AudioManager.play_ui_move()
	_options_panel.visible = false
	_options_backdrop.visible = false
	_options_button.grab_focus()

func _cycle_difficulty(delta: int) -> void:
	var count: int = BlitzData.DIFFICULTIES.size()
	var next_id: int = posmod(GameState.difficulty + delta, count)
	GameState.set_difficulty(next_id)
	AudioManager.play_ui_move()
	_refresh_options_labels()

func _toggle_rumble() -> void:
	GameState.set_rumble_enabled(not GameState.rumble_enabled)
	AudioManager.play_ui_move()
	_refresh_options_labels()

func _on_play_pressed() -> void:
	GameState.is_two_player = false
	AudioManager.play_ui_confirm()
	GameState.request_screen("draft")

func _on_versus_pressed() -> void:
	GameState.is_two_player = true
	AudioManager.play_ui_confirm()
	GameState.start_new_run(GameState.selected_archetype)
	GameState.request_screen("match")

func _on_settings_pressed() -> void:
	AudioManager.play_ui_confirm()
	GameState.request_screen("settings")

func _on_practice_pressed() -> void:
	GameState.is_two_player = false
	AudioManager.play_ui_confirm()
	GameState.start_new_run(GameState.selected_archetype)
	GameState.is_practice_mode = true
	GameState.request_screen("match")

func _on_trophy_pressed() -> void:
	AudioManager.play_ui_confirm()
	GameState.request_screen("trophy_room")

func _on_quit_pressed() -> void:
	get_tree().quit()
