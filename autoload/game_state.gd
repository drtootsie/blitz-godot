extends Node

signal screen_requested(screen_name: String)
signal relic_added(relic_id: int)
signal duo_unlocked(duo_id: int)

const META_SAVE_PATH := "user://blitz_meta.json"
const SETTINGS_SAVE_PATH := "user://blitz_settings.json"
const TOTAL_ROUNDS := 4
const REBINDABLE_ACTIONS: Array[String] = [
	"action_pass",
	"action_juke",
	"action_signature",
	"action_switch",
	"action_turbo",
	"action_pause",
]

var trophy_tokens: int = 0
var unlocked_archetypes: Array[int] = [
	BlitzData.ArchetypeId.SPEEDSTER,
	BlitzData.ArchetypeId.ENFORCER,
	BlitzData.ArchetypeId.SHARPSHOOTER,
	BlitzData.ArchetypeId.PLAYMAKER,
]
var unlocked_secret_teams: Array[int] = [
	BlitzData.SecretTeamId.STANDARD,
]
var selected_secret_team: int = BlitzData.SecretTeamId.STANDARD
var runs_won: int = 0
var total_touchdowns: int = 0
var total_late_hits: int = 0
var high_contrast_visuals: bool = false
var reduced_screen_shake: bool = false
var custom_bindings: Dictionary = {}
var _default_action_events: Dictionary = {}
var difficulty: int = BlitzData.DifficultyId.PRO
var rumble_enabled: bool = true
var career_high_score: int = 0
var career_longest_td: int = 0
var career_most_sacks: int = 0
var career_win_streak: int = 0
var career_best_win_streak: int = 0
var unlocked_trophies: Array[int] = []

# Active Run State
var is_two_player: bool = false
var is_practice_mode: bool = false
var selected_archetype: int = BlitzData.ArchetypeId.SPEEDSTER
var current_round: int = 0 # 0..3 (round 3 is Boss Final)
var bracket_teams: Array[int] = []
var active_relics: Array[int] = []
var active_duos: Array[int] = []
var active_curse: int = -1
var active_halftime_chaos: int = BlitzData.HalftimeChaosId.NONE

func _ready() -> void:
	_capture_default_bindings()
	load_meta()
	load_settings()

func load_meta() -> void:
	if not FileAccess.file_exists(META_SAVE_PATH):
		return
	var f := FileAccess.open(META_SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var data: Dictionary = parsed
	trophy_tokens = int(data.get("trophy_tokens", 0))
	runs_won = int(data.get("runs_won", 0))
	total_touchdowns = int(data.get("total_touchdowns", 0))
	total_late_hits = int(data.get("total_late_hits", 0))
	difficulty = clampi(int(data.get("difficulty", BlitzData.DifficultyId.PRO)), 0, BlitzData.DIFFICULTIES.size() - 1)
	rumble_enabled = bool(data.get("rumble_enabled", true))
	career_high_score = int(data.get("career_high_score", 0))
	career_longest_td = int(data.get("career_longest_td", 0))
	career_most_sacks = int(data.get("career_most_sacks", 0))
	career_win_streak = int(data.get("career_win_streak", 0))
	career_best_win_streak = int(data.get("career_best_win_streak", 0))
	var saved_trophies: Array = data.get("unlocked_trophies", [])
	unlocked_trophies.clear()
	for tid in saved_trophies:
		unlocked_trophies.append(int(tid))
	var saved_unlocked: Array = data.get("unlocked_archetypes", [])
	if not saved_unlocked.is_empty():
		unlocked_archetypes.clear()
		for item in saved_unlocked:
			unlocked_archetypes.append(int(item))
	var saved_teams: Array = data.get("unlocked_secret_teams", [])
	if not saved_teams.is_empty():
		unlocked_secret_teams.clear()
		for tid in saved_teams:
			unlocked_secret_teams.append(int(tid))
	selected_secret_team = int(data.get("selected_secret_team", BlitzData.SecretTeamId.STANDARD))

func save_meta() -> void:
	var data := {
		"trophy_tokens": trophy_tokens,
		"unlocked_archetypes": unlocked_archetypes,
		"unlocked_secret_teams": unlocked_secret_teams,
		"selected_secret_team": selected_secret_team,
		"runs_won": runs_won,
		"total_touchdowns": total_touchdowns,
		"total_late_hits": total_late_hits,
		"difficulty": difficulty,
		"rumble_enabled": rumble_enabled,
		"career_high_score": career_high_score,
		"career_longest_td": career_longest_td,
		"career_most_sacks": career_most_sacks,
		"career_win_streak": career_win_streak,
		"career_best_win_streak": career_best_win_streak,
		"unlocked_trophies": unlocked_trophies,
	}
	var f := FileAccess.open(META_SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data, "\t"))

