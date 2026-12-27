# `blitz-godot` — Handoff Notes for Next Session

## Current State (Verified)
- **Repo:** `~/git/blitz-godot` (Godot `4.8.stable`, `GL Compatibility` renderer, 1P roguelite *NFL Blitz* + *Tape to Tape* loop).
- **Wired & Passing:** `tests/test_runner.gd` (**30/30 passing**), 60-frame headless smoke checks clean on `scenes/main.tscn` and `scenes/match/match_scene.tscn`.
- **Implemented:**
  - Full 1P Roguelite flow: Title -> Archetype Draft -> 4-Round Bracket -> Relic Draft -> Halftime Chaos -> Boss Curse Pact -> 3D Match.
  - Pre-snap Playbook cards with mini-turf `PlayDiagram` route/blitz drawings (`scripts/data/blitz_data.gd`, `scenes/match/match_scene.gd`).
  - Articulated `PlayerRig` (`scenes/match/player_rig.tscn` + `player_rig.gd`), hit-stop timers, 3D dive hop, dynamic pass-flight camera FOV.
- **Latest Video Capture:** `/home/pepper-pancoast/.gemini/antigravity-cli/brain/ece6eeb9-f9fd-4244-8315-4195effcc59f/blitz3d_v2_demo.mp4` (Microsoft Edge is now registered as default `video/mp4` handler).

## Feedback From Watching `blitz3d_v2_demo.mp4`
Paul's reaction: *"everyone basically stopped, it was kind of neat, but i couldn't see like the tackling or passing or anything. i feel like we have a lot to do."*

### Priority Visual & Gameplay Upgrades for Next Session
1. **Make Passing Unmistakably Readable:**
   - Larger/spinning 3D football mesh with a glowing **pass-arc trail** (`ImmediateMesh` / ribbon / particles) and a **turf landing target ring** (`X` / pulsing circle) so throws and trajectories pop on screen.
2. **Make Tackling & Hits Visceral:**
   - Distinct tackle collision states: defender lunge/wrap, carrier knockback impulse, hit-flash + turf dust/spark particles, flying helmet/knockdown physics, and clear **late-hit** collisions after the whistle.
3. **Keep All 10 Players Dynamically Moving (No "Frozen/Stopping" Feel):**
   - Add O-line / D-line trench engagement at the snap, smarter defender pursuit angles (not clumping at one point), and receivers continuing to block/scramble after a catch or throw.
4. **Upgrade 3D Stadium & Broadcast Look:**
   - Replace the bare green slab + black void with: stadium stands/bleachers, animated/colored crowd, stadium floodlight towers, painted yard numbers (`10`–`50`), team endzone art, and a tighter *Blitz*-style broadcast/chase camera angle with richer lighting/shadows.
5. **Better Gameplay Verification Videos:**
   - Record real unscripted/input-driven plays showing: (a) snap + O-line clash + WR routes, (b) visible pass arc + catch, (c) big tackle/fumble + particles, and (d) post-whistle late hit.

## Suggested Prompt for New Session
> Read `~/git/blitz-godot/HANDOFF_NOTES.md` and let's tackle the 3D visuals, readable pass arc/target, visceral tackling/particles, and stadium atmosphere so `blitz-godot` looks and plays like real *NFL Blitz*.
