extends Control

@onready var records_label: Label = %RecordsLabel
@onready var trophy_grid: GridContainer = %TrophyGrid
@onready var back_button: Button = %BackButton

func _ready() -> void:
	records_label.text = "HIGH SCORE: %d   |   LONGEST TD: %d YDS   |   MOST SACKS: %d   |   WIN STREAK: %d (BEST: %d)   |   RUNS WON: %d" % [
		GameState.career_high_score,
		GameState.career_longest_td,
		GameState.career_most_sacks,
		GameState.career_win_streak,
		GameState.career_best_win_streak,
		GameState.runs_won,
	]
	back_button.pressed.connect(_on_back_pressed)
	_build_trophies()
	back_button.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()

func _build_trophies() -> void:
	for child in trophy_grid.get_children():
		child.queue_free()
	for spec in BlitzData.TROPHIES:
		var tid: int = int(spec["id"])
		var unlocked: bool = GameState.is_trophy_unlocked(tid)
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(360, 120)
		var style := StyleBoxFlat.new()
		var col: Color = spec["color"]
		style.bg_color = Color(0.08, 0.12, 0.22, 0.96) if unlocked else Color(0.05, 0.07, 0.12, 0.85)
		style.border_width_left = 2
		style.border_width_top = 2
		style.border_width_right = 2
		style.border_width_bottom = 2
		style.border_color = col if unlocked else Color(0.28, 0.32, 0.40, 0.8)
		style.corner_radius_top_left = 8
		style.corner_radius_top_right = 8
		style.corner_radius_bottom_left = 8
		style.corner_radius_bottom_right = 8
		style.content_margin_left = 16
		style.content_margin_right = 16
		style.content_margin_top = 12
		style.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", style)

		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 6)
		card.add_child(vbox)

		var title := Label.new()
		title.text = "[%s] %s" % ["UNLOCKED" if unlocked else "LOCKED", String(spec["name"])]
		title.add_theme_font_size_override("font_size", 18)
		title.add_theme_color_override("font_color", col if unlocked else Color(0.55, 0.60, 0.68, 1.0))
		vbox.add_child(title)

		var desc := Label.new()
		desc.text = String(spec["desc"])
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 14)
		desc.add_theme_color_override("font_color", Color8(226, 232, 240) if unlocked else Color(0.45, 0.50, 0.58, 1.0))
		vbox.add_child(desc)

		trophy_grid.add_child(card)

func _on_back_pressed() -> void:
	AudioManager.play_ui_move()
	GameState.request_screen("title")
