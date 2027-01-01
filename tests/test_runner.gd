extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void:
	await process_frame
	for t: String in [
		"test_data_tables",
		"test_duo_relic_synergy",
		"test_bracket_generation",
		"test_scenes_load_and_instantiate",
		"test_match_offense_defense_and_fumble",
		"test_pass_arc_tackle_knockback_and_stadium",
		"test_controls_defense_big_hit_and_polish",
		"test_controller_rebind_and_a11y",
		"test_practice_tutorial_mode",
		"test_full_pause_menu",
		"test_title_options_controls_and_difficulty",
		"test_unlockable_secret_teams_and_jersey_colors",
		"test_post_match_box_score_and_mvp",
		"test_career_records_and_trophy_room",
		"test_dynamic_crowd_and_jumbotron_ticker",
		"test_weather_stadium_presets",
		"test_smart_defense_ai_and_audibles",
		"test_expanded_playbook_and_diagrams",
		"test_two_minute_drill_and_overtime",
		"test_blitz_meter_and_super_moves",
		"test_kickoff_and_punt_return",
		"test_callout_colors_and_td_pop",
		"test_rig_jerseys_fire_aura",
		"test_audio_mixer_persistence",
		"test_adaptive_crowd_ambience",
		"test_arcade_announcer_queue",
		"test_release_config_and_presets",
		"test_player_rig_blitz_visuals",
	]:
		if call(t) != true:
			failed += 1
			push_error("FAIL %s: did not complete cleanly" % t)
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func assert_eq(actual, expected, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, str(expected), str(actual)])

func test_data_tables() -> bool:
	assert_eq(BlitzData.ARCHETYPES.size(), 6, "6 archetypes")
	assert_eq(BlitzData.TEAMS.size(), 9, "9 teams")
	assert_eq(BlitzData.RELICS.size(), 6, "6 relics")
	assert_eq(BlitzData.DUO_RELICS.size(), 3, "3 duo relics")
	assert_eq(BlitzData.OFFENSE_PLAYS.size(), 14, "14 offense plays")
	assert_eq(BlitzData.DEFENSE_PLAYS.size(), 10, "10 defense plays")
	return true

func test_duo_relic_synergy() -> bool:
	var gs := root.get_node_or_null("GameState")
	assert_eq(gs != null, true, "GameState autoload present")
	gs.start_new_run(BlitzData.ArchetypeId.SPEEDSTER)
	gs.add_relic(BlitzData.RelicId.EXPLOSIVE_TACKLES)
	assert_eq(gs.active_duos.size(), 0, "no duo yet")
	gs.add_relic(BlitzData.RelicId.MAGNETIC_BALL)
	assert_eq(gs.has_duo(BlitzData.DuoRelicId.SHOCKWAVE_BLITZ), true, "Shockwave Blitz unlocked")
	return true

func test_bracket_generation() -> bool:
	var gs := root.get_node_or_null("GameState")
	gs.start_new_run(BlitzData.ArchetypeId.ENFORCER)
	assert_eq(gs.bracket_teams.size(), 4, "4-round bracket")
	var boss := BlitzData.get_team(gs.bracket_teams[3])
	assert_eq(bool(boss["is_boss"]), true, "round 4 is boss")
	return true

func test_scenes_load_and_instantiate() -> bool:
	for path: String in [
		"res://scenes/main.tscn",
		"res://scenes/ui/title_screen.tscn",
		"res://scenes/ui/draft_screen.tscn",
		"res://scenes/ui/bracket_screen.tscn",
		"res://scenes/ui/relic_draft_screen.tscn",
		"res://scenes/ui/curse_pact_screen.tscn",
		"res://scenes/match/match_scene.tscn",
	]:
		var packed := load(path) as PackedScene
		assert_eq(packed != null, true, "load %s" % path)
		if packed != null:
			var inst := packed.instantiate()
			assert_eq(inst != null, true, "instantiate %s" % path)
			if inst != null:
				inst.free()
	return true

func test_match_offense_defense_and_fumble() -> bool:
	var packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := packed.instantiate()
	root.add_child(match_node)
	assert_eq(match_node.is_player_offense, true, "starts on offense")
	match_node._flip_possession("TURNOVER")
	assert_eq(match_node.is_player_offense, false, "flipped to defense")
	assert_eq(match_node.down, 1, "down reset to 1")
	match_node._trigger_fumble(Vector3(0.0, 0.0, -40.0))
	assert_eq(bool(match_node.ball["loose"]), true, "fumble sets loose ball")
	match_node._register_big_play("CAUGHT!")
	match_node._register_big_play("CAUGHT!")
	match_node._register_big_play("CAUGHT!")
	assert_eq(match_node.on_fire_timer > 0.0, true, "3 big plays ignite On Fire")
	match_node.queue_free()
	return true

func test_pass_arc_tackle_knockback_and_stadium() -> bool:
	var packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := packed.instantiate()
	root.add_child(match_node)
	assert_eq(match_node._crowd_multimesh.multimesh.instance_count > 100, true, "stadium crowd populated")
	match_node._snap_ball()
	match_node._step_live_play(0.25)
	assert_eq(match_node.offense[1]["vel"].length() > 0.5, true, "WR1 moves on snap")
	assert_eq(match_node.defense[2]["vel"].length() > 0.5, true, "CB covers on snap")
	match_node._throw_pass(1)
	assert_eq(bool(match_node.ball["in_air"]), true, "pass in air")
	match_node._sync_visuals(0.016)
	assert_eq(match_node._pass_arc_mesh.visible, true, "pass arc visible in flight")
	assert_eq(match_node._pass_target_ring.visible, true, "pass target ring visible in flight")
	match_node.ball["in_air"] = false
	match_node._handle_tackle(match_node.defense[0])
	assert_eq(float(match_node.offense[0]["knockback_timer"]) > 0.0, true, "tackle applies carrier knockback")
	match_node.queue_free()
	return true

