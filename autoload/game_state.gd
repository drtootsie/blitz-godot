extends Node

signal screen_requested(screen_name: String)
signal relic_added(relic_id: int)
signal duo_unlocked(duo_id: int)

const META_SAVE_PATH := "user://blitz_meta.json"
const TOTAL_ROUNDS := 4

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

# Active Run State
var is_two_player: bool = false
var selected_archetype: int = BlitzData.ArchetypeId.SPEEDSTER
var current_round: int = 0 # 0..3 (round 3 is Boss Final)
var bracket_teams: Array[int] = []
var active_relics: Array[int] = []
var active_duos: Array[int] = []
var active_curse: int = -1
var active_halftime_chaos: int = BlitzData.HalftimeChaosId.NONE

func _ready() -> void:
	load_meta()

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

func request_screen(screen_name: String) -> void:
	screen_requested.emit(screen_name)
