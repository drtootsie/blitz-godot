extends Control

@onready var cards_row: HBoxContainer = %CardsRow
@onready var back_button: Button = %BackButton
@onready var tokens_label: Label = %TokensLabel

var _first_button: Button = null

func _ready() -> void:
	tokens_label.text = "TROPHY TOKENS: %d" % GameState.trophy_tokens
	back_button.pressed.connect(func() -> void:
		AudioManager.play_ui_move()
		GameState.request_screen("title")
	)
	_build_cards()
	if _first_button != null:
		_first_button.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		AudioManager.play_ui_move()
		GameState.request_screen("title")

func _build_cards() -> void:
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