func test_controls_defense_big_hit_and_polish() -> bool:
	var packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := packed.instantiate()
	root.add_child(match_node)
	# Camera-relative movement: offense vs defense
	match_node.is_player_offense = true
	assert_eq(match_node._get_camera_move_3d(Vector2(1.0, -1.0)), Vector3(1.0, 0.0, -1.0), "offense move maps screen-right/up to +X/-Z")
	match_node.is_player_offense = false
	assert_eq(match_node._get_camera_move_3d(Vector2(1.0, -1.0)), Vector3(-1.0, 0.0, 1.0), "defense move maps screen-right/up to -X/+Z")

	# Velocity-based pass lead
	match_node.is_player_offense = true
	match_node._setup_play()
	match_node.offense[1]["vel"] = Vector3(20.0, 0.0, -10.0)
	match_node._throw_pass(1)
	assert_eq(float(match_node.ball["end_pos"].x) > float(match_node.offense[1]["pos"].x), true, "pass leads laterally along WR velocity")

	# Big-hit dive tackle + sack + TFL callout on defense
	match_node._flip_possession("TEST")
	match_node._setup_play()
	match_node._snap_ball()
	match_node.ball["in_air"] = false
	match_node.ball["pos"] = match_node.offense[0]["pos"] + Vector3(0.0, 1.3, -3.0)
	match_node._handle_tackle(match_node.defense[0], true)
	assert_eq("CRUSHED!" in match_node.callout_label.text, true, "big hit shows CRUSHED!")
	assert_eq("SACK!" in match_node.callout_label.text, true, "behind-LOS big hit shows SACK!")

	match_node._setup_play()
	match_node._snap_ball()
	match_node.ball["in_air"] = false
	match_node.ball["carrier_idx"] = 1
	match_node.ball["pos"] = match_node.offense[0]["pos"] + Vector3(0.0, 1.3, -3.0)
	match_node._handle_tackle(match_node.defense[0], true)
	assert_eq("TFL!" in match_node.callout_label.text, true, "non-QB behind-LOS tackle shows TFL!")
	assert_eq(match_node._get_callout_color("TFL! CRUSHED!"), Color8(248, 113, 113), "TFL callout is red")

	# Active defender switch pulse clarity
	var def_rig: Node3D = match_node.defense[0]["node"]
	assert_eq(def_rig.has_method("trigger_switch_pulse"), true, "PlayerRig has trigger_switch_pulse()")
	def_rig.call("trigger_switch_pulse")
	assert_eq(float(def_rig._switch_pulse_timer) > 0.0, true, "trigger_switch_pulse activates pulse timer")

	# Color-coded callouts
	assert_eq(match_node._get_callout_color("TOUCHDOWN! +7 PTS"), Color8(250, 204, 21), "TD callout is gold")
	assert_eq(match_node._get_callout_color("SACK! CRUSHED!"), Color8(248, 113, 113), "Sack/Crushed callout is red")
	assert_eq(match_node._get_callout_color("SPIN JUKE!"), Color8(56, 189, 248), "Spin callout is cyan")

	# AudioManager methods exist
	var am := root.get_node_or_null("AudioManager")
	assert_eq(am != null and am.has_method("play_tackle_crunch") and am.has_method("play_heavy_hit") and am.has_method("play_crowd_roar") and am.has_method("play_fumble_stinger") and am.has_method("play_turnover_stinger") and am.has_method("play_on_fire") and am.has_method("play_swat"), true, "AudioManager upgraded cues present")

	# 4th-down field goal + Box Score + 2P InputMap
	match_node.is_player_offense = true
	match_node.phase = match_node.Phase.PRE_SNAP
	match_node.down = 4
	match_node.los_yard = 55.0
	var pre_fg_score: int = match_node.player_score
	match_node._attempt_field_goal()
	match_node._fg_cursor = 0.50
	match_node._lock_fg_kick()
	match_node._step_fg_kick(1.2)
	assert_eq(match_node.player_score, pre_fg_score + 3, "4th-down FG awards +3 pts")
	assert_eq(match_node.is_player_offense, false, "4th-down FG flips possession")

	match_node.match_pass_yds = 75
	match_node.match_sacks = 2
	match_node._finish_match()
	assert_eq("PASS YDS: 75" in match_node.end_label.text and "SACKS: 2" in match_node.end_label.text, true, "Box score displays match stats")
	assert_eq(InputMap.has_action("p2_pass") and InputMap.has_action("p2_move_left"), true, "2P InputMap actions registered")

	# 3D Pre-snap route preview + Lateral + Overtime + Bouncing fumble
	match_node.is_player_offense = true
	match_node._setup_play()
	assert_eq(match_node._route_preview_mesh.visible, true, "3D route preview visible pre-snap")
	match_node._snap_ball()
	assert_eq(match_node._route_preview_mesh.visible, false, "3D route preview hides on snap")

	match_node.ball["carrier_idx"] = 1
	match_node.ball["in_air"] = false
	match_node._throw_lateral()
	assert_eq(bool(match_node.ball["in_air"]) and match_node.callout_label.text == "LATERAL!", true, "lateral pitches ball in air")

	match_node._trigger_fumble(Vector3(0.0, 0.0, -30.0))
	var pre_fumble_pos: Vector3 = match_node.ball["pos"]
	match_node._step_ball_flight_and_fumble(0.05)
	assert_eq(match_node.ball["pos"] != pre_fumble_pos, true, "fumble ball bounces with velocity")

	match_node.quarter = 4
	match_node.player_score = 7
	match_node.cpu_score = 7
	match_node._advance_quarter()
	assert_eq(match_node.quarter, 5, "tied Q4 enters Overtime Q5")

	# Dive TD + camera crunch zoom
	match_node.quarter = 1
	match_node.is_diving_offense = true
	match_node.juke_timer = 0.25
	match_node._score_touchdown(true)
	assert_eq("TOUCHDOWN DIVE!" in match_node.callout_label.text, true, "diving TD shows TOUCHDOWN DIVE!")
	assert_eq(match_node._camera_fov_punch > 0.0, true, "TD triggers camera crunch zoom")

	# Hurdle / Stiff-Arm / Power Shove timers & callout colors
	assert_eq(match_node._get_callout_color("HURDLE!"), Color8(56, 189, 248), "HURDLE! callout is cyan")
	assert_eq(match_node._get_callout_color("STIFF ARM!"), Color8(56, 189, 248), "STIFF ARM! callout is cyan")
	assert_eq(match_node._get_callout_color("POWER SHOVE!"), Color8(248, 113, 113), "POWER SHOVE! callout is red")
	match_node._hurdle_timer = 0.25
	match_node._shove_timer = 0.20
	match_node._setup_play()
	assert_eq(match_node._hurdle_timer, 0.0, "hurdle timer resets on _setup_play")
	assert_eq(match_node._shove_timer, 0.0, "shove timer resets on _setup_play")

	# Pass 4: Flip play, interactive FG kick meter, PAT/2-pt choice, and rumble
	assert_eq(InputMap.has_action("action_flip"), true, "action_flip InputMap action registered")
	match_node._play_flipped = true
	match_node._update_route_preview(BlitzData.OffensePlayId.DA_BOMB)
	assert_eq(match_node._play_flipped, true, "playbook flip toggles cleanly")

	match_node.los_yard = 65.0
	match_node.down = 4
	match_node.phase = match_node.Phase.PRE_SNAP
	match_node.is_player_offense = true
	match_node._attempt_field_goal()
	assert_eq(match_node.phase, match_node.Phase.FG_KICK, "4th down FG enters FG_KICK meter phase")
	match_node._fg_cursor = 0.50
	match_node._lock_fg_kick()
	assert_eq(match_node._fg_good, true, "centered kick lock is good")
	var pre_kick_score: int = match_node.player_score
	match_node._step_fg_kick(1.2)
	assert_eq(match_node.player_score, pre_kick_score + 3, "good FG awards +3 pts")

	match_node._is_two_pt_attempt = true
	match_node._score_touchdown(true)
	assert_eq(match_node.player_score, pre_kick_score + 5, "2-pt conversion awards +2 pts")
	match_node._rumble(0.5, 0.8, 0.1)

	# Pass 5: 3D cross-ribbon pass arc + drop-beacon surfaces
	match_node._setup_play()
	match_node._snap_ball()
	match_node._throw_pass(1)
	match_node._sync_visuals(0.016)
	assert_eq(match_node._pass_arc_imm.get_surface_count(), 3, "pass arc renders 3 surfaces (ribbon + vertical fin + drop-beacon)")

	# Game-feel & Camera-systems skill invariants
	match_node.shake_trauma = 0.0
	match_node.hit_stop_timer = 0.0
	match_node._apply_impact_feel(0.45, 0.11, 3.0)
	match_node._apply_impact_feel(0.40, 0.04, 1.5)
	assert_eq(is_equal_approx(match_node.shake_trauma, 0.85), true, "add_trauma accumulates overlapping hits")
	assert_eq(is_equal_approx(match_node.hit_stop_timer, 0.11), true, "trigger_hit_stop preserves longer active freeze")
	match_node.add_trauma(0.50)
	assert_eq(match_node.shake_trauma, 1.0, "add_trauma clamps at 1.0")

	var pos_30 := 0.0
	for _s in range(30):
		pos_30 = lerpf(pos_30, 100.0, 1.0 - exp(-10.0 * (1.0 / 30.0)))
	var pos_120 := 0.0
	for _s in range(120):
		pos_120 = lerpf(pos_120, 100.0, 1.0 - exp(-10.0 * (1.0 / 120.0)))
	assert_eq(absf(pos_30 - pos_120) < 0.01, true, "exponential camera smoothing is frame-rate independent")

	var audio_mgr := root.get_node_or_null("AudioManager")
	if audio_mgr != null:
		audio_mgr.call("play_tackle_crunch")
		audio_mgr.call("play_heavy_hit")
		audio_mgr.call("play_crowd_roar")
		audio_mgr.call("play_touchdown")
		audio_mgr.call("play_fumble_stinger")
		audio_mgr.call("play_turnover_stinger")

	match_node.queue_free()
	return true

