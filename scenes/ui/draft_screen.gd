extends Control

@onready var cards_row: HBoxContainer = %CardsRow
@onready var back_button: Button = %BackButton
@onready var tokens_label: Label = %TokensLabel

var _first_button: Button = null
var _teams_row: HBoxContainer = null

func _ready() -> void:
	tokens_label.text = "TROPHY TOKENS: %d" % GameState.trophy_tokens
	back_button.pressed.connect(func() -> void:
		AudioManager.play_ui_move()
		GameState.request_screen("title")
	)
	_build_secret_teams_row()
	_build_cards()
	if _first_button != null:
		_first_button.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		AudioManager.play_ui_move()
		GameState.request_screen("title")

func _build_secret_teams_row() -> void:
	var vbox := cards_row.get_parent() as VBoxContainer
	if _teams_row == null:
		var lbl := Label.new()
		lbl.text = "JERSEY & SECRET TEAM BONUSES"
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 16)
		lbl.add_theme_color_override("font_color", Color8(56, 189, 248))
		vbox.add_child(lbl)
		vbox.move_child(lbl, back_button.get_index())

		_teams_row = HBoxContainer.new()
		_teams_row.alignment = BoxContainer.ALIGNMENT_CENTER
		_teams_row.add_theme_constant_override("separation", 12)
		vbox.add_child(_teams_row)
		vbox.move_child(_teams_row, back_button.get_index())

	for child in _teams_row.get_children():
		child.queue_free()

	for spec in BlitzData.SECRET_TEAMS:
		var tid: int = int(spec["id"])
		var unlocked: bool = GameState.is_secret_team_unlocked(tid)
		var selected: bool = (GameState.selected_secret_team == tid)
		var cost: int = int(spec.get("unlock_cost", 0))
		var status: String = "EQUIPPED" if selected else ("EQUIP" if unlocked else "UNLOCK: %d TOKENS" % cost)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(240, 68)
		btn.add_theme_font_size_override("font_size", 14)
		btn.text = "%s\n%s  [%s]" % [String(spec["name"]), String(spec["desc"]), status]
		var col: Color = spec["color"]
		btn.modulate = col if (unlocked or selected) else Color(0.62, 0.65, 0.72, 1.0)
		btn.pressed.connect(_on_secret_team_pressed.bind(tid))
		_teams_row.add_child(btn)

func _on_secret_team_pressed(team_id: int) -> void:
	if not GameState.is_secret_team_unlocked(team_id):
		if GameState.try_unlock_secret_team(team_id):
			AudioManager.play_ui_confirm()
			tokens_label.text = "TROPHY TOKENS: %d" % GameState.trophy_tokens
			_build_secret_teams_row()
		else:
			AudioManager.play_ui_move()
		return
	GameState.select_secret_team(team_id)
	AudioManager.play_ui_confirm()
	_build_secret_teams_row()

func _build_cards() -> void:
	_first_button = null
	for child in cards_row.get_children():
		child.queue_free()
	for spec in BlitzData.ARCHETYPES:
		var arch_id: int = int(spec["id"])
		var unlocked: bool = GameState.is_archetype_unlocked(arch_id)
		var cost: int = int(spec["unlock_cost"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(185, 290)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.add_theme_font_size_override("font_size", 15)
		var status_line := "READY" if unlocked else "UNLOCK: %d TOKENS" % cost
		btn.text = "%s\n[%s]\n\nSPD: %d\nPASS: %d\nSIG: %s\n%s\n\n%s" % [
			spec["name"],
			spec["role_tag"],
			int(spec["turbo_speed"]),
			int(spec["pass_speed"]),
			spec["signature_name"],
			spec["signature_desc"],
			status_line,
		]
		btn.modulate = spec["color"] if unlocked else Color(0.65, 0.65, 0.72, 1.0)
		btn.pressed.connect(_on_card_pressed.bind(arch_id))
		cards_row.add_child(btn)
		if _first_button == null:
			_first_button = btn

func _on_card_pressed(arch_id: int) -> void:
	if not GameState.is_archetype_unlocked(arch_id):
		if GameState.try_unlock_archetype(arch_id):
			AudioManager.play_ui_confirm()
			tokens_label.text = "TROPHY TOKENS: %d" % GameState.trophy_tokens
			_build_cards()
		else:
			AudioManager.play_ui_move()
		return
	AudioManager.play_ui_confirm()
	GameState.start_new_run(arch_id)
	GameState.request_screen("bracket")
