extends Control

@onready var round_label: Label = %RoundLabel
@onready var opponent_label: Label = %OpponentLabel
@onready var scouting_label: Label = %ScoutingLabel
@onready var relics_label: Label = %RelicsLabel
@onready var kickoff_button: Button = %KickoffButton

func _ready() -> void:
	var opp: Dictionary = GameState.get_current_opponent()
	var arch: Dictionary = BlitzData.get_archetype(GameState.selected_archetype)
	var is_boss: bool = bool(opp["is_boss"])
	round_label.text = "ROUND %d OF %d  %s" % [
		GameState.current_round + 1,
		GameState.TOTAL_ROUNDS,
		"•  BOSS FINAL!" if is_boss else "",
	]
	opponent_label.text = "%s  VS  %s" % [arch["name"], opp["name"]]
	opponent_label.modulate = opp["color"]
	scouting_label.text = "TENDENCY: %s\nSCOUTING TIP: %s" % [opp["tendency"], opp["tip"]]

	var relic_names: PackedStringArray = []
	for rid in GameState.active_relics:
		relic_names.append(BlitzData.get_relic(rid)["name"])
	for did in GameState.active_duos:
		relic_names.append("★ DUO: " + BlitzData.get_duo_relic(did)["name"])
	relics_label.text = "ACTIVE RELICS: " + (", ".join(relic_names) if not relic_names.is_empty() else "NONE YET")

	kickoff_button.pressed.connect(func() -> void:
		AudioManager.play_whistle()
		if GameState.current_round == GameState.TOTAL_ROUNDS - 1:
			GameState.request_screen("curse_pact")
		else:
			GameState.request_screen("match")
	)
	kickoff_button.grab_focus()