func is_archetype_unlocked(arch_id: int) -> bool:
	return arch_id in unlocked_archetypes

func try_unlock_archetype(arch_id: int) -> bool:
	if is_archetype_unlocked(arch_id):
		return true
	var spec := BlitzData.get_archetype(arch_id)
	var cost: int = int(spec.get("unlock_cost", 0))
	if trophy_tokens < cost:
		return false
	trophy_tokens -= cost
	unlocked_archetypes.append(arch_id)
	save_meta()
	return true

func start_new_run(archetype_id: int) -> void:
	is_practice_mode = false
	selected_archetype = archetype_id
	current_round = 0
	active_relics.clear()
	active_duos.clear()
	active_curse = -1
	active_halftime_chaos = BlitzData.HalftimeChaosId.NONE
	_generate_bracket()

func _generate_bracket() -> void:
	bracket_teams.clear()
	var regulars: Array[int] = [0, 1, 2, 3, 4, 5]
	regulars.shuffle()
	bracket_teams.append(regulars[0])
	bracket_teams.append(regulars[1])
	bracket_teams.append(regulars[2])
	var bosses: Array[int] = [6, 7, 8]
	bosses.shuffle()
	bracket_teams.append(bosses[0])

func get_current_opponent() -> Dictionary:
	if bracket_teams.is_empty():
		_generate_bracket()
	var idx := clampi(current_round, 0, bracket_teams.size() - 1)
	return BlitzData.get_team(bracket_teams[idx])

func has_relic(relic_id: int) -> bool:
	return relic_id in active_relics

func has_duo(duo_id: int) -> bool:
	return duo_id in active_duos

func add_relic(relic_id: int) -> void:
	if relic_id in active_relics:
		return
	active_relics.append(relic_id)
	relic_added.emit(relic_id)
	for duo in BlitzData.DUO_RELICS:
		var duo_id: int = int(duo["id"])
		if duo_id in active_duos:
			continue
		if int(duo["first"]) in active_relics and int(duo["second"]) in active_relics:
			active_duos.append(duo_id)
			duo_unlocked.emit(duo_id)

func get_relic_draft_choices(count: int = 3) -> Array[Dictionary]:
	var pool: Array[Dictionary] = []
	for relic in BlitzData.RELICS:
		if not (int(relic["id"]) in active_relics):
			pool.append(relic)
	pool.shuffle()
	var result: Array[Dictionary] = []
	for i in range(mini(count, pool.size())):
		result.append(pool[i])
	return result

func advance_round(won: bool) -> void:
	if won:
		trophy_tokens += 15 if current_round < TOTAL_ROUNDS - 1 else 40
		current_round += 1
		if current_round >= TOTAL_ROUNDS:
			runs_won += 1
		save_meta()

func is_run_complete() -> bool:
	return current_round >= TOTAL_ROUNDS

func set_difficulty(diff_id: int) -> void:
	difficulty = clampi(diff_id, 0, BlitzData.DIFFICULTIES.size() - 1)
	save_meta()

func set_rumble_enabled(enabled: bool) -> void:
	rumble_enabled = enabled
	save_meta()

func get_difficulty_spec() -> Dictionary:
	return BlitzData.get_difficulty(difficulty)

func is_secret_team_unlocked(team_id: int) -> bool:
	return team_id in unlocked_secret_teams