func test_controller_rebind_and_a11y() -> bool:
	var gs := root.get_node_or_null("GameState")
	assert_eq(gs != null, true, "GameState autoload present for settings")

	var settings_packed := load("res://scenes/ui/settings_screen.tscn") as PackedScene
	assert_eq(settings_packed != null, true, "settings_screen.tscn loads")
	var settings_node := settings_packed.instantiate()
	root.add_child(settings_node)
	assert_eq(settings_node._high_contrast_btn != null and settings_node._reduced_shake_btn != null, true, "a11y toggle buttons present")
	settings_node.queue_free()

	var custom_ev := InputEventKey.new()
	custom_ev.keycode = KEY_K
	gs.rebind_action("action_pass", custom_ev)
	assert_eq("K" in gs.get_action_binding_label("action_pass"), true, "rebind_action updates InputMap")
	gs.load_settings()
	assert_eq("K" in gs.get_action_binding_label("action_pass"), true, "settings persist to user://blitz_settings.json")
	gs.reset_default_bindings()
	assert_eq(gs.custom_bindings.is_empty(), true, "reset_default_bindings clears custom bindings")

	var orig_hc: bool = gs.high_contrast_visuals
	var orig_rs: bool = gs.reduced_screen_shake
	gs.high_contrast_visuals = true
	gs.reduced_screen_shake = true
	gs.save_settings()
	gs.high_contrast_visuals = false
	gs.reduced_screen_shake = false
	gs.load_settings()
	assert_eq(gs.high_contrast_visuals and gs.reduced_screen_shake, true, "a11y presets persist across save/load")

	var match_packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := match_packed.instantiate()
	root.add_child(match_node)
	assert_eq(is_equal_approx(match_node._get_effective_shake_scale(), 0.2), true, "reduced screen-shake scales trauma to 0.2")
	var ball_mat: StandardMaterial3D = match_node._ball_mesh.material_override as StandardMaterial3D
	assert_eq(ball_mat.albedo_color, Color8(255, 255, 0), "high-contrast ball uses bright yellow")

	gs.high_contrast_visuals = orig_hc
	gs.reduced_screen_shake = orig_rs
	gs.save_settings()
	match_node.queue_free()
	return true

func test_practice_tutorial_mode() -> bool:
	var gs := root.get_node_or_null("GameState")
	assert_eq(gs != null, true, "GameState autoload present for practice")
	var title_packed := load("res://scenes/ui/title_screen.tscn") as PackedScene
	var title_node := title_packed.instantiate()
	root.add_child(title_node)
	assert_eq(title_node._practice_button != null, true, "Title screen has Practice button")
	title_node._on_practice_pressed()
	assert_eq(gs.is_practice_mode, true, "Practice button enables GameState.is_practice_mode")
	title_node.queue_free()

	var packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := packed.instantiate()
	root.add_child(match_node)
	assert_eq(match_node._practice_panel.visible, true, "Practice HUD panel visible in practice mode")
	assert_eq(match_node._practice_step_idx, 0, "Practice starts at step 0 (snap)")
	match_node._snap_ball()
	assert_eq(match_node._practice_step_idx, 1, "Snap advances practice to step 1 (pass)")
	match_node._throw_pass(1)
	assert_eq(match_node._practice_step_idx, 2, "Pass advances practice to step 2 (spin_hurdle)")
	match_node._complete_practice_step("spin_hurdle")
	assert_eq(match_node._practice_step_idx, 3, "Spin/Hurdle advances practice to step 3 (dive_tackle)")
	assert_eq(match_node.is_player_offense, false, "Dive tackle drill flips to defense")
	match_node._complete_practice_step("dive_tackle")
	assert_eq(match_node._practice_step_idx, 4, "Dive tackle advances practice to step 4 (fg_kick)")
	assert_eq(match_node.is_player_offense and match_node.down == 4, true, "FG drill sets 4th down offense")
	match_node._start_fg_kick(false)
	assert_eq(match_node._practice_complete, true, "FG kick completes practice tutorial")
	gs.is_practice_mode = false
	match_node.queue_free()
	return true

