extends Node

const SCENES := {
	"title": preload("res://scenes/ui/title_screen.tscn"),
	"draft": preload("res://scenes/ui/draft_screen.tscn"),
	"bracket": preload("res://scenes/ui/bracket_screen.tscn"),
	"match": preload("res://scenes/match/match_scene.tscn"),
	"relic_draft": preload("res://scenes/ui/relic_draft_screen.tscn"),
	"curse_pact": preload("res://scenes/ui/curse_pact_screen.tscn"),
	"settings": preload("res://scenes/ui/settings_screen.tscn"),
	"trophy_room": preload("res://scenes/ui/trophy_room_screen.tscn"),
}

@onready var screen_root: Node = $ScreenRoot
var _current_screen: Node = null

func _ready() -> void:
	GameState.screen_requested.connect(_on_screen_requested)
	_on_screen_requested("title")

func _on_screen_requested(screen_name: String) -> void:
	if _current_screen != null and is_instance_valid(_current_screen):
		_current_screen.queue_free()
		_current_screen = null
	var packed: PackedScene = SCENES.get(screen_name)
	if packed == null:
		push_error("Unknown screen: %s" % screen_name)
		return
	_current_screen = packed.instantiate()
	screen_root.add_child(_current_screen)