func try_unlock_secret_team(team_id: int) -> bool:
	if is_secret_team_unlocked(team_id):
		return true
	var spec: Dictionary = BlitzData.get_secret_team(team_id)
	var cost: int = int(spec.get("unlock_cost", 0))
	if trophy_tokens < cost:
		return false
	trophy_tokens -= cost
	unlocked_secret_teams.append(team_id)
	selected_secret_team = team_id
	save_meta()
	return true

func select_secret_team(team_id: int) -> void:
	if is_secret_team_unlocked(team_id):
		selected_secret_team = team_id
		save_meta()

func get_effective_archetype(arch_id: int) -> Dictionary:
	var base: Dictionary = BlitzData.get_archetype(arch_id).duplicate()
	if selected_secret_team != BlitzData.SecretTeamId.STANDARD and is_secret_team_unlocked(selected_secret_team):
		var team_spec: Dictionary = BlitzData.get_secret_team(selected_secret_team)
		base["color"] = team_spec["color"]
		base["base_speed"] = float(base.get("base_speed", 300.0)) + float(team_spec.get("speed_bonus", 0.0))
		base["turbo_speed"] = float(base.get("turbo_speed", 450.0)) + float(team_spec.get("speed_bonus", 0.0))
		base["pass_speed"] = float(base.get("pass_speed", 700.0)) + float(team_spec.get("pass_bonus", 0.0))
		base["tackle_force"] = float(base.get("tackle_force", 1.0)) + float(team_spec.get("tackle_bonus", 0.0))
		base["secret_team_name"] = String(team_spec.get("name", ""))
	return base

func is_trophy_unlocked(trophy_id: int) -> bool:
	return trophy_id in unlocked_trophies

func unlock_trophy(trophy_id: int) -> bool:
	if trophy_id in unlocked_trophies:
		return false
	unlocked_trophies.append(trophy_id)
	return true

func record_match_result(p_score: int, sacks: int, longest_td: int, won: bool, is_champ: bool) -> Array[int]:
	career_high_score = maxi(career_high_score, p_score)
	career_longest_td = maxi(career_longest_td, longest_td)
	career_most_sacks = maxi(career_most_sacks, sacks)
	if won:
		career_win_streak += 1
		career_best_win_streak = maxi(career_best_win_streak, career_win_streak)
	else:
		career_win_streak = 0
	var newly_unlocked: Array[int] = []
	if won and unlock_trophy(BlitzData.TrophyId.FIRST_WIN):
		newly_unlocked.append(BlitzData.TrophyId.FIRST_WIN)
	if longest_td >= 60 and unlock_trophy(BlitzData.TrophyId.LONG_BOMB):
		newly_unlocked.append(BlitzData.TrophyId.LONG_BOMB)
	if sacks >= 3 and unlock_trophy(BlitzData.TrophyId.SACK_MASTER):
		newly_unlocked.append(BlitzData.TrophyId.SACK_MASTER)
	if career_best_win_streak >= 3 and unlock_trophy(BlitzData.TrophyId.STREAK_KING):
		newly_unlocked.append(BlitzData.TrophyId.STREAK_KING)
	if p_score >= 28 and unlock_trophy(BlitzData.TrophyId.HIGH_ROLLER):
		newly_unlocked.append(BlitzData.TrophyId.HIGH_ROLLER)
	if is_champ and won and unlock_trophy(BlitzData.TrophyId.CHAMPION):
		newly_unlocked.append(BlitzData.TrophyId.CHAMPION)
	save_meta()
	return newly_unlocked

func request_screen(screen_name: String) -> void:
	screen_requested.emit(screen_name)

func _capture_default_bindings() -> void:
	_default_action_events.clear()
	for action: String in REBINDABLE_ACTIONS:
		if InputMap.has_action(action):
			var evs: Array[InputEvent] = []
			for ev in InputMap.action_get_events(action):
				evs.append(ev.duplicate())
			_default_action_events[action] = evs