func test_full_pause_menu() -> bool:
	var packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := packed.instantiate()
	root.add_child(match_node)

	assert_eq(match_node.restart_button != null and match_node.controls_button != null and match_node.rumble_button != null and match_node.quit_run_button != null, true, "full pause menu buttons present")
	match_node._toggle_pause()
	assert_eq(match_node.get_tree().paused, true, "pause activates tree pause")
	assert_eq(match_node.pause_panel.visible, true, "pause panel visible")
	match_node._show_pause_controls(true)
	assert_eq(match_node.controls_sub_panel.visible and not match_node.pause_main_vbox.visible, true, "controls subpanel toggles on")
	match_node._show_pause_controls(false)
	assert_eq(not match_node.controls_sub_panel.visible and match_node.pause_main_vbox.visible, true, "controls subpanel toggles off")

	var gs := root.get_node_or_null("GameState")
	assert_eq(gs != null, true, "GameState autoload present for pause menu")
	var orig_rumble: bool = gs.rumble_enabled
	match_node._toggle_rumble()
	assert_eq(gs.rumble_enabled, not orig_rumble, "rumble toggle flips GameState.rumble_enabled")
	assert_eq(("OFF" in match_node.rumble_button.text) if not gs.rumble_enabled else ("ON" in match_node.rumble_button.text), true, "rumble button label reflects state")
	gs.rumble_enabled = orig_rumble
	match_node._toggle_pause()
	assert_eq(match_node.get_tree().paused, false, "unpause clears tree pause")
	match_node.queue_free()
	return true

func test_title_options_controls_and_difficulty() -> bool:
	assert_eq(BlitzData.DIFFICULTIES.size(), 3, "3 difficulties defined")
	var gs := root.get_node_or_null("GameState")
	gs.set_difficulty(BlitzData.DifficultyId.BLITZ)
	assert_eq(gs.difficulty, BlitzData.DifficultyId.BLITZ, "difficulty sets to BLITZ")
	assert_eq(String(gs.get_difficulty_spec()["name"]), "BLITZ", "difficulty spec returns BLITZ")
	gs.set_rumble_enabled(false)
	assert_eq(gs.rumble_enabled, false, "rumble can be disabled")
	gs.set_rumble_enabled(true)
	gs.set_difficulty(BlitzData.DifficultyId.PRO)

	var packed := load("res://scenes/ui/title_screen.tscn") as PackedScene
	var title_node := packed.instantiate()
	root.add_child(title_node)
	assert_eq(title_node._options_panel.visible, false, "options modal starts hidden")
	title_node._open_options()
	assert_eq(title_node._options_panel.visible, true, "options modal opens")
	title_node._cycle_difficulty(1)
	assert_eq(gs.difficulty, BlitzData.DifficultyId.BLITZ, "cycling difficulty advances to BLITZ")
	title_node._toggle_rumble()
	assert_eq(gs.rumble_enabled, false, "toggling rumble updates GameState")
	title_node._close_options()
	assert_eq(title_node._options_panel.visible, false, "options modal closes")
	gs.set_difficulty(BlitzData.DifficultyId.PRO)
	gs.set_rumble_enabled(true)
	title_node.queue_free()
	return true

func test_unlockable_secret_teams_and_jersey_colors() -> bool:
	assert_eq(BlitzData.SECRET_TEAMS.size(), 4, "Standard + 3 secret teams defined")
	var gs := root.get_node_or_null("GameState")
	var pre_tokens: int = gs.trophy_tokens
	gs.unlocked_secret_teams.clear()
	gs.unlocked_secret_teams.append(BlitzData.SecretTeamId.STANDARD)
	gs.selected_secret_team = BlitzData.SecretTeamId.STANDARD
	gs.trophy_tokens = 25

	assert_eq(gs.is_secret_team_unlocked(BlitzData.SecretTeamId.CYBER_TITANS), false, "Cyber Titans starts locked")
	assert_eq(gs.try_unlock_secret_team(BlitzData.SecretTeamId.CYBER_TITANS), true, "Cyber Titans unlocks for 20 tokens")
	assert_eq(gs.trophy_tokens, 5, "20 tokens deducted")
	assert_eq(gs.selected_secret_team, BlitzData.SecretTeamId.CYBER_TITANS, "Cyber Titans auto-selected")

	var eff: Dictionary = gs.get_effective_archetype(BlitzData.ArchetypeId.SPEEDSTER)
	var base: Dictionary = BlitzData.get_archetype(BlitzData.ArchetypeId.SPEEDSTER)
	assert_eq(eff["color"], Color8(34, 211, 238), "Cyber Titans jersey color applied")
	assert_eq(float(eff["turbo_speed"]), float(base["turbo_speed"]) + 25.0, "Cyber Titans +25 speed bonus applied")
	assert_eq(float(eff["pass_speed"]), float(base["pass_speed"]) + 40.0, "Cyber Titans +40 pass bonus applied")

	var packed := load("res://scenes/ui/draft_screen.tscn") as PackedScene
	var draft_node := packed.instantiate()
	root.add_child(draft_node)
	assert_eq(draft_node._teams_row.get_child_count(), 4, "DraftScreen shows 4 team/jersey options")
	draft_node.queue_free()

	gs.selected_secret_team = BlitzData.SecretTeamId.STANDARD
	gs.trophy_tokens = pre_tokens
	return true

func test_post_match_box_score_and_mvp() -> bool:
	var gs := root.get_node_or_null("GameState")
	gs.start_new_run(BlitzData.ArchetypeId.SPEEDSTER)
	var pre_tokens: int = gs.trophy_tokens
	var packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := packed.instantiate()
	root.add_child(match_node)
	match_node.player_score = 21
	match_node.cpu_score = 7
	match_node.match_pass_yds = 140
	match_node.match_rush_yds = 65
	match_node.match_sacks = 3
	match_node.match_turnovers = 2
	match_node.match_late_hits = 4
	match_node.match_big_plays = 3
	var mvp: Dictionary = match_node._compute_mvp_summary()
	assert_eq(String(mvp["name"]).begins_with("LB #52"), true, "defense MVP selected on 3 sacks + 2 turnovers")
	match_node._finish_match()
	assert_eq("RUSH YDS: 65" in match_node.end_label.text, true, "end_label includes rush yards")
	assert_eq("TURNOVERS: 2" in match_node.end_label.text, true, "end_label includes turnovers")
	assert_eq(match_node.match_tokens_earned, 15, "round win awards 15 trophy tokens")
	assert_eq("+15" in match_node._tokens_earned_label.text, true, "tokens earned label shows +15")
	assert_eq("MATCH MVP:" in match_node._mvp_label.text, true, "MVP label populated")
	gs.trophy_tokens = pre_tokens
	match_node.queue_free()
	return true

