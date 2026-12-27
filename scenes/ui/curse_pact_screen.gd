extends Control

@onready var curses_row: HBoxContainer = %CursesRow
@onready var decline_button: Button = %DeclineButton

func _ready() -> void:
	var first_btn: Button = null
	for curse in BlitzData.CURSES:
		var cid: int = int(curse["id"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(300, 240)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.add_theme_font_size_override("font_size", 17)
		btn.text = "%s\n\n%s\n\n%s" % [
			curse["name"],
			curse["reward"],
			curse["risk"],
		]
		btn.modulate = curse["color"]
		btn.pressed.connect(func() -> void:
			AudioManager.play_ui_confirm()
			GameState.active_curse = cid
			GameState.request_screen("match")
		)
		curses_row.add_child(btn)
		if first_btn == null:
			first_btn = btn

	decline_button.pressed.connect(func() -> void:
		AudioManager.play_ui_move()
		GameState.active_curse = -1
		GameState.request_screen("match")
	)
	if first_btn != null:
		first_btn.grab_focus()
	else:
		decline_button.grab_focus()
