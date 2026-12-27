extends Control

@onready var choices_row: HBoxContainer = %ChoicesRow

func _ready() -> void:
	var choices := GameState.get_relic_draft_choices(3)
	if choices.is_empty():
		GameState.request_screen("bracket")
		return
	var first_btn: Button = null
	for relic in choices:
		var rid: int = int(relic["id"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(300, 260)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.add_theme_font_size_override("font_size", 18)
		btn.text = "%s\n[%s]\n\n%s\n%s" % [
			relic["name"],
			relic["tag"],
			relic["desc1"],
			relic["desc2"],
		]
		btn.modulate = relic["color"]
		btn.pressed.connect(func() -> void:
			AudioManager.play_ui_confirm()
			GameState.add_relic(rid)
			GameState.request_screen("bracket")
		)
		choices_row.add_child(btn)
		if first_btn == null:
			first_btn = btn
	if first_btn != null:
		first_btn.grab_focus()