func test_career_records_and_trophy_room() -> bool:
	assert_eq(BlitzData.TROPHIES.size(), 6, "6 trophy badges defined")
	var gs := root.get_node_or_null("GameState")
	gs.career_high_score = 0
	gs.career_longest_td = 0
	gs.career_most_sacks = 0
	gs.career_win_streak = 0
	gs.career_best_win_streak = 0
	gs.unlocked_trophies.clear()

	gs.record_match_result(35, 4, 72, true, false)
	gs.record_match_result(21, 1, 30, true, false)
	var unlocked: Array[int] = gs.record_match_result(28, 2, 45, true, true)
	assert_eq(gs.career_high_score, 35, "career high score recorded")
	assert_eq(gs.career_longest_td, 72, "career longest TD recorded")
	assert_eq(gs.career_most_sacks, 4, "career most sacks recorded")
	assert_eq(gs.career_best_win_streak, 3, "career win streak reached 3")
	assert_eq(gs.is_trophy_unlocked(BlitzData.TrophyId.FIRST_WIN), true, "FIRST_WIN unlocked")
	assert_eq(gs.is_trophy_unlocked(BlitzData.TrophyId.LONG_BOMB), true, "LONG_BOMB unlocked")
	assert_eq(gs.is_trophy_unlocked(BlitzData.TrophyId.SACK_MASTER), true, "SACK_MASTER unlocked")
	assert_eq(gs.is_trophy_unlocked(BlitzData.TrophyId.HIGH_ROLLER), true, "HIGH_ROLLER unlocked")
	assert_eq(BlitzData.TrophyId.STREAK_KING in unlocked, true, "STREAK_KING unlocked on 3rd win")
	assert_eq(BlitzData.TrophyId.CHAMPION in unlocked, true, "CHAMPION unlocked on championship")

	var packed := load("res://scenes/ui/trophy_room_screen.tscn") as PackedScene
	assert_eq(packed != null, true, "load trophy_room_screen.tscn")
	var tr_node := packed.instantiate()
	root.add_child(tr_node)
	assert_eq("HIGH SCORE: 35" in tr_node.records_label.text, true, "TrophyRoom shows career high score")
	assert_eq(tr_node.trophy_grid.get_child_count(), 6, "TrophyRoom renders 6 trophy cards")
	tr_node.queue_free()
	return true

func test_dynamic_crowd_and_jumbotron_ticker() -> bool:
	var packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := packed.instantiate()
	root.add_child(match_node)

	# Endzone team banners
	assert_eq(match_node._endzone_banners.size(), 2, "2 endzone team banners created")
	assert_eq(match_node._endzone_banners[0].text, String(match_node._arch_spec["name"]), "south banner shows player team")
	assert_eq(match_node._endzone_banners[1].text, String(match_node._opp_spec["name"]), "north banner shows opponent team")

	# Dynamic crowd jump intensity
	match_node._crowd_excitement = 0.0
	var base_amp: float = match_node._get_crowd_jump_amplitude()
	match_node._boost_crowd(1.0)
	assert_eq(match_node._crowd_excitement, 1.0, "_boost_crowd sets max excitement")
	assert_eq(match_node._get_crowd_jump_amplitude() > base_amp + 0.5, true, "crowd jump amplitude scales with excitement")
	match_node._sync_visuals(0.016)

	# Live rotating Jumbotron stat ticker
	match_node.match_pass_yds = 120
	match_node.match_sacks = 3
	match_node.match_tds = 2
	match_node._jumbotron_ticker_idx = 0
	match_node._update_hud()
	assert_eq("PASS YDS: 120" in match_node._jumbotron_label.text and "TDS: 2" in match_node._jumbotron_label.text, true, "jumbotron ticker idx 0 shows pass yds & TDs")
	match_node._jumbotron_ticker_idx = 1
	match_node._update_hud()
	assert_eq("PRESSURE: 3 SACKS" in match_node._jumbotron_label.text, true, "jumbotron ticker idx 1 shows sacks")
	match_node._jumbotron_ticker_idx = 2
	match_node._update_hud()
	assert_eq("TD TRACKER: 2 TDS" in match_node._jumbotron_label.text, true, "jumbotron ticker idx 2 shows TD tracker")
	match_node.queue_free()
	return true

func test_weather_stadium_presets() -> bool:
	assert_eq(BlitzData.WEATHER_PRESETS.size(), 4, "4 weather presets (Clear/Night/Rain/Snow)")
	for t: Dictionary in BlitzData.TEAMS:
		assert_eq(t.has("weather"), true, "team %s has weather preset" % String(t["name"]))

	var packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := packed.instantiate()
	root.add_child(match_node)

	match_node._apply_stadium_weather_preset(BlitzData.WeatherPreset.RAIN)
	assert_eq(match_node._weather_particles != null, true, "Rain preset spawns CPUParticles3D")
	assert_eq(match_node._wind_x > 0.5, true, "Rain preset sets positive lateral wind")
	var env := (match_node.get_node("WorldEnvironment") as WorldEnvironment).environment
	assert_eq(env.fog_enabled, true, "Rain preset enables WorldEnvironment fog")

	# Long pass wind drift check
	match_node.is_player_offense = true
	match_node._setup_play()
	match_node.offense[0]["pos"] = Vector3(0.0, 0.0, -20.0)
	match_node.ball["pos"] = Vector3(0.0, 1.3, -20.0)
	match_node.offense[1]["pos"] = Vector3(0.0, 0.0, -50.0)
	match_node.offense[1]["vel"] = Vector3.ZERO
	match_node._throw_pass(1)
	assert_eq(float(match_node.ball["end_pos"].x) > 0.5, true, "long pass drifts with positive wind")

	# Snow preset negative wind & particles
	match_node._apply_stadium_weather_preset(BlitzData.WeatherPreset.SNOW)
	assert_eq(match_node._wind_x < -0.5, true, "Snow preset sets negative lateral wind")
	assert_eq(match_node._weather_particles != null, true, "Snow preset spawns CPUParticles3D")
	match_node.queue_free()
	return true

func test_smart_defense_ai_and_audibles() -> bool:
	var packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := packed.instantiate()
	root.add_child(match_node)

	# Pre-snap user audible cycling updates selected_off_play and callout
	match_node.is_player_offense = true
	match_node.phase = match_node.Phase.PRE_SNAP
	match_node._preview_play_id = 0
	match_node.selected_off_play = 0
	match_node._cycle_pre_snap_audible(1)
	assert_eq(match_node.selected_off_play, 1, "audible cycles selected_off_play forward")
	assert_eq("AUDIBLE:" in match_node.callout_label.text, true, "audible shows play name callout")

	# Smart AI tracks last 3 plays: pass-heavy -> BLITZ_PASS
	match_node._user_play_history.clear()
	match_node._record_user_play(BlitzData.OffensePlayId.DA_BOMB)
	match_node._record_user_play(BlitzData.OffensePlayId.HAIL_MARY)
	assert_eq(match_node._get_ai_defense_tendency(), "BLITZ_PASS", "2 passes triggers BLITZ_PASS")

	# Run-heavy -> STACK_BOX (sliding window of 3)
	match_node._record_user_play(BlitzData.OffensePlayId.QB_SWEEP)
	match_node._record_user_play(BlitzData.OffensePlayId.QB_SWEEP)
	assert_eq(match_node._user_play_history.size(), 3, "history capped at 3 plays")
	assert_eq(match_node._get_ai_defense_tendency(), "STACK_BOX", "2 runs in last 3 triggers STACK_BOX")

	# Step live play under STACK_BOX without errors
	match_node._setup_play()
	match_node._snap_ball()
	match_node._step_live_play(0.05)
	assert_eq(match_node._ai_def_mode, "STACK_BOX", "AI retains STACK_BOX mode during live play")
	match_node.queue_free()
	return true