func _serialize_event(ev: InputEvent) -> Dictionary:
	if ev is InputEventKey:
		var kev := ev as InputEventKey
		return {"type": "key", "keycode": int(kev.keycode)}
	if ev is InputEventJoypadButton:
		var jev := ev as InputEventJoypadButton
		return {"type": "joy_button", "button_index": int(jev.button_index)}
	if ev is InputEventJoypadMotion:
		var mev := ev as InputEventJoypadMotion
		return {"type": "joy_axis", "axis": int(mev.axis), "axis_value": float(mev.axis_value)}
	return {}

func _deserialize_event(d: Dictionary) -> InputEvent:
	var t := String(d.get("type", ""))
	if t == "key":
		var kev := InputEventKey.new()
		kev.keycode = int(d.get("keycode", 0)) as Key
		return kev
	if t == "joy_button":
		var jev := InputEventJoypadButton.new()
		jev.button_index = int(d.get("button_index", 0)) as JoyButton
		return jev
	if t == "joy_axis":
		var mev := InputEventJoypadMotion.new()
		mev.axis = int(d.get("axis", 0)) as JoyAxis
		mev.axis_value = float(d.get("axis_value", 1.0))
		return mev
	return null

func rebind_action(action: String, new_event: InputEvent) -> void:
	if not InputMap.has_action(action) or new_event == null:
		return
	var is_key := new_event is InputEventKey
	var is_joy := (new_event is InputEventJoypadButton) or (new_event is InputEventJoypadMotion)
	var kept: Array[InputEvent] = []
	for ev in InputMap.action_get_events(action):
		if is_key and ev is InputEventKey:
			continue
		if is_joy and (ev is InputEventJoypadButton or ev is InputEventJoypadMotion):
			continue
		kept.append(ev)
	InputMap.action_erase_events(action)
	for ev in kept:
		InputMap.action_add_event(action, ev)
	InputMap.action_add_event(action, new_event)
	var serialized: Array[Dictionary] = []
	for ev in InputMap.action_get_events(action):
		var sd := _serialize_event(ev)
		if not sd.is_empty():
			serialized.append(sd)
	custom_bindings[action] = serialized
	save_settings()

func reset_default_bindings() -> void:
	for action: String in _default_action_events.keys():
		if not InputMap.has_action(action):
			continue
		InputMap.action_erase_events(action)
		var evs: Array = _default_action_events[action]
		for ev in evs:
			InputMap.action_add_event(action, (ev as InputEvent).duplicate())
	custom_bindings.clear()
	save_settings()

func get_action_binding_label(action: String) -> String:
	if not InputMap.has_action(action):
		return "UNBOUND"
	var parts: Array[String] = []
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			parts.append(OS.get_keycode_string((ev as InputEventKey).keycode))
		elif ev is InputEventJoypadButton:
			parts.append("PadBtn %d" % int((ev as InputEventJoypadButton).button_index))
		elif ev is InputEventJoypadMotion:
			parts.append("PadAxis %d" % int((ev as InputEventJoypadMotion).axis))
	return " / ".join(parts) if not parts.is_empty() else "UNBOUND"

func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_SAVE_PATH):
		return
	var f := FileAccess.open(SETTINGS_SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var data: Dictionary = parsed
	high_contrast_visuals = bool(data.get("high_contrast_visuals", false))
	reduced_screen_shake = bool(data.get("reduced_screen_shake", false))
	var saved_bindings = data.get("bindings", {})
	if typeof(saved_bindings) == TYPE_DICTIONARY:
		custom_bindings = saved_bindings.duplicate(true)
		for action_key in custom_bindings.keys():
			var action := String(action_key)
			if not InputMap.has_action(action):
				continue
			var list = custom_bindings[action_key]
			if typeof(list) != TYPE_ARRAY or (list as Array).is_empty():
				continue
			InputMap.action_erase_events(action)
			for item in list:
				if typeof(item) == TYPE_DICTIONARY:
					var ev := _deserialize_event(item as Dictionary)
					if ev != null:
						InputMap.action_add_event(action, ev)

func save_settings() -> void:
	var data := {
		"high_contrast_visuals": high_contrast_visuals,
		"reduced_screen_shake": reduced_screen_shake,
		"bindings": custom_bindings,
	}
	var f := FileAccess.open(SETTINGS_SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data, "\t"))
