extends Control

const ACTION_LABELS := {
	"action_pass": "SNAP / PASS",
	"action_juke": "SPIN / DIVE",
	"action_signature": "SIGNATURE / FG",
	"action_switch": "SWITCH / HURDLE",
	"action_turbo": "TURBO",
	"action_pause": "PAUSE",
}

var _listening_action: String = ""
var _action_buttons: Dictionary = {}
var _high_contrast_btn: Button
var _reduced_shake_btn: Button
var _reset_btn: Button
var _back_btn: Button
var _status_label: Label

func _ready() -> void:
	_build_ui()
	_refresh_labels()
	if not _action_buttons.is_empty():
		var first_btn: Button = _action_buttons[GameState.REBINDABLE_ACTIONS[0]]
		first_btn.grab_focus()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color8(12, 16, 26)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -340.0
	panel.offset_top = -290.0
	panel.offset_right = 340.0
	panel.offset_bottom = 290.0
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "CONTROLS & ACCESSIBILITY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color8(250, 204, 21))
	vbox.add_child(title)

	_status_label = Label.new()
	_status_label.text = "Select an action to rebind (Key or Gamepad button)."
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(_status_label)

	var ordered_btns: Array[Button] = []
	for action: String in GameState.REBINDABLE_ACTIONS:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(580, 38)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		btn.pressed.connect(_on_rebind_pressed.bind(action))
		vbox.add_child(btn)
		_action_buttons[action] = btn
		ordered_btns.append(btn)

	_high_contrast_btn = Button.new()
	_high_contrast_btn.custom_minimum_size = Vector2(580, 40)
	_high_contrast_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_high_contrast_btn.pressed.connect(_on_toggle_high_contrast)
	vbox.add_child(_high_contrast_btn)
	ordered_btns.append(_high_contrast_btn)

	_reduced_shake_btn = Button.new()
	_reduced_shake_btn.custom_minimum_size = Vector2(580, 40)
	_reduced_shake_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_reduced_shake_btn.pressed.connect(_on_toggle_reduced_shake)
	vbox.add_child(_reduced_shake_btn)
	ordered_btns.append(_reduced_shake_btn)

	_reset_btn = Button.new()
	_reset_btn.custom_minimum_size = Vector2(580, 40)
	_reset_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_reset_btn.text = "RESET DEFAULT BINDINGS"
	_reset_btn.pressed.connect(_on_reset_pressed)
	vbox.add_child(_reset_btn)
	ordered_btns.append(_reset_btn)

	_back_btn = Button.new()
	_back_btn.custom_minimum_size = Vector2(580, 42)
	_back_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_back_btn.text = "BACK TO TITLE"
	_back_btn.pressed.connect(_on_back_pressed)
	vbox.add_child(_back_btn)
	ordered_btns.append(_back_btn)

	for i in range(ordered_btns.size()):
		var prev_b := ordered_btns[(i - 1 + ordered_btns.size()) % ordered_btns.size()]
		var next_b := ordered_btns[(i + 1) % ordered_btns.size()]
		ordered_btns[i].focus_neighbor_top = ordered_btns[i].get_path_to(prev_b)
		ordered_btns[i].focus_neighbor_bottom = ordered_btns[i].get_path_to(next_b)

func _refresh_labels() -> void:
	for action: String in GameState.REBINDABLE_ACTIONS:
		var btn: Button = _action_buttons[action]
		var nice_name: String = String(ACTION_LABELS.get(action, action))
		btn.text = "%s:  %s" % [nice_name, GameState.get_action_binding_label(action)]
	_high_contrast_btn.text = "HIGH-CONTRAST BALL & RING: %s" % ("ON" if GameState.high_contrast_visuals else "OFF")
	_reduced_shake_btn.text = "REDUCED SCREEN-SHAKE: %s" % ("ON" if GameState.reduced_screen_shake else "OFF")

func _on_rebind_pressed(action: String) -> void:
	_listening_action = action
	var nice_name: String = String(ACTION_LABELS.get(action, action))
	_status_label.text = "PRESS A KEY OR GAMEPAD BUTTON FOR %s..." % nice_name
	AudioManager.play_ui_move()

func _input(event: InputEvent) -> void:
	if _listening_action.is_empty():
		return
	if (event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo) or (event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed):
		GameState.rebind_action(_listening_action, event)
		var done_action := _listening_action
		_listening_action = ""
		_status_label.text = "Updated %s!" % String(ACTION_LABELS.get(done_action, done_action))
		AudioManager.play_ui_confirm()
		_refresh_labels()
		get_viewport().set_input_as_handled()

func _on_toggle_high_contrast() -> void:
	GameState.high_contrast_visuals = not GameState.high_contrast_visuals
	GameState.save_settings()
	AudioManager.play_ui_confirm()
	_refresh_labels()

func _on_toggle_reduced_shake() -> void:
	GameState.reduced_screen_shake = not GameState.reduced_screen_shake
	GameState.save_settings()
	AudioManager.play_ui_confirm()
	_refresh_labels()

func _on_reset_pressed() -> void:
	GameState.reset_default_bindings()
	_status_label.text = "Restored default bindings."
	AudioManager.play_ui_confirm()
	_refresh_labels()

func _on_back_pressed() -> void:
	AudioManager.play_ui_confirm()
	GameState.request_screen("title")