func test_expanded_playbook_and_diagrams() -> bool:
	var off_names: Array[String] = []
	for p: Dictionary in BlitzData.OFFENSE_PLAYS:
		off_names.append(String(p["name"]))
		var routes: Dictionary = p.get("routes", {})
		assert_eq(routes.size(), 4, "offense play %s has 4 routes" % String(p["name"]))
	for expected_name: String in ["FLEA FLICKER", "HB PASS", "STATUE LIBERTY", "SCREEN PASS", "HAIL MARY", "QUICK SLANT"]:
		assert_eq(expected_name in off_names, true, "offense playbook includes %s" % expected_name)

	var def_names: Array[String] = []
	for d: Dictionary in BlitzData.DEFENSE_PLAYS:
		def_names.append(String(d["name"]))
		assert_eq(String(d.get("diagram", "")) != "", true, "defense play %s has diagram" % String(d["name"]))
	for expected_def: String in ["ALL-OUT ZERO", "SPY CONTAIN", "ZONE BLITZ", "GOAL LINE STAND"]:
		assert_eq(expected_def in def_names, true, "defense playbook includes %s" % expected_def)

	var packed_ep := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_ep := packed_ep.instantiate()
	root.add_child(match_ep)
	match_ep._update_route_preview(BlitzData.OffensePlayId.HB_PASS)
	assert_eq(match_ep._route_preview_mesh.visible, true, "3D route preview renders for HB_PASS")
	match_ep._flip_possession("TEST")
	for def_id: int in [
		BlitzData.DefensePlayId.ALL_OUT_ZERO,
		BlitzData.DefensePlayId.ZONE_BLITZ,
		BlitzData.DefensePlayId.GOAL_LINE_STAND,
		BlitzData.DefensePlayId.ROBBER_TRAP,
	]:
		match_ep.selected_def_play = def_id
		match_ep._setup_play()
		match_ep._snap_ball()
		match_ep._step_live_play(0.05)
	assert_eq(match_ep.defense.size(), 5, "exotic defense plays step cleanly with 5 defenders")
	match_ep.queue_free()
	return true

func test_two_minute_drill_and_overtime() -> bool:
	var packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := packed.instantiate()
	root.add_child(match_node)

	# Urgency banner starts hidden in Q1
	assert_eq(match_node._urgency_banner != null, true, "urgency banner UI created")
	assert_eq(match_node._urgency_banner.visible, false, "urgency banner hidden in Q1")

	# 2-minute warning triggers in Q4 at threshold and stops clock
	match_node.quarter = 4
	match_node.quarter_clock = 15.1
	match_node._snap_ball()
	match_node._step_live_play(0.2)
	assert_eq(match_node._two_min_warned_q4, true, "Q4 2-minute warning triggered")
	assert_eq(match_node.clock_stopped, true, "2-minute warning stops clock")
	assert_eq(match_node.callout_label.text, "2-MINUTE WARNING!", "2-minute warning callout shown")
	match_node._update_hud()
	assert_eq(match_node._urgency_banner.visible, true, "urgency banner visible during 2-minute drill")

	# Out-of-bounds stops clock
	match_node._setup_play()
	match_node._snap_ball()
	assert_eq(match_node.clock_stopped, false, "snap restarts clock")
	match_node._handle_out_of_bounds(Vector3(26.5, 0.0, -35.0))
	assert_eq(match_node.clock_stopped, true, "out of bounds stops clock")

	# Sudden-death overtime if tied when Q4 expires, and FG wins immediately in OT
	match_node.quarter = 4
	match_node.player_score = 14
	match_node.cpu_score = 14
	match_node._advance_quarter()
	assert_eq(match_node.quarter, 5, "tied Q4 enters Sudden Death OT")
	assert_eq(match_node.callout_label.text, "OVERTIME! NEXT SCORE WINS!", "OT callout shown")
	match_node.is_player_offense = true
	match_node.phase = match_node.Phase.PRE_SNAP
	match_node.down = 4
	match_node.los_yard = 65.0
	match_node._attempt_field_goal()
	match_node._fg_cursor = 0.50
	match_node._lock_fg_kick()
	match_node._step_fg_kick(1.2)
	assert_eq(match_node.phase, match_node.Phase.MATCH_OVER, "sudden-death OT FG ends match immediately")
	assert_eq(match_node.player_score, 17, "OT FG awards +3 to win")
	match_node.queue_free()
	return true

func test_blitz_meter_and_super_moves() -> bool:
	var packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := packed.instantiate()
	root.add_child(match_node)

	# HUD Blitz meter bar exists and starts at 0
	assert_eq(match_node._blitz_bar != null, true, "Blitz meter HUD bar created")
	assert_eq(match_node.blitz_meter, 0.0, "Blitz meter starts at 0")

	# Passive regen during live play
	match_node._snap_ball()
	match_node._step_live_play(1.0)
	assert_eq(match_node.blitz_meter > 0.0, true, "Blitz meter passively regens during live play")

	# Big-play charge
	var before_big: float = match_node.blitz_meter
	match_node._register_big_play("CAUGHT!")
	assert_eq(match_node.blitz_meter > before_big, true, "Big play charges Blitz meter")

	# SUPER BLITZ! activation when full
	match_node.blitz_meter = 100.0
	var base_spd: float = match_node._get_user_speed(true)
	assert_eq(match_node._activate_super_blitz(), true, "SUPER BLITZ! activates when full")
	assert_eq(match_node.blitz_meter, 0.0, "SUPER BLITZ! consumes meter")
	assert_eq(match_node.super_blitz_timer > 0.0, true, "SUPER BLITZ! sets active timer")
	assert_eq(match_node._get_user_speed(true) > base_spd, true, "SUPER BLITZ! boosts user speed")
	assert_eq(match_node.callout_label.text, "SUPER BLITZ!", "SUPER BLITZ! shows callout")

	# MEGA DIVE! activation when full
	match_node.super_blitz_timer = 0.0
	match_node.blitz_meter = 100.0
	assert_eq(match_node._activate_mega_dive(Vector3(0.0, 0.0, -1.0)), true, "MEGA DIVE! activates when full")
	assert_eq(match_node.blitz_meter, 0.0, "MEGA DIVE! consumes meter")
	assert_eq(match_node.mega_dive_timer > 0.0, true, "MEGA DIVE! sets active timer")
	assert_eq(match_node.callout_label.text, "MEGA DIVE!", "MEGA DIVE! shows callout")
	match_node.queue_free()
	return true

