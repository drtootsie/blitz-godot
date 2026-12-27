# Blitz-Godot: Retrospective & Next-Session Polish Plan

**Status:** Passes 1–5 complete (`68/68` tests passing in `tests/test_runner.gd`; `blitz_godot_tv.apk` + `blitz_godot.pck` exported and verified under `GL Compatibility`).

---

## 1. Retrospective: What We Built

### Pass 1 — 3D Stadium, Pass Readability, Tackling & 10-Player AI
- **Player Rigs (`scenes/match/player_rig.gd`):** Added helmets, facemasks, shoulder pads, `trigger_hit_flash()` (0.20s emission flash), `set_helmet_visible()`, idle breathing bob, and sharper knockdown/dive poses.
- **Lighting & Post-Processing (`scenes/match/match_scene.tscn`):** Enabled ACES/Reinhard tonemapping (`tonemap_mode = 2`), `glow_enabled`, and stronger directional lighting (`light_energy = 1.45`).
- **Stadium Atmosphere (`scenes/match/match_scene.gd`):** Built 4-sided tiered bleachers, animated `MultiMeshInstance3D` crowd, 4 corner floodlight towers with `OmniLight3D`s, painted `10`–`50` yard numbers, hash marks, and endzone `Label3D`s.
- **Passing & Tackling:** Scaled up football with white laces and spiral spin; added `ImmediateMesh` glowing pass-arc ribbon and pulsing turf landing target ring + `X`; added `CPUParticles3D` turf/spark bursts, flying helmets, and directional knockbacks.
- **AI & Separation:** Added boids-style teammate separation, RB trench pass-protection, post-catch WR blocking, WR scramble/weave after routes finish, and split defense (2 rushers, 2 CBs with cushion, 1 deep safety).

### Pass 2 — Core *NFL Blitz* Gameplay Feel
- **Camera & Goalpost Occlusion:** Added orange endzone corner pylons, moved own goalpost to `z = 9.5`, and clamped offensive camera `target_cam.z <= 8.2` so goalposts never block QB dropback.
- **Broken Tackles & Spin Evades:** Added `break_chance` in `_step_player_offense` with knockback, stun, hit flash, and `"SPIN EVADE!"` / `"BROKEN TACKLE!"` callouts.
- **Pass Defense & Readability:** Added tighter pass breakup/INT tuning (28% INT vs 72% `"PASS DEFLECTED! INCOMPLETE!"`) and open/tight/covered WR badge colors (green/gold/red).
- **Play-Over & Callouts:** Added `CalloutLabel` scale-bounce tween and a `1.85s` `PLAY_OVER` late-hit window.

### Pass 3 — Jumbotron, Shockwaves, Dives & On-Fire
- **3D Jumbotron:** North-endzone scoreboard (`_jumbotron_label`) updating live with score, quarter, clock, and `ON FIRE!`.
- **Shockwaves & Dives:** Added expanding shockwave rings on tackles/fumbles/blasts/late hits, Turbo+`B` `"AIRBORNE DIVE!"`, `B`-in-air `"DIVING CATCH!"` (`1.45x` catch radius), yardage callouts (`+X YDS! FIRST DOWN!`, `SACKED!`), multi-target post-whistle late hits, and On-Fire ember trail.

### Pass 4 — Full *NFL Blitz* Controls, Kicking, PAT/2-Pt & Haptics (AI-DLC)
- **Ball-Carrier & Defense Face-Button Moves:** Added `Y` **HURDLE!** / Turbo+`Y` **STIFF ARM!** on offense, ball-in-air WR steering (`45%` blend), and `A` **POWER SHOVE!** on defense (`1.30x` tackle radius + guaranteed `big_hit`).
- **Controller Rumble (`_rumble`):** Wired `Input.start_joy_vibration` across tackles, sacks, fumbles, late hits, stiff arms, kicks, and touchdowns.
- **Interactive 3D Field Goal & PAT/2-Pt Choice:** Added `Phase.FG_KICK` oscillating kick meter (`[A]` lock + 3D parabolic flight through the uprights) and `Phase.PAT_CHOICE` (`[A] PAT KICK +1` / `[B] 2-PT BLITZ +2` from the 5-yard line).
- **Playbook Flip (`action_flip`):** Added `LB`/`RB` (`Q`/`E`) pre-snap route mirroring in both 3D route previews and live route execution.
- **Git & Packaging:** Initialized `main` git repos for both `blitz-godot` and `blitz-retro-bowl`, installed Godot 4.8 export templates + Android `build-tools/36.1.0` & `cmdline-tools/latest`, and built `build/android/blitz_godot_tv.apk` + `build/portmaster/blitz_godot.pck`.

---

