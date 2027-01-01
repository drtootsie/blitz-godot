extends Control

@onready var play_button: Button = %PlayButton
@onready var quit_button: Button = %QuitButton
@onready var stats_label: Label = %StatsLabel
var _versus_button: Button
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

	_trophy_button = Button.new()
	_trophy_button.custom_minimum_size = Vector2(360, 52)
	_trophy_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_trophy_button.add_theme_font_size_override("font_size", 20)
	_trophy_button.text = "CAREER & TROPHY ROOM"
	_trophy_button.pressed.connect(_on_trophy_pressed)
	center_box.add_child(_trophy_button)
	center_box.move_child(_trophy_button, _versus_button.get_index() + 1)

	play_button.grab_focus()

func _on_play_pressed() -> void:
	GameState.is_two_player = false
	AudioManager.play_ui_confirm()
	GameState.request_screen("draft")

func _on_versus_pressed() -> void:
	GameState.is_two_player = true
	AudioManager.play_ui_confirm()
	GameState.start_new_run(GameState.selected_archetype)
	GameState.request_screen("match")

func _on_trophy_pressed() -> void:
	AudioManager.play_ui_confirm()
	GameState.request_screen("trophy_room")

func _on_quit_pressed() -> void:
	get_tree().quit()