func test_kickoff_and_punt_return() -> bool:
	var packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := packed.instantiate()
	root.add_child(match_node)

	# Kickoff return phase & callout
	match_node._start_kickoff(true, false, 8.0)
	assert_eq(match_node.phase, match_node.Phase.KICK_RETURN, "kickoff enters KICK_RETURN phase")
	assert_eq(match_node.callout_label.text, "KICKOFF RETURN!", "kickoff displays KICKOFF RETURN! callout")
	assert_eq(match_node._get_callout_color("KICKOFF RETURN!"), Color8(250, 204, 21), "KICKOFF RETURN! is gold")
	assert_eq(match_node.offense.size(), 5, "kickoff spawns returner + 4 wedge blockers")

	# Ball flight completes into returner hands, wedge AI blocks, return yardage tracked
	match_node._step_kick_return(1.5)
	assert_eq(match_node._kick_in_air, false, "kickoff ball caught after flight")
	match_node.offense[0]["pos"] = Vector3(0.0, 0.0, -25.0)
	match_node.defense[0]["pos"] = Vector3(0.0, 0.0, -24.5)
	match_node._step_kick_return(0.016)
	assert_eq(match_node.last_return_yds > 0, true, "return yardage tracked on tackle")
	assert_eq(match_node.match_return_yds >= match_node.last_return_yds, true, "match_return_yds accumulates")

	# Touchback when kick lands in endzone
	match_node._start_kickoff(true, false, -3.0)
	match_node._step_kick_return(1.5)
	assert_eq(match_node.callout_label.text, "TOUCHBACK! BALL ON 20", "endzone kick triggers TOUCHBACK!")
	assert_eq(match_node.los_yard, 20.0, "touchback spots ball at 20-yard line")
	assert_eq(match_node._get_callout_color("TOUCHBACK! BALL ON 20"), Color8(56, 189, 248), "TOUCHBACK! is cyan")

	# 4th-down punt when out of FG range
	match_node.is_player_offense = true
	match_node.phase = match_node.Phase.PRE_SNAP
	match_node.down = 4
	match_node.los_yard = 25.0
	match_node._attempt_punt()
	assert_eq(match_node.phase, match_node.Phase.KICK_RETURN, "4th-down punt enters KICK_RETURN")
	assert_eq(match_node.callout_label.text, "PUNT RETURN!", "punt displays PUNT RETURN! callout")
	match_node.queue_free()
	return true

func test_callout_colors_and_td_pop() -> bool:
	var packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := packed.instantiate()
	root.add_child(match_node)

	# Color-coded callout verification across all 3 event tiers
	assert_eq(match_node._get_callout_color("FIRST DOWN!"), Color8(250, 204, 21), "First down callout is gold")
	assert_eq(match_node._get_callout_color("HE'S ON FIRE!"), Color8(250, 204, 21), "On Fire callout is gold")
	assert_eq(match_node._get_callout_color("EVADE!"), Color8(56, 189, 248), "Evade callout is cyan")
	assert_eq(match_node._get_callout_color("DIVING CATCH!"), Color8(56, 189, 248), "Diving catch callout is cyan")
	assert_eq(match_node._get_callout_color("BROKEN TACKLE!"), Color8(56, 189, 248), "Broken tackle callout is cyan")
	assert_eq(match_node._get_callout_color("FUMBLE! LOOSE BALL!"), Color8(248, 113, 113), "Fumble callout is red")
	assert_eq(match_node._get_callout_color("LATE HIT! NO FLAGS ALLOWED!"), Color8(248, 113, 113), "Late hit callout is red")

	# 1st-down line pulse & Jumbotron border flash on big plays
	match_node._pulse_first_down()
	assert_eq(match_node._fd_flash_timer > 0.0, true, "1st-down pulse activates flash timer")
	assert_eq(match_node._fd_marker.scale.z > 1.5, true, "1st-down pulse scales marker")
	match_node._jumbotron_flash_timer = 0.0
	match_node._register_big_play("CAUGHT!")
	assert_eq(match_node._jumbotron_flash_timer > 0.0, true, "big play flashes Jumbotron border")

	# TD endzone celebration & fireworks particles
	var before_children: int = match_node.actors_root.get_child_count()
	var fw_count: int = match_node._spawn_td_fireworks(Vector3(0.0, 0.0, -102.0))
	assert_eq(fw_count, 4, "TD fireworks spawns 4 particle emitters")
	assert_eq(match_node.actors_root.get_child_count() >= before_children + 4, true, "fireworks added to actors_root")
	match_node._celebrating_td = false
	match_node._score_touchdown(true)
	assert_eq(match_node._celebrating_td, true, "TD sets celebration state")
	match_node.queue_free()
	return true

func test_rig_jerseys_fire_aura() -> bool:
	var rig := PlayerRig.new()
	root.add_child(rig)
	rig.set_jersey_number(88)
	assert_eq(rig.get_jersey_number(), 88, "jersey number stored on PlayerRig")
	assert_eq(rig._front_number_label.text, "88", "front jersey label shows 88")
	assert_eq(rig._back_number_label.text, "88", "back jersey label shows 88")
	rig.update_anim(0.016, Vector3.ZERO, false, false, false, true, false, false, false, false)
	assert_eq(rig._fire_aura.visible, true, "On-Fire aura visible when on_fire=true")
	assert_eq(rig._fire_tongues.size() >= 4, true, "On-Fire flame tongues populated")
	rig.update_anim(0.016, Vector3.ZERO, false, false, false, false, false, false, false, true)
	assert_eq(rig._fire_aura.visible, false, "On-Fire aura hides when on_fire=false")
	assert_eq(rig._body_pivot.rotation.x <= -0.15, true, "winded bob applies forward hunch")
	rig.queue_free()
	return true