## 2. Technical Lessons Learned
- **GDScript 2.0 `Variant` Inference:** `Dictionary` values are `Variant`, so `var x := dict["pos"] - other["pos"]` fails headless/strict type inference. Always use explicit types (`var hit_dir: Vector3 = ...`, `var d: float = ...`).
- **GL Compatibility Renderer:** `CPUParticles3D`, `ImmediateMesh`, `MultiMeshInstance3D`, `Label3D`, and `OmniLight3D` all work cleanly under OpenGL ES 3 (`--rendering-driver opengl3`).
- **Fast Visual Verification:** Temporary Movie Maker capture (`xvfb-run` + `godot4 --write-movie` + `ffmpeg`) catches camera occlusion, pass-arc visibility, and pacing issues much faster than headless tests alone. Remember to delete any `_demo_capture.*` files afterward.

---

## 3. Polish Backlog (Next Session)

### Priority 1: User Defense Feel (`scenes/match/match_scene.gd`)
- **Big-Hit Dive Tackle Bonus:** When the user connects on a `DIVE TACKLE!` (`juke_timer > 0.0` in `_step_player_defense`), guarantee heavy knockback, boost fumble chance (e.g., 35%), trigger a shockwave ring, and show `"CRUSHED!"`.
- **Sack & TFL Feedback:** Detect sacks behind the line of scrimmage on user defense and fire `"SACK!"` + crowd roar + camera punch.
- **Active Defender Clarity:** Make the user-controlled defender ring/arrow pop more clearly against turf and crowd colors, especially on `action_switch`.

### Priority 2: Audio Punch (`autoload/audio_manager.gd`)
- Currently `AudioManager` only has 6 basic `AudioStreamGenerator` sine+noise tones (`play_ui_move`, `play_ui_confirm`, `play_whistle`, `play_pass`, `play_tackle`, `play_touchdown`).
- Add:
  - **Crowd Roar / Cheer:** Filtered noise swell on Touchdowns, Big Gains, Sacks, and Interceptions.
  - **Heavy Hit Crunch:** Layered low thud + crisp pad crack for big tackles, broken tackles, and post-whistle late hits.
  - **Turnover / Fumble Stinger & On-Fire Igniter:** Distinct arcade audio cues so big momentum swings feel unmistakable.

### Priority 3: On-Field Visual Polish (`scenes/match/match_scene.gd`, `scenes/match/player_rig.gd`)
- **Color-Coded `CalloutLabel`:** Tint callouts by event type (gold for TD / 1st Down / On Fire, cyan for Spin Evade / Diving Catch, red/orange for Tackle / Sack / Fumble / Late Hit).
- **3D First-Down & Turnover Pop:** Pulse the 1st-down line or flash the Jumbotron border on TDs, 1st downs, and turnovers.
- **Celebration / Endzone Flair:** Give the ball carrier a quick victory pose/spike or fireworks burst in the endzone on a Touchdown.

### Priority 4: Playbook, Pacing & Hardware Verification
- **Play-Call / Route Variety Check:** Verify offensive play selection, blitz packages, and rogue-lite relic synergies (`EXPLOSIVE_TACKLES`, `SHOCKWAVE_BLITZ`, `GIANT_GOALPOSTS`) feel balanced across a full quarter.
- **Gamepad & Target Smoke Check:** Verify `InputMap` actions (`move_*`, `action_pass`, `action_switch`, `action_juke`, `action_turbo`, `action_signature`, `action_pause`) work smoothly with a Bluetooth Xbox controller for Google TV (`LEANBACK_LAUNCHER`) and PortMaster `aarch64`.

### Long-Term Goal: 8-Bit *Retro Bowl*-Style *Blitz*
- Keep `blitz-godot` as the flagship **3D *NFL Blitz* arcade roguelite**, and as a future separate project/mode build a **2D 8-bit *Retro Bowl* meets *Blitz*** edition (top-down sprite field, slingshot/quick-read passing, and *Blitz* late hits/On-Fire).

---

## 4. Prompt for New Session

Copy and paste this into a fresh session:

```text
Read ~/git/blitz-godot/RETRO_AND_POLISH.md and let's tackle the polish backlog:
1. Upgrade User Defense feel in scenes/match/match_scene.gd (big-hit dive tackle bonus + 35% fumble + "CRUSHED!", user "SACK!" callout, clearer active-defender indicator).
2. Upgrade procedural arcade audio in autoload/audio_manager.gd (layered heavy tackle crunch, crowd roar on TDs/sacks/INTs, fumble/late-hit stingers).
3. Color-code CalloutLabel by play type, add TD endzone celebration/fireworks + Jumbotron flash, and verify everything passes tests/test_runner.gd plus a short gameplay capture.
```