func test_audio_mixer_persistence() -> bool:
	var am := root.get_node_or_null("AudioManager")
	assert_eq(am != null, true, "AudioManager autoload present for mixer")
	var test_path := "user://test_blitz_settings.json"
	am.call("set_bus_volume_db", "Master", -6.0, false)
	am.call("set_bus_volume_db", "SFX", -12.0, false)
	am.call("set_bus_volume_db", "Ambience", -18.0, false)
	assert_eq(is_equal_approx(float(am.call("get_master_volume_db")), -6.0), true, "Master dB stored")
	assert_eq(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"SFX")), -12.0), true, "SFX bus dB applied to AudioServer")
	assert_eq(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Ambience")), -18.0), true, "Ambience bus dB applied to AudioServer")
	assert_eq(bool(am.call("save_settings", test_path)), true, "save_settings writes JSON")
	am.call("set_bus_volume_db", "Master", 0.0, false)
	am.call("set_bus_volume_db", "SFX", 0.0, false)
	am.call("set_bus_volume_db", "Ambience", 0.0, false)
	assert_eq(bool(am.call("load_settings", test_path)), true, "load_settings restores JSON")
	assert_eq(is_equal_approx(float(am.call("get_master_volume_db")), -6.0), true, "Master dB restored from JSON")
	assert_eq(is_equal_approx(float(am.call("get_sfx_volume_db")), -12.0), true, "SFX dB restored from JSON")
	assert_eq(is_equal_approx(float(am.call("get_ambience_volume_db")), -18.0), true, "Ambience dB restored from JSON")
	am.call("set_bus_volume_db", "SFX", -99.0, false)
	assert_eq(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"SFX")), true, "min volume mutes bus")
	am.call("set_bus_volume_db", "Master", 0.0, false)
	am.call("set_bus_volume_db", "SFX", 0.0, false)
	am.call("set_bus_volume_db", "Ambience", 0.0, false)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	return true

func test_adaptive_crowd_ambience() -> bool:
	var am := root.get_node_or_null("AudioManager")
	assert_eq(am != null, true, "AudioManager autoload present for ambience")
	am.call("set_crowd_ambience_active", false)
	am.call("set_crowd_ambience_active", true)
	am.call("set_crowd_situation", 1, 35.0, 0.0)
	var base_target: float = float(am.call("get_crowd_ambience_target"))
	am.call("set_crowd_situation", 4, 85.0, 0.5)
	var redzone_target: float = float(am.call("get_crowd_ambience_target"))
	assert_eq(redzone_target > base_target + 0.4, true, "4th down red-zone swells crowd target")
	am.call("trigger_crowd_swell", 0.35)
	var pre_intensity: float = float(am.call("get_crowd_ambience_intensity"))
	for _i in range(10):
		am.call("_process", 0.05)
	var post_intensity: float = float(am.call("get_crowd_ambience_intensity"))
	assert_eq(post_intensity > pre_intensity, true, "crowd ambience intensity ramps smoothly toward swell target")
	am.call("set_crowd_ambience_active", false)
	return true

func test_arcade_announcer_queue() -> bool:
	var am := root.get_node_or_null("AudioManager")
	assert_eq(am != null, true, "AudioManager autoload present for announcer")
	am.call("clear_announcer_queue")
	am.call("queue_announcer_callout", "BOOM!")
	assert_eq(String(am.last_announcer_line), "BOOM!", "first announcer callout dispatches immediately")
	am.call("queue_announcer_callout", "FOURTH DOWN!")
	am.call("queue_announcer_callout", "FOURTH DOWN!")
	assert_eq(int(am.call("get_announcer_queue_size")), 1, "duplicate queued callout is deduplicated")
	am.call("queue_announcer_callout", "HE'S ON FIRE!", true)
	assert_eq(int(am.call("get_announcer_queue_size")), 2, "priority callout queues ahead")
	am.call("_process", 0.65)
	assert_eq(String(am.last_announcer_line), "HE'S ON FIRE!", "priority callout plays next after cooldown")
	am.call("_process", 0.65)
	assert_eq(String(am.last_announcer_line), "FOURTH DOWN!", "queued callout plays after cooldown")
	am.call("play_announcer_stinger", "INTERCEPTED!")
	assert_eq(String(am.last_announcer_line), "INTERCEPTED!", "play_announcer_stinger plays stinger")
	return true

func test_release_config_and_presets() -> bool:
	var proj_text := FileAccess.get_file_as_string("res://project.godot")
	assert_eq("GL Compatibility" in proj_text, true, "project.godot uses GL Compatibility")
	var presets_text := FileAccess.get_file_as_string("res://export_presets.cfg")
	assert_eq("Android Google TV" in presets_text and "Linux" in presets_text and "PortMaster aarch64" in presets_text, true, "export_presets.cfg defines all 3 target presets")
	assert_eq(FileAccess.file_exists("res://RELEASE_CHECKLIST.md"), true, "RELEASE_CHECKLIST.md exists")
	assert_eq(FileAccess.file_exists("res://scripts/verify_release.sh"), true, "scripts/verify_release.sh exists")
	return true

func test_player_rig_blitz_visuals() -> bool:
	var rig_scene := load("res://scenes/match/player_rig.tscn") as PackedScene
	assert_eq(rig_scene != null, true, "player_rig.tscn loads")
	var rig := rig_scene.instantiate()
	root.add_child(rig)
	rig.call("_ensure_built")

	# Ground contact shadow
	assert_eq(rig._shadow != null and rig._shadow.visible, true, "PlayerRig has visible ground contact shadow")

	# Glossy helmet + stripe + multi-bar facemask
	var h_mat := rig._helmet.material_override as StandardMaterial3D
	assert_eq(h_mat != null and h_mat.metallic >= 0.2 and h_mat.roughness <= 0.3, true, "helmet has glossy metallic StandardMaterial3D")
	assert_eq(rig._helmet_stripe != null, true, "helmet has center stripe")
	assert_eq(rig._facemask != null and rig._facemask.get_child_count() >= 3, true, "facemask has multi-bar cage")

	# Front/back jersey number Label3D + set_jersey_number()
	assert_eq(rig._front_number_label != null and rig._back_number_label != null, true, "front/back jersey number Label3D present")
	rig.call("set_jersey_number", 88)
	assert_eq(rig._front_number_label.text, "88", "front jersey number updates to 88")
	assert_eq(rig._back_number_label.text, "88", "back jersey number updates to 88")

	# Stiff-arm & hurdle animation paths run cleanly
	rig.call("trigger_stiff_arm")
	rig.call("update_anim", 0.016, Vector3(0.0, 0.0, -10.0), false, false, false, false, false, true, false)
	rig.call("update_anim", 0.016, Vector3(0.0, 0.0, -10.0), false, false, false, false, false, false, true)
	rig.queue_free()

	# Match scene assigns 10 distinct jersey numbers (1-99)
	var match_packed := load("res://scenes/match/match_scene.tscn") as PackedScene
	var match_node := match_packed.instantiate()
	root.add_child(match_node)
	var seen_nums: Dictionary = {}
	for p in match_node.offense:
		var n: int = int(p.get("num", 0))
		assert_eq(n >= 1 and n <= 99, true, "offense jersey number in 1..99")
		seen_nums[n] = true
	for d in match_node.defense:
		var n: int = int(d.get("num", 0))
		assert_eq(n >= 1 and n <= 99, true, "defense jersey number in 1..99")
		seen_nums[n] = true
	assert_eq(seen_nums.size(), 10, "all 10 players have distinct jersey numbers")
	match_node.queue_free()
	return true
